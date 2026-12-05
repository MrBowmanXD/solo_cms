class TagsController < ApplicationController
  allow_unauthenticated_access

  def show
    @tag = Tag.find_by!(slug: params[:slug])
    @posts = @tag.posts.published.includes(:category, :user)
  end
end
