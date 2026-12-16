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
        var cards = document.querySelectorAll('#flipClock .fc-card');
        if (!cards.length) return;
        var ap = document.getElementById('fcAmPm'), sec = document.getElementById('fcSec');
        function pad(n) { return n < 10 ? '0' + n : '' + n; }
        function tick() {
            var d = new Date(), h = d.getHours(), h12 = h % 12 || 12;
            var digits = (pad(h12) + pad(d.getMinutes())).split('');
            cards.forEach(function (c, i) {
                if (c.textContent !== digits[i]) {
                    c.textContent = digits[i];
                    c.classList.remove('flip'); void c.offsetWidth; c.classList.add('flip');
                }
            });
            ap.textContent = h >= 12 ? 'PM' : 'AM';
            sec.textContent = pad(d.getSeconds());
        }
        tick();
        setInterval(tick, 1000);
    })();
</script>
<script>
    (function () {
        var items = document.querySelectorAll('.notif-item');
        var KEY = 'readNotifs';
        function load() { try { return JSON.parse(localStorage.getItem(KEY) || '[]'); } catch (e) { return []; } }
        function save(a) { try { localStorage.setItem(KEY, JSON.stringify(a.slice(-500))); } catch (e) {} }
        function render() {
            var read = load(), unread = 0;
            items.forEach(function (el) {
                var isRead = read.indexOf(el.getAttribute('data-nid')) !== -1;
                el.classList.toggle('read', isRead);
                if (!isRead) unread++;
            });
            document.querySelectorAll('.notif-badge').forEach(function (b) {
                b.textContent = unread;
                if (b.classList.contains('position-absolute')) b.style.display = unread > 0 ? '' : 'none';
            });
        }
        function markRead(id) { var r = load(); if (r.indexOf(id) === -1) { r.push(id); save(r); } render(); }
        items.forEach(function (el) {
            var id = el.getAttribute('data-nid');
            el.querySelector('.notif-tick').addEventListener('click', function (e) { e.preventDefault(); e.stopPropagation(); markRead(id); });
            el.querySelector('a').addEventListener('click', function () { var r = load(); if (r.indexOf(id) === -1) { r.push(id); save(r); } });
        });
        var all = document.getElementById('notifReadAll');
        if (all) all.addEventListener('click', function (e) {
            e.stopPropagation();
            var r = load(); items.forEach(function (el) { var id = el.getAttribute('data-nid'); if (r.indexOf(id) === -1) r.push(id); });
            save(r); render();
        });
        render();
    })();
</script>
</body>
</html>
