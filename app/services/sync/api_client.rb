require "set"

module Sync
  # Generic paginated API fetcher using page-number pagination.
  #
  # Accepts a block that takes a page number (Integer, 1-indexed) and returns:
  #   { records: [...], has_next: true | false }
  #
  # Defensive against:
  #   - APIs that never return has_next: false (MAX_PAGES cap)
  #   - APIs that return empty pages mid-stream (stops immediately)
  #   - Repeated pages: page numbers are tracked and revisits break the loop
  class ApiClient
    MAX_PAGES = 50

    def initialize(&fetch_page)
      @fetch_page = fetch_page
      @seen_pages = Set.new
    end

    def each_record
      return enum_for(:each_record) unless block_given?

      page = 1

      loop do
        break if page > MAX_PAGES
        break if @seen_pages.include?(page)

        response = @fetch_page.call(page)
        records  = Array(response[:records])

        break if records.empty?

        @seen_pages.add(page)
        records.each { |record| yield record }

        break unless response[:has_next]

        page += 1
      end
    end
  end
end
