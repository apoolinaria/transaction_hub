module Sync
  # Fetches all accounts (bank accounts + credit cards) from the API and
  # upserts them into the local accounts table.
  #
  # Returns the full list of persisted Account records so the Orchestrator
  # can immediately use them to build transaction sources.
  class AccountSyncer
    SOURCES = [
      { endpoint: "/bank_accounts", source_type: "bank" },
      { endpoint: "/credit_cards",  source_type: "credit_card" }
    ].freeze

    def self.call(user:)
      new(user: user).call
    end

    def initialize(user:)
      @user = user
    end

    def call
      SOURCES.flat_map { |source| sync_source(source) }
    end

    private

    def sync_source(source)
      response = Sync::Client.connection.get(source[:endpoint])

      Array(response.body["data"]).map do |raw|
        upsert_account(raw, source[:source_type])
      end
    end

    def upsert_account(raw, source_type)
      account = Account.find_or_initialize_by(
        source_type: source_type,
        external_id: raw["uuid"]
      )

      account.assign_attributes(
        user:        @user,
        name:        raw["display_name"] || raw["name"],
        institution: raw["bank_name"] || raw["brand"],
        currency:    "USD",
        raw_payload: raw
      )

      account.save!
      account
    end
  end
end
