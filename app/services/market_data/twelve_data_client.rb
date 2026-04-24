require "json"
require "net/http"
require "uri"

module MarketData
  class TwelveDataClient
    BASE_URL = "https://api.twelvedata.com".freeze

    def initialize(api_key:, base_url: BASE_URL)
      @api_key = api_key
      @base_url = base_url
    end

    def fetch_series(symbol:, interval:, outputsize:)
      uri = URI("#{base_url}/time_series")
      uri.query = URI.encode_www_form(
        apikey: api_key,
        symbol: symbol,
        interval: interval,
        outputsize: outputsize,
        timezone: "America/New_York",
        order: "DESC"
      )

      response = Net::HTTP.get_response(uri)
      payload = JSON.parse(response.body)

      if !response.is_a?(Net::HTTPSuccess) || payload["status"] == "error"
        raise payload["message"] || "Unable to fetch #{interval} data for #{symbol}"
      end

      Array(payload["values"]).map do |row|
        {
          datetime: row.fetch("datetime"),
          close: row.fetch("close").to_f,
          open: row.fetch("open").to_f,
          high: row.fetch("high").to_f,
          low: row.fetch("low").to_f,
          volume: row["volume"].to_f
        }
      end
    end

    private

    attr_reader :api_key, :base_url
  end
end
