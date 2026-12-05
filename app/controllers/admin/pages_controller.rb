module Admin
  class PagesController < BaseController
    before_action :set_page, only: %i[show edit update destroy publish unpublish]

    def index
      @pages = Page.order(:title)
    end

    def show
    end

    def new
      @page = Page.new
    end

    def create
      @page = Page.new(page_params)

      if @page.save
        redirect_to admin_page_path(@page), notice: "Page was created."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      if @page.update(page_params)
        redirect_to admin_page_path(@page), notice: "Page was updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @page.destroy
      redirect_to admin_pages_path, notice: "Page was deleted.", status: :see_other
    end

    def publish
      @page.update!(published_at: Time.current)
      redirect_to admin_page_path(@page), notice: "Page was published."
    end

    def unpublish
      @page.update!(published_at: nil)
      redirect_to admin_page_path(@page), notice: "Page was moved to drafts."
    end

    private

    def set_page
      @page = Page.find_by!(slug: params[:id])
    end

    def page_params
      params.require(:page).permit(:title, :slug, :published_at, :body, :nav_order, :show_in_navigation)
    end
  end
end
