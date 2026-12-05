class PicksController < ApplicationController
  before_action :require_own_pick!
  before_action :require_unlocked!

  def edit
    load_entrants
  end

  def update
    if root_slot.nil? || !root_slot.path_ids.include?(@pick.slot_id)
      load_entrants
      flash.now[:alert] = "Choose a winner from this part of the draw."
      render "edit", status: :unprocessable_content
    elsif save_picks
      flash[:notice] = "Pick made"
      redirect_to @pick.entry
    else
      load_entrants
      render "edit", status: :unprocessable_content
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

  def load_entrants
    @entrants = Slot.includes(matchup: :entrants).find(@pick.slot.subtree_ids).filter_map(&:matchup).flat_map(&:entrants).uniq
  end

  def pick_params
    params.require(:pick).permit(:entrant_id)
  end

  def save_picks
    ActiveRecord::Base.transaction do
      picks.each do |p|
        p.update(pick_params)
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
    return @root_slot if defined?(@root_slot)

    @root_slot = Slot.joins(matchup: :entrants).where(entrants: { id: pick_params[:entrant_id] }).max_by(&:depth)
  end
end
