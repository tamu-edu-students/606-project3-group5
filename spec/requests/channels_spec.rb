require 'rails_helper'

RSpec.describe 'Channels', type: :request do
  def login_as(user)
    allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(user)
  end

  describe 'GET course page shows channels' do
    let!(:course) { Course.create!(name: 'CS101', crn: '10101', description: 'Intro', created_by: nil) }
    let!(:channel1) { Channel.create!(name: 'General', description: 'General discussion', course_id: course.id) }
    let!(:channel2) { Channel.create!(name: 'Homework', description: 'Homework help', course_id: course.id) }

    it 'renders the course page with channel names' do
      login_as(create(:user, role: 'student'))
      get "/courses/#{course.id}"
      expect(response).to have_http_status(:ok)
      expect(response.body).to include('General')
      expect(response.body).to include('Homework')
    end
  end

  describe 'GET /courses/:course_id/channels/:id' do
    let!(:course) { Course.create!(name: 'CS102', crn: '10202', description: 'Data Structures', created_by: nil) }
    let!(:channel) { Channel.create!(name: 'Announcements', description: 'Course announcements', course_id: course.id) }

    it 'renders the channel show page' do
      login_as(create(:user, role: 'student'))
      get "/courses/#{course.id}/channels/#{channel.id}"
      expect(response).to have_http_status(:ok)
      expect(response.body).to include('Announcements')
    end
  end

  describe 'POST /courses/:course_id/channels' do
    let!(:course) { Course.create!(name: 'CS103', crn: '10303', description: 'Algorithms', created_by: nil) }

    it 'creates a channel and redirects back to course' do
      login_as(create(:user, role: 'admin'))
      expect {
        post "/courses/#{course.id}/channels", params: { channel: { name: 'Projects', description: 'Project discussions' } }
      }.to change { Channel.where(course_id: course.id).count }.by(1)

      expect(response).to redirect_to(course_path(course))
    end
  end

  describe 'PATCH /courses/:course_id/channels/:id' do
    let!(:course) { Course.create!(name: 'CS104', crn: '10404', description: 'Systems', created_by: nil) }
    let!(:channel) { Channel.create!(name: 'Labs', description: 'Lab discussions', course_id: course.id) }

    it 'updates the channel and redirects' do
      login_as(create(:user, role: 'admin'))
      patch "/courses/#{course.id}/channels/#{channel.id}", params: { channel: { description: 'Updated lab info' } }

      expect(response).to redirect_to(course_path(course))
      expect(channel.reload.description).to eq('Updated lab info')
    end
  end

  describe 'DELETE /courses/:course_id/channels/:id' do
    let!(:course) { Course.create!(name: 'CS105', crn: '10505', description: 'Databases', created_by: nil) }
    let!(:channel) { Channel.create!(name: 'Q&A', description: 'Questions and answers', course_id: course.id) }

    it 'deletes the channel and redirects' do
      login_as(create(:user, role: 'admin'))
      expect {
        delete "/courses/#{course.id}/channels/#{channel.id}"
      }.to change { Channel.where(course_id: course.id).count }.by(-1)

      expect(response).to redirect_to(course_path(course))
    end
  end
end
