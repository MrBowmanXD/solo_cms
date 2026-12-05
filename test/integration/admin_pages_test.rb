require "test_helper"

class AdminPagesTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:one) }

  test "renders the dashboard" do
    get admin_root_path

    assert_response :success
    assert_select "h1", text: "Dashboard"
  end

  test "creates a page" do
    assert_difference -> { Page.count }, 1 do
      post admin_pages_path, params: {
        page: { title: "Terms", published_at: Time.current, body: "<p>Terms.</p>" }
      }
    end

    assert_redirected_to admin_page_path(Page.order(:created_at).last)
    assert Page.order(:created_at).last.published?
  end

  test "publishes and unpublishes a page" do
    page = pages(:privacy)

    patch publish_admin_page_path(page)
    assert_redirected_to admin_page_path(page)
    assert page.reload.published?

    patch unpublish_admin_page_path(page)
    assert_redirected_to admin_page_path(page)
    assert page.reload.draft?
  end

  test "destroys a page" do
    assert_difference -> { Page.count }, -1 do
      delete admin_page_path(pages(:privacy))
    end

    assert_redirected_to admin_pages_path
  end
end
