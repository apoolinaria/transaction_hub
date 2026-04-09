class TransactionQuery
  SORT_OPTIONS = {
    "date_desc"        => { transacted_on: :desc },
    "date_asc"         => { transacted_on: :asc },
    "amount_desc"      => { amount_in_cents: :desc },
    "amount_asc"       => { amount_in_cents: :asc },
    "description_asc"  => { description: :asc },
    "description_desc" => { description: :desc }
  }.freeze

  DEFAULT_SORT = "date_desc"

  def initialize(params = {})
    @params = params
  end

  def call
    Transaction
      .includes(:account, :category)
      .order(sort_order)
  end

  def sort_key
    SORT_OPTIONS.key?(@params[:sort]) ? @params[:sort] : DEFAULT_SORT
  end

  private

  def sort_order
    SORT_OPTIONS[sort_key]
  end
end
