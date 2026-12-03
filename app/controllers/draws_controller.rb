class DrawsController < ApplicationController
  before_action :require_admin!
  before_action :load_tournament
  before_action :require_no_draw!

  def new
    @draw = Draw.new(tournament: @tournament)
  end

  def create
    @draw = Draw.new(tournament: @tournament, entrants: params.require(:draw)[:entrants])
    if @draw.save
      redirect_to @tournament, notice: "Draw saved: #{@draw.lines.size} entrants."
    else
      render "new"
    end
  end

  private

  def load_tournament
    @tournament = Tournament.find(params[:tournament_id])
  end

  def require_no_draw!
    if @tournament.slots.exists?
      redirect_to @tournament, alert: "#{@tournament.name} already has a draw."
    end
  end
end
