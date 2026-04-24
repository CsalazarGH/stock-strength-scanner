

<img width="1536" height="814" alt="Screenshot 2026-04-23 at 10 22 03 PM" src="https://github.com/user-attachments/assets/835d3b9a-07c1-4f5b-acac-925bffea5e60" />
<img width="1536" height="814" alt="Screenshot 2026-04-23 at 10 22 09 PM" src="https://github.com/user-attachments/assets/4fcc0354-bc7a-4762-a3fb-0bcd31051466" />
<img width="1536" height="814" alt="Screenshot 2026-04-23 at 10 22 13 PM" src="https://github.com/user-attachments/assets/139c3a4e-ce4a-4cea-85ec-870329edc7e9" />
# Stock Strength Scanner

A small Rails app for ranking watchlist names by relative strength and relative weakness versus `SPY`.

It scores each symbol using:

- `D1` relative strength versus SPY
- `M5` relative strength versus SPY
- alignment with SPY direction
- price position versus `SMA20` and `SMA50`
- price position versus intraday `VWAP`
- whether the stock is up or down on the day

The dashboard auto-refreshes and splits candidates into `LONG` and `SHORT` boards.

## Stack

- Ruby `4.0.3`
- Rails `8.1.3`
- SQLite
- Importmap + Stimulus
- Custom CSS

## Setup

```bash
PATH="/Users/chrissalazar/Documents/Codex/2026-04-23/ok-is-github-connected-for-you/.rubies/ruby-4.0.3/bin:$PATH" bundle install
PATH="/Users/chrissalazar/Documents/Codex/2026-04-23/ok-is-github-connected-for-you/.rubies/ruby-4.0.3/bin:$PATH" bundle exec rails db:prepare db:seed
PATH="/Users/chrissalazar/Documents/Codex/2026-04-23/ok-is-github-connected-for-you/.rubies/ruby-4.0.3/bin:$PATH" bundle exec rails server
```

## Live API Mode

Without an API key, the app runs in demo mode so the UI stays usable.

To use live market data, set:

```bash
export TWELVE_DATA_API_KEY="your_key_here"
export DASHBOARD_REFRESH_SECONDS=30
```

If your local Ruby hits TLS certificate errors on macOS, this app auto-falls back to
Homebrew's CA bundle at `/opt/homebrew/etc/ca-certificates/cert.pem` when the default
OpenSSL cert file is missing.

The app currently uses the Twelve Data `time_series` endpoint for both daily and 5-minute bars.

## Notes

- The watchlist is editable in the UI.
- Default seeded symbols are in [db/seeds.rb](/Users/chrissalazar/Documents/Codex/2026-04-23/ok-is-github-connected-for-you/db/seeds.rb).
- The ranking logic lives in [app/services/market_scanner.rb](/Users/chrissalazar/Documents/Codex/2026-04-23/ok-is-github-connected-for-you/app/services/market_scanner.rb).
