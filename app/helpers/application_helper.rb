module ApplicationHelper
  include Pagy::Method
  include PagyBootstrapHelper

  def province_options(country_code)
    # On cherche le pays via son code ISO (ex: "CA", "FR")
    country = Carmen::Country.coded(country_code)

    if country
      # On récupère les subdivisions (provinces/états)
      country.subregions.map { |s| [ s.name, s.code ] }
    else
      []
    end
  end

  def badge_color(item)
    return "" unless item.expires_at
    days_left = (item.expires_at.to_date - Date.current).to_i
    return "bg-red text-red-fg" if days_left <= 0
    return "bg-yellow text-yellow-fg" if days_left <= 7
    return "bg-blue text-blue-fg" if days_left <= 30
    "bg-green text-green-fg"
  end

  def icon_name(format)
    return "calendar-key" if format == :token
    return "device-desktop" if format == :domain
    "browser-check"
  end
end
