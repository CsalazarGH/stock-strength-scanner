# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
defaults = {
  "AAPL" => "Apple",
  "MSFT" => "Microsoft",
  "NVDA" => "NVIDIA",
  "META" => "Meta",
  "AMZN" => "Amazon",
  "GOOGL" => "Alphabet",
  "TSLA" => "Tesla",
  "AMD" => "Advanced Micro Devices",
  "PLTR" => "Palantir",
  "NFLX" => "Netflix",
  "COIN" => "Coinbase",
  "UBER" => "Uber"
}

defaults.each do |symbol, company_name|
  TrackedSymbol.find_or_create_by!(symbol: symbol) do |tracked_symbol|
    tracked_symbol.company_name = company_name
    tracked_symbol.active = true
  end
end
