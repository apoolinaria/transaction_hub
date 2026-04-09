module Sync
  # transforms a raw API hash into normalized transaction attributes,
  # or returns nil if the record is too malformed to store.
  #
  # this is the single place that absorbs inconsistencies across sources —
  # field names, amount formats, and date formats all vary by API. everything
  # downstream works only with the normalized output.
  #
  # a record is rejected (nil) only when external_id, amount_in_cents, or
  # transacted_on can't be determined. description is allowed to be nil.
  class TransactionNormalizer
    def self.call(raw)
      new(raw).call
    end

    def initialize(raw)
      @raw = raw.transform_keys(&:to_s)
    end

    def call
      external_id     = fetch("uuid", "id", "external_id", "transaction_id")
      amount_in_cents = parse_amount(fetch("amount_cents", "amount", "transaction_amount"))
      transacted_on   = parse_date(fetch("date", "transacted_on", "posted_date", "transaction_date"))

      return nil if external_id.blank? || amount_in_cents.nil? || transacted_on.nil?

      {
        external_id:     external_id.to_s.strip,
        amount_in_cents: amount_in_cents,
        description:     normalize_text(fetch("description", "merchant", "memo", "name")),
        transacted_on:   transacted_on
      }
    end

    private

    # returns the first key that exists in the payload, trying left to right.
    def fetch(*keys)
      keys.each { |k| return @raw[k] if @raw.key?(k) }
      nil
    end

    # integers are already cents and passed through directly. strings have
    # commas and spaces stripped before being multiplied by 100 and rounded —
    # rounding handles float imprecision (19.99 * 100 = 1998.9999... → 1999).
    def parse_amount(value)
      return nil if value.nil?
      return value if value.is_a?(Integer)
      (Float(value.to_s.gsub(/[,\s]/, "")) * 100).round
    rescue ArgumentError, TypeError
      nil
    end

    # strips, collapses internal whitespace, and lowercases so that
    # "  Starbucks  COFFEE  " and "starbucks coffee" produce the same fingerprint.
    def normalize_text(value)
      value.to_s.strip.gsub(/\s+/, " ").downcase.presence
    end

    # unix timestamps are converted via Time.at in UTC to avoid date boundary
    # shifts. strings fall through to Date.parse for ISO 8601 and common variants.
    def parse_date(value)
      return nil if value.nil?
      return value if value.is_a?(Date)
      return Time.at(value).utc.to_date if value.is_a?(Integer) || value.is_a?(Float)
      Date.parse(value.to_s)
    rescue ArgumentError, TypeError
      nil
    end
  end
end
