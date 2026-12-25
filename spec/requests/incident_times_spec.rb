require 'rails_helper'

RSpec.describe "IncidentTimes", type: :request do
  let(:user) { create(:user) }
  let(:incident) { create(:incident, user: user) }

  let!(:first) { create(:incident_time, incident: incident) }
  let!(:second) { create(:incident_time, incident: incident) }

  before do
    sign_in user
  end

  describe "PATCH /move_higher" do
    it "時系列を上に移動できる" do
      patch move_higher_incident_incident_time_path(incident, second)

      expect(response).to have_http_status(:see_other)
      expect(first.reload.position).to eq(2)
      expect(second.reload.position).to eq(1)
    end

    it "時系列一覧にリダイレクトする" do
      patch move_higher_incident_incident_time_path(incident, second)

      expect(response).to redirect_to(
        incident_incident_times_path(incident, anchor: "table-time-record")
      )
    end
  end

  describe "PATCH /move_lower" do
    it "時系列を下に移動できる" do
      patch move_lower_incident_incident_time_path(incident, first)

      expect(response).to have_http_status(:see_other)
      expect(first.reload.position).to eq(2)
      expect(second.reload.position).to eq(1)
    end

    it "時系列一覧にリダイレクトする" do
      patch move_lower_incident_incident_time_path(incident, first)

      expect(response).to redirect_to(
        incident_incident_times_path(incident, anchor: "table-time-record")
      )
    end
  end

  describe "他ユーザーの事件へのアクセス制御" do
    let(:other_user) { create(:user) }
    let(:other_incident) { create(:incident, user: other_user) }

    let!(:other_first) do
      create(:incident_time, incident: other_incident)
    end

    let!(:other_second) do
      create(:incident_time, incident: other_incident)
    end

    it "他ユーザーの時系列を上に移動できない" do
      patch move_higher_incident_incident_time_path(
        other_incident, other_second
      )

      expect(response).to have_http_status(:not_found)
      expect(other_first.reload.position).to eq(1)
      expect(other_second.reload.position).to eq(2)
    end

    it "他ユーザーの時系列を下に移動できない" do
      patch move_lower_incident_incident_time_path(
        other_incident, other_first
      )

      expect(response).to have_http_status(:not_found)
      expect(other_first.reload.position).to eq(1)
      expect(other_second.reload.position).to eq(2)
    end

    it "自分の事件IDと他ユーザーの時系列IDを組み合わせても操作できない" do
      patch move_higher_incident_incident_time_path(
        incident, other_second
      )

      expect(response).to have_http_status(:not_found)
      expect(other_first.reload.position).to eq(1)
      expect(other_second.reload.position).to eq(2)
    end
  end

  describe "未ログイン時のアクセス制御" do
    before do
      sign_out user
    end

    it "未ログインでは時系列を移動できない" do
      patch move_higher_incident_incident_time_path(incident, second)

      expect(response).to redirect_to(new_user_session_path)
      expect(first.reload.position).to eq(1)
      expect(second.reload.position).to eq(2)
    end
  end

  describe "GETによる並び替えの拒否" do
    it "GETでは時系列を上に移動できない" do
      get move_higher_incident_incident_time_path(incident, second)

      expect(response).to have_http_status(:not_found)
      expect(first.reload.position).to eq(1)
      expect(second.reload.position).to eq(2)
    end

    it "GETでは時系列を下に移動できない" do
      get move_lower_incident_incident_time_path(incident, first)

      expect(response).to have_http_status(:not_found)
      expect(first.reload.position).to eq(1)
      expect(second.reload.position).to eq(2)
    end
  end

  describe "同一ユーザーの別事件へのアクセス制御" do
    let(:another_incident) { create(:incident, user: user) }

    let!(:another_first) do
      create(:incident_time, incident: another_incident)
    end

    let!(:another_second) do
      create(:incident_time, incident: another_incident)
    end

    it "別事件の時系列IDを指定しても上に移動できない" do
      patch move_higher_incident_incident_time_path(
        incident, another_second
      )

      expect(response).to have_http_status(:not_found)

      expect(first.reload.position).to eq(1)
      expect(second.reload.position).to eq(2)

      expect(another_first.reload.position).to eq(1)
      expect(another_second.reload.position).to eq(2)
    end

    it "別事件の時系列IDを指定しても下に移動できない" do
      patch move_lower_incident_incident_time_path(
        incident, another_first
      )

      expect(response).to have_http_status(:not_found)

      expect(first.reload.position).to eq(1)
      expect(second.reload.position).to eq(2)

      expect(another_first.reload.position).to eq(1)
      expect(another_second.reload.position).to eq(2)
    end
  end
end
