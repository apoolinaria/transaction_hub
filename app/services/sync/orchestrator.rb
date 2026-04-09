module Sync
  # this is responsible for driving the full sync pipeline for one or more sources.
  #   ApiClient → TransactionNormalizer → FingerprintGenerator → UpsertService
  #
  # this creates a SyncRun record at the start and marks it complete or failed at the end.
  # this increments the counters (fetched, inserted, updated, skipped, malformed) live
  # so that a SyncRun is inspectable even if the job dies mid-run.
  class Orchestrator
    def self.call(sources:)
      new(sources: sources).call
    end

    def initialize(sources:)
      @sources = sources
      @sync_run = SyncRun.create!(started_at: Time.current)
    end

    def call
      @sources.each { |source| process_source(**source) }
      @sync_run.update!(status: :completed, completed_at: Time.current)
      @sync_run
    rescue => e
      @sync_run&.update!(
        status: :failed,
        completed_at: Time.current,
        error_log: format_error(e)
      )
      raise
    end

    private

    def process_source(account:, fetcher:)
      client = ApiClient.new { |page| fetcher.call(page) }

      client.each_record do |raw|
        @sync_run.increment!(:records_fetched)

        attrs = TransactionNormalizer.call(raw)

        if attrs.nil?
          @sync_run.increment!(:malformed_count)
          next
        end

        attrs[:fingerprint] = FingerprintGenerator.call(
          account_id:      account.id,
          amount_in_cents: attrs[:amount_in_cents],
          description:     attrs[:description],
          transacted_on:   attrs[:transacted_on]
        )

        result = UpsertService.call(
          account:     account,
          attrs:       attrs,
          raw_payload: raw,
          sync_run:    @sync_run
        )

        case result.outcome
        when :inserted          then @sync_run.increment!(:records_inserted)
        when :updated           then @sync_run.increment!(:records_updated)
        when :duplicate_skipped then @sync_run.increment!(:duplicates_skipped)
        end
      end
    end

    def format_error(error)
      "#{error.class}: #{error.message}\n#{error.backtrace&.first(10)&.join("\n")}"
    end
  end
end
