class EntrantsController < ApplicationController
  before_action :require_admin!
  before_action :load_choices, only: [:new, :create]

  def new
    @entrant = Entrant.new
  end

  def create
    @entrant = Entrant.new(entrant_params)
    if @entrant.save
      redirect_to entrants_path
    else
      render "new"
    end
  end

  def index
    @entrants = Entrant.all
  end

  private

  def load_choices
    @tournaments = Tournament.all
    @players = Player.all
  end

  def entrant_params
    params.require(:entrant).permit(:player_id, :tournament_id)
  end
end
