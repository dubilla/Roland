class PicksController < ApplicationController
  before_action :require_own_pick!
  before_action :require_unlocked!

  def edit
    @entrants = Slot.includes(matchup: :opponents).find(@pick.slot.subtree_ids).map(&:matchup).compact.flat_map(&:entrants)
  end

  def update
    if save_picks
      flash[:notice] = "Pick made"
      redirect_to @pick.entry
    else
      render "edit"
    end
  end

  private

  def require_own_pick!
    @pick = Pick.find(params[:id])
    unless @pick.entry.user == current_user
      redirect_to @pick.entry.group_tournament, alert: "You can only change your own picks."
    end
  end

  def require_unlocked!
    if @pick.entry.tournament.locked?
      redirect_to @pick.entry, alert: "Picks are locked."
    end
  end

  def pick_params
    params.require(:pick).permit(:entrant_id)
  end

  def save_picks
    ActiveRecord::Base.transaction do
      picks.each do |p|
        p.update_attributes(pick_params)
      end
    end
  end

  def picks
    @pick.entry.picks.joins(:slot).where(slot: slots)
  end

  def slots
    @slots ||= root_slot.path.reverse[0..(root_slot.depth - @pick.slot.depth)]
  end

  def root_slot
    Slot.joins(:tournament).joins(matchup: :entrants).distinct.where("entrants.id = ?", pick_params[:entrant_id]).order("slots.id").first
  end
end
