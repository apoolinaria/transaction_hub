class SyncRun < ApplicationRecord
  has_many :duplicate_transactions, dependent: :destroy

  enum :status, { running: "running", completed: "completed", failed: "failed" }

  validates :status, presence: true

  def duration_seconds
    return nil unless started_at && completed_at
    (completed_at - started_at).to_f
  end
end
