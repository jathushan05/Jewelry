<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Record Pawn Repayment" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />
<c:set var="cur" value="${not empty shopSettings.currencySymbol ? shopSettings.currencySymbol : 'LKR '}" />

<div class="d-flex justify-content-between align-items-center mb-4">
    <div>
        <h4 class="font-luxury text-gold mb-1">Record Full Pawn Repayment</h4>
        <p class="text-secondary small mb-0">Full settlement automatically records the gold handover.</p>
    </div>
    <a href="${pageContext.request.contextPath}/repayments" class="btn btn-outline-gold">
        <i class="bi bi-arrow-left me-1"></i>Back to Repayments
    </a>
</div>

<div class="row g-4">
    <div class="col-lg-8">
        <div class="luxury-card p-4">
            <form method="post" action="${pageContext.request.contextPath}/repayments" id="repaymentForm">
                <input type="hidden" name="paymentType" id="paymentType" value="FULL">
                <div class="row g-3">
                    <div class="col-12 position-relative">
                        <label class="form-label">Search &amp; Select Pawn Ticket *</label>
                        <input type="hidden" name="pawnId" id="repayPawnId" value="${preselectedPawnId}" required>
                        <div class="input-group">
                            <span class="input-group-text bg-light"><i class="bi bi-search text-gold"></i></span>
                            <input type="text" class="form-control" id="pawnComboInput"
                                   placeholder="Search by Ticket #, Customer Name, NIC, Phone, Gold Code, or Shop/Bank Pawn..."
                                   autocomplete="off"
                                   onfocus="openPawnMenu()" oninput="onPawnSearchInput()">
                            <button type="button" class="btn btn-outline-gold" id="clearPawnSearchBtn" onclick="clearPawnSelection()" title="Clear">
                                <i class="bi bi-x-lg"></i>
                            </button>
                        </div>
                        <div id="pawnDropdownMenu" class="list-group shadow-lg position-absolute w-100 d-none"
                             style="z-index: 1050; max-height: 260px; overflow-y: auto; top: 100%; left: 0; border: 1px solid var(--border-strong); border-radius: 10px;">
                        </div>
                        <div class="form-text text-danger d-none" id="noPawnMatchHint">
                            No open pawn agreement matches your search.
                        </div>
                    </div>

                    <div class="col-md-4">
                        <label class="form-label">Pawn Date</label>
                        <input type="text" class="form-control" id="repayPawnDateDisplay" readonly style="background: #faf4e1;" placeholder="—">
                        <input type="hidden" name="lateCharges" id="lateCharges" value="0.00">
                    </div>

                    <div class="col-md-4">
                        <label class="form-label">Payment Type</label>
                        <div class="form-control fw-semibold text-gold" style="background: #faf4e1;">FULL PAYMENT</div>
                    </div>

                    <div class="col-md-4">
                        <label class="form-label">Payment Method *</label>
                        <select class="form-select" name="paymentMethod" required>
                            <option value="CASH">CASH</option>
                            <option value="CARD">CARD</option>
                            <option value="BANK_TRANSFER">BANK_TRANSFER</option>
                            <option value="CHEQUE">CHEQUE</option>
                            <option value="ONLINE">ONLINE</option>
                        </select>
                    </div>

                    <div class="col-12 d-none" id="overdueLateBanner">
                        <div class="p-2 px-3 rounded-3 d-flex flex-wrap justify-content-between align-items-center gap-2 small"
                             style="background: #fef2f2; border: 1px solid #fca5a5; color: #b91c1c;">
                            <div>
                                <i class="bi bi-exclamation-octagon-fill me-1"></i>
                                <strong id="overdueBannerTitle">Overdue Pledge</strong> —
                                <span id="overdueBannerDetail">Late charges apply.</span>
                            </div>
                            <span class="badge badge-overdue" id="overdueBannerBadge">OVERDUE</span>
                        </div>
                    </div>

                    <div class="col-md-3">
                        <label class="form-label">Principal Paid</label>
                        <input type="number" step="0.01" min="0" class="form-control repay-part" name="principalPaid" id="principalPaid" value="0.00">
                    </div>

                    <div class="col-md-3">
                        <label class="form-label">Interest Paid</label>
                        <input type="number" step="0.01" min="0" class="form-control repay-part" name="interestPaid" id="interestPaid" value="0.00">
                    </div>

                    <div class="col-md-3">
                        <label class="form-label">Payment Date *</label>
                        <input type="date" class="form-control" name="paymentDate" id="repayPaymentDate" value="${today}" required onchange="recalcTieredInterest()">
                    </div>

                    <div class="col-md-3">
                        <label class="form-label">Total Amount Paid</label>
                        <input type="text" class="form-control fw-bold text-gold" id="totalRepayDisplay" readonly style="background: #faf4e1;">
                    </div>

                    <div class="col-md-6">
                        <label class="form-label">Reference Number</label>
                        <input type="text" class="form-control" name="referenceNumber" placeholder="Optional bank/card reference">
                    </div>

                    <div class="col-md-6">
                        <label class="form-label">Remarks</label>
                        <input type="text" class="form-control" name="remarks" placeholder="Optional note">
                    </div>
                </div>

                <div class="mt-4 d-flex gap-2">
                    <button type="submit" class="btn btn-gold px-4" ${empty openPawns ? 'disabled' : ''}>
                        <i class="bi bi-check2-circle me-1"></i>Pay Full Amount &amp; Record Handover
                    </button>
                    <a href="${pageContext.request.contextPath}/repayments" class="btn btn-outline-secondary">Cancel</a>
                </div>
            </form>
        </div>
    </div>

