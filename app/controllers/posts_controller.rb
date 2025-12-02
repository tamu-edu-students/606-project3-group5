class PostsController < ApplicationController
  before_action :require_login
  before_action :set_post, only: [ :edit, :update, :destroy, :upvote, :remove_upvote ]
  before_action :set_channel, only: [ :new, :create ]

  # GET /channels/:channel_id/posts/new
  def new
    @post = @channel.posts.build
  end

  # POST /channels/:channel_id/posts
  def create
    @post = @channel.posts.build(post_params)
    @post.user = current_user
    @post.upvote_count = 0

    if @post.save
      redirect_to course_channel_path(@channel.course, @channel), notice: "Post was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # GET /posts/:id/edit
  def edit
    # Ensure user owns the post
    unless can_edit_post?(@post)
      redirect_to course_channel_path(@post.channel.course, @post.channel), alert: "You are not authorized to edit this post."
    end
  end

  # PATCH/PUT /posts/:id
  def update
    unless can_edit_post?(@post)
      redirect_to course_channel_path(@post.channel.course, @post.channel), alert: "You are not authorized to edit this post."
      return
    end

    if @post.update(post_params)
      redirect_to course_channel_path(@post.channel.course, @post.channel), notice: "Post was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /posts/:id
  def destroy
    unless can_delete_post?(@post)
      redirect_to course_channel_path(@post.channel.course, @post.channel), alert: "You are not authorized to delete this post."
      return
    end

    @post.destroy
    redirect_to course_channel_path(@post.channel.course, @post.channel), notice: "Post was successfully deleted."
  end

  # POST /posts/:id/upvote
  def upvote
    upvote = @post.post_upvotes.find_or_initialize_by(user: current_user)

    if upvote.new_record?
      if upvote.save
        @post.increment!(:upvote_count)
        redirect_to course_channel_path(@post.channel.course, @post.channel), notice: "Post upvoted successfully."
      else
        redirect_to course_channel_path(@post.channel.course, @post.channel), alert: "Unable to upvote post."
      end
    else
      redirect_to course_channel_path(@post.channel.course, @post.channel), notice: "You have already upvoted this post."
    end
  end

  # DELETE /posts/:id/upvote
  def remove_upvote
    upvote = @post.post_upvotes.find_by(user: current_user)

    if upvote
      upvote.destroy
      @post.decrement!(:upvote_count)
      redirect_to course_channel_path(@post.channel.course, @post.channel), notice: "Upvote removed successfully."
    else
      redirect_to course_channel_path(@post.channel.course, @post.channel), alert: "You have not upvoted this post."
    end
  end

  private

  def set_post
    @post = Post.find(params[:id])
  end

  def set_channel
    @channel = Channel.find(params[:channel_id])
  end

  def post_params
    params.require(:post).permit(:title, :content, :type, :resolved)
  end

  def can_edit_post?(post)
    current_user.id == post.user_id || current_user.role == "admin" || current_user.role == "course_moderator"
  end

  def can_delete_post?(post)
    current_user.id == post.user_id || current_user.role == "admin" || current_user.role == "course_moderator"
  end
end
