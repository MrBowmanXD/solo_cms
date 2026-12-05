require "test_helper"

class PageTest < ActiveSupport::TestCase
  test "generates a slug from the title" do
    page = Page.new(title: "Terms of Service")
    page.validate

    assert_equal "terms-of-service", page.slug
  end

  test "published scope excludes pages without a publish date" do
    assert_includes Page.published, pages(:about)
    assert_not_includes Page.published, pages(:privacy)
  end

  test "draft? is true without a publish date" do
    assert pages(:privacy).draft?
  end
end
