require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'admin authorization' do
    let(:config_data) do
      {
        'development' => ['dev_admin@tamu.edu'],
        'test' => ['test_admin@tamu.edu'],
        'production' => ['prod_admin@tamu.edu']
      }
    end

    before do
      allow(File).to receive(:exist?).and_return(true)
      allow(YAML).to receive(:load_file).and_return(config_data)
      User.instance_variable_set(:@admin_emails, nil)
    end

    after do
      User.instance_variable_set(:@admin_emails, nil)
    end

    describe '.admin_emails' do
      it 'loads environment specific admin emails' do
        expect(User.admin_emails).to contain_exactly('test_admin@tamu.edu')
      end
    end

    context 'when user email is in authorized admin list for the current environment' do
      let(:admin_email) { 'test_admin@tamu.edu' }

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
            name: 'Test Admin'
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

    context 'when environment is production' do
      let(:production_email) { 'prod_admin@tamu.edu' }
      let(:production_env) { ActiveSupport::StringInquirer.new('production') }

      before do
        allow(Rails).to receive(:env).and_return(production_env)
        User.instance_variable_set(:@admin_emails, nil)
      end

      it 'does not auto assign admin role on creation' do
        user = create(:user, email: production_email, role: nil)
        expect(user.role).not_to eq('admin')
      end

      it 'does not assign admin role during OAuth creation' do
        auth_hash = double(
          provider: 'google_oauth2',
          uid: '99999',
          info: double(
            email: production_email,
            name: 'Prod Admin'
          )
        )

        user = User.from_google(auth_hash)
        expect(user.role).not_to eq('admin')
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
