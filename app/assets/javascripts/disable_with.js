document.addEventListener("submit", function(event) {
  Array.prototype.forEach.call(event.target.querySelectorAll("[data-disable-with]"), function(button) {
    setTimeout(function() {
      button.setAttribute("data-enable-with", button.value);
      button.disabled = true;
      button.value = button.getAttribute("data-disable-with");
    });
  });
});

window.addEventListener("pageshow", function() {
  Array.prototype.forEach.call(document.querySelectorAll("[data-enable-with]"), function(button) {
    button.disabled = false;
    button.value = button.getAttribute("data-enable-with");
    button.removeAttribute("data-enable-with");
  });
});
