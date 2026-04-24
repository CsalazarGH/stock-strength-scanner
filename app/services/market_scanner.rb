class MarketScanner
  Signal = Struct.new(
    :symbol,
    :company_name,
    :price,
    :day_change_pct,
    :m5_change_pct,
    :d1_relative_strength,
    :m5_relative_strength,
    :sma20,
    :sma50,
    :vwap,
    :above_sma20,
    :above_sma50,
    :above_vwap,
    :aligned_with_spy,
    :score,
    :bias,
    :signal_labels,
    keyword_init: true
  )

  def initialize(symbols:, refresh_every:)
    @symbols = symbols
    @refresh_every = refresh_every
  end

  def call(force: false)
    Rails.cache.fetch(cache_key, expires_in: refresh_every.seconds, force: force) do
      build_dashboard
    end
  rescue StandardError => error
    {
      as_of: Time.current.iso8601,
      mode: api_key.present? ? "live" : "demo",
      error: error.message,
      refresh_every: refresh_every,
      spy: nil,
      longs: [],
      shorts: [],
      all: [],
      request_log: client.request_log
    }
  end

  private

  attr_reader :symbols, :refresh_every

  def build_dashboard
    benchmark = build_benchmark
    signals = symbols.filter_map do |tracked_symbol|
      build_signal(tracked_symbol, benchmark)
    rescue StandardError
      nil
    end

    sorted = signals.sort_by { |signal| -signal.score.abs }

    {
      as_of: Time.current.iso8601,
      mode: api_key.present? ? "live" : "demo",
      error: nil,
      refresh_every: refresh_every,
      spy: benchmark,
      longs: sorted.select { |signal| signal.bias == :long }.first(8),
      shorts: sorted.select { |signal| signal.bias == :short }.first(8),
      all: sorted,
      request_log: client.request_log
    }
  end

  def build_benchmark
    daily = client.fetch_series(symbol: "SPY", interval: "1day", outputsize: 60)
    intraday = client.fetch_series(symbol: "SPY", interval: "5min", outputsize: 30)

    current_price = intraday.first.fetch(:close)
    previous_close = daily.second.fetch(:close)
    {
      symbol: "SPY",
      price: current_price,
      day_change_pct: percent_change(current_price, previous_close),
      m5_change_pct: percent_change(current_price, intraday.second.fetch(:close))
    }
  end

  def build_signal(tracked_symbol, benchmark)
    daily = client.fetch_series(symbol: tracked_symbol.symbol, interval: "1day", outputsize: 60)
    intraday = client.fetch_series(symbol: tracked_symbol.symbol, interval: "5min", outputsize: 30)

    current_price = intraday.first.fetch(:close)
    previous_close = daily.second.fetch(:close)
    day_change_pct = percent_change(current_price, previous_close)
    m5_change_pct = percent_change(current_price, intraday.second.fetch(:close))
    d1_relative_strength = day_change_pct - benchmark.fetch(:day_change_pct)
    m5_relative_strength = m5_change_pct - benchmark.fetch(:m5_change_pct)
    sma20 = average(daily.first(20).map { |bar| bar.fetch(:close) })
    sma50 = average(daily.first(50).map { |bar| bar.fetch(:close) })
    vwap = intraday_vwap(intraday)
    above_sma20 = current_price >= sma20
    above_sma50 = current_price >= sma50
    above_vwap = current_price >= vwap
    aligned_long = day_change_pct.positive? && benchmark.fetch(:day_change_pct).positive?
    aligned_short = day_change_pct.negative? && benchmark.fetch(:day_change_pct).negative?
    long_score = score_long(
      day_change_pct: day_change_pct,
      d1_relative_strength: d1_relative_strength,
      m5_relative_strength: m5_relative_strength,
      above_sma20: above_sma20,
      above_sma50: above_sma50,
      above_vwap: above_vwap,
      aligned_with_spy: aligned_long
    )
    short_score = score_short(
      day_change_pct: day_change_pct,
      d1_relative_strength: d1_relative_strength,
      m5_relative_strength: m5_relative_strength,
      above_sma20: above_sma20,
      above_sma50: above_sma50,
      above_vwap: above_vwap,
      aligned_with_spy: aligned_short
    )
    bias = long_score >= short_score ? :long : :short
    score = bias == :long ? long_score : short_score

    Signal.new(
      symbol: tracked_symbol.symbol,
      company_name: tracked_symbol.company_name.presence || tracked_symbol.symbol,
      price: current_price,
      day_change_pct: day_change_pct,
      m5_change_pct: m5_change_pct,
      d1_relative_strength: d1_relative_strength,
      m5_relative_strength: m5_relative_strength,
      sma20: sma20,
      sma50: sma50,
      vwap: vwap,
      above_sma20: above_sma20,
      above_sma50: above_sma50,
      above_vwap: above_vwap,
      aligned_with_spy: bias == :long ? aligned_long : aligned_short,
      score: score.round(1),
      bias: bias,
      signal_labels: signal_labels(
        bias: bias,
        aligned_with_spy: bias == :long ? aligned_long : aligned_short,
        above_sma20: above_sma20,
        above_sma50: above_sma50,
        above_vwap: above_vwap,
        day_change_pct: day_change_pct
      )
    )
  end

  def score_long(day_change_pct:, d1_relative_strength:, m5_relative_strength:, above_sma20:, above_sma50:, above_vwap:, aligned_with_spy:)
    score = 0
    score += [ d1_relative_strength * 11, 0 ].max
    score += [ m5_relative_strength * 9, 0 ].max
    score += [ day_change_pct * 6, 0 ].max
    score += 10 if aligned_with_spy
    score += 9 if above_sma20
    score += 12 if above_sma50
    score += 8 if above_vwap
    score
  end

  def score_short(day_change_pct:, d1_relative_strength:, m5_relative_strength:, above_sma20:, above_sma50:, above_vwap:, aligned_with_spy:)
    score = 0
    score += [ -d1_relative_strength * 11, 0 ].max
    score += [ -m5_relative_strength * 9, 0 ].max
    score += [ -day_change_pct * 6, 0 ].max
    score += 10 if aligned_with_spy
    score += 9 unless above_sma20
    score += 12 unless above_sma50
    score += 8 unless above_vwap
    score
  end

  def signal_labels(bias:, aligned_with_spy:, above_sma20:, above_sma50:, above_vwap:, day_change_pct:)
    labels = []
    labels << (aligned_with_spy ? "Aligned with SPY" : "Fighting SPY")
    labels << (bias == :long ? "Above VWAP" : "Below VWAP") if above_vwap == (bias == :long)
    labels << (bias == :long ? "Above SMA20" : "Below SMA20") if above_sma20 == (bias == :long)
    labels << (bias == :long ? "Above SMA50" : "Below SMA50") if above_sma50 == (bias == :long)
    labels << (day_change_pct.positive? ? "Up on day" : "Down on day")
    labels
  end

  def intraday_vwap(intraday)
    volume_sum = intraday.sum { |bar| bar.fetch(:volume) }
    return intraday.first.fetch(:close) if volume_sum.zero?

    intraday.sum { |bar| bar.fetch(:close) * bar.fetch(:volume) } / volume_sum
  end

  def average(values)
    values.sum / values.size
  end

  def percent_change(current, previous)
    return 0.0 if previous.to_f.zero?

    ((current - previous) / previous) * 100.0
  end

  def cache_key
    symbols_digest = symbols.map(&:symbol).sort.join("-")
    "market-scan:v1:#{symbols_digest}:#{api_key.present? ? 'live' : 'demo'}"
  end

  def api_key
    ENV["TWELVE_DATA_API_KEY"].presence
  end

  def client
    @client ||= if api_key.present?
      MarketData::TwelveDataClient.new(api_key: api_key)
    else
      MarketData::DemoClient.new
    end
  end
end
