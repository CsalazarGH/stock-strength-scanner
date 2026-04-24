class TrackedSymbol < ApplicationRecord
  before_validation :normalize_symbol

  validates :symbol, presence: true, uniqueness: true

  scope :active, -> { where(active: true) }
  scope :ordered, -> { order(:symbol) }

  private

  def normalize_symbol
    self.symbol = symbol.to_s.upcase.strip
  end
end
