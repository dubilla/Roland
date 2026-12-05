function submitLabel(button, label) {
  if (button.tagName === "BUTTON") {
    if (label === undefined) return button.textContent;
    button.textContent = label;
  } else {
    if (label === undefined) return button.value;
    button.value = label;
  }
}

document.addEventListener("submit", function(event) {
  Array.prototype.forEach.call(event.target.querySelectorAll("[data-disable-with]"), function(button) {
    setTimeout(function() {
      button.setAttribute("data-enable-with", submitLabel(button));
      button.disabled = true;
      submitLabel(button, button.getAttribute("data-disable-with"));
    });
  });
});

window.addEventListener("pageshow", function() {
  Array.prototype.forEach.call(document.querySelectorAll("[data-enable-with]"), function(button) {
    button.disabled = false;
    submitLabel(button, button.getAttribute("data-enable-with"));
    button.removeAttribute("data-enable-with");
  });
});
