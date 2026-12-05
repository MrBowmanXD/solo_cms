require "test_helper"

class AdminPostsTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:one) }

  test "requires authentication" do
    sign_out
    get admin_posts_path

    assert_redirected_to new_session_path
  end

  test "lists all posts" do
    get admin_posts_path

    assert_response :success
    assert_select "td p", text: posts(:published).title
    assert_select "td p", text: posts(:draft).title
  end

  test "creates a post authored by the signed-in user" do
    assert_difference -> { Post.count }, 1 do
      post admin_posts_path, params: {
        post: {
          title: "A brand new post",
          excerpt: "A short excerpt.",
          category_id: categories(:engineering).id,
          published_at: Time.current,
          body: "<p>Hello from the test suite.</p>"
        }
      }
    end

    created = Post.order(:created_at).last
    assert_redirected_to admin_post_path(created)
    assert_equal users(:one), created.user
    assert_equal "a-brand-new-post", created.slug
    assert created.published?
  end

  test "re-renders the form with invalid attributes" do
    assert_no_difference -> { Post.count } do
      post admin_posts_path, params: { post: { title: "", category_id: categories(:engineering).id } }
    end

    assert_response :unprocessable_entity
  end

  test "updates a post" do
    patch admin_post_path(posts(:draft)), params: { post: { title: "Updated title" } }

    assert_redirected_to admin_post_path(posts(:draft))
    assert_equal "Updated title", posts(:draft).reload.title
  end

  test "publishes a draft" do
    post = posts(:draft)
    assert_nil post.published_at

    patch publish_admin_post_path(post)

    assert_redirected_to admin_post_path(post)
    assert post.reload.published?
  end

  test "moves a published post back to drafts" do
    post = posts(:published)

    patch unpublish_admin_post_path(post)

    assert_redirected_to admin_post_path(post)
    assert post.reload.draft?
  end

  test "destroys a post" do
    assert_difference -> { Post.count }, -1 do
      delete admin_post_path(posts(:draft))
    end

    assert_redirected_to admin_posts_path
  end
end
