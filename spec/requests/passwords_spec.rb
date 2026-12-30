require 'rails_helper'

RSpec.describe "Passwords", type: :request do
  include ActiveSupport::Testing::TimeHelpers
  let!(:user) { create(:user) }

  describe "POST /users/password" do
    context "登録済みのメールアドレスの場合" do
      it "パスワード再設定メールが生成される" do
        expect {
          post user_password_path, params: {
            user: { email: user.email }
          }
        }.to change { ActionMailer::Base.deliveries.count }.by(1)

        mail = ActionMailer::Base.deliveries.last
        expect(mail.to).to eq([ user.email ])
      end
    end

    context "未登録のメールアドレスの場合" do
      it "パスワード再設定メールが生成されない" do
        expect {
          post user_password_path, params: {
            user: { email: "unknown@example.com" }
          }
        }.not_to change { ActionMailer::Base.deliveries.count }
      end
    end

    context "メールアドレスの登録状況にかかわらず" do
      it "同様の応答を返す" do
        post user_password_path, params: {
          user: { email: user.email }
        }

        registered_status = response.status
        registered_location = response.location
        registered_notice = flash[:notice]

        post user_password_path, params: {
          user: { email: "unknown@example.com" }
        }

        expect(response).to have_http_status(:redirect)
        expect(response.status).to eq(registered_status)
        expect(response.location).to eq(registered_location)
        expect(flash[:notice]).to be_present
        expect(flash[:notice]).to eq(registered_notice)
      end
    end
  end

  describe "PATCH /users/password" do
    context "有効なトークンの場合" do
      it "パスワードを変更できる" do
        token = user.send_reset_password_instructions

        patch user_password_path, params: {
          user: {
            reset_password_token: token,
            password: "new_password",
            password_confirmation: "new_password"
          }
        }

        expect(response).to have_http_status(:redirect)
        expect(user.reload.valid_password?("new_password")).to be true
        expect(user.valid_password?("password")).to be false
      end
    end

    context "無効なトークンの場合" do
      it "パスワードを変更できない" do
        user.send_reset_password_instructions

        patch user_password_path, params: {
          user: {
            reset_password_token: "invalid_token",
            password: "new_password",
            password_confirmation: "new_password"
          }
        }

        expect(user.reload.valid_password?("password")).to be true
        expect(user.valid_password?("new_password")).to be false
      end
    end

    context "有効期限切れのトークンの場合" do
      it "パスワードを変更できない" do
        token = user.send_reset_password_instructions

        travel_to 7.hours.from_now do
          patch user_password_path, params: {
            user: {
              reset_password_token: token,
              password: "new_password",
              password_confirmation: "new_password"
            }
          }

          expect(user.reload.valid_password?("password")).to be true
          expect(user.valid_password?("new_password")).to be false
        end
      end
    end

    context "使用済みのトークンの場合" do
      it "パスワードを再度変更できない" do
        token = user.send_reset_password_instructions

        patch user_password_path, params: {
          user: {
            reset_password_token: token,
            password: "new_password",
            password_confirmation: "new_password"
          }
        }

        expect(user.reload.valid_password?("new_password")).to be true

        sign_out user

        patch user_password_path, params: {
          user: {
            reset_password_token: token,
            password: "another_password",
            password_confirmation: "another_password"
          }
        }

        expect(user.reload.valid_password?("new_password")).to be true
        expect(user.valid_password?("another_password")).to be false
      end
    end

    context "パスワード再設定に成功した場合" do
      it "自動的にログインする" do
        token = user.send_reset_password_instructions

        patch user_password_path, params: {
          user: {
            reset_password_token: token,
            password: "new_password",
            password_confirmation: "new_password"
          }
        }

        expect(user.reload.valid_password?("new_password")).to be true

        get incidents_path

        expect(response).to have_http_status(:ok)
      end
    end
  end
end
