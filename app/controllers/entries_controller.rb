class EntriesController < ApplicationController
  def new
    @entry = Entry.new
  end

  def create
    group_tournament = GroupTournament.find(params[:group_tournament_id])
    @entry = group_tournament.entries.build(entry_params)
    @entry.user = current_user
    @entry.tournament.slots.sort_by(&:id).each do |s|
      @entry.picks.build(slot: s)
    end
    if @entry.save
      redirect_to @entry.group_tournament
    else
      render 'new'
    end
  end

  def show
    @entry = Entry.includes(group_tournament: { tournament: { matchups: { opponents: { entrant: :player } } } }, picks: { slot: { matchup: :entrants } } ).find(params[:id])
    unless @entry.user == current_user || @entry.tournament.locked?
      redirect_to @entry.group_tournament, alert: "You can see other entries once picks lock."
    end
  end

  def destroy
    entry = Entry.find(params[:id])
    if entry.user == current_user
      entry.destroy
      flash[:notice] = "Entry deleted"
      redirect_to entry.group_tournament
    else
      redirect_to entry.group_tournament, alert: "You can only delete your own entry."
    end
  end

  private

  def entry_params
    params.require(:entry).permit(:name)
  end
end
