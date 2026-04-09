module Sync
  # Handles deduplication and persistence for a single transaction.
  #
  # Two-layer deduplication strategy:
  #   1. Exact match — same (account_id, external_id): already stored.
  #      If content changed (fingerprint differs), update it.
  #      If content is identical, record as duplicate and skip.
  #   2. Near-duplicate — different external_id but identical fingerprint:
  #      same transaction reported with a new ID. Record and skip.
  #
  # All operations run inside a transaction to prevent races.
  class UpsertService
    Result = Struct.new(:outcome, :transaction, keyword_init: true)

    def self.call(account:, attrs:, raw_payload:, sync_run:)
      new(account: account, attrs: attrs, raw_payload: raw_payload, sync_run: sync_run).call
    end

    def initialize(account:, attrs:, raw_payload:, sync_run:)
      @account = account
      @attrs = attrs
      @raw_payload = raw_payload
      @sync_run = sync_run
    end

    def call
      ActiveRecord::Base.transaction do
        existing = Transaction.find_by(account_id: @account.id, external_id: @attrs[:external_id])
        return handle_known(existing) if existing

        near_dup = Transaction.find_by(fingerprint: @attrs[:fingerprint])
        if near_dup
          record_duplicate(near_dup)
          return Result.new(outcome: :duplicate_skipped, transaction: near_dup)
        end

        txn = Transaction.create!(transaction_attrs)
        Result.new(outcome: :inserted, transaction: txn)
      end
    end

    private

    def handle_known(existing)
      if existing.fingerprint == @attrs[:fingerprint]
        record_duplicate(existing)
        Result.new(outcome: :duplicate_skipped, transaction: existing)
      else
        existing.update!(transaction_attrs.except(:account_id, :external_id))
        Result.new(outcome: :updated, transaction: existing)
      end
    end

    def record_duplicate(existing_transaction)
      DuplicateTransaction.create!(
        existing_transaction: existing_transaction,
        account:              @account,
        sync_run:             @sync_run,
        external_id:          @attrs[:external_id],
        amount_cents:         @attrs[:amount_in_cents],
        description:          @attrs[:description],
        transacted_on:        @attrs[:transacted_on],
        fingerprint:          @attrs[:fingerprint],
        raw_payload:          @raw_payload
      )
    end

    def transaction_attrs
      {
        account_id:     @account.id,
        external_id:    @attrs[:external_id],
        amount_in_cents: @attrs[:amount_in_cents],
        description:    @attrs[:description],
        transacted_on:  @attrs[:transacted_on],
        fingerprint:    @attrs[:fingerprint],
        raw_payload:    @raw_payload
      }
    end
  end
end
