class TransactionsController < ApplicationController
  def index
    query = TransactionQuery.new(params)
    @transactions = query.call
    @sort = query.sort_key
  end
end
