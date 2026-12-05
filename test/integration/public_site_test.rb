require "test_helper"

class PublicSiteTest < ActionDispatch::IntegrationTest
  test "home page lists published posts only" do
    get root_path
    follow_redirect!

    assert_response :success
    assert_select "h2", text: posts(:published).title
    assert_select "h2", text: posts(:draft).title, count: 0
  end

  test "shows a published post" do
    get post_path(posts(:published))

    assert_response :success
    assert_select "h1", text: posts(:published).title
  end

  test "hides draft posts" do
    get post_path(posts(:draft))

    assert_response :not_found
  end

  test "shows a published page" do
    get page_path(pages(:about))

    assert_response :success
    assert_select "h1", text: pages(:about).title
  end

  test "hides draft pages" do
    get page_path(pages(:privacy))

    assert_response :not_found
  end

  test "shows posts in a category" do
    get category_path(categories(:engineering))

    assert_response :success
    assert_select "h2", text: posts(:published).title
  end

  test "shows posts with a tag" do
    get tag_path(tags(:rails))

    assert_response :success
    assert_select "h2", text: posts(:published).title
  end
end
