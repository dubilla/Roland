module ApplicationHelper
  def pick_lock_status(tournament)
    render "ui/badge", label: pick_lock_meta(tournament), tone: tournament.locked? ? "neutral" : "accent"
  end

  def pick_lock_meta(tournament)
    tournament.locked? ? "Picks locked" : safe_join(["Picks lock ", local_time_tag(tournament.starts_at)])
  end

  def pick_result(pick)
    winner = pick&.entrant && pick.slot.matchup&.winner
    return unless winner

    winner.entrant == pick.entrant ? "won" : "lost"
  end

  def local_time_tag(time)
    time_tag time, time.strftime("%a %b %-d, %-l:%M %p ET"), class: "local-time"
  end
end
