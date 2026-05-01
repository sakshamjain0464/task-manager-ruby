module ApplicationHelper
  def flash_class(key)
    case key.to_sym
    when :notice
      "flash flash--notice"
    when :alert
      "flash flash--alert"
    else
      "flash flash--info"
    end
  end

  def nav_link_class(path)
    current_page?(path) ? "nav-link nav-link--active" : "nav-link"
  end
end
