require 'rails_helper'

RSpec.describe "IncidentTimes", type: :system do
  let(:user) { create(:user) }
  let(:incident) { create(:incident, user: user) }

  before do
    login_as(user)
  end

  describe "時系列の新規作成" do
    context "入力内容が正しい場合" do
      it "時系列を作成できる" do
        visit incident_incident_times_path(incident)

        # フォームを表示
        click_link "時系列登録"

        within "#time-record-form" do
          fill_in "incident_time_year", with: "2026"
          fill_in "incident_time_month", with: "9"
          fill_in "incident_time_date", with: "10"
          fill_in "incident_time_hour", with: "12"
          fill_in "incident_time_minute", with: "30"
          fill_in "incident_time_second", with: "15"
          fill_in "incident_time_body", with: "事件が発生した"

          click_button "登録"
        end

        # Turboなどの処理完了を待つ
        expect(page).to have_content("事件が発生した")

        incident_time = IncidentTime.last

        expect(incident_time).to be_present
        expect(incident_time.year).to eq(2026)
        expect(incident_time.month).to eq(9)
        expect(incident_time.date).to eq(10)
        expect(incident_time.hour).to eq(12)
        expect(incident_time.minute).to eq(30)
        expect(incident_time.second).to eq(15)
        expect(incident_time.body).to eq("事件が発生した")
      end
    end

    context "本文が空の場合" do
      it "時系列を作成できない" do
        visit incident_incident_times_path(incident)

        click_link "時系列登録"

        within "#time-record-form" do
          fill_in "incident_time_year", with: "2026"
          fill_in "incident_time_month", with: "9"
          fill_in "incident_time_date", with: "10"
          fill_in "incident_time_body", with: ""

          click_button "登録"
        end

        expect(page).to have_content("行動・移動を入力してください")

        expect(
          IncidentTime.where(incident: incident).count
        ).to eq(0)
      end
    end
  end

  describe "移動ボタンの表示制御" do
    context "時系列が1件の場合" do
      let!(:first) { create(:incident_time, incident: incident) }

      it "上下の移動ボタンが表示されない" do
        visit incident_incident_times_path(incident)

        within "#time-record-#{first.id}" do
          expect(page).to have_no_css('button[aria-label="上に移動"]')
          expect(page).to have_no_css('button[aria-label="下に移動"]')
        end
      end
    end

    context "時系列が3件の場合" do
      let!(:first) { create(:incident_time, incident: incident) }
      let!(:second) { create(:incident_time, incident: incident) }
      let!(:third) { create(:incident_time, incident: incident) }

      it "先頭・中間・末尾で移動ボタンが正しく表示される" do
        visit incident_incident_times_path(incident)

        within "#time-record-#{first.id}" do
          expect(page).to have_no_css('button[aria-label="上に移動"]')
          expect(page).to have_css('button[aria-label="下に移動"]')
        end

        within "#time-record-#{second.id}" do
          expect(page).to have_css('button[aria-label="上に移動"]')
          expect(page).to have_css('button[aria-label="下に移動"]')
        end

        within "#time-record-#{third.id}" do
          expect(page).to have_css('button[aria-label="上に移動"]')
          expect(page).to have_no_css('button[aria-label="下に移動"]')
        end
      end
    end
  end

  describe "時系列の並び替え" do
    let!(:first) { create(:incident_time, incident: incident) }
    let!(:second) { create(:incident_time, incident: incident) }
    let!(:third) { create(:incident_time, incident: incident) }

    it "上ボタンで時系列を上に移動できる" do
      visit incident_incident_times_path(incident)

      within "#time-record-#{second.id}" do
        find('button[aria-label="上に移動"]').click
      end

      expect(page).to have_css(
        "#table-time-record > tr:nth-child(1)#time-record-#{second.id}"
      )

      expect(all("#table-time-record > tr").map { |row| row[:id] }).to eq(
        [
          "time-record-#{second.id}",
          "time-record-#{first.id}",
          "time-record-#{third.id}"
        ]
      )

      expect(second.reload.position).to eq(1)
      expect(first.reload.position).to eq(2)
      expect(third.reload.position).to eq(3)

      within "#time-record-#{second.id}" do
        expect(page).to have_no_css('button[aria-label="上に移動"]')
        expect(page).to have_css('button[aria-label="下に移動"]')
      end
    end

    it "下ボタンで時系列を下に移動できる" do
      visit incident_incident_times_path(incident)

      within "#time-record-#{second.id}" do
        find('button[aria-label="下に移動"]').click
      end

      expect(page).to have_css(
        "#table-time-record > tr:nth-child(3)#time-record-#{second.id}"
      )

      expect(all("#table-time-record > tr").map { |row| row[:id] }).to eq(
        [
          "time-record-#{first.id}",
          "time-record-#{third.id}",
          "time-record-#{second.id}"
        ]
      )

      expect(first.reload.position).to eq(1)
      expect(third.reload.position).to eq(2)
      expect(second.reload.position).to eq(3)

      within "#time-record-#{second.id}" do
        expect(page).to have_css('button[aria-label="上に移動"]')
        expect(page).to have_no_css('button[aria-label="下に移動"]')
      end
    end
  end

  describe "Turbo Streamによる移動ボタンの更新" do
    let!(:first) { create(:incident_time, incident: incident) }
    let!(:second) { create(:incident_time, incident: incident) }

    it "新規登録後に移動ボタンの表示が更新される" do
      visit incident_incident_times_path(incident)

      within "#time-record-#{second.id}" do
        expect(page).to have_no_css('button[aria-label="下に移動"]')
      end

      click_link "時系列登録"

      within "#time-record-form" do
        fill_in "incident_time_body", with: "新しい時系列"
        click_button "登録"
      end

      expect(page).to have_content("新しい時系列")

      new_time = incident.incident_times.find_by!(body: "新しい時系列")

      expect(page).to have_css("#table-time-record > tr", count: 3)

      within "#time-record-#{second.id}" do
        expect(page).to have_css('button[aria-label="上に移動"]')
        expect(page).to have_css('button[aria-label="下に移動"]')
      end

      within "#time-record-#{new_time.id}" do
        expect(page).to have_css('button[aria-label="上に移動"]')
        expect(page).to have_no_css('button[aria-label="下に移動"]')
      end

      expect(new_time.position).to eq(3)
    end

    it "先頭削除後に移動ボタンの表示が更新される" do
      third = create(:incident_time, incident: incident)

      visit incident_incident_times_path(incident)

      accept_confirm do
        within "#time-record-#{first.id}" do
          click_link "削除"
        end
      end

      expect(page).to have_no_css("#time-record-#{first.id}")

      within "#time-record-#{second.id}" do
        expect(page).to have_no_css('button[aria-label="上に移動"]')
        expect(page).to have_css('button[aria-label="下に移動"]')
      end

      expect(second.reload.position).to eq(1)
      expect(third.reload.position).to eq(2)
      expect(IncidentTime.exists?(first.id)).to be false
    end

    it "末尾削除後に移動ボタンの表示が更新される" do
      third = create(:incident_time, incident: incident)

      visit incident_incident_times_path(incident)

      accept_confirm do
        within "#time-record-#{third.id}" do
          click_link "削除"
        end
      end

      expect(page).to have_no_css("#time-record-#{third.id}")

      within "#time-record-#{second.id}" do
        expect(page).to have_css('button[aria-label="上に移動"]')
        expect(page).to have_no_css('button[aria-label="下に移動"]')
      end

      expect(first.reload.position).to eq(1)
      expect(second.reload.position).to eq(2)
      expect(IncidentTime.exists?(third.id)).to be false
    end

    it "編集後も移動ボタンの表示と並び順が維持される" do
      visit incident_incident_times_path(incident)

      within "#time-record-#{first.id}" do
        click_link "更新"
      end

      within "#time-record-form" do
        fill_in "incident_time_body", with: "編集後の時系列"
        click_button "更新"
      end

      expect(page).to have_content("編集後の時系列")

      within "#time-record-#{first.id}" do
        expect(page).to have_no_css('button[aria-label="上に移動"]')
        expect(page).to have_css('button[aria-label="下に移動"]')
      end

      within "#time-record-#{second.id}" do
        expect(page).to have_css('button[aria-label="上に移動"]')
        expect(page).to have_no_css('button[aria-label="下に移動"]')
      end

      expect(all("#table-time-record > tr").map { |row| row[:id] }).to eq(
        [
          "time-record-#{first.id}",
          "time-record-#{second.id}"
        ]
      )

      expect(first.reload.body).to eq("編集後の時系列")
      expect(first.position).to eq(1)
      expect(second.reload.position).to eq(2)
    end
  end
end
