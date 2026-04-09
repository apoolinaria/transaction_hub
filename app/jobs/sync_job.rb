class SyncJob < ApplicationJob
  queue_as :default

  def perform
    user     = User.sole
    accounts = Sync::AccountSyncer.call(user: user)
    sources  = accounts.map { |account| { account: account, fetcher: Sync::HttpFetcher.new(account) } }

    Sync::Orchestrator.call(sources: sources)
  end
end
