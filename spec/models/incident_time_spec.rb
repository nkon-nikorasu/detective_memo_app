require 'rails_helper'

RSpec.describe IncidentTime, type: :model do
  describe "バリデーション" do
    it "すべての値が正しければ有効" do
      incident_time = build(:incident_time)

      expect(incident_time).to be_valid
    end

    describe "year" do
      it "nilでも有効" do
        incident_time = build(:incident_time, year: nil)

        expect(incident_time).to be_valid
      end

      it "0なら有効" do
        incident_time = build(:incident_time, year: 0)

        expect(incident_time).to be_valid
      end

      it "9999なら有効" do
        incident_time = build(:incident_time, year: 9999)

        expect(incident_time).to be_valid
      end

      it "-1なら無効" do
        incident_time = build(:incident_time, year: -1)

        expect(incident_time).to be_invalid
      end

      it "10000なら無効" do
        incident_time = build(:incident_time, year: 10_000)

        expect(incident_time).to be_invalid
      end

      it "小数なら無効" do
        incident_time = build(:incident_time, year: 2026.5)

        expect(incident_time).to be_invalid
      end
    end

    describe "month" do
      it "nilでも有効" do
        incident_time = incident_time = build(:incident_time, year: 2026, month: nil, date: nil, hour: nil, minute: nil, second: nil)

        expect(incident_time).to be_valid
      end

      it "1なら有効" do
        incident_time = build(:incident_time, month: 1)

        expect(incident_time).to be_valid
      end

      it "12なら有効" do
        incident_time = build(:incident_time, month: 12)

        expect(incident_time).to be_valid
      end

      it "0なら無効" do
        incident_time = build(:incident_time, month: 0)

        expect(incident_time).to be_invalid
      end

      it "13なら無効" do
        incident_time = build(:incident_time, month: 13)

        expect(incident_time).to be_invalid
      end
    end

    describe "date" do
      it "1なら有効" do
        incident_time = build(:incident_time, date: 1)

        expect(incident_time).to be_valid
      end

      it "31なら有効" do
        incident_time = build(:incident_time, month: 10, date: 31)

        expect(incident_time).to be_valid
      end

      it "0なら無効" do
        incident_time = build(:incident_time, date: 0)

        expect(incident_time).to be_invalid
      end

      it "32なら無効" do
        incident_time = build(:incident_time, date: 32)

        expect(incident_time).to be_invalid
      end
    end

    describe "hour" do
      it "1なら有効" do
        incident_time = build(:incident_time, hour: 1)

        expect(incident_time).to be_valid
      end

      it "23なら有効" do
        incident_time = build(:incident_time, hour: 23)

        expect(incident_time).to be_valid
      end

      it "0なら有効" do
        incident_time = build(:incident_time, hour: 0)

        expect(incident_time).to be_valid
      end

      it "24なら無効" do
        incident_time = build(:incident_time, hour: 24)

        expect(incident_time).to be_invalid
      end
    end

    describe "minute" do
      it "1なら有効" do
        incident_time = build(:incident_time, minute: 1)

        expect(incident_time).to be_valid
      end

      it "59なら有効" do
        incident_time = build(:incident_time, minute: 59)

        expect(incident_time).to be_valid
      end

      it "0なら有効" do
        incident_time = build(:incident_time, minute: 0)

        expect(incident_time).to be_valid
      end

      it "60なら無効" do
        incident_time = build(:incident_time, minute: 60)

        expect(incident_time).to be_invalid
      end
    end

    describe "second" do
      it "1なら有効" do
        incident_time = build(:incident_time, second: 1)

        expect(incident_time).to be_valid
      end

      it "59なら有効" do
        incident_time = build(:incident_time, second: 59)

        expect(incident_time).to be_valid
      end

      it "0なら有効" do
        incident_time = build(:incident_time, second: 0)

        expect(incident_time).to be_valid
      end

      it "60なら無効" do
        incident_time = build(:incident_time, second: 60)

        expect(incident_time).to be_invalid
      end
    end

    describe "日付と時刻の組み合わせ" do
      context "有効な組み合わせ" do
        it "年月日と時分秒を指定できる" do
          incident_time = build(
            :incident_time,
            year: 2026,
            month: 9,
            date: 18,
            hour: 13,
            minute: 30,
            second: 20
          )

          expect(incident_time).to be_valid
        end

        it "月日と時刻を指定できる" do
          incident_time = build(
            :incident_time,
            year: nil,
            month: 9,
            date: 18,
            hour: 13
          )

          expect(incident_time).to be_valid
        end

        it "日と時刻を指定できる" do
          incident_time = build(
            :incident_time,
            year: nil,
            month: nil,
            date: 18,
            hour: 13
          )

          expect(incident_time).to be_valid
        end

        it "時刻だけを指定できる" do
          incident_time = build(
            :incident_time,
            year: nil,
            month: nil,
            date: nil,
            hour: 13,
            minute: 30,
            second: 20
          )

          expect(incident_time).to be_valid
        end

        it "分と秒だけを指定できる" do
          incident_time = build(
            :incident_time,
            year: nil,
            month: nil,
            date: nil,
            hour: nil,
            minute: 30,
            second: 20
          )

          expect(incident_time).to be_valid
        end

        it "秒だけを指定できる" do
          incident_time = build(
            :incident_time,
            year: nil,
            month: nil,
            date: nil,
            hour: nil,
            minute: nil,
            second: 20
          )

          expect(incident_time).to be_valid
        end
      end

      context "無効な組み合わせ" do
        it "年と日の間で月を省略できない" do
          incident_time = build(
            :incident_time,
            year: 2026,
            month: nil,
            date: 18,
            hour: nil,
            minute: nil,
            second: nil
          )

          expect(incident_time).to be_invalid
        end

        it "年と時刻だけは指定できない" do
          incident_time = build(
            :incident_time,
            year: 2026,
            month: nil,
            date: nil,
            hour: 13
          )

          expect(incident_time).to be_invalid
        end

        it "年月と時刻だけは指定できない" do
          incident_time = build(
            :incident_time,
            year: 2026,
            month: 9,
            date: nil,
            hour: 13
          )

          expect(incident_time).to be_invalid
        end

        it "月と時刻だけは指定できない" do
          incident_time = build(
            :incident_time,
            year: nil,
            month: 9,
            date: nil,
            hour: 13
          )

          expect(incident_time).to be_invalid
        end

        it "日付と分秒を組み合わせる場合は時が必要" do
          incident_time = build(
            :incident_time,
            year: nil,
            month: 9,
            date: 18,
            hour: nil,
            minute: 30,
            second: 20
          )

          expect(incident_time).to be_invalid
        end
      end
    end

    describe "実在する日付" do
      it "2024年2月29日は有効" do
        incident_time = build(
          :incident_time,
          year: 2024,
          month: 2,
          date: 29
        )

        expect(incident_time).to be_valid
      end

      it "2026年2月29日は無効" do
        incident_time = build(
          :incident_time,
          year: 2026,
          month: 2,
          date: 29
        )

        expect(incident_time).to be_invalid
      end

      it "4月31日は無効" do
        incident_time = build(
          :incident_time,
          year: nil,
          month: 4,
          date: 31
        )

        expect(incident_time).to be_invalid
      end

      it "年が不明な2月29日は有効" do
        incident_time = build(
          :incident_time,
          year: nil,
          month: 2,
          date: 29
        )

        expect(incident_time).to be_valid
      end
    end

    describe "body" do
      it "bodyがない場合は無効" do
        incident_time = build(:incident_time, body: nil)

        expect(incident_time).to be_invalid
      end

      it "30文字以内なら有効" do
        incident_time = build(:incident_time, body: "あ" * 30)

        expect(incident_time).to be_valid
      end

      it "31文字なら無効" do
        incident_time = build(:incident_time, body: "あ" * 31)

        expect(incident_time).to be_invalid
      end
    end
  end

  describe "並び順の管理" do
    let(:incident) { create(:incident) }
    let(:other_incident) { create(:incident) }

    it "同じ事件内でpositionが順番に設定される" do
      first = create(:incident_time, incident: incident)
      second = create(:incident_time, incident: incident)
      third = create(:incident_time, incident: incident)

      expect(first.reload.position).to eq(1)
      expect(second.reload.position).to eq(2)
      expect(third.reload.position).to eq(3)
    end

    it "別の事件ではpositionが1から設定される" do
      create(:incident_time, incident: incident)
      create(:incident_time, incident: incident)

      other_time = create(:incident_time, incident: other_incident)

      expect(other_time.position).to eq(1)
    end

    it "事件の先頭の時系列を上に移動しても別の事件に影響しない" do
      other_time = create(:incident_time, incident: other_incident)
      first = create(:incident_time, incident: incident)

      expect {
        first.move_higher
      }.not_to change { other_time.reload.position }
    end

    it "事件の末尾の時系列を下に移動しても別の事件に影響しない" do
      last = create(:incident_time, incident: incident)
      other_time = create(:incident_time, incident: other_incident)

      expect {
        last.move_lower
      }.not_to change { other_time.reload.position }
    end

    it "同じ事件内で時系列を上に移動できる" do
      first = create(:incident_time, incident: incident)
      second = create(:incident_time, incident: incident)
      third = create(:incident_time, incident: incident)

      second.move_higher

      expect(first.reload.position).to eq(2)
      expect(second.reload.position).to eq(1)
      expect(third.reload.position).to eq(3)
    end

    it "同じ事件内で時系列を下に移動できる" do
      first = create(:incident_time, incident: incident)
      second = create(:incident_time, incident: incident)
      third = create(:incident_time, incident: incident)

      second.move_lower

      expect(first.reload.position).to eq(1)
      expect(second.reload.position).to eq(3)
      expect(third.reload.position).to eq(2)
    end

    it "先頭の時系列を上に移動しても並び順が変化しない" do
      first = create(:incident_time, incident: incident)
      second = create(:incident_time, incident: incident)

      first.move_higher

      expect(first.reload.position).to eq(1)
      expect(second.reload.position).to eq(2)
    end

    it "末尾の時系列を下に移動しても並び順が変化しない" do
      first = create(:incident_time, incident: incident)
      second = create(:incident_time, incident: incident)

      second.move_lower

      expect(first.reload.position).to eq(1)
      expect(second.reload.position).to eq(2)
    end

    it "時系列を削除すると残りのpositionが詰められる" do
      first = create(:incident_time, incident: incident)
      second = create(:incident_time, incident: incident)
      third = create(:incident_time, incident: incident)

      second.destroy!

      expect(first.reload.position).to eq(1)
      expect(third.reload.position).to eq(2)
    end

    it "時系列を削除した後も新しい時系列は末尾に追加される" do
      first = create(:incident_time, incident: incident)
      second = create(:incident_time, incident: incident)
      third = create(:incident_time, incident: incident)

      second.destroy!

      new_time = create(:incident_time, incident: incident)

      expect(first.reload.position).to eq(1)
      expect(third.reload.position).to eq(2)
      expect(new_time.reload.position).to eq(3)
    end

    it "時系列を並び替えても別ユーザーの時系列に影響しない" do
      user = create(:user)
      other_user = create(:user)

      own_incident = create(:incident, user: user)
      other_incident = create(:incident, user: other_user)

      first = create(:incident_time, incident: own_incident)
      second = create(:incident_time, incident: own_incident)

      other_first = create(:incident_time, incident: other_incident)
      other_second = create(:incident_time, incident: other_incident)

      second.move_higher

      expect(first.reload.position).to eq(2)
      expect(second.reload.position).to eq(1)

      expect(other_first.reload.position).to eq(1)
      expect(other_second.reload.position).to eq(2)
    end

    it "時系列を削除しても別ユーザーの時系列に影響しない" do
      user = create(:user)
      other_user = create(:user)

      own_incident = create(:incident, user: user)
      other_incident = create(:incident, user: other_user)

      first = create(:incident_time, incident: own_incident)
      second = create(:incident_time, incident: own_incident)

      other_first = create(:incident_time, incident: other_incident)
      other_second = create(:incident_time, incident: other_incident)

      first.destroy!

      expect(second.reload.position).to eq(1)

      expect(other_first.reload.position).to eq(1)
      expect(other_second.reload.position).to eq(2)
    end
  end
end
