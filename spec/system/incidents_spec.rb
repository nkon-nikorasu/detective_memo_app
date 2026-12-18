require 'rails_helper'

RSpec.describe "Incident", type: :system do
  let(:user) { create(:user) }

  before do
    login_as(user)
  end

  describe "事件メモの新規作成" do
    context "入力内容が正しい場合" do
      before do
        visit incidents_path

        click_link "新規作成"

        within "#incident-form" do
          fill_in "事件名", with: "殺人事件"
          select "殺人", from: "タグ"
          fill_in "説明", with: "事件についてのテスト内容"

          click_button "登録"
        end

        expect(page).to have_content("殺人事件")
      end

      it "事件メモを作成できる" do
        incident = user.incidents.find_by!(name: "殺人事件")

        expect(page).to have_current_path(incident_path(incident))
        expect(incident.body).to eq("事件についてのテスト内容")
      end

      it "詳細画面からヘッダーを使って一覧画面に戻れる" do
        incident = user.incidents.find_by!(name: "殺人事件")
        expect(page).to have_current_path(incident_path(incident))

        within "header" do
          click_link "事件記録一覧"
        end

        expect(page).to have_current_path(incidents_path)
        expect(page).to have_content("殺人事件")
        expect(page).to have_no_css("dialog[open]")
        expect(page).to have_no_css('[data-controller="redirect"]', visible: :all)
      end

      it "ブラウザの戻る操作で最新の一覧画面を表示できる" do
        incident = user.incidents.find_by!(name: "殺人事件")
        expect(page).to have_current_path(incident_path(incident))

        page.go_back

        expect(page).to have_current_path(incidents_path)
        expect(page).to have_content("殺人事件")
        expect(page).to have_no_css("dialog[open]")
        expect(page).to have_no_css('[data-controller="redirect"]', visible: :all)
      end
    end
  end
end
