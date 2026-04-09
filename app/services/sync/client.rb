module Sync
  # Shared Faraday connection for all sync HTTP calls.
  # Single place for base URL, auth, and middleware configuration.
  module Client
    BASE_URL = "https://take-home-11tn.onrender.com"
    AUTH     = "finta-take-home"

    def self.connection
      @connection ||= Faraday.new(url: BASE_URL) do |f|
        f.request  :json
        f.response :json
        f.response :raise_error
        f.headers["Authorization"] = AUTH
      end
    end
  end
end
