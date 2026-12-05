module Admin
  class PostsController < BaseController
    before_action :set_post, only: %i[show edit update destroy publish unpublish]

    def index
      @posts = Post.includes(:category, :user).order(created_at: :desc)
      @posts = @posts.where(published_at: nil) if params[:status] == "drafts"
      @posts = @posts.published if params[:status] == "published"
    end

    def show
    end

    def new
      @post = Post.new
    end

    def create
      @post = Post.new(post_params.merge(user: Current.user))

      if @post.save
        redirect_to admin_post_path(@post), notice: "Post was created."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      if @post.update(post_params)
        redirect_to admin_post_path(@post), notice: "Post was updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @post.destroy
      redirect_to admin_posts_path, notice: "Post was deleted.", status: :see_other
    end

    def publish
      @post.update!(published_at: Time.current)
      redirect_to admin_post_path(@post), notice: "Post was published."
    end

    def unpublish
      @post.update!(published_at: nil)
      redirect_to admin_post_path(@post), notice: "Post was moved to drafts."
    end

    private

    def set_post
      @post = Post.find_by!(slug: params[:id])
    end

    def post_params
      params.require(:post).permit(:title, :slug, :excerpt, :category_id, :published_at, :body, tag_ids: [])
    end
  end
end
