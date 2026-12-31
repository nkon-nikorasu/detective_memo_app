require 'rails_helper'

RSpec.describe "Sessions", type: :request do
  describe "POST /users/sign_in" do
    context "通常登録ユーザーの場合" do
      let!(:user) { create(:user) }

      it "正しいパスワードでログインできる" do
        post user_session_path, params: {
          user: {
            email: user.email,
            password: "password"
          }
        }

        get incidents_path
        expect(response).to have_http_status(:ok)
      end
    end

    context "Google認証ユーザーの場合" do
      let!(:oauth_user) do
        create(:user,
               provider: "google_oauth2",
               uid: "123456789")
      end

      it "正しいパスワードでもログインできない" do
        post user_session_path, params: {
          user: {
            email: oauth_user.email,
            password: "password"
          }
        }

        get incidents_path
        expect(response).to redirect_to(new_user_session_path)
      end
    end
  end
end
