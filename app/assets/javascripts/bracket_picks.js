document.addEventListener("DOMContentLoaded", function() {
  var form = document.querySelector("form[data-bracket-picks]");
  if (!form) return;

  var dirty = false;
  var count = form.querySelector("[data-pick-count]");

  function sectionFor(slotId) {
    return form.querySelector('section[data-slot-id="' + slotId + '"]');
  }

  function winnerOf(section) {
    var input = section.querySelector("input:checked");
    return input ? { id: input.value, name: input.parentNode.querySelector(".contender-name").textContent } : null;
  }

  function advance(section) {
    var winner = winnerOf(section);
    var parent = sectionFor(section.getAttribute("data-parent-slot-id"));

    if (!parent) {
      var champion = form.querySelector('[data-champion-of="' + section.getAttribute("data-slot-id") + '"]');
      if (champion) champion.textContent = winner ? winner.name : "";
      return;
    }

    var input = parent.querySelector('input[data-position="' + section.getAttribute("data-position") + '"]');
    var id = winner ? winner.id : "";
    if (input.value === id) return;

    input.checked = false;
    input.value = id;
    input.disabled = !winner;
    input.parentNode.querySelector(".contender-name").textContent = winner ? winner.name : "";
    advance(parent);
  }

  function updateCount() {
    var total = count.getAttribute("data-total");
    count.textContent = form.querySelectorAll("section input:checked").length + " of " + total + " picks made";
  }

  form.addEventListener("change", function(event) {
    var section = event.target.closest("section[data-slot-id]");
    if (!section) return;
    dirty = true;
    advance(section);
    updateCount();
  });

  form.addEventListener("submit", function() {
    dirty = false;
  });

  window.addEventListener("beforeunload", function(event) {
    if (dirty) {
      event.preventDefault();
      event.returnValue = "";
    }
  });
});
