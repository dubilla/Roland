module Api
  class EntriesController < BaseController
    def index
      entries = Entry.includes(:user, :picks, group_tournament: [:group, { tournament: :slots }]).order(:id)
      entries = entries.joins(:group_tournament).where(group_tournaments: { tournament_id: params[:tournament_id] }) if params[:tournament_id].present?
      render json: { entries: entries.map { |entry| EntryJson.summary(entry) } }
    end

    def show
      render json: EntryJson.detail(Entry.find(params[:id]))
    end
  end
end
