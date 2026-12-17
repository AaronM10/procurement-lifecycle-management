module ApplicationHelper
    def format_currency(value)
      value.present? ? number_to_currency(value, unit: "£", precision: 0) : "Not provided"
    end
end
