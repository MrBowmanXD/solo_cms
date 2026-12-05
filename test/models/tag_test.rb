require "test_helper"

class TagTest < ActiveSupport::TestCase
  test "generates a slug from the name" do
    tag = Tag.new(name: "Hot Takes")
    tag.validate

    assert_equal "hot-takes", tag.slug
  end

  test "requires a unique name" do
    duplicate = Tag.new(name: "rails")

    assert_not duplicate.valid?
    assert_includes duplicate.errors[:name], "has already been taken"
  end
end
