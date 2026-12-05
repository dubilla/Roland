module Api
  class TournamentsController < BaseController
    def index
      tournaments = Tournament.includes(:entrants).order(:starts_at)
      render json: { tournaments: tournaments.map { |t| TournamentJson.summary(t) } }
    end

    def show
      render json: TournamentJson.detail(Tournament.find(params[:id]))
    end

    def create
      tournament = Tournament.new(tournament_params)
      if tournament.save
        render json: TournamentJson.detail(tournament), status: :created
      else
        render_errors(tournament)
      end
    end

    def update
      tournament = Tournament.find(params[:id])
      if tournament_params.empty?
        render json: { errors: ["Nothing to change. Send name, starts_at or locked."] }, status: :unprocessable_content
      elsif tournament.update(tournament_params)
        render json: TournamentJson.detail(tournament)
      else
        render_errors(tournament)
      end
    end

    private

    def tournament_params
      @tournament_params ||= params.permit(tournament: [:name, :starts_at, :locked])[:tournament] || ActionController::Parameters.new.permit
    end
  end
end
