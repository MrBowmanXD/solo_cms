require "test_helper"

class CategoryTest < ActiveSupport::TestCase
  test "generates a slug from the name" do
    category = Category.new(name: "Release Notes")
    category.validate

    assert_equal "release-notes", category.slug
  end

  test "keeps an explicit slug" do
    category = Category.new(name: "Release Notes", slug: "custom")
    category.validate

    assert_equal "custom", category.slug
  end

  test "requires a unique name" do
    duplicate = Category.new(name: "engineering")

    assert_not duplicate.valid?
    assert_includes duplicate.errors[:name], "has already been taken"
  end

  test "cannot be destroyed while it has posts" do
    category = categories(:engineering)

    assert_no_difference -> { Category.count } do
      category.destroy
    end
    assert category.errors.any?
  end
end
