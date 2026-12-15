<%@ page contentType="text/html;charset=UTF-8" %>
        </main>
    </div>
</div>

<!-- Shared Delete Confirmation Modal -->
<div class="modal fade" id="confirmDeleteModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title text-gold font-luxury"><i class="bi bi-exclamation-diamond me-2"></i>Confirm Deletion</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <p class="mb-0 text-dark" id="confirmDeleteMessage">Are you sure you want to delete this record?</p>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Cancel</button>
                <form id="confirmDeleteForm" method="post" action="">
                    <input type="hidden" name="action" value="delete">
                    <input type="hidden" name="id" id="confirmDeleteId" value="">
                    <button type="submit" class="btn btn-danger px-4">
                        <i class="bi bi-trash me-1"></i>Delete
                    </button>
                </form>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/app.js"></script>
<script>
    (function () {
        var clockEl = document.getElementById('liveClockText');
        if (!clockEl) return;
        function pad(n) { return n < 10 ? '0' + n : n; }
        function tick() {
            var d = new Date();
            var hours = d.getHours();
            var ampm = hours >= 12 ? 'PM' : 'AM';
            var h12 = hours % 12; if (h12 === 0) h12 = 12;
            clockEl.textContent = pad(h12) + ':' + pad(d.getMinutes()) + ':' + pad(d.getSeconds()) + ' ' + ampm;
        }
        tick();
        setInterval(tick, 1000);
    })();
</script>
</body>
</html>
