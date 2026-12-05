require "test_helper"

class AdminTaxonomyTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:one) }

  test "creates a category" do
    assert_difference -> { Category.count }, 1 do
      post admin_categories_path, params: { category: { name: "Marketing" } }
    end

    assert_redirected_to admin_categories_path
    assert_equal "marketing", Category.order(:created_at).last.slug
  end

  test "does not delete a category that has posts" do
    category = categories(:engineering)

    assert_no_difference -> { Category.count } do
      delete admin_category_path(category)
    end

    assert_redirected_to admin_categories_path
    assert_not_nil flash[:alert]
  end

  test "creates a tag" do
    assert_difference -> { Tag.count }, 1 do
      post admin_tags_path, params: { tag: { name: "Testing" } }
    end

    assert_redirected_to admin_tags_path
    assert_equal "testing", Tag.order(:created_at).last.slug
  end

  test "updates a tag" do
    patch admin_tag_path(tags(:rails)), params: { tag: { name: "Ruby on Rails" } }

    assert_redirected_to admin_tags_path
    assert_equal "Ruby on Rails", tags(:rails).reload.name
  end
end
