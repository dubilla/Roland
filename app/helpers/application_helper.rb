module ApplicationHelper
  def pick_lock_status(tournament)
    if tournament.locked?
      render "ui/badge", label: "Picks locked", tone: "neutral"
    else
      render "ui/badge", label: safe_join(["Picks lock ", local_time_tag(tournament.starts_at)]), tone: "accent"
    end
  end

  def local_time_tag(time)
    time_tag time, time.strftime("%a %b %-d, %-l:%M %p ET"), class: "local-time"
  end
end
