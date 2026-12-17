function enhanceDepartmentSelect(select) {
  if (select.dataset.departmentDropdownEnhanced === "true") {
    return;
  }

  var wrapper = document.createElement("div");
  wrapper.className = "uos-department-dropdown";

  var button = document.createElement("button");
  button.type = "button";
  button.className = "uos-department-dropdown-toggle";
  button.setAttribute("aria-haspopup", "listbox");
  button.setAttribute("aria-expanded", "false");

  var menu = document.createElement("div");
  menu.className = "uos-department-dropdown-menu";
  menu.setAttribute("role", "listbox");

  var options = Array.prototype.slice.call(select.options);

  function selectedText() {
    var selectedOption = select.options[select.selectedIndex];
    return selectedOption && selectedOption.value ? selectedOption.text : "Select a department or faculty";
  }

  function closeMenu() {
    wrapper.classList.remove("is-open");
    button.setAttribute("aria-expanded", "false");
  }

  function openMenu() {
    wrapper.classList.add("is-open");
    button.setAttribute("aria-expanded", "true");
  }

  function updateButtonText() {
    button.textContent = selectedText();
    button.classList.toggle("has-value", Boolean(select.value));
  }

  options.forEach(function(option) {
    var item = document.createElement("button");
    item.type = "button";
    item.className = "uos-department-dropdown-option";
    item.textContent = option.text;
    item.dataset.value = option.value;
    item.setAttribute("role", "option");

    if (!option.value) {
      item.classList.add("is-placeholder");
    }

    item.addEventListener("click", function() {
      select.value = option.value;
      select.dispatchEvent(new Event("change", { bubbles: true }));
      updateButtonText();
      closeMenu();
      button.focus();
    });

    menu.appendChild(item);
  });

  button.addEventListener("click", function() {
    if (wrapper.classList.contains("is-open")) {
      closeMenu();
    } else {
      openMenu();
    }
  });

  document.addEventListener("click", function(event) {
    if (!wrapper.contains(event.target)) {
      closeMenu();
    }
  });

  document.addEventListener("keydown", function(event) {
    if (event.key === "Escape") {
      closeMenu();
    }
  });

  select.parentNode.insertBefore(wrapper, select);
  wrapper.appendChild(select);
  wrapper.appendChild(button);
  wrapper.appendChild(menu);
  select.classList.add("uos-native-select-hidden");
  select.dataset.departmentDropdownEnhanced = "true";
  updateButtonText();
}

function initDepartmentDropdowns() {
  document.querySelectorAll(".uos-department-select").forEach(enhanceDepartmentSelect);
}

document.addEventListener("DOMContentLoaded", initDepartmentDropdowns);
document.addEventListener("turbo:load", initDepartmentDropdowns);
