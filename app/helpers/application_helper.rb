module ApplicationHelper
  def site_settings
    @site_settings ||= SiteSetting.first || SiteSetting.new
  end

  def clinic_name
    site_settings.clinic_name.presence || "Clínica de Estética"
  end

  def clinic_tagline
    site_settings.tagline.presence || "Bienestar, cuidado y belleza natural."
  end

  def navigation_pages
    @navigation_pages ||= Page.published.navigation.limit(8)
  end

  def booking_url
    site_settings.booking_url
  end

  def section_cta_url(section)
    section.cta_url.presence || booking_url
  end

  def admin_nav_link(label, path)
    active = current_page?(path)
    classes = if active
      "rounded-md bg-rose-600 px-3 py-2 text-white"
    else
      "rounded-md px-3 py-2 hover:bg-gray-800 hover:text-white"
    end

    link_to label, path, class: classes
  end

  def status_badge(published)
    if published
      content_tag :span, "Published",
        class: "inline-flex rounded-full bg-emerald-100 px-2.5 py-0.5 text-xs font-semibold text-emerald-800"
    else
      content_tag :span, "Draft",
        class: "inline-flex rounded-full bg-amber-100 px-2.5 py-0.5 text-xs font-semibold text-amber-800"
    end
  end
end
