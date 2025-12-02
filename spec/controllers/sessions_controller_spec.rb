require 'rails_helper'

RSpec.describe "Sessions", type: :request do
  describe 'GET /auth/google_oauth2/callback' do
    let(:auth_hash) do
      OmniAuth::AuthHash.new({
        provider: 'google_oauth2',
        uid: '123456789',
        info: {
          name: 'John Doe',
          email: 'john.doe@tamu.edu'
        }
      })
    end

    before do
      OmniAuth.config.test_mode = true
      OmniAuth.config.mock_auth[:google_oauth2] = auth_hash
    end

    context 'with valid @tamu.edu email' do
      let(:config_path) { Rails.root.join('config', 'admin_emails.yml') }

      it 'creates a new user and redirects to role selection' do
        expect {
          get '/auth/google_oauth2/callback'
        }.to change(User, :count).by(1)

        expect(response).to redirect_to(select_role_path)
        expect(flash[:notice]).to include('Welcome! Please select your role to continue.')
      end

      context 'when email is listed as an authorized admin' do
        let(:admin_email) { auth_hash.info.email }

        before do
          User.instance_variable_set(:@admin_emails, nil)

          allow(File).to receive(:exist?).and_wrap_original do |method, *args|
            args.first == config_path ? true : method.call(*args)
          end

          allow(YAML).to receive(:load_file).and_wrap_original do |method, path|
            path == config_path ? { Rails.env => [admin_email] } : method.call(path)
          end
        end

        it 'auto assigns admin role to new user and redirects to dashboard' do
          expect {
            get '/auth/google_oauth2/callback'
          }.to change(User, :count).by(1)

          user = User.find_by(email: admin_email)
          expect(user).to be_present
          expect(user.role).to eq('admin')
          expect(response).to redirect_to(dashboard_path)
          expect(flash[:notice]).to eq('Successfully signed in!')
        end

        it 'keeps existing admin role and redirects to dashboard' do
          existing = create(:user,
            email: admin_email,
            provider: 'google_oauth2',
            google_uid: auth_hash.uid,
            role: 'admin'
          )

          expect {
            get '/auth/google_oauth2/callback'
          }.not_to change(User, :count)

          expect(existing.reload.role).to eq('admin')
          expect(response).to redirect_to(dashboard_path)
          expect(flash[:notice]).to eq('Successfully signed in!')
        end
      end

      context 'when auto admin assignment is disabled' do
        let(:admin_email) { auth_hash.info.email }

        before do
          User.instance_variable_set(:@admin_emails, nil)
          allow(User).to receive(:auto_assign_admin?).and_return(false)

          allow(File).to receive(:exist?).and_wrap_original do |method, *args|
            args.first == config_path ? true : method.call(*args)
          end

          allow(YAML).to receive(:load_file).and_wrap_original do |method, path|
            path == config_path ? { Rails.env => [admin_email] } : method.call(path)
          end
        end

        it 'keeps role unset and redirects to role selection' do
          get '/auth/google_oauth2/callback'

          user = User.find_by(email: admin_email)
          expect(user).to be_present
          expect(user.role).to be_nil
          expect(response).to redirect_to(select_role_path)
          expect(flash[:notice]).to include('Please select your role')
        end
      end

      it 'signs in existing user with role and redirects to dashboard' do
        user = create(:user,
          email: 'john.doe@tamu.edu',
          provider: 'google_oauth2',
          google_uid: '123456789',
          role: 'student'
        )

        expect {
          get '/auth/google_oauth2/callback'
        }.not_to change(User, :count)

        expect(response).to redirect_to(dashboard_path)
        expect(flash[:notice]).to include('Successfully signed in!')
      end

      it 'signs in existing user without role and redirects to role selection' do
        user = create(:user,
          email: 'john.doe@tamu.edu',
          provider: 'google_oauth2',
          google_uid: '123456789',
          role: nil
        )

        expect {
          get '/auth/google_oauth2/callback'
        }.not_to change(User, :count)

        expect(response).to redirect_to(select_role_path)
        expect(flash[:notice]).to include('Welcome! Please select your role to continue.')
      end
    end

    context 'with non-@tamu.edu email' do
      let(:auth_hash) do
        OmniAuth::AuthHash.new({
          provider: 'google_oauth2',
          uid: '123456789',
          info: {
            name: 'John Doe',
            email: 'john.doe@gmail.com'
          }
        })
      end

      it 'redirects to root with error' do
        get '/auth/google_oauth2/callback'
        expect(response).to redirect_to(root_path)
        expect(flash[:alert]).to include('Authentication failed')
      end
    end
  end

  describe 'DELETE /logout' do
    it 'logs out user and redirects to root' do
      sign_in_user

      delete '/logout'
      expect(response).to redirect_to(root_path)
      expect(flash[:notice]).to include('Successfully signed out!')
    end
  end

  describe 'GET /logout' do
    it 'logs out user and redirects to root via GET request' do
      sign_in_user

      get '/logout'
      expect(response).to redirect_to(root_path)
      expect(flash[:notice]).to include('Successfully signed out!')
    end
  end

  describe 'GET /auth/failure' do
    it 'redirects to root with error message' do
      get '/auth/failure'
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to eq('Authentication failed. Please try again.')
    end
  end
end
