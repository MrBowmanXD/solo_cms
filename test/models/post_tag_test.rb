require "test_helper"

class PostTagTest < ActiveSupport::TestCase
  test "does not allow the same tag on a post twice" do
    existing = post_tags(:published_rails)
    duplicate = PostTag.new(post: existing.post, tag: existing.tag)

    assert_not duplicate.valid?
  end
end
