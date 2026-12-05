module Api
  class DrawsController < BaseController
    before_action :load_tournament

    def create
      draw = Draw.new(tournament: @tournament, entrants: params.require(:entrants))
      if draw.save
        render json: TournamentJson.detail(@tournament.reload), status: :created
      else
        render_errors(draw)
      end
    end

    def destroy
      if @tournament.slots.empty?
        render json: { errors: ["#{@tournament.name} has no draw."] }, status: :unprocessable_content
      elsif @tournament.delete_draw
        render json: TournamentJson.detail(@tournament.reload)
      else
        render json: { errors: ["#{@tournament.name} already has entries, so its draw can't be deleted."] }, status: :unprocessable_content
      end
    end

    private

    def load_tournament
      @tournament = Tournament.find(params[:tournament_id])
    end
  end
end
