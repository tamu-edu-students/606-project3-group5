require 'rails_helper'

RSpec.describe CoursesController, type: :controller do
  let(:user) { create(:user) }

  before do
    session[:user_id] = user.id
  end

  describe 'authorization based on role' do
    context 'when user is a professor' do
      before { user.update!(role: 'prof') }

      it 'allows access to new course action' do
        get :new
        expect(response).to be_successful
      end

      it 'allows access to create course action' do
        post :create, params: { course: { name: 'Test Course', crn: 'CS101-500' } }
        expect(response).to redirect_to(courses_path)
      end
    end

    context 'when user is a student' do
      before { user.update!(role: 'student') }

      it 'denies access to new course action' do
        get :new
        expect(response).to redirect_to(dashboard_path)
        expect(flash[:alert]).to eq('Access Denied')
      end

      it 'denies access to create course action' do
        post :create, params: { course: { name: 'Test Course', course_number: 'CS101', section: '500' } }
        expect(response).to redirect_to(dashboard_path)
        expect(flash[:alert]).to eq('Access Denied')
      end
    end

    context 'when professor changes role to student' do
      before { user.update!(role: 'prof') }

      it 'loses course creation access after role change' do
        # Verify prof can access
        get :new
        expect(response).to be_successful

        # Change role to student
        user.update!(role: 'student')

        # Verify student cannot access
        get :new
        expect(response).to redirect_to(dashboard_path)
        expect(flash[:alert]).to eq('Access Denied')
      end
    end

    context 'when student changes role to professor' do
      before { user.update!(role: 'student') }

      it 'gains course creation access after role change' do
        # Verify student cannot access
        get :new
        expect(response).to redirect_to(dashboard_path)
        expect(flash[:alert]).to eq('Access Denied')

        # Change role to prof
        user.update!(role: 'prof')

        # Verify prof can access
        get :new
        expect(response).to be_successful
      end
    end
  end
end
