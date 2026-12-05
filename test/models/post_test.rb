require "test_helper"

class PostTest < ActiveSupport::TestCase
  test "generates a slug from the title" do
    post = Post.new(title: "Hello Rails World", user: users(:one), category: categories(:engineering))
    post.validate

    assert_equal "hello-rails-world", post.slug
  end

  test "requires a title" do
    post = Post.new(user: users(:one), category: categories(:engineering))

    assert_not post.valid?
    assert_includes post.errors[:title], "can't be blank"
  end

  test "published scope only includes posts with a past publish date" do
    published = Post.published

    assert_includes published, posts(:published)
    assert_not_includes published, posts(:draft)
  end

  test "draft scope only includes unpublished posts" do
    assert_includes Post.drafts, posts(:draft)
    assert_not_includes Post.drafts, posts(:published)
  end

  test "published? is false when the publish date is in the future" do
    post = posts(:published)
    post.published_at = 1.day.from_now

    assert_not post.published?
    assert post.draft?
  end

  test "reading_time rounds up to the nearest minute" do
    post = posts(:published)
    post.body = "<p>#{"word " * 350}</p>"

    assert_equal 2, post.reading_time
  end

  test "to_param returns the slug" do
    assert_equal "a-published-post", posts(:published).to_param
  end
end
