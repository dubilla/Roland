module Api
  class MatchupsController < BaseController
    def update
      matchup = Matchup.includes(opponents: :entrant).find(params[:id])
      winner = params.expect(matchup: [:winner])[:winner]
      raise ActionController::ParameterMissing, :winner if winner.nil?
      winner = winner.to_s.strip
      matches = winner.empty? ? [] : matchup.opponents.select { |o| names_for(o).include?(winner.downcase) }

      if !winner.empty? && matches.size != 1
        names = matchup.opponents.map(&:display_name).join(" or ")
        problem = matches.empty? ? "#{winner} isn't in this match." : "More than one player in this match is called #{winner}."
        render json: { errors: ["#{problem} Send #{names.presence || "one of its two players"}, or an entrant id."] }, status: :unprocessable_content
      elsif matchup.record_winner(matches.first&.entrant_id)
        render json: TournamentJson.result(matchup)
      else
        render_errors(matchup)
      end
    end

    private

    def names_for(opponent)
      [opponent.entrant_id.to_s, opponent.entrant.name.to_s.downcase, opponent.display_name.to_s.downcase]
    end
  end
end
