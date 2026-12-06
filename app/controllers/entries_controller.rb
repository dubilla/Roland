class EntriesController < ApplicationController
  before_action :load_unlocked_group_tournament!, only: [:new, :create]
  before_action :load_own_unlocked_entry!, only: [:update]

  def new
    @entry = Entry.new
  end

  def create
    @entry = @group_tournament.entries.build(entry_params)
    @entry.user = current_user
    @entry.tournament.slots.sort_by(&:id).each do |s|
      @entry.picks.build(slot: s)
    end
    if @entry.save
      redirect_to @entry.group_tournament
    else
      render 'new', status: :unprocessable_content
    end
  end

  def show
    @entry = Entry.includes(group_tournament: { tournament: { slots: { matchup: { opponents: { entrant: :player } } } } }, picks: [{ entrant: :player }, { slot: { matchup: { opponents: :entrant } } }]).find(params[:id])
    unless @entry.user == current_user || @entry.tournament.locked?
      return redirect_to @entry.group_tournament, alert: "You can see other entries once picks lock."
    end
    @bracket = Bracket.new(@entry.tournament)
    @standings = Standings.new(@entry.group_tournament) if @entry.tournament.locked?
    @picks_by_slot_id = @entry.picks.index_by(&:slot_id)
    @winners_by_slot_id = @picks_by_slot_id.transform_values(&:entrant)
  end

  def update
    picks = params[:picks]
    @entry.assign_picks(picks.respond_to?(:to_unsafe_h) ? picks.to_unsafe_h : {})
    redirect_to @entry, notice: "Picks saved"
  end

  def destroy
    entry = Entry.find(params[:id])
    if entry.user != current_user
      redirect_to entry.group_tournament, alert: "You can only delete your own entry."
    elsif entry.tournament.locked?
      redirect_to entry.group_tournament, alert: "Picks are locked, so entries can't be deleted."
    else
      entry.destroy
      flash[:notice] = "Entry deleted"
      redirect_to entry.group_tournament
    end
  end

  private

  def load_unlocked_group_tournament!
    @group_tournament = GroupTournament.find(params[:group_tournament_id])
    if @group_tournament.tournament.locked?
      redirect_to @group_tournament, alert: "Picks are locked, so new entries can't be created."
    end
  end

  def load_own_unlocked_entry!
    @entry = Entry.find(params[:id])
    if @entry.user != current_user
      redirect_to @entry.group_tournament, alert: "You can only change your own picks."
    elsif @entry.tournament.locked?
      redirect_to @entry, alert: "Picks are locked."
    end
  end

  def entry_params
    params.require(:entry).permit(:name)
  end
end
