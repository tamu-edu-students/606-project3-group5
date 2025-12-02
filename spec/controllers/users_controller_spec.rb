require 'rails_helper'

RSpec.describe UsersController, type: :controller do
  let(:user) { create(:user, role: nil) }
  let(:user_with_role) { create(:user, role: 'admin') }

  before do
    session[:user_id] = user.id
  end

  describe 'GET #select_role' do
    context 'when user has no role' do
      it 'renders the select_role template' do
        get :select_role
        expect(response).to render_template(:select_role)
        expect(assigns(:user)).to eq(user)
      end
    end

    context 'when user already has a role and wants to change it' do
      before { session[:user_id] = user_with_role.id }

      it 'allows access to change role' do
        get :select_role
        expect(response).to render_template(:select_role)
        expect(assigns(:user)).to eq(user_with_role)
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
        patch :update_role, params: { role: 'student' }

        expect(user.reload.role).to eq('student')
        expect(response).to redirect_to(dashboard_path)
        expect(flash[:notice]).to eq('Role selected successfully!')
      end
    end

    context 'when changing existing role' do
      before { session[:user_id] = user_with_role.id }

      it 'updates role and shows success message' do
        patch :update_role, params: { role: 'student' }

        expect(user_with_role.reload.role).to eq('student')
        expect(response).to redirect_to(dashboard_path)
        expect(flash[:notice]).to eq('Role updated successfully!')
      end
    end

    context 'with invalid role' do
      it 'does not update role and renders select_role with error' do
        patch :update_role, params: { role: 'invalid_role' }

        expect(user.reload.role).to be_nil
        expect(response).to render_template(:select_role)
        expect(flash[:alert]).to eq('Please select a valid role.')
      end
    end

    context 'with no role parameter' do
      it 'does not update role and renders select_role with error' do
        patch :update_role, params: {}

        expect(user.reload.role).to be_nil
        expect(response).to render_template(:select_role)
        expect(flash[:alert]).to eq('Please select a valid role.')
      end
    end

    context 'when unauthorized user tries to select admin role' do
      it 'denies access and renders role selection with error' do
        patch :update_role, params: { role: 'admin' }

        expect(user.reload.role).to be_nil
        expect(response).to render_template(:select_role)
        expect(flash[:alert]).to eq('Access denied. Admin role is restricted.')
      end
    end

    context 'when authorized user selects admin role' do
      before do
        allow(Rails.application.credentials).to receive(:admin_emails).and_return([user.email])
      end

      it 'allows admin role selection' do
        patch :update_role, params: { role: 'admin' }

        expect(user.reload.role).to eq('admin')
        expect(response).to redirect_to(dashboard_path)
        expect(flash[:notice]).to eq('Role selected successfully!')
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
