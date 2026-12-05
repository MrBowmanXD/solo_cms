require "test_helper"

class AdminPageSectionsTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:one) }

  test "renders the page builder on the page edit screen" do
    get edit_admin_page_path(pages(:about))

    assert_response :success
    assert_select "h2", text: "Constructor de la página"
    assert_select "p", text: "About"
  end

  test "adds a section to a page" do
    assert_difference -> { pages(:about).sections.count }, 1 do
      post admin_page_sections_path(pages(:about)), params: {
        page_section: { kind: "rich_text", eyebrow: "Más info", title: "Nueva sección" }
      }
    end

    assert_redirected_to edit_admin_page_path(pages(:about))
    section = pages(:about).sections.order(:position).last
    assert_equal "rich_text", section.kind
    assert_equal "Nueva sección", section.title
  end

  test "updates a section and its items" do
    section = page_sections(:about_hero)

    assert_difference -> { section.items.count }, 1 do
      patch admin_page_section_path(pages(:about), section), params: {
        page_section: {
          title: "Nuestro equipo",
          items_attributes: {
            "0" => { icon: "✦", title: "Nuevo servicio", subtitle: "45 min", body: "Descripción" }
          }
        }
      }
    end

    assert_redirected_to edit_admin_page_path(pages(:about))
    assert_equal "Nuestro equipo", section.reload.title
    assert_equal "Nuevo servicio", section.items.order(:position).last.title
  end

  test "moves a section up" do
    first = page_sections(:about_hero)
    second = page_sections(:about_text)

    patch move_up_admin_page_section_path(pages(:about), second)

    assert_redirected_to edit_admin_page_path(pages(:about))
    assert_equal 0, second.reload.position
    assert_equal 1, first.reload.position
  end

  test "destroys a section" do
    assert_difference -> { pages(:about).sections.count }, -1 do
      delete admin_page_section_path(pages(:about), page_sections(:about_text))
    end

    assert_redirected_to edit_admin_page_path(pages(:about))
  end
end