<!-- Payment Received & Gold Handover Animation Overlay -->
<div id="paidAnimOverlay" class="d-none position-fixed top-0 start-0 w-100 h-100 d-flex align-items-center justify-content-center"
     style="background: rgba(27, 47, 32, 0.58); backdrop-filter: blur(10px); -webkit-backdrop-filter: blur(10px); z-index: 2200;">
    <div class="repay-anim-card text-center">
        <div class="repay-exchange-stage" aria-hidden="true">
            <i class="bi bi-stars re-spark re-s1"></i>
            <i class="bi bi-stars re-spark re-s2"></i>
            <i class="bi bi-check-circle-fill re-check-badge"></i>

            <!-- Money moving to Shop (top lane, left -> right) -->
            <svg class="re-money-bill" width="66" height="40" viewBox="0 0 66 40" fill="none">
                <rect x="2" y="6" width="62" height="30" rx="6" fill="#15803d" stroke="#f3f8c2" stroke-width="2"/>
                <rect x="8" y="11" width="50" height="20" rx="3" stroke="#bbf7d0" stroke-width="1.5" stroke-dasharray="4 2"/>
                <circle cx="33" cy="21" r="6" fill="#dcfce7"/>
                <text x="33" y="25" text-anchor="middle" fill="#15803d" font-size="11" font-weight="700">$</text>
            </svg>

            <!-- Gold Ring returning to Customer (middle lane, right -> left) -->
            <svg class="re-gold-ring" width="62" height="62" viewBox="0 0 62 62" fill="none">
                <circle cx="31" cy="36" r="15" stroke="#c9962b" stroke-width="6"/>
                <circle cx="31" cy="36" r="15" stroke="#f3f8c2" stroke-width="1.8" stroke-dasharray="10 22"/>
                <polygon points="31,8 39,18 31,24 23,18" fill="#32533a" stroke="#d9c37a" stroke-width="2"/>
            </svg>

            <!-- Customer Hand (Left) -->
            <svg class="re-hand-left" width="84" height="54" viewBox="0 0 84 54" fill="none">
                <path d="M4 32 H38 C46 32 52 26 58 26 H72 C76 26 78 31 74 34 L58 43 H26 L4 46 Z"
                      fill="#e8be96" stroke="#8a5a36" stroke-width="2"/>
                <rect x="0" y="29" width="16" height="20" rx="3" fill="#32533a"/>
            </svg>

            <!-- Shop Hand (Right) -->
            <svg class="re-hand-right" width="84" height="54" viewBox="0 0 84 54" fill="none">
                <path d="M80 32 H46 C38 32 32 26 26 26 H12 C8 26 6 31 10 34 L26 43 H58 L80 46 Z"
                      fill="#dca97b" stroke="#7a4c2a" stroke-width="2"/>
                <rect x="68" y="29" width="16" height="20" rx="3" fill="#243d2a"/>
            </svg>
        </div>

        <span class="badge rounded-pill badge-completed px-3 py-1 mb-2">
            <i class="bi bi-check-circle-fill me-1"></i>Repayment Successfully Completed
        </span>
        <h4 class="font-luxury mb-1" style="color:#243d2a;">Payment Received &amp; Gold Handed Over!</h4>
        <div class="fw-bold mb-2" id="paidAnimAmount" style="color:#15803d;font-size:1.15rem;"></div>
        <p class="text-secondary small mb-0">Full payment recorded. Returning pledged gold &amp; opening receipt...</p>
    </div>
