document.addEventListener("DOMContentLoaded", function() {
  var format = new Intl.DateTimeFormat(undefined, {
    weekday: "short", month: "short", day: "numeric",
    hour: "numeric", minute: "2-digit", timeZoneName: "short"
  });

  Array.prototype.forEach.call(document.querySelectorAll("time.local-time"), function(el) {
    var parts = {};
    format.formatToParts(new Date(el.getAttribute("datetime"))).forEach(function(part) {
      parts[part.type] = part.value;
    });
    var time = parts.hour + ":" + parts.minute + (parts.dayPeriod ? " " + parts.dayPeriod.toUpperCase() : "");
    el.textContent = parts.weekday + " " + parts.month + " " + parts.day + ", " + time + " " + parts.timeZoneName;
  });
});
