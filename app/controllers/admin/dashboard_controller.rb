module Admin
  class DashboardController < BaseController
    def show
      @posts_count = Post.count
      @published_count = Post.published.count
      @drafts_count = Post.drafts.count
      @pages_count = Page.count
      @categories_count = Category.count
      @recent_posts = Post.includes(:category, :user).order(created_at: :desc).limit(5)
    end
  end
end
