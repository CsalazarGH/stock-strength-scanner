class TrackedSymbolsController < ApplicationController
  def create
    tracked_symbol = TrackedSymbol.new(tracked_symbol_params)

    if tracked_symbol.save
      redirect_to root_path, notice: "#{tracked_symbol.symbol} added to the watchlist."
    else
      redirect_to root_path, alert: tracked_symbol.errors.full_messages.to_sentence
    end
  end

  def destroy
    tracked_symbol = TrackedSymbol.find(params[:id])
    tracked_symbol.destroy

    redirect_to root_path, notice: "#{tracked_symbol.symbol} removed from the watchlist."
  end

  private

  def tracked_symbol_params
    params.require(:tracked_symbol).permit(:symbol, :company_name)
  end
end