</div>
<style>
.repay-anim-card {
    width: min(440px, 92vw);
    background: linear-gradient(155deg, #ffffff 0%, #f8f8f2 60%, #f3f8c2 100%);
    border: 2px solid #d9c37a;
    border-radius: 24px;
    padding: 2rem 1.75rem 1.75rem;
    box-shadow: 0 28px 64px rgba(27, 47, 32, 0.35);
    animation: repayCardPop 0.42s cubic-bezier(0.22, 1, 0.36, 1) both;
}
.repay-exchange-stage { position: relative; width: 240px; height: 155px; margin: 0 auto 0.9rem; }
.re-hand-left { position: absolute; left: 4px; bottom: 12px; animation: reHandInL 0.75s cubic-bezier(0.22, 1, 0.36, 1) both; }
.re-hand-right { position: absolute; right: 4px; bottom: 12px; animation: reHandInR 0.75s cubic-bezier(0.22, 1, 0.36, 1) both; }
.re-gold-ring { position: absolute; left: 26px; top: 12px; animation: reGoldGlide 1.15s cubic-bezier(0.22, 1, 0.36, 1) 0.1s both; }
.re-money-bill { position: absolute; right: 26px; top: 56px; animation: reMoneyGlide 1.2s cubic-bezier(0.22, 1, 0.36, 1) 0.25s both; }
.re-check-badge {
    position: absolute; left: 50%; top: 50%; transform: translate(-50%, -50%) scale(0);
    font-size: 2rem; color: #15803d; background: #fff; border-radius: 50%;
    box-shadow: 0 4px 16px rgba(21, 128, 61, 0.35);
    animation: reCheckPop 0.45s cubic-bezier(0.22, 1, 0.36, 1) 0.95s forwards;
}
.re-spark { position: absolute; color: #c9a23f; font-size: 1.15rem; animation: reSpark 1.3s ease-in-out infinite; }
.re-s1 { top: 4px; left: 46%; }
.re-s2 { top: 38px; right: 16%; animation-delay: 0.4s; }
@keyframes repayCardPop { from { opacity: 0; transform: scale(0.86) translateY(20px); } to { opacity: 1; transform: scale(1) translateY(0); } }
@keyframes reHandInL { from { transform: translateX(-34px); opacity: 0; } to { transform: translateX(0); opacity: 1; } }
@keyframes reHandInR { from { transform: translateX(34px); opacity: 0; } to { transform: translateX(0); opacity: 1; } }
@keyframes reGoldGlide {
    0%   { transform: translateX(0) scale(0.75); opacity: 0; }
    25%  { opacity: 1; }
    100% { transform: translateX(118px) scale(1.06); opacity: 1; filter: drop-shadow(0 0 14px rgba(217, 195, 122, 0.95)); }
}
@keyframes reMoneyGlide {
    0%   { transform: translateX(0) rotate(8deg) scale(0.85); opacity: 0; }
    25%  { opacity: 1; }
    100% { transform: translateX(-118px) rotate(-6deg) scale(1); opacity: 1; filter: drop-shadow(0 6px 12px rgba(21, 128, 61, 0.32)); }
}
@keyframes reCheckPop {
    0%   { transform: translate(-50%, -50%) scale(0); }
    70%  { transform: translate(-50%, -50%) scale(1.18); }
    100% { transform: translate(-50%, -50%) scale(1); }
}
@keyframes reSpark { 0%, 100% { transform: scale(0.75); opacity: 0.45; } 50% { transform: scale(1.25); opacity: 1; } }
</style>

    <div class="col-lg-4">
        <div class="luxury-card p-4 h-100">
            <h6 class="font-luxury text-gold mb-3"><i class="bi bi-calculator me-2"></i>Live Pawn Balance</h6>
            <div id="pawnSumEmpty" class="text-secondary small">Select an open pawn ticket to view its principal and accrued interest breakdown.</div>
            <div id="pawnSumBox" class="d-none">
                <div class="d-flex justify-content-between py-2 border-bottom" style="border-color: var(--border-subtle) !important;">
                    <span class="text-secondary small">Customer</span>
                    <span class="fw-semibold" id="psCustomer">—</span>
                </div>
                <div class="d-flex justify-content-between py-2 border-bottom" style="border-color: var(--border-subtle) !important;">
                    <span class="text-secondary small">Pawn Date</span>
                    <span class="fw-semibold" id="psPawnDate">—</span>
                </div>
                <div class="d-flex justify-content-between py-2 border-bottom" style="border-color: var(--border-subtle) !important;">
                    <span class="text-secondary small">Rate &amp; Rule</span>
                    <span class="small text-end" id="psRate">—</span>
                </div>
                <div class="d-flex justify-content-between py-2 border-bottom" style="border-color: var(--border-subtle) !important;">
                    <span class="text-secondary small">Original Gold Price</span>
                    <span class="fw-semibold" id="psGoldPrice">—</span>
                </div>
                <div class="d-flex justify-content-between py-2 border-bottom" style="border-color: var(--border-subtle) !important;">
                    <span class="text-secondary small">Original Principal</span>
                    <span class="fw-semibold" id="psLoan">—</span>
                </div>
                <div class="d-flex justify-content-between py-2 border-bottom" style="border-color: var(--border-subtle) !important;">
                    <span class="text-secondary small">Outstanding Principal</span>
                    <span class="fw-semibold" id="psPrincipal">—</span>
                </div>
                <div class="d-flex justify-content-between py-2 border-bottom" style="border-color: var(--border-subtle) !important;">
                    <span class="text-secondary small">Outstanding Interest</span>
                    <span id="psInterest">—</span>
                </div>
                <div class="d-flex justify-content-between py-2 border-bottom d-none" id="psLateRow" style="border-color: var(--border-subtle) !important;">
                    <span class="text-secondary small">Overdue Charge</span>
                    <span class="text-danger fw-semibold" id="psLate">—</span>
                </div>
                <div class="d-flex justify-content-between py-3">
                    <span class="text-gold fw-semibold">Total Due Now</span>
                    <span class="fs-5 fw-bold text-gold" id="psTotal">—</span>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
    const openPawns = <c:out value="${openPawnsJson}" escapeXml="false" />;
    const curPrefix = '${cur}';
    const preselectedPawnId = '${preselectedPawnId}';
    let activePawn = null;

    const pawnHiddenId = document.getElementById('repayPawnId');
    const pawnCombo = document.getElementById('pawnComboInput');
    const pawnMenu = document.getElementById('pawnDropdownMenu');
    const noPawnHint = document.getElementById('noPawnMatchHint');

    function escHtml(s) {
        if (s === null || s === undefined) return '';
        const d = document.createElement('div');
        d.textContent = String(s);
        return d.innerHTML;
    }

    function pawnLabel(p) {
        const typeStr = p.pawnType === 'BANK' ? 'Bank Pawn' : 'Shop Pawn';
        return p.pawnTicketNumber + ' [' + typeStr + '] — ' + (p.customerName || '')
            + ' (' + (p.goldType || '') + ' ' + (p.goldModel || '') + ' • Principal: ' + fmt(p.outstandingPrincipal || p.loanAmount) + ')';
    }

    function renderPawnMenu(query) {
        const q = (query || '').trim().toLowerCase();
        pawnMenu.innerHTML = '';
        const matches = openPawns.filter(p => {
            if (!q) return true;
            const hay = [
                p.pawnTicketNumber,
                p.pawnType === 'BANK' ? 'bank pawn' : 'shop pawn',
                p.customerName,
                p.customerCode,
                p.customerNic,
                p.customerContact,
                p.goldCode,
                p.goldType,
                p.goldModel
            ].join(' ').toLowerCase();
            return hay.includes(q);
        });

        matches.forEach(p => {
            const btn = document.createElement('button');
            btn.type = 'button';
            btn.className = 'list-group-item list-group-item-action py-2 small';
            const typeBadge = p.pawnType === 'BANK'
                ? '<span class="badge badge-active ms-1">Bank</span>'
                : '<span class="badge badge-gold ms-1">Shop</span>';
            btn.innerHTML = '<div class="d-flex justify-content-between align-items-center">'
                + '<div><strong>' + escHtml(p.pawnTicketNumber) + '</strong>' + typeBadge
                + ' — <span class="fw-semibold">' + escHtml(p.customerName) + '</span>'
                + ' <span class="text-secondary">(' + escHtml(p.customerNic || '') + (p.customerContact ? ' • ' + escHtml(p.customerContact) : '') + ')</span></div>'
                + '<span class="fw-bold text-gold">' + fmt(p.outstandingPrincipal || p.loanAmount) + '</span>'
                + '</div>'
                + '<div class="text-secondary" style="font-size:0.75rem;">'
                + escHtml(p.goldCode || '') + ' • ' + escHtml(p.goldType || '') + ' ' + escHtml(p.goldModel || '')
                + ' (' + Number(p.goldWeight || 0).toFixed(3) + 'g) • Due: ' + escHtml(toIsoDate(p.dueDateIso || p.dueDate))
                + '</div>';
            btn.onclick = function () {
                selectPawnItem(p);
            };
            pawnMenu.appendChild(btn);
        });

        if (q && matches.length === 0) {
            noPawnHint.classList.remove('d-none');
            pawnMenu.classList.add('d-none');
        } else {
            noPawnHint.classList.add('d-none');
            pawnMenu.classList.toggle('d-none', matches.length === 0);
        }
    }

    function openPawnMenu() {
        renderPawnMenu(pawnHiddenId.value ? '' : pawnCombo.value);
    }

    function onPawnSearchInput() {
        pawnHiddenId.value = '';
        activePawn = null;
        onPawnSelect();
        renderPawnMenu(pawnCombo.value);
    }

    function selectPawnItem(p) {
        pawnHiddenId.value = p.id;
        pawnCombo.value = pawnLabel(p);
        pawnMenu.classList.add('d-none');
        noPawnHint.classList.add('d-none');
        onPawnSelect();
    }

    function clearPawnSelection() {
        pawnHiddenId.value = '';
        pawnCombo.value = '';
        activePawn = null;
        onPawnSelect();
        pawnCombo.focus();
        openPawnMenu();
    }

    document.addEventListener('click', function (e) {
        if (pawnCombo && pawnMenu && !pawnCombo.contains(e.target) && !pawnMenu.contains(e.target)) {
            pawnMenu.classList.add('d-none');
        }
    });

    function fmt(n) {
        return curPrefix + Number(n || 0).toLocaleString(undefined, { minimumFractionDigits: 2, maximumFractionDigits: 2 });
    }

    function toIsoDate(v) {
        if (!v) return '';
        if (typeof v === 'string') {
            const m = v.match(/^(\d{4}-\d{2}-\d{2})/);
            if (m) return m[1];
            const parsed = new Date(v);
            if (!isNaN(parsed.getTime())) return parsed.toISOString().slice(0, 10);
            return '';
        }
        if (typeof v === 'number') {
            const parsed = new Date(v);
            if (!isNaN(parsed.getTime())) return parsed.toISOString().slice(0, 10);
        }
        return '';
    }

    function addCalendarMonths(isoStr, monthsToAdd) {
        const parts = isoStr.split('-').map(Number);
        const total = (parts[1] - 1) + monthsToAdd;
        const y = parts[0] + Math.floor(total / 12);
        const m = total % 12;
        const lastDay = new Date(y, m + 1, 0).getDate();
        const day = Math.min(parts[2], lastDay);
        const pad = n => String(n).padStart(2, '0');
        return y + '-' + pad(m + 1) + '-' + pad(day);
    }

    function diffMonthsAndDays(startIso, endIso) {
        const sDate = new Date(startIso + 'T00:00:00');
        const eDate = new Date(endIso + 'T00:00:00');
        if (eDate <= sDate) return { months: 0, days: 0 };
        let months = (eDate.getFullYear() - sDate.getFullYear()) * 12 + (eDate.getMonth() - sDate.getMonth());
        let anchorIso = addCalendarMonths(startIso, months);
        let anchor = new Date(anchorIso + 'T00:00:00');
        if (anchor > eDate) {
            months -= 1;
            anchorIso = addCalendarMonths(startIso, months);
            anchor = new Date(anchorIso + 'T00:00:00');
        }
        const days = Math.round((eDate - anchor) / (1000 * 60 * 60 * 24));
        return { months: Math.max(0, months), days: Math.max(0, days) };
    }

    function quarterSlab(days, zeroAsFirstQuarter) {
        if (days <= 0) return zeroAsFirstQuarter ? { factor: 0.25, label: '1/4' } : { factor: 0, label: '0' };
        if (days <= 7) return { factor: 0.25, label: '1/4' };
        if (days <= 14) return { factor: 0.50, label: '2/4' };
        if (days <= 21) return { factor: 0.75, label: '3/4' };
        return { factor: 1.00, label: '1' };
    }

    const cfgDefaultRate = ${not empty interestConfig && not empty interestConfig.defaultInterestRate ? interestConfig.defaultInterestRate : 2.00};
    const cfgGraceDays = ${not empty interestConfig ? interestConfig.gracePeriodDays : 0};
    const cfgLateRate = ${not empty interestConfig ? interestConfig.lateFeeRate : 0.50};
    const cfgUseFirstMonth = ${not empty interestConfig ? interestConfig.useFirstMonthRule : true};
    const cfgFirstMonth7d = ${not empty interestConfig && not empty interestConfig.firstMonth7dRate ? interestConfig.firstMonth7dRate : 1.00};
    const cfgSlabRatesJson = '<c:out value="${interestConfig.slabRatesJson}" escapeXml="false"/>';
    const cfgAmountRangesJson = '<c:out value="${interestConfig.amountRangesJson}" escapeXml="false"/>';

    function resolveAmountRange(loanAmt) {
        if (!cfgAmountRangesJson || !cfgAmountRangesJson.trim()) return null;
        try {
            const arr = JSON.parse(cfgAmountRangesJson);
            if (!Array.isArray(arr)) return null;
            for (const r of arr) {
                if (!r || !r.rate || Number(r.rate) <= 0) continue;
                const min = r.min !== null && r.min !== undefined ? Number(r.min) : 0;
                const max = r.max !== null && r.max !== undefined ? Number(r.max) : Infinity;
                if (loanAmt >= min && loanAmt <= max) return r;
            }
        } catch (e) {}
        return null;
    }

    function lookupCustomSlab(jsonStr, key, days, zeroAsFirst) {
        if (!jsonStr || !jsonStr.trim()) return null;
        if (days <= 0 && !zeroAsFirst) return null;
        const idx = days <= 7 ? 0 : (days <= 14 ? 1 : (days <= 21 ? 2 : 3));
        try {
            const obj = JSON.parse(jsonStr);
            if (obj && Array.isArray(obj[key]) && obj[key][idx] !== null && obj[key][idx] !== undefined) {
                const v = Number(obj[key][idx]);
                if (!isNaN(v) && v >= 0) return v;
            }
        } catch (e) {}
        return null;
    }

    function recalcTieredInterest() {
        if (!activePawn) return;
        const payDateStr = document.getElementById('repayPaymentDate').value;
        const pawnDateStr = toIsoDate(activePawn.pawnDateIso || activePawn.pawnDate);
        if (!payDateStr || !pawnDateStr) return;

        const pawnDate = new Date(pawnDateStr + 'T00:00:00');
        const evalDate = new Date(payDateStr + 'T00:00:00');
        const principal = Number(activePawn.outstandingPrincipal || activePawn.loanAmount || 0);
        const alreadyPaidInt = Number(activePawn.interestPaid || 0);

        // Always use the pawn's own snapshotted interest settings locked at creation time
        const rawRate = Number(activePawn.interestRate !== undefined && activePawn.interestRate !== null ? activePawn.interestRate : cfgDefaultRate);
        const monthlyRateDec = (activePawn.interestRateType === 'ANNUAL' ? (rawRate / 12) : rawRate) / 100;
        const monthlyRatePct = (monthlyRateDec * 100);
        const fm7Pct = (activePawn.firstMonth7dRate !== undefined && activePawn.firstMonth7dRate !== null)
            ? Number(activePawn.firstMonth7dRate) : 1.00;

        const dueDateStr = toIsoDate(activePawn.dueDateIso || activePawn.dueDate);
        const graceDays = (activePawn.gracePeriodDays !== undefined && activePawn.gracePeriodDays !== null)
            ? Number(activePawn.gracePeriodDays) : 0;
        const lateRate = (activePawn.lateFeeRate !== undefined && activePawn.lateFeeRate !== null)
            ? Number(activePawn.lateFeeRate) : 0;

        let ovDays = 0;
        if (dueDateStr && principal > 0) {
            const dueDate = new Date(dueDateStr + 'T00:00:00');
            if (evalDate > dueDate) {
                ovDays = Math.round((evalDate - dueDate) / (1000 * 60 * 60 * 24));
            }
        }
        const isOverdueRateActive = Boolean(dueDateStr && principal > 0 && ovDays > graceDays && lateRate > 0);
        const slabJson = activePawn.slabRatesJson || '';
        const nonOvSlabJson = slabJson;
        let ovRuleDesc = '';

        if (isOverdueRateActive) {
            // Overdue Rule: ALL months + remaining days from Pawn Date to Payment Date use the Overdue Interest Rate
            const omd = diffMonthsAndDays(pawnDateStr, payDateStr);
            const customOv = lookupCustomSlab(slabJson, 'ov', omd.days, omd.months === 0);
            let accruedOv = 0;
            if (customOv !== null) {
                accruedOv = principal * (lateRate / 100) * omd.months + principal * (customOv / 100);
                ovRuleDesc = (omd.months > 0 ? (omd.months + ' mo @ ' + lateRate + '% + ') : '') + omd.days + 'd (@ ' + customOv + '%)';
            } else {
                const oq = quarterSlab(omd.days, omd.months === 0);
                const totalOvFactor = omd.months + oq.factor;
                accruedOv = principal * (lateRate / 100) * totalOvFactor;
                ovRuleDesc = omd.months + ' mo' + (omd.days > 0 ? (' + ' + omd.days + 'd (' + oq.label + ')') : '') + ' @ ' + lateRate + '%';
            }
            activePawn.outstandingInterest = Math.max(0, Number((accruedOv - alreadyPaidInt).toFixed(2)));
            document.getElementById('psRate').textContent = 'Overdue: ' + ovRuleDesc;
        } else if (evalDate <= pawnDate) {
            const customFm0 = lookupCustomSlab(nonOvSlabJson, 'fm', 0, true);
            const effPct = customFm0 !== null ? customFm0 : fm7Pct;
            activePawn.outstandingInterest = Math.max(0, Number((principal * (effPct / 100) - alreadyPaidInt).toFixed(2)));
            document.getElementById('psRate').textContent = '1st mo 0–7d (' + Number(effPct).toFixed(2).replace(/\.00$/, '') + '%)';
        } else {
            const md = diffMonthsAndDays(pawnDateStr, payDateStr);
            let accrued = 0;
            let ruleText = '';
            if (md.months === 0) {
                const customFm = lookupCustomSlab(nonOvSlabJson, 'fm', md.days, true);
                if (customFm !== null) {
                    accrued = principal * (customFm / 100);
                    ruleText = '1st mo ' + md.days + 'd (@ ' + customFm + '%)';
                } else if (md.days <= 7) {
                    accrued = principal * (fm7Pct / 100);
                    ruleText = '1st mo ' + md.days + 'd (0–7d @ ' + fm7Pct.toFixed(2).replace(/\.00$/, '') + '%)';
                } else {
                    const q = quarterSlab(md.days, true);
                    accrued = principal * monthlyRateDec * q.factor;
                    ruleText = '1st mo ' + md.days + 'd (' + q.label + ' × ' + monthlyRatePct.toFixed(2) + '%)';
                }
            } else {
                const customSm = lookupCustomSlab(nonOvSlabJson, 'sm', md.days, false);
                if (customSm !== null) {
                    accrued = principal * monthlyRateDec * md.months + principal * (customSm / 100);
                    ruleText = md.months + ' mo @ ' + monthlyRatePct.toFixed(2) + '% + ' + md.days + 'd (@ ' + customSm + '%)';
                } else {
                    const q = quarterSlab(md.days, false);
                    accrued = principal * monthlyRateDec * (md.months + q.factor);
                    ruleText = md.months + ' mo @ ' + monthlyRatePct.toFixed(2) + '%';
                    if (md.days > 0) {
                        ruleText += ' + ' + md.days + 'd (' + q.label + ')';
                    }
                }
            }
            activePawn.outstandingInterest = Math.max(0, Number((accrued - alreadyPaidInt).toFixed(2)));
            document.getElementById('psRate').textContent = ruleText;
        }

        const lateDue = 0;
        activePawn.lateChargesDue = 0;
        activePawn.overdueDays = ovDays;

        const banner = document.getElementById('overdueLateBanner');
        const psLateRow = document.getElementById('psLateRow');
        if (ovDays > 0) {
            banner.classList.remove('d-none');
            const withinGrace = graceDays > 0 && ovDays <= graceDays;
            if (withinGrace) {
                const remGrace = graceDays - ovDays;
                document.getElementById('overdueBannerBadge').textContent = 'IN GRACE PERIOD (' + ovDays + '/' + graceDays + ' DAYS)';
                document.getElementById('overdueBannerDetail').textContent =
                    'Due date was ' + dueDateStr + ' (' + ovDays + ' day(s) past due, within ' + graceDays
                    + '-day grace period — ' + remGrace + ' grace day(s) left). Standard non-overdue rate applies.';
            } else {
                document.getElementById('overdueBannerBadge').textContent = ovDays + ' DAYS OVERDUE';
                document.getElementById('overdueBannerDetail').textContent =
                    'Due date was ' + dueDateStr
                    + (graceDays > 0 ? ' (Grace: ' + graceDays + 'd)' : ' (No grace period)')
                    + '. Full period from ' + pawnDateStr + ' calculated at overdue rate [' + (ovRuleDesc || (lateRate + '%/mo')) + ']: '
                    + fmt(activePawn.outstandingInterest) + '.';
            }
        } else {
            banner.classList.add('d-none');
        }
        if (psLateRow) {
            psLateRow.classList.add('d-none');
        }

        activePawn.totalRedemptionDue = principal + activePawn.outstandingInterest;
        const psIntEl = document.getElementById('psInterest');
        psIntEl.textContent = fmt(activePawn.outstandingInterest);
        psIntEl.className = isOverdueRateActive ? 'text-danger fw-semibold' : '';
        document.getElementById('psLate').textContent = fmt(0);
        document.getElementById('psTotal').textContent = fmt(activePawn.totalRedemptionDue);
        applyPaymentTypeDefaults();
    }

    function onPawnSelect() {
        const id = parseInt(document.getElementById('repayPawnId').value, 10);
        activePawn = openPawns.find(p => p.id === id) || null;
        if (!activePawn) {
            document.getElementById('pawnSumEmpty').classList.remove('d-none');
            document.getElementById('pawnSumBox').classList.add('d-none');
            document.getElementById('overdueLateBanner').classList.add('d-none');
            document.getElementById('repayPawnDateDisplay').value = '';
            return;
        }
        const pawnDateStr = toIsoDate(activePawn.pawnDateIso || activePawn.pawnDate);
        document.getElementById('repayPawnDateDisplay').value = pawnDateStr || '—';
        document.getElementById('pawnSumEmpty').classList.add('d-none');
        document.getElementById('pawnSumBox').classList.remove('d-none');
        document.getElementById('psCustomer').textContent = activePawn.customerName;
        document.getElementById('psPawnDate').textContent = pawnDateStr || '—';
        document.getElementById('psGoldPrice').textContent = fmt(activePawn.totalGoldPrice);
        document.getElementById('psLoan').textContent = fmt(activePawn.loanAmount);
        document.getElementById('psPrincipal').textContent = fmt(activePawn.outstandingPrincipal || activePawn.loanAmount);
        document.getElementById('psLate').textContent = fmt(activePawn.lateChargesDue);
        recalcTieredInterest();
    }

    function applyPaymentTypeDefaults() {
        if (!activePawn) return;
        const type = document.getElementById('paymentType').value;
        const pIn = document.getElementById('principalPaid');
        const iIn = document.getElementById('interestPaid');
        const lIn = document.getElementById('lateCharges');

        if (type === 'FULL') {
            pIn.value = Number(activePawn.outstandingPrincipal || activePawn.loanAmount || 0).toFixed(2);
            iIn.value = Number(activePawn.outstandingInterest || 0).toFixed(2);
            lIn.value = Number(activePawn.lateChargesDue || 0).toFixed(2);
        } else if (type === 'INTEREST_ONLY' || type === 'RENEWAL') {
            pIn.value = '0.00';
            iIn.value = Number(activePawn.outstandingInterest || 0).toFixed(2);
            lIn.value = Number(activePawn.lateChargesDue || 0).toFixed(2);
        } else if (type === 'PRINCIPAL_ONLY') {
            pIn.value = Number(activePawn.outstandingPrincipal || activePawn.loanAmount || 0).toFixed(2);
            iIn.value = '0.00';
            lIn.value = '0.00';
        }
        recalcRepayTotal();
    }

    function recalcRepayTotal() {
        const p = parseFloat(document.getElementById('principalPaid').value) || 0;
        const i = parseFloat(document.getElementById('interestPaid').value) || 0;
        const l = parseFloat(document.getElementById('lateCharges').value) || 0;
        document.getElementById('totalRepayDisplay').value = fmt(p + i + l);
    }

    document.querySelectorAll('.repay-part').forEach(el => el.addEventListener('input', recalcRepayTotal));
    document.getElementById('repaymentForm').addEventListener('submit', function (e) {
        if (!activePawn || !pawnHiddenId.value) {
            e.preventDefault();
            alert('Please search and select an open pawn ticket first.');
            pawnCombo.focus();
            return;
        }
        e.preventDefault();
        const form = this;
        const amtEl = document.getElementById('paidAnimAmount');
        if (amtEl) amtEl.textContent = document.getElementById('totalRepayDisplay').value || '';
        document.getElementById('paidAnimOverlay').classList.remove('d-none');
        setTimeout(function () {
            form.submit();
        }, 1450);
    });
    if (preselectedPawnId) {
        const found = openPawns.find(p => String(p.id) === String(preselectedPawnId));
        if (found) {
            selectPawnItem(found);
        }
    } else {
        onPawnSelect();
    }
    recalcRepayTotal();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
