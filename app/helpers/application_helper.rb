module ApplicationHelper
  def pick_lock_status(tournament)
    if tournament.locked?
      content_tag :p, "Picks locked", class: "pick-lock"
    else
      content_tag :p, safe_join(["Picks lock ", local_time_tag(tournament.starts_at)]), class: "pick-lock"
    end
  end

  def local_time_tag(time)
    time_tag time, time.strftime("%a %b %-d, %-l:%M %p ET"), class: "local-time"
  end
end
