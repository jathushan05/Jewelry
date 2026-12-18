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

<!-- Global Quick-Look Modal (Customer / Gold Details) -->
<div class="modal fade" id="quickLookModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered modal-lg">
        <div class="modal-content" style="border-radius: 16px; border: 1px solid var(--border-subtle);">
            <div class="modal-header" style="background: #fdfbf0; border-color: var(--border-subtle);">
                <h5 class="modal-title text-gold font-luxury" id="quickLookTitle">Quick Details</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body" id="quickLookBody">
                <div class="text-center py-4 text-secondary">Loading...</div>
            </div>
            <div class="modal-footer" id="quickLookFooter" style="border-color: var(--border-subtle);">
                <button type="button" class="btn btn-outline-secondary btn-sm" data-bs-dismiss="modal">Close</button>
            </div>
        </div>
    </div>
</div>
<style>
    .ql-link { cursor: pointer; text-decoration: none; border-bottom: 1px dashed rgba(180, 130, 10, 0.55); transition: color .15s, border-color .15s; }
    .ql-link:hover { color: #b87b00 !important; border-bottom-color: #b87b00; }
</style>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/app.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/motion.js?v=1"></script>
<script>
    /* Global compact table sort icon & column sorter for every section */
    (function () {
        function cellVal(tr, idx) {
            var td = tr.children[idx];
            if (!td) return '';
            var t = (td.innerText || td.textContent || '').trim();
            var iso = t.match(/\d{4}-\d{2}-\d{2}/);
            if (iso) return iso[0];
            var num = t.replace(/[^0-9.\-]/g, '');
            if (num && !isNaN(parseFloat(num)) && /^[^a-zA-Z]*\d/.test(t)) return parseFloat(num);
            return t.toLowerCase();
        }
        function sortTableByCol(table, colIdx, dir) {
            var tbody = table.tBodies[0];
            if (!tbody) return;
            var rows = Array.prototype.slice.call(tbody.rows).filter(function (r) {
                return !(r.cells.length === 1 && r.cells[0].colSpan > 1);
            });
            if (rows.length < 2) return;
            rows.sort(function (a, b) {
                var va = cellVal(a, colIdx), vb = cellVal(b, colIdx);
                if (typeof va === 'number' && typeof vb === 'number') return dir === 'asc' ? va - vb : vb - va;
                return dir === 'asc' ? String(va).localeCompare(String(vb)) : String(vb).localeCompare(String(va));
            });
            rows.forEach(function (r) { tbody.appendChild(r); });
        }
        document.querySelectorAll('.page-content table.table-luxury').forEach(function (tbl) {
            if (tbl.dataset.hasCustomSort === '1') return;
            if (!tbl.tHead || !tbl.tBodies[0]) return;
            var ths = tbl.tHead.rows[0] ? Array.prototype.slice.call(tbl.tHead.rows[0].cells) : [];
            if (!ths.length) return;
            var dateIdx = -1;
            ths.forEach(function (th, i) {
                var txt = (th.textContent || '').trim();
                if (/actions?|edit|receipt|photo/i.test(txt)) return;
                if (dateIdx === -1 && /date|registered|period|duration/i.test(txt)) dateIdx = i;
                th.setAttribute('data-sort', i);
                var ic = document.createElement('i');
                ic.className = 'bi bi-arrow-down-up sort-ind';
                th.appendChild(ic);
                th.addEventListener('click', function () {
                    var next = th.dataset.dir === 'asc' ? 'desc' : 'asc';
                    ths.forEach(function (h) { h.classList.remove('sorted'); delete h.dataset.dir; });
                    th.dataset.dir = next;
                    th.classList.add('sorted');
                    sortTableByCol(tbl, i, next);
                });
            });
            var card = tbl.closest('.luxury-card');
            if (card && !card.dataset.sortCornerAdded) {
                card.dataset.sortCornerAdded = '1';
                var targetIdx = dateIdx !== -1 ? dateIdx : 0;
                var bar = document.createElement('div');
                bar.className = 'd-flex justify-content-end mb-1 no-print';
                var btn = document.createElement('button');
                btn.type = 'button';
                btn.className = 'sort-icon-btn';
                btn.title = 'Toggle Sort Order';
                btn.innerHTML = '<i class="bi bi-arrow-down-up"></i>';
                var curDir = 'desc';
                btn.addEventListener('click', function () {
                    curDir = curDir === 'desc' ? 'asc' : 'desc';
                    sortTableByCol(tbl, targetIdx, curDir);
                });
                bar.appendChild(btn);
                card.parentNode.insertBefore(bar, card);
            }
        });
    })();

    /* Global live search suggestions & instant filtering (no need to click Search button) */
    (function () {
        document.querySelectorAll('form[method="get"] input[name="search"]').forEach(function (inp) {
            var form = inp.closest('form');
            var table = document.querySelector('.page-content table.table-luxury');
            if (!table || !table.tBodies[0]) return;
            var rows = Array.prototype.slice.call(table.tBodies[0].rows).filter(function (r) {
                return !(r.cells.length === 1 && r.cells[0].colSpan > 1);
            });
            var parent = inp.parentNode;
            if (getComputedStyle(parent).position === 'static') {
                parent.style.position = 'relative';
            }
            inp.setAttribute('autocomplete', 'off');

            var menu = document.createElement('div');
            menu.className = 'list-group shadow-lg position-absolute d-none';
            menu.style.cssText = 'z-index:1060;left:0;right:0;top:100%;max-height:240px;overflow-y:auto;border:1px solid var(--border-strong);border-radius:10px;background:#fff;';
            parent.appendChild(menu);

            var initialServerSearch = (inp.value || '').trim();

            function rowSummary(tr) {
                var c0 = tr.cells[0] ? (tr.cells[0].innerText || '').trim().split('\n')[0].trim() : '';
                var c1 = tr.cells[1] ? (tr.cells[1].innerText || '').trim().split('\n')[0].trim() : '';
                var c2 = tr.cells[2] ? (tr.cells[2].innerText || '').trim().split('\n')[0].trim() : '';
                return { key: c0 || c1, title: c0, sub: [c1, c2].filter(Boolean).join(' • ') };
            }

            function renderSuggestions(showMenu) {
                var q = (inp.value || '').trim().toLowerCase();
                menu.innerHTML = '';
                var matched = [];
                rows.forEach(function (tr) {
                    var txt = (tr.innerText || tr.textContent || '').toLowerCase();
                    var ok = !q || txt.indexOf(q) !== -1;
                    tr.style.display = ok ? '' : 'none';
                    if (ok) matched.push(tr);
                });
                if (!showMenu || !q) {
                    menu.classList.add('d-none');
                    return;
                }
                if (!matched.length) {
                    var empty = document.createElement('div');
                    empty.className = 'list-group-item small text-secondary py-2';
                    empty.textContent = 'No matching records on screen — press Enter to search server.';
                    menu.appendChild(empty);
                    menu.classList.remove('d-none');
                    return;
                }
                matched.slice(0, 8).forEach(function (tr) {
                    var info = rowSummary(tr);
                    var btn = document.createElement('button');
                    btn.type = 'button';
                    btn.className = 'list-group-item list-group-item-action py-1 px-2 small d-flex justify-content-between align-items-center gap-2';
                    var left = document.createElement('span');
                    left.className = 'text-truncate';
                    var b = document.createElement('strong');
                    b.className = 'text-gold me-1';
                    b.textContent = info.title;
                    left.appendChild(b);
                    if (info.sub) {
                        var s = document.createElement('span');
                        s.className = 'text-secondary';
                        s.textContent = info.sub;
                        left.appendChild(s);
                    }
                    btn.appendChild(left);
                    btn.addEventListener('click', function () {
                        inp.value = info.key;
                        menu.classList.add('d-none');
                        if (form) form.submit();
                    });
                    menu.appendChild(btn);
                });
                menu.classList.remove('d-none');
            }

            inp.addEventListener('input', function () {
                if (initialServerSearch && !(inp.value || '').trim() && form) {
                    form.submit();
                    return;
                }
                renderSuggestions(true);
            });
            inp.addEventListener('focus', function () {
                if ((inp.value || '').trim()) renderSuggestions(true);
            });
            document.addEventListener('click', function (e) {
                if (!inp.contains(e.target) && !menu.contains(e.target)) {
                    menu.classList.add('d-none');
                }
            });
        });
    })();
</script>
<script>
    (function () {
        var ctx = '${pageContext.request.contextPath}';
        var cur = '${not empty shopSettings.currencySymbol ? shopSettings.currencySymbol : "LKR "}';
        var modalEl = document.getElementById('quickLookModal');
        if (!modalEl) return;
        var modal = null;
        function esc(s) {
            if (s === null || s === undefined || s === '') return '—';
            var d = document.createElement('div'); d.textContent = String(s); return d.innerHTML;
        }
        function money(v) {
            var n = Number(v || 0);
            return cur + n.toLocaleString(undefined, { minimumFractionDigits: 2, maximumFractionDigits: 2 });
        }
        function weight(v) {
            var n = Number(v || 0);
            return n.toLocaleString(undefined, { minimumFractionDigits: 3, maximumFractionDigits: 3 }) + ' g';
        }
        function renderCustomer(data) {
            var c = data.customer || {};
            document.getElementById('quickLookTitle').innerHTML = '<i class="bi bi-person-vcard me-2"></i>Customer Details — ' + esc(c.fullName);
            var pawns = data.pawns || [], golds = data.goldItems || [], plans = data.plans || [];
            var html = '<div class="row g-3 mb-3">'
                + '<div class="col-6 col-md-3"><div class="small text-secondary">Code</div><span class="badge badge-gold">' + esc(c.customerCode) + '</span></div>'
                + '<div class="col-6 col-md-3"><div class="small text-secondary">NIC Number</div><div class="fw-semibold">' + esc(c.nicNumber) + '</div></div>'
                + '<div class="col-6 col-md-3"><div class="small text-secondary">Phone</div><div class="fw-semibold">' + esc(c.contactNumber) + '</div></div>'
                + '<div class="col-6 col-md-3"><div class="small text-secondary">Area</div><span class="badge badge-active">' + esc(c.areaName) + '</span></div>'
                + '<div class="col-12 col-md-8"><div class="small text-secondary">Address</div><div>' + esc(c.address) + '</div></div>'
                + '<div class="col-12 col-md-4"><div class="small text-secondary">Registered</div><div>' + esc(c.registrationDate) + '</div></div>'
                + '</div>';
            if (pawns.length) {
                html += '<h6 class="text-gold small fw-bold text-uppercase mt-3 mb-2">Pawn Agreements (' + pawns.length + ')</h6>'
                    + '<div class="table-responsive"><table class="table table-sm table-luxury mb-2"><thead><tr><th>Ticket</th><th>Type</th><th>Gold</th><th class="text-end">Loan</th><th>Pawn Date</th><th>Due Date</th><th>Status</th></tr></thead><tbody>';
                pawns.forEach(function (p) {
                    html += '<tr><td><a href="' + ctx + '/pawns?action=ticket&id=' + p.id + '" class="badge badge-gold text-decoration-none">' + esc(p.pawnTicketNumber) + '</a></td>'
                        + '<td class="small">' + (p.pawnType === 'BANK' ? 'Bank Pawn' : 'Shop Pawn') + '</td>'
                        + '<td class="small"><span class="ql-link fw-semibold" data-ql-gold="' + p.goldId + '">' + esc(p.goldCode) + ' • ' + esc(p.goldType) + ' ' + esc(p.goldModel) + '</span></td>'
                        + '<td class="text-end">' + money(p.loanAmount) + '</td>'
                        + '<td class="small">' + esc(p.pawnDate) + (p.createdTimeFormatted ? ' <span class="text-secondary">' + esc(p.createdTimeFormatted) + '</span>' : '') + '</td>'
                        + '<td class="small">' + esc(p.dueDate) + '</td>'
                        + '<td><span class="badge ' + (p.pawnStatus === 'OVERDUE' ? 'badge-overdue' : (p.pawnStatus === 'REDEEMED' ? 'badge-completed' : 'badge-active')) + '">' + esc(p.pawnStatus) + '</span></td></tr>';
                });
                html += '</tbody></table></div>';
            }
            if (golds.length) {
                html += '<h6 class="text-gold small fw-bold text-uppercase mt-3 mb-2">Gold Items (' + golds.length + ')</h6>'
                    + '<div class="table-responsive"><table class="table table-sm table-luxury mb-0"><thead><tr><th>Code</th><th>Item</th><th class="text-end">Weight</th><th class="text-end">Valuation</th><th>Notes</th></tr></thead><tbody>';
                golds.forEach(function (g) {
                    html += '<tr><td><span class="badge badge-gold ql-link" data-ql-gold="' + g.id + '">' + esc(g.goldCode) + '</span></td>'
                        + '<td>' + esc(g.goldType) + ' ' + esc(g.goldModel) + '</td>'
                        + '<td class="text-end">' + weight(g.goldWeight) + '</td>'
                        + '<td class="text-end fw-semibold">' + money(g.totalGoldPrice) + '</td>'
                        + '<td class="small text-secondary">' + esc(g.notes) + '</td></tr>';
                });
                html += '</tbody></table></div>';
            }
            document.getElementById('quickLookBody').innerHTML = html;
            document.getElementById('quickLookFooter').innerHTML =
                '<a href="' + ctx + '/customers?action=view&id=' + c.id + '" class="btn btn-gold btn-sm"><i class="bi bi-box-arrow-up-right me-1"></i>Open Full Portfolio</a>'
                + '<button type="button" class="btn btn-outline-secondary btn-sm" data-bs-dismiss="modal">Close</button>';
        }
        function renderGold(data) {
            var g = data.gold || {}, c = data.customer || {}, p = data.pawn, gc = data.custody;
            document.getElementById('quickLookTitle').innerHTML = '<i class="bi bi-gem me-2"></i>Gold Item Details — ' + esc(g.goldCode);
            var html = '<div class="row g-3 mb-3">'
                + '<div class="col-6 col-md-3"><div class="small text-secondary">Gold Code</div><span class="badge badge-gold">' + esc(g.goldCode) + '</span></div>'
                + '<div class="col-6 col-md-3"><div class="small text-secondary">Karat &amp; Model</div><div class="fw-semibold">' + esc(g.goldType) + ' ' + esc(g.goldModel) + '</div></div>'
                + '<div class="col-6 col-md-3"><div class="small text-secondary">Weight</div><div class="fw-semibold">' + weight(g.goldWeight) + '</div></div>'
                + '<div class="col-6 col-md-3"><div class="small text-secondary">Valuation</div><div class="fw-bold text-gold">' + money(g.totalGoldPrice) + '</div></div>'
                + '<div class="col-6 col-md-4"><div class="small text-secondary">Rate / 8g</div><div>' + money(g.pricePerGram) + '</div></div>'
                + '<div class="col-6 col-md-4"><div class="small text-secondary">Start Date</div><div>' + esc(g.startDate) + '</div></div>'
                + '<div class="col-12 col-md-4"><div class="small text-secondary">Owner / Customer</div><div><span class="ql-link fw-semibold" data-ql-customer="' + c.id + '">' + esc(c.fullName) + '</span> <span class="small text-secondary">(' + esc(c.contactNumber) + ')</span></div></div>'
                + '<div class="col-12"><div class="small text-secondary">Description / Notes</div><div>' + esc(g.notes) + '</div></div>'
                + '</div>';
            if (p) {
                html += '<div class="p-3 rounded-3 mb-2" style="background:#fdfbf0;border:1px solid var(--border-subtle);">'
                    + '<div class="d-flex justify-content-between align-items-center mb-2"><span class="fw-bold text-gold small text-uppercase">Linked Pawn Agreement</span>'
                    + '<a href="' + ctx + '/pawns?action=ticket&id=' + p.id + '" class="badge badge-gold text-decoration-none">Ticket #' + esc(p.pawnTicketNumber) + '</a></div>'
                    + '<div class="row g-2 small">'
                    + '<div class="col-6 col-md-3"><span class="text-secondary">Type:</span> <strong>' + (p.pawnType === 'BANK' ? 'Bank Pawn' : 'Shop Pawn') + '</strong></div>'
                    + '<div class="col-6 col-md-3"><span class="text-secondary">Loan:</span> <strong>' + money(p.loanAmount) + '</strong></div>'
                    + '<div class="col-6 col-md-3"><span class="text-secondary">Pawn Date:</span> <strong>' + esc(p.pawnDate) + (p.createdTimeFormatted ? ' ' + esc(p.createdTimeFormatted) : '') + '</strong></div>'
                    + '<div class="col-6 col-md-3"><span class="text-secondary">Due Date:</span> <strong>' + esc(p.dueDate) + '</strong></div>'
                    + '<div class="col-6 col-md-3"><span class="text-secondary">Status:</span> <span class="badge ' + (p.pawnStatus === 'OVERDUE' ? 'badge-overdue' : (p.pawnStatus === 'REDEEMED' ? 'badge-completed' : 'badge-active')) + '">' + esc(p.pawnStatus) + '</span></div>'
                    + (gc ? '<div class="col-6 col-md-5"><span class="text-secondary">Vault / Locker:</span> <strong>' + esc(gc.storageLocation) + ' / ' + esc(gc.lockerNumber) + ' (' + esc(gc.packetNumber) + ')</strong></div>' : '')
                    + '</div></div>';
            }
            document.getElementById('quickLookBody').innerHTML = html;
            document.getElementById('quickLookFooter').innerHTML =
                (p ? '<a href="' + ctx + '/pawns?action=ticket&id=' + p.id + '" class="btn btn-gold btn-sm"><i class="bi bi-printer me-1"></i>View Pawn Ticket</a>' : '')
                + '<button type="button" class="btn btn-outline-secondary btn-sm" data-bs-dismiss="modal">Close</button>';
        }
        function openQuickLook(type, id) {
            if (!id) return;
            if (!modal) modal = new bootstrap.Modal(modalEl);
            document.getElementById('quickLookTitle').textContent = 'Loading...';
            document.getElementById('quickLookBody').innerHTML = '<div class="text-center py-4 text-secondary"><div class="spinner-border spinner-border-sm text-warning me-2"></div>Loading details...</div>';
            modal.show();
            fetch(ctx + '/quick-look?type=' + encodeURIComponent(type) + '&id=' + encodeURIComponent(id))
                .then(function (r) { return r.json(); })
                .then(function (data) {
                    if (data.error) {
                        document.getElementById('quickLookTitle').textContent = 'Not Found';
                        document.getElementById('quickLookBody').innerHTML = '<div class="text-danger py-3">' + esc(data.error) + '</div>';
                        return;
                    }
                    if (data.type === 'customer') renderCustomer(data);
                    else renderGold(data);
                })
                .catch(function () {
                    document.getElementById('quickLookBody').innerHTML = '<div class="text-danger py-3">Unable to load details.</div>';
                });
        }
        document.addEventListener('click', function (e) {
            var el = e.target.closest && e.target.closest('[data-ql-customer],[data-ql-gold]');
            if (!el) return;
            e.preventDefault();
            if (el.hasAttribute('data-ql-customer')) openQuickLook('customer', el.getAttribute('data-ql-customer'));
            else openQuickLook('gold', el.getAttribute('data-ql-gold'));
        });
    })();
</script>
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
        if (location.hash) {
            var target = document.getElementById(location.hash.slice(1));
            if (target) {
                target.scrollIntoView({ behavior: 'smooth', block: 'center' });
                target.style.outline = '2px solid #FDB813';
                target.style.backgroundColor = '#fff7d1';
            }
        }
    })();
</script>
</body>
</html>
