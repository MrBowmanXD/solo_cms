class PostsController < ApplicationController
  allow_unauthenticated_access

  def index
    @posts = Post.published.includes(:category, :user, :tags)
    @categories = Category.alphabetical
    @featured = @posts.first
    @posts = @posts.where.not(id: @featured.id) if @featured
  end

  def show
    @post = Post.published.includes(:category, :user, :tags).find_by!(slug: params[:slug])
    @related = Post.published.where(category: @post.category).where.not(id: @post.id).limit(3)
  end
end
