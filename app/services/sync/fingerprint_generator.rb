require "digest"

module Sync
  # Generates a deterministic SHA-256 fingerprint from normalized transaction content.
  # account_id is included so fingerprints are scoped per account —
  # the same transaction on two different accounts will not collide.
  class FingerprintGenerator
    def self.call(account_id:, amount_in_cents:, description:, transacted_on:)
      components = [
        account_id.to_s,
        amount_in_cents.to_s,
        description.to_s,
        transacted_on.to_s
      ]
      Digest::SHA256.hexdigest(components.join("|"))
    end
  end
end
