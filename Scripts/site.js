function confirmAction(message) {
  return window.confirm(message || "Are you sure?");
}

function toggleStudentCodeFields() {
  var roleSelects = document.querySelectorAll(".student-role-select");
  roleSelects.forEach(function (select) {
    var formGrid = select.closest(".form-grid");
    var studentField = formGrid ? formGrid.querySelector(".student-code-field") : null;
    if (!studentField) {
      return;
    }
    var show = select.value === "Student";
    studentField.style.display = show ? "" : "none";
    var input = studentField.querySelector("input");
    if (input) {
      input.disabled = !show;
      if (!show) {
        input.value = "";
      }
    }
  });
}

document.addEventListener("DOMContentLoaded", function () {
  toggleStudentCodeFields();
  document.querySelectorAll(".student-role-select").forEach(function (select) {
    select.addEventListener("change", toggleStudentCodeFields);
  });
});
