module Sync
  # Fetches one page of transactions for a given account.
  #
  # Bank:        GET /bank_accounts/:uuid/transactions?page=N
  # Credit card: GET /credit_cards/:uuid/transactions?page=N
  class HttpFetcher
    PAGE_SIZE = 20

    def initialize(account)
      @account = account
    end

    def call(page)
      response = Sync::Client.connection.get(endpoint) do |req|
        req.params[:page]     = page
        req.params[:per_page] = PAGE_SIZE
      end

      pagination = response.body.fetch("pagination", {})

      {
        records:  Array(response.body["data"]),
        has_next: pagination.fetch("has_next", false)
      }
    end

    private

    def endpoint
      case @account.source_type
      when "bank"        then "/bank_accounts/#{@account.external_id}/transactions"
      when "credit_card" then "/credit_cards/#{@account.external_id}/transactions"
      else raise ArgumentError, "Unknown source_type: #{@account.source_type}"
      end
    end
  end
end
