<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Record Pawn Repayment" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />
<c:set var="cur" value="${not empty shopSettings.currencySymbol ? shopSettings.currencySymbol : 'LKR '}" />

<div class="d-flex justify-content-between align-items-center mb-4">
    <div>
        <h4 class="font-luxury text-gold mb-1">Record Full Pawn Repayment</h4>
        <p class="text-secondary small mb-0">Full settlement automatically records gold handover on the Gold Redemption page.</p>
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
                    <div class="col-12">
                        <label class="form-label">Select Pawn Ticket *</label>
                        <select class="form-select" name="pawnId" id="repayPawnId" required onchange="onPawnSelect()">
                            <option value="">-- Choose Open Pawn Ticket --</option>
                            <c:forEach var="p" items="${openPawns}">
                                <option value="${p.id}" ${preselectedPawnId == p.id ? 'selected' : ''}>
                                    ${p.pawnTicketNumber} — <c:out value="${p.customerName}" /> (Principal: ${cur}${p.outstandingPrincipal} | Due: ${cur}${p.totalRedemptionDue})
                                </option>
                            </c:forEach>
                        </select>
                    </div>

                    <div class="col-md-4">
                        <label class="form-label">Payment Date *</label>
                        <input type="date" class="form-control" name="paymentDate" id="repayPaymentDate" value="${today}" required onchange="recalcTieredInterest()">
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

                    <div class="col-md-3">
                        <label class="form-label">Principal Paid</label>
                        <input type="number" step="0.01" min="0" class="form-control repay-part" name="principalPaid" id="principalPaid" value="0.00">
                    </div>

                    <div class="col-md-3">
                        <label class="form-label">Interest Paid</label>
                        <input type="number" step="0.01" min="0" class="form-control repay-part" name="interestPaid" id="interestPaid" value="0.00">
                    </div>

                    <div class="col-md-3">
                        <label class="form-label">Late Charges</label>
                        <input type="number" step="0.01" min="0" class="form-control repay-part" name="lateCharges" id="lateCharges" value="0.00">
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

<!-- Payment Paid Animation Overlay -->
<div id="paidAnimOverlay" class="d-none position-fixed top-0 start-0 w-100 h-100 d-flex align-items-center justify-content-center"
     style="background: rgba(249, 247, 242, 0.92); backdrop-filter: blur(6px); z-index: 2000;">
    <div class="luxury-card p-5 text-center shadow-lg" style="max-width: 420px; border: 2px solid var(--gold-primary);">
        <div class="mx-auto mb-3 d-flex align-items-center justify-content-center rounded-circle"
             style="width: 84px; height: 84px; background: #dcfce7; border: 3px solid #16a34a; animation: popScale 0.45s ease;">
            <i class="bi bi-check-lg text-success" style="font-size: 2.8rem;"></i>
        </div>
        <h4 class="font-luxury text-gold mb-2">Payment Paid!</h4>
        <p class="text-secondary small mb-0">Full payment recorded. Gold handover saved automatically...</p>
    </div>
</div>
<style>
@keyframes popScale {
    0% { transform: scale(0.4); opacity: 0; }
    70% { transform: scale(1.12); opacity: 1; }
    100% { transform: scale(1); }
}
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
                <div class="d-flex justify-content-between py-2 border-bottom" style="border-color: var(--border-subtle) !important;">
                    <span class="text-secondary small">Late Charges Due</span>
                    <span id="psLate">—</span>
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
    let activePawn = null;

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

    function recalcTieredInterest() {
        if (!activePawn) return;
        const payDateStr = document.getElementById('repayPaymentDate').value;
        const pawnDateStr = toIsoDate(activePawn.pawnDateIso || activePawn.pawnDate);
        if (!payDateStr || !pawnDateStr) return;

        const pawnDate = new Date(pawnDateStr + 'T00:00:00');
        const evalDate = new Date(payDateStr + 'T00:00:00');
        const principal = Number(activePawn.outstandingPrincipal || activePawn.loanAmount || 0);
        const alreadyPaidInt = Number(activePawn.interestPaid || 0);

        if (evalDate <= pawnDate) {
            activePawn.outstandingInterest = Math.max(0, principal * 0.01 - alreadyPaidInt);
            document.getElementById('psRate').textContent = 'Within 7 days (1%)';
        } else {
            let months = (evalDate.getFullYear() - pawnDate.getFullYear()) * 12 + (evalDate.getMonth() - pawnDate.getMonth());
            let anchor = new Date(pawnDate.getTime());
            anchor.setMonth(anchor.getMonth() + months);
            if (anchor > evalDate) {
                months -= 1;
                anchor = new Date(pawnDate.getTime());
                anchor.setMonth(anchor.getMonth() + months);
            }
            const remDays = Math.round((evalDate - anchor) / (1000 * 60 * 60 * 24));
            let accrued = 0;
            let ruleText = '';
            if (months === 0) {
                if (remDays <= 7) {
                    accrued = principal * 0.01;
                    ruleText = remDays + ' days (≤7d: 1%)';
                } else {
                    accrued = principal * 0.02;
                    ruleText = remDays + ' days (>7d: 2%)';
                }
            } else {
                accrued = principal * 0.02 * months;
                ruleText = months + ' mo @ 2%';
                if (remDays > 0 && remDays <= 15) {
                    accrued += principal * 0.01;
                    ruleText += ' + ' + remDays + 'd @ 1%';
                } else if (remDays > 15) {
                    accrued += principal * 0.02;
                    ruleText += ' + ' + remDays + 'd @ 2%';
                }
            }
            activePawn.outstandingInterest = Math.max(0, accrued - alreadyPaidInt);
            document.getElementById('psRate').textContent = ruleText;
        }
        activePawn.totalRedemptionDue = principal + activePawn.outstandingInterest + Number(activePawn.lateChargesDue || 0);
        document.getElementById('psInterest').textContent = fmt(activePawn.outstandingInterest);
        document.getElementById('psTotal').textContent = fmt(activePawn.totalRedemptionDue);
        applyPaymentTypeDefaults();
    }

    function onPawnSelect() {
        const id = parseInt(document.getElementById('repayPawnId').value, 10);
        activePawn = openPawns.find(p => p.id === id) || null;
        if (!activePawn) {
            document.getElementById('pawnSumEmpty').classList.remove('d-none');
            document.getElementById('pawnSumBox').classList.add('d-none');
            return;
        }
        document.getElementById('pawnSumEmpty').classList.add('d-none');
        document.getElementById('pawnSumBox').classList.remove('d-none');
        document.getElementById('psCustomer').textContent = activePawn.customerName;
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
        if (!activePawn) return;
        e.preventDefault();
        const form = this;
        document.getElementById('paidAnimOverlay').classList.remove('d-none');
        setTimeout(function () {
            form.submit();
        }, 900);
    });
    onPawnSelect();
    recalcRepayTotal();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
