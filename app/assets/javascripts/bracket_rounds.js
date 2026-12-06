document.addEventListener("DOMContentLoaded", function() {
  document.querySelectorAll("[data-bracket]").forEach(function(frame) {
    var box = frame.querySelector(".bracket");
    var buttons = Array.prototype.slice.call(frame.querySelectorAll("[data-bracket-jump]"));
    if (!box || buttons.length === 0) return;

    function roundFor(button) {
      return box.querySelector('.round[data-round="' + button.getAttribute("data-bracket-jump") + '"]');
    }

    var jumpedTo = null;

    function insetLeft() {
      return box.getBoundingClientRect().left + (parseFloat(getComputedStyle(box).scrollPaddingLeft) || 0);
    }

    buttons.forEach(function(button) {
      button.addEventListener("click", function() {
        var round = roundFor(button);
        if (!round) return;
        jumpedTo = button;
        markCurrent();
        var slot = round.querySelector(".bracket-slot");
        var header = round.querySelector(".round-name");
        var left = box.scrollLeft + round.getBoundingClientRect().left - insetLeft();
        var top = slot ? box.scrollTop + slot.getBoundingClientRect().top - box.getBoundingClientRect().top - header.offsetHeight - 8 : 0;
        box.scrollTo({ left: left, top: Math.max(0, top), behavior: "smooth" });
      });
    });

    function markCurrent() {
      var edge = insetLeft();
      var current = buttons[0];
      buttons.forEach(function(button) {
        var round = roundFor(button);
        if (!round) return;
        var rect = round.getBoundingClientRect();
        if (rect.left - edge <= rect.width / 2) current = button;
      });
      if (jumpedTo) current = jumpedTo;
      buttons.forEach(function(button) {
        if (button === current) {
          button.setAttribute("aria-current", "true");
        } else {
          button.removeAttribute("aria-current");
        }
      });
    }

    ["wheel", "touchstart", "pointerdown", "keydown"].forEach(function(type) {
      box.addEventListener(type, function() { jumpedTo = null; }, { passive: true });
    });
    box.addEventListener("scroll", markCurrent, { passive: true });
    window.addEventListener("resize", markCurrent);
    markCurrent();
  });
});
