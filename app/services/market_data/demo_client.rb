module MarketData
  class DemoClient
    PREVIEW_LIMIT = 2

    def initialize
      @request_log = []
    end

    def fetch_series(symbol:, interval:, outputsize:)
      seed = symbol.each_byte.sum + interval.each_byte.sum
      step = interval == "1day" ? 1.45 : 0.24
      points = []
      base_price = 70 + (seed % 180)
      now = Time.zone.now.change(sec: 0)

      outputsize.times do |index|
        drift = Math.sin((seed + index) / 4.0) * step
        bias = ((seed % 9) - 4) * 0.08
        close = (base_price + drift * index + bias * index).round(2)
        open = (close - Math.cos((seed + index) / 5.0) * step).round(2)
        high = [ close, open ].max + step * 1.15
        low = [ close, open ].min - step * 1.1
        volume = 75_000 + ((seed * (index + 3)) % 400_000)
        timestamp = interval == "1day" ? now - index.days : now - (index * 5).minutes

        points << {
          datetime: timestamp.strftime(interval == "1day" ? "%Y-%m-%d" : "%Y-%m-%d %H:%M:%S"),
          close: close,
          open: open,
          high: high.round(2),
          low: low.round(2),
          volume: volume
        }
      end

      @request_log << {
        provider: "Demo Generator",
        symbol: symbol,
        interval: interval,
        outputsize: outputsize,
        url: "demo://time_series?symbol=#{symbol}&interval=#{interval}&outputsize=#{outputsize}",
        status: "ok",
        meta: {
          "symbol" => symbol,
          "interval" => interval,
          "timezone" => "America/New_York"
        },
        preview: points.first(PREVIEW_LIMIT)
      }

      points
    end

    def request_log
      @request_log.dup
    end
  end
end
