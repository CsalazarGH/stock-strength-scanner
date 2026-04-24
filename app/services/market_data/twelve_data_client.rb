require "json"
require "net/http"
require "uri"

module MarketData
  class TwelveDataClient
    BASE_URL = "https://api.twelvedata.com".freeze
    PREVIEW_LIMIT = 2

    def initialize(api_key:, base_url: BASE_URL)
      @api_key = api_key
      @base_url = base_url
      @request_log = []
    end

    def fetch_series(symbol:, interval:, outputsize:)
      uri = URI("#{base_url}/time_series")
      query_params = {
        apikey: api_key,
        symbol: symbol,
        interval: interval,
        outputsize: outputsize,
        timezone: "America/New_York",
        order: "DESC"
      }
      uri.query = URI.encode_www_form(query_params)

      response = Net::HTTP.get_response(uri)
      payload = JSON.parse(response.body)

      if !response.is_a?(Net::HTTPSuccess) || payload["status"] == "error"
        raise payload["message"] || "Unable to fetch #{interval} data for #{symbol}"
      end

      series = Array(payload["values"]).map do |row|
        {
          datetime: row.fetch("datetime"),
          close: row.fetch("close").to_f,
          open: row.fetch("open").to_f,
          high: row.fetch("high").to_f,
          low: row.fetch("low").to_f,
          volume: row["volume"].to_f
        }
      end

      log_request(
        symbol: symbol,
        interval: interval,
        outputsize: outputsize,
        uri: uri,
        query_params: query_params,
        status: payload["status"] || "ok",
        meta: payload["meta"] || {},
        preview: series.first(PREVIEW_LIMIT)
      )

      series
    rescue StandardError => error
      log_request(
        symbol: symbol,
        interval: interval,
        outputsize: outputsize,
        uri: uri,
        query_params: query_params,
        status: "error",
        meta: { "error" => error.message, "error_class" => error.class.name },
        preview: []
      )
      raise
    end

    def request_log
      @request_log.dup
    end

    private

    attr_reader :api_key, :base_url

    def sanitized_url(uri, query_params)
      sanitized_params = query_params.merge(apikey: api_key.present? ? "[FILTERED]" : "")
      sanitized_uri = uri.dup
      sanitized_uri.query = URI.encode_www_form(sanitized_params)
      sanitized_uri.to_s
    end

    def log_request(symbol:, interval:, outputsize:, uri:, query_params:, status:, meta:, preview:)
      @request_log << {
        provider: "Twelve Data",
        symbol: symbol,
        interval: interval,
        outputsize: outputsize,
        url: sanitized_url(uri, query_params),
        status: status,
        meta: meta,
        preview: preview
      }
    end
  end
end
