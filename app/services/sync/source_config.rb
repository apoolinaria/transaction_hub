module Sync
  # Pairs an Account record with a callable that fetches one page of
  # transactions for it.
  #
  # The fetcher must accept a page number (Integer, 1-indexed) and return:
  #   { records: Array<Hash>, has_next: true | false }
  #
  # Example:
  #   Sync::SourceConfig.new(
  #     account: account,
  #     fetcher: Sync::HttpFetcher.new(account)
  #   )
  SourceConfig = Struct.new(:account, :fetcher, keyword_init: true) do
    def fetch_page(page:)
      fetcher.call(page)
    end
  end
end
