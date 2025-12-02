require 'rails_helper'

RSpec.describe "Posts", type: :request do
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }
  let(:professor_user) { create(:user, role: 'admin') }
  let(:course) { create(:course, creator: user) }
  let(:channel) { create(:channel, course: course) }
  let(:post_record) { create(:post, channel: channel, user: user) }

  def login_as(user)
    allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(user)
  end

  describe "POST /channels/:channel_id/posts (create)" do
    context "when user is logged in" do
      before { login_as(user) }

      context "with valid parameters" do
        let(:valid_params) do
          {
            post: {
              title: "New Question",
              content: "This is a test question",
              type: "question"
            }
          }
        end

        it "creates a new post" do
          expect {
            post channel_posts_path(channel), params: valid_params
          }.to change(Post, :count).by(1)
        end

        it "assigns the post to the current user" do
          post channel_posts_path(channel), params: valid_params
          expect(Post.last.user).to eq(user)
        end

        it "initializes upvote_count to 0" do
          post channel_posts_path(channel), params: valid_params
          expect(Post.last.upvote_count).to eq(0)
        end

        it "creates a question type post" do
          post channel_posts_path(channel), params: valid_params
          expect(Post.last.type).to eq("question")
        end

        it "creates a note type post" do
          note_params = valid_params.deep_merge(post: { type: "note" })
          post channel_posts_path(channel), params: note_params
          expect(Post.last.type).to eq("note")
        end
      end

      context "with invalid parameters" do
        let(:invalid_params) do
          { post: { title: "", content: "", type: "question" } }
        end

        it "does not create a new post and returns 422" do
          expect {
            post channel_posts_path(channel), params: invalid_params
          }.not_to change(Post, :count)
          expect(response).to have_http_status(:unprocessable_entity)
        end
      end
    end
  end

  describe "GET /channels/:channel_id/posts/new (new)" do
    before { login_as(user) }

    it "renders the new post form" do
      get new_channel_post_path(channel)
      expect(response).to have_http_status(:ok)
    end
  end

  describe "PATCH /posts/:id (update)" do
    context "when user owns the post" do
      before { login_as(user) }

      it "updates the post title" do
        patch post_path(post_record), params: { post: { title: "Updated Title" } }
        post_record.reload
        expect(post_record.title).to eq("Updated Title")
      end

      it "updates the post content" do
        patch post_path(post_record), params: { post: { content: "Updated content" } }
        post_record.reload
        expect(post_record.content).to eq("Updated content")
      end

      it "marks question as resolved" do
        question = create(:post, :question, channel: channel, user: user)
        patch post_path(question), params: { post: { resolved: true } }
        question.reload
        expect(question.resolved).to be true
      end

      it "does not update with invalid params and returns 422" do
        patch post_path(post_record), params: { post: { title: "" } }
        expect(response).to have_http_status(:unprocessable_entity)
        expect(post_record.reload.title).not_to eq("")
      end
    end

    context "when user does not own the post" do
      before { login_as(other_user) }

      it "does not update the post" do
        original_title = post_record.title
        patch post_path(post_record), params: { post: { title: "Hacked" } }
        post_record.reload
        expect(post_record.title).to eq(original_title)
      end

      it "redirects back to the channel with alert" do
        patch post_path(post_record), params: { post: { title: "Hacked" } }
        expect(response).to redirect_to(course_channel_path(channel.course, channel))
      end
    end

    context "when user is an admin" do
      before { login_as(professor_user) }

      it "allows admin to update any post" do
        patch post_path(post_record), params: { post: { title: "Admin Updated" } }
        post_record.reload
        expect(post_record.title).to eq("Admin Updated")
      end
    end

    context "when user is a course moderator" do
      let(:ta_user) { create(:user, role: 'course_moderator') }
      before { login_as(ta_user) }

      it "allows course moderator to update any post" do
        patch post_path(post_record), params: { post: { title: "Moderator Updated" } }
        post_record.reload
        expect(post_record.title).to eq("Moderator Updated")
      end
    end
  end

  describe "DELETE /posts/:id (destroy)" do
    context "when user owns the post" do
      before { login_as(user) }

      it "deletes the post" do
        post_to_delete = create(:post, channel: channel, user: user)
        expect {
          delete post_path(post_to_delete)
        }.to change(Post, :count).by(-1)
      end
    end

    context "when user does not own the post" do
      before { login_as(other_user) }

      it "does not delete the post" do
        post_to_delete = create(:post, channel: channel, user: user)
        expect {
          delete post_path(post_to_delete)
        }.not_to change(Post, :count)
      end

      it "redirects back to the channel with alert" do
        post_to_delete = create(:post, channel: channel, user: user)
        delete post_path(post_to_delete)
        expect(response).to redirect_to(course_channel_path(channel.course, channel))
      end
    end

    context "when user is an admin" do
      before { login_as(professor_user) }

      it "allows admin to delete any post" do
        post_to_delete = create(:post, channel: channel, user: user)
        expect {
          delete post_path(post_to_delete)
        }.to change(Post, :count).by(-1)
      end
    end

    context "when user is a course moderator" do
      let(:ta_user) { create(:user, role: 'course_moderator') }
      before { login_as(ta_user) }

      it "allows course moderator to delete any post" do
        post_to_delete = create(:post, channel: channel, user: user)
        expect {
          delete post_path(post_to_delete)
        }.to change(Post, :count).by(-1)
      end
    end
  end

  describe "POST /posts/:id/upvote (upvote functionality)" do
    context "when user is logged in" do
      before { login_as(user) }

      it "creates a new upvote" do
        expect {
          post upvote_post_path(post_record)
        }.to change(PostUpvote, :count).by(1)
      end

      it "increments the post upvote count" do
        expect {
          post upvote_post_path(post_record)
          post_record.reload
        }.to change(post_record, :upvote_count).from(0).to(1)
      end

      it "associates the upvote with the correct user and post" do
        post upvote_post_path(post_record)
        upvote = PostUpvote.last
        expect(upvote.user).to eq(user)
        expect(upvote.post).to eq(post_record)
      end

      it "prevents duplicate upvotes from the same user" do
        post upvote_post_path(post_record)
        expect {
          post upvote_post_path(post_record)
        }.not_to change(PostUpvote, :count)
      end

      it "allows multiple users to upvote the same post" do
        post upvote_post_path(post_record)
        login_as(other_user)
        expect {
          post upvote_post_path(post_record)
        }.to change(PostUpvote, :count).by(1)
      end

      it "correctly increments count with multiple upvotes" do
        post upvote_post_path(post_record)
        login_as(other_user)
        post upvote_post_path(post_record)
        post_record.reload
        expect(post_record.upvote_count).to eq(2)
      end
    end

    context "when user is not logged in" do
      it "does not create an upvote" do
        expect {
          post upvote_post_path(post_record)
        }.not_to change(PostUpvote, :count)
      end
    end
  end

  describe "DELETE /posts/:id/upvote (remove upvote functionality)" do
    context "when user is logged in" do
      before do
        login_as(user)
        create(:post_upvote, post: post_record, user: user)
        post_record.update(upvote_count: 1)
      end

      it "removes the upvote" do
        expect {
          delete upvote_post_path(post_record)
        }.to change(PostUpvote, :count).by(-1)
      end

      it "decrements the post upvote count" do
        expect {
          delete upvote_post_path(post_record)
          post_record.reload
        }.to change(post_record, :upvote_count).from(1).to(0)
      end

      it "removes only the current user's upvote" do
        # Add another user's upvote
        other_upvote = create(:post_upvote, post: post_record, user: other_user)
        post_record.update(upvote_count: 2)

        delete upvote_post_path(post_record)

        expect(PostUpvote.exists?(other_upvote.id)).to be true
        expect(PostUpvote.exists?(user: user, post: post_record)).to be false
      end
    end

    context "when user hasn't upvoted" do
      before { login_as(user) }

      it "does not change upvote count" do
        expect {
          delete upvote_post_path(post_record)
        }.not_to change(PostUpvote, :count)
      end
    end
  end

  describe "Post filtering and sorting" do
    let!(:old_question) { create(:post, :question, channel: channel, user: user, created_at: 3.days.ago) }
    let!(:new_question) { create(:post, :question, channel: channel, user: user, created_at: 1.day.ago) }
    let!(:resolved_question) { create(:post, :question, :resolved, channel: channel, user: user, created_at: 2.days.ago) }
    let!(:note) { create(:post, :note, channel: channel, user: user, created_at: 1.hour.ago) }

    it "filters posts by question type" do
      questions = channel.posts.where(type: 'question')
      expect(questions).to include(old_question, new_question, resolved_question)
      expect(questions).not_to include(note)
    end

    it "filters posts by note type" do
      notes = channel.posts.where(type: 'note')
      expect(notes).to include(note)
      expect(notes).not_to include(old_question, new_question, resolved_question)
    end

    it "filters resolved posts" do
      resolved = channel.posts.where(resolved: true)
      expect(resolved).to include(resolved_question)
      expect(resolved).not_to include(old_question, new_question)
    end

    it "filters unresolved posts" do
      unresolved = channel.posts.where(resolved: false)
      expect(unresolved).to include(old_question, new_question, note)
      expect(unresolved).not_to include(resolved_question)
    end

    it "sorts posts by newest first" do
      sorted = channel.posts.order(created_at: :desc)
      expect(sorted.to_a).to eq([ note, new_question, resolved_question, old_question ])
    end

    it "sorts posts by oldest first" do
      sorted = channel.posts.order(created_at: :asc)
      expect(sorted.to_a).to eq([ old_question, resolved_question, new_question, note ])
    end
  end

  describe "Post model scopes" do
    let!(:question1) { create(:post, :question, channel: channel, user: user) }
    let!(:question2) { create(:post, :question, :resolved, channel: channel, user: user) }
    let!(:note1) { create(:post, :note, channel: channel, user: user) }

    it "questions scope returns only questions" do
      expect(Post.questions).to include(question1, question2)
      expect(Post.questions).not_to include(note1)
    end

    it "notes scope returns only notes" do
      expect(Post.notes).to include(note1)
      expect(Post.notes).not_to include(question1, question2)
    end

    it "resolved scope returns only resolved posts" do
      expect(Post.resolved).to include(question2)
      expect(Post.resolved).not_to include(question1, note1)
    end

    it "unresolved scope returns only unresolved posts" do
      expect(Post.unresolved).to include(question1, note1)
      expect(Post.unresolved).not_to include(question2)
    end
  end

  describe "Post helper methods" do
    let(:question) { create(:post, :question, channel: channel, user: user) }
    let(:note) { create(:post, :note, channel: channel, user: user) }

    it "question? returns true for questions" do
      expect(question.question?).to be true
      expect(note.question?).to be false
    end

    it "note? returns true for notes" do
      expect(note.note?).to be true
      expect(question.note?).to be false
    end

    it "upvoted_by? returns true when user has upvoted" do
      create(:post_upvote, post: question, user: user)
      expect(question.upvoted_by?(user)).to be true
      expect(question.upvoted_by?(other_user)).to be false
    end
  end
end
