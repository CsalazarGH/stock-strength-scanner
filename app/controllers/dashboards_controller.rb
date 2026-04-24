class DashboardsController < ApplicationController
  def index
    @dashboard = scanner.call
  end

  def refresh
    dashboard = scanner.call(force: true)

    render json: {
      html: render_to_string(
        partial: "dashboards/content",
        formats: [ :html ],
        locals: { dashboard: dashboard }
      ),
      as_of: dashboard[:as_of]
    }
  end

  private

  def scanner
    @scanner ||= MarketScanner.new(
      symbols: TrackedSymbol.active.ordered.to_a,
      refresh_every: refresh_every_seconds
    )
  end

  def refresh_every_seconds
    ENV.fetch("DASHBOARD_REFRESH_SECONDS", 30).to_i.clamp(10, 300)
  end
end
