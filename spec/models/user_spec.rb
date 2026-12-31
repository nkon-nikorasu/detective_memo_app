require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'バリデーションチェック' do
    it "正しい情報ならユーザーを作成できる" do
      user = build(:user)

      expect(user).to be_valid
    end

    it "メールアドレスがない場合は無効" do
      user = build(:user, email: nil)

      expect(user).to be_invalid
    end

    it "パスワードがない場合は無効" do
      user = build(:user, password: nil)

      expect(user).to be_invalid
    end

    it "メールアドレスが重複している場合は無効" do
      user = create(:user)
      duplicate_user = build(:user, email: user.email)

      expect(duplicate_user).to be_invalid
    end
  end

  describe ".from_omniauth" do
    let(:auth) do
      OmniAuth::AuthHash.new(
        provider: "google_oauth2",
        uid: "123456789",
        info: {
          email: "google_user@example.com",
          email_verified: true
        }
      )
    end

    it "初回のGoogle認証でユーザーを作成できる" do
      expect {
        User.from_omniauth(auth)
      }.to change(User, :count).by(1)

      user = User.find_by!(email: auth.info.email)

      expect(user.provider).to eq("google_oauth2")
      expect(user.uid).to eq("123456789")
      expect(user.encrypted_password).to be_present
    end
  end
end
