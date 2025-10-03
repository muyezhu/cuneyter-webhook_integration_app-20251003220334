module ApplicationHelper
  def field_class(model, field, base_class = "")
    if model.errors[field].any?
      "#{base_class} border-red-500 focus:border-red-500"
    else
      base_class
    end
  end
  
  def field_error_message(model, field)
    if model.errors[field].any?
      content_tag :p, model.errors[field].first, class: "text-red-500 text-sm mt-1"
    end
  end
end
