module Admin
  class PageSectionsController < BaseController
    before_action :set_page
    before_action :set_section, only: %i[edit update destroy move_up move_down]

    def new
      kind = PageSection::KINDS.key?(params[:kind]) ? params[:kind] : "rich_text"
      @section = @page.sections.new(kind: kind)
    end

    def create
      @section = @page.sections.new(section_params)

      if @section.save
        redirect_to edit_admin_page_path(@page), notice: "Section was added."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      if @section.update(section_params)
        redirect_to edit_admin_page_path(@page), notice: "Section was updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @section.destroy
      redirect_to edit_admin_page_path(@page), notice: "Section was deleted.", status: :see_other
    end

    def move_up
      move(-1)
    end

    def move_down
      move(1)
    end

    private

    def set_page
      @page = Page.find_by!(slug: params[:page_id])
    end

    def set_section
      @section = @page.sections.find(params[:id])
    end

    def move(offset)
      sections = @page.sections.ordered.to_a
      index = sections.index(@section)
      target = index + offset

      if target.between?(0, sections.length - 1)
        sections[index], sections[target] = sections[target], sections[index]
        sections.each_with_index { |section, position| section.update_column(:position, position) }
        redirect_to edit_admin_page_path(@page), notice: "Section order updated."
      else
        redirect_to edit_admin_page_path(@page)
      end
    end

    def section_params
      params.require(:page_section).permit(
        :kind, :eyebrow, :title, :subtitle, :body, :image, :cta_label, :cta_url,
        items_attributes: %i[id icon title subtitle body position image _destroy]
      )
    end
  end
end
