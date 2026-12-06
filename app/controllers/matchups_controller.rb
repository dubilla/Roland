class MatchupsController < ApplicationController
  before_action :require_admin!
  before_action :load_matchup

  def edit
  end

  def update
    if @matchup.record_winner(params.expect(matchup: [:winner_id]).fetch(:winner_id))
      redirect_to tournament_path(@matchup.tournament), notice: "Result saved"
    else
      render :edit, status: :unprocessable_content
    end
  end

  private

  def load_matchup
    @matchup = Matchup.includes(opponents: { entrant: :player }).find(params[:id])
  end
end
