require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'admin authorization' do
    before do
      # Mock Rails credentials
      allow(Rails.application.credentials).to receive(:admin_emails).and_return(['mihirsanjay@tamu.edu'])
    end

    context 'when user email is in authorized admin list' do
      let(:admin_email) { 'mihirsanjay@tamu.edu' }
      
      it 'returns true for authorized_admin?' do
        user = create(:user, email: admin_email)
        expect(user.authorized_admin?).to be true
      end

      it 'automatically assigns admin role on creation' do
        user = build(:user, email: admin_email, role: nil)
        user.save!
        expect(user.role).to eq('admin')
      end

      it 'assigns admin role during OAuth creation' do
        auth_hash = double(
          provider: 'google_oauth2',
          uid: '12345',
          info: double(
            email: admin_email,
            name: 'Mihir Sanjay'
          )
        )

        user = User.from_google(auth_hash)
        expect(user.role).to eq('admin')
      end
    end

    context 'when user email is not in authorized admin list' do
      let(:regular_email) { 'student@tamu.edu' }
      
      it 'returns false for authorized_admin?' do
        user = create(:user, email: regular_email)
        expect(user.authorized_admin?).to be false
      end

      it 'does not assign admin role on creation' do
        user = create(:user, email: regular_email, role: nil)
        expect(user.role).to be_nil
      end

      it 'does not assign admin role during OAuth creation' do
        auth_hash = double(
          provider: 'google_oauth2',
          uid: '67890',
          info: double(
            email: regular_email,
            name: 'Regular Student'
          )
        )

        user = User.from_google(auth_hash)
        expect(user.role).to be_nil
      end
    end
  end

  describe 'role validation' do
    it 'allows valid roles' do
      %w[student course_moderator admin].each do |role|
        user = build(:user, role: role)
        expect(user).to be_valid
      end
    end

    it 'rejects invalid roles' do
      user = build(:user, role: 'invalid_role')
      expect(user).not_to be_valid
      expect(user.errors[:role]).to include('is not included in the list')
    end

    it 'allows nil role' do
      user = build(:user, role: nil)
      expect(user).to be_valid
    end
  end
end
