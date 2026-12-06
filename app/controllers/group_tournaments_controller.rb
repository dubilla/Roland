class GroupTournamentsController < ApplicationController
  before_action :require_admin!, only: [:create]

  def create
    @group_tournament = GroupTournament.new(group_tournament_params)
    @group_tournament.save
    redirect_to @group_tournament.group
  end

  def show
    @group_tournament = GroupTournament.includes(entries: :user).find(params[:id])
    @standings = Standings.new(@group_tournament) if @group_tournament.tournament.locked?
  end

  private

  def group_tournament_params
    params.permit(:group_id, :tournament_id)
  end
end
