require 'rails_helper'

RSpec.describe 'profiles/select_role.html.erb', type: :view do
  let(:user) { build_stubbed(:user, role: nil) }

  before do
    assign(:user, user)
    allow(view).to receive(:update_role_path).and_return('/update_role')
    allow(view).to receive(:profile_path).and_return('/profile')
  end

  it 'posts to the update_role_path when selecting a role' do
    render

    expect(rendered).to include('action="/update_role"')
    expect(rendered).to include('name="user[role]"')
  end

  it 'offers student and course moderator role options' do
    render

    expect(rendered).to include('value="student"')
    expect(rendered).to include('value="course_moderator"')
    expect(rendered).not_to include('value="admin"')
  end
end
