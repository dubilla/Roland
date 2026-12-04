document.addEventListener("submit", function(event) {
  var submitter = event.submitter || event.target.querySelector("[data-confirm]");
  var message = (submitter && submitter.getAttribute("data-confirm")) || event.target.getAttribute("data-confirm");
  if (message && !window.confirm(message)) {
    event.preventDefault();
    event.stopImmediatePropagation();
  }
}, true);
