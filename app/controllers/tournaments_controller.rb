class TournamentsController < ApplicationController
  def index
    @tournaments = Tournament.all
  end

  def show
    @tournament = Tournament.includes(slots: { matchup: { opponents: { entrant: :player } } }).find(params[:id])
    @rounds = Bracket.new(@tournament).rounds.filter_map do |round|
      matchups = round.slots.filter_map(&:matchup)
      [round.name, matchups] if matchups.any?
    end
  end
end
