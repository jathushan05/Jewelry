document.addEventListener("DOMContentLoaded", function () {
    const toggleBtn = document.getElementById("sidebarToggle");
    const backdrop = document.getElementById("sidebarBackdrop");

    if (toggleBtn) {
        toggleBtn.addEventListener("click", function () {
            if (window.innerWidth < 992) {
                document.body.classList.toggle("sidebar-open");
            } else {
                document.body.classList.toggle("sidebar-collapsed");
            }
        });
    }

    if (backdrop) {
        backdrop.addEventListener("click", function () {
            document.body.classList.remove("sidebar-open");
        });
    }

    // Shared Delete Confirmation Modal
    const deleteModalEl = document.getElementById("confirmDeleteModal");
    if (deleteModalEl) {
        const deleteModal = new bootstrap.Modal(deleteModalEl);
        const deleteMessage = document.getElementById("confirmDeleteMessage");
        const deleteForm = document.getElementById("confirmDeleteForm");
        const deleteIdInput = document.getElementById("confirmDeleteId");

        document.querySelectorAll("[data-delete-url]").forEach(function (btn) {
            btn.addEventListener("click", function () {
                deleteForm.action = btn.getAttribute("data-delete-url");
                deleteIdInput.value = btn.getAttribute("data-delete-id");
                const itemName = btn.getAttribute("data-delete-name") || "this record";
                deleteMessage.textContent = "Are you sure you want to permanently delete " + itemName + "? This action cannot be undone.";
                deleteModal.show();
            });
        });
    }

    // Auto-hide flash alerts after 5 seconds
    document.querySelectorAll(".alert-auto-dismiss").forEach(function (alertEl) {
        setTimeout(function () {
            const alert = bootstrap.Alert.getOrCreateInstance(alertEl);
            alert.close();
        }, 5000);
    });
});


// Phone: close the slide-in menu after tapping a link
document.addEventListener("click", function (e) {
    var link = e.target.closest && e.target.closest(".sidebar .sidebar-link");
    if (link && window.innerWidth < 992 && link.getAttribute("href") && link.getAttribute("href") !== "#") {
        document.body.classList.remove("sidebar-open");
    }
});
