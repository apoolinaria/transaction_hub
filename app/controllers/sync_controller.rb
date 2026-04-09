class SyncController < ApplicationController
  def create
    SyncJob.perform_later
    redirect_to transactions_path, notice: "Sync started — results will appear shortly."
  end
end
