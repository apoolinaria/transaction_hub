module TransactionsHelper
  # renders a sortable column header link.
  # clicking toggles between asc/desc for that column; defaults to desc on first click.
  def sort_header(label, column, current_sort)
    asc_key  = "#{column}_asc"
    desc_key = "#{column}_desc"

    next_sort = current_sort == desc_key ? asc_key : desc_key
    active    = current_sort.start_with?(column)

    icon = if active
      current_sort == desc_key ? " ↓" : " ↑"
    else
      ""
    end

    link_to transactions_path(sort: next_sort),
            class: "sort-link #{"sort-link--active" if active}",
            data: { turbo_frame: "transactions" } do
      "#{label}#{icon}".html_safe
    end
  end
end
