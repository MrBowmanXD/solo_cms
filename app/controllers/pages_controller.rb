class PagesController < ApplicationController
  allow_unauthenticated_access

  def home
    @page = Page.published.find_by(slug: "inicio")
    return redirect_to posts_path unless @page

    render :show
  end

  def show
    @page = Page.published.find_by!(slug: params[:slug])
  end
end
