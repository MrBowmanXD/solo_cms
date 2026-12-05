class CategoriesController < ApplicationController
  allow_unauthenticated_access

  def show
    @category = Category.find_by!(slug: params[:slug])
    @posts = @category.posts.published.includes(:user, :tags)
  end
end
