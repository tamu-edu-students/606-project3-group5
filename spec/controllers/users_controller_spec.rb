require 'rails_helper'

RSpec.describe UsersController, type: :controller do
  let(:user) { create(:user, role: nil) }
  let(:course_moderator) { create(:user, role: 'course_moderator') }
  let(:student) { create(:user, role: 'student') }

  before do
    session[:user_id] = user.id
  end

  describe 'GET #select_role' do
    context 'when user has no role' do
      it 'renders the select_role template' do
        get :select_role
        expect(response).to render_template('profiles/select_role')
        expect(assigns(:user)).to eq(user)
      end
    end

    context 'when auto admin assignment is disabled' do
      before do
        allow(User).to receive(:auto_assign_admin?).and_return(false)
        allow_any_instance_of(User).to receive(:authorized_admin?).and_return(true)
      end

      it 'does not grant admin access automatically' do
        get :select_role

        expect(user.reload.role).to be_nil
        expect(response).to render_template('profiles/select_role')
        expect(flash[:notice]).to be_nil
      end
    end

    context 'when user already has a role' do
      before { session[:user_id] = course_moderator.id }

      it 'redirects to dashboard with an alert' do
        get :select_role
        expect(response).to redirect_to(dashboard_path)
        expect(flash[:alert]).to eq('You have already selected a role.')
      end
    end

    context 'when user is not logged in' do
      before { session[:user_id] = nil }

      it 'redirects to root path' do
        get :select_role
        expect(response).to redirect_to(root_path)
      end
    end
  end

  describe 'PATCH #update_role' do
    context 'with valid role' do
      it 'updates user role and redirects to dashboard' do
        patch :update_role, params: { role: 'course_moderator' }

        expect(user.reload.role).to eq('course_moderator')
        expect(response).to redirect_to(dashboard_path)
        expect(flash[:notice]).to eq('Role selected successfully!')
      end
    end

    context 'with nested role parameter' do
      it 'accepts role under user params' do
        patch :update_role, params: { user: { role: 'student' } }

        expect(user.reload.role).to eq('student')
        expect(response).to redirect_to(dashboard_path)
        expect(flash[:notice]).to eq('Role selected successfully!')
      end
    end

    context 'with student role' do
      it 'updates role to student and redirects' do
        patch :update_role, params: { role: 'student' }

        expect(user.reload.role).to eq('student')
        expect(response).to redirect_to(dashboard_path)
        expect(flash[:notice]).to eq('Role selected successfully!')
      end
    end

    context 'when role is already set' do
      before { session[:user_id] = course_moderator.id }

      it 'does not update and redirects with alert' do
        expect do
          patch :update_role, params: { role: 'student' }
        end.not_to change { course_moderator.reload.role }

        expect(response).to redirect_to(dashboard_path)
        expect(flash[:alert]).to eq('You have already selected a role.')
      end
    end

    context 'with invalid role submission' do
      it 'does not update role and re-renders select_role with error' do
        patch :update_role, params: { role: 'admin' }

        expect(user.reload.role).to be_nil
        expect(response).to render_template('profiles/select_role')
        expect(flash.now[:alert]).to eq('Please select a valid role.')
      end
    end

    context 'with no role parameter' do
      it 'does not update role and re-renders select_role with error' do
        patch :update_role, params: {}

        expect(user.reload.role).to be_nil
        expect(response).to render_template('profiles/select_role')
        expect(flash.now[:alert]).to eq('Please select a valid role.')
      end
    end

    context 'when user is not logged in' do
      before { session[:user_id] = nil }

      it 'redirects to root path' do
        patch :update_role, params: { role: 'student' }
        expect(response).to redirect_to(root_path)
      end
    end
  end
end
