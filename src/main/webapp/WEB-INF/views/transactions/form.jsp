<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Record Customer Payment" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />
<c:set var="cur" value="${not empty shopSettings.currencySymbol ? shopSettings.currencySymbol : 'LKR '}" />

<div class="d-flex justify-content-between align-items-center mb-4">
    <div>
        <h4 class="font-luxury text-gold mb-1">Record Installment Payment</h4>
        <p class="text-secondary small mb-0">Payments are verified against the outstanding balance inside an atomic database transaction.</p>
    </div>
    <a href="${pageContext.request.contextPath}/transactions" class="btn btn-outline-gold">
        <i class="bi bi-arrow-left me-1"></i>Back to Transactions
    </a>
</div>

<div class="row g-4">
    <div class="col-lg-8">
        <div class="luxury-card p-4">
            <form method="post" action="${pageContext.request.contextPath}/transactions" id="recordPaymentForm">
                <input type="hidden" name="action" value="record">

                <div class="row g-3">
                    <div class="col-12">
                        <label class="form-label">Select Open Payment Plan *</label>
                        <select class="form-select" name="paymentPlanId" id="paymentPlanId" required onchange="onPlanSelected()">
                            <option value="">-- Choose Customer &amp; Payment Plan --</option>
                            <c:forEach var="p" items="${openPlans}">
                                <option value="${p.id}" ${preselectedPlanId == p.id ? 'selected' : ''}>
                                    ${p.planCode} — <c:out value="${p.customerName}" /> (${p.goldType} ${p.goldModel}) — Bal: ${cur}${p.remainingBalance}
                                </option>
                            </c:forEach>
                        </select>
                    </div>

                    <div class="col-md-4">
                        <label class="form-label">Payment Date *</label>
                        <input type="date" class="form-control" name="paymentDate" value="${today}" required>
                    </div>

                    <div class="col-md-4">
                        <label class="form-label">Payment Amount *</label>
                        <input type="number" step="0.01" min="0.01" class="form-control" name="amount" id="paymentAmount"
                               required placeholder="0.00">
                        <div class="form-text text-warning small" id="maxAmountHint">Select a plan to view maximum payable balance.</div>
                    </div>

                    <div class="col-md-4">
                        <label class="form-label">Payment Method *</label>
                        <select class="form-select" name="paymentMethod" required>
                            <option value="CASH">CASH</option>
                            <option value="CARD">CARD</option>
                            <option value="BANK_TRANSFER">BANK TRANSFER</option>
                            <option value="CHEQUE">CHEQUE</option>
                            <option value="ONLINE">ONLINE</option>
                        </select>
                    </div>

                    <div class="col-md-6">
                        <label class="form-label">Reference Number</label>
                        <input type="text" class="form-control" name="referenceNumber"
                               placeholder="Bank slip, card auth code, or cheque #">
                    </div>

                    <div class="col-md-6">
                        <label class="form-label">Remarks</label>
                        <input type="text" class="form-control" name="remarks"
                               placeholder="Optional installment note">
                    </div>
                </div>

                <div class="mt-4 d-flex gap-2">
                    <button type="submit" class="btn btn-gold px-4" ${empty openPlans ? 'disabled' : ''}>
                        <i class="bi bi-check2-circle me-1"></i>Confirm &amp; Generate Receipt
                    </button>
                    <a href="${pageContext.request.contextPath}/transactions" class="btn btn-outline-secondary">Cancel</a>
                </div>
            </form>
        </div>
    </div>

    <div class="col-lg-4">
        <div class="luxury-card p-4 h-100">
            <h6 class="font-luxury text-gold mb-3"><i class="bi bi-wallet2 me-2"></i>Plan Balance Summary</h6>
            <div id="planSummaryEmpty" class="text-secondary small">
                Choose an open payment plan on the left to inspect its scheduled monthly installment and remaining balance.
            </div>
            <div id="planSummaryBox" class="d-none">
                <div class="mb-3">
                    <div class="small text-secondary">Customer</div>
                    <div class="fw-semibold text-dark" id="sumCustomer">—</div>
                </div>
                <div class="mb-3">
                    <div class="small text-secondary">Gold Item</div>
                    <div class="text-dark" id="sumGold">—</div>
                </div>
                <div class="d-flex justify-content-between py-2 border-bottom" style="border-color: var(--border-subtle) !important;">
                    <span class="text-secondary small">Plan Amount</span>
                    <span id="sumPrincipal">—</span>
                </div>
                <div class="d-flex justify-content-between py-2 border-bottom" style="border-color: var(--border-subtle) !important;">
                    <span class="text-secondary small">Interest (2%/mo)</span>
                    <span id="sumInterest">—</span>
                </div>
                <div class="d-flex justify-content-between py-2 border-bottom" style="border-color: var(--border-subtle) !important;">
                    <span class="text-secondary small">Total Payment Amount</span>
                    <span class="fw-semibold" id="sumTotal">—</span>
                </div>
                <div class="d-flex justify-content-between py-2 border-bottom" style="border-color: rgba(212,175,55,0.15) !important;">
                    <span class="text-secondary small">Already Paid</span>
                    <span style="color: #16a34a;" id="sumPaid">—</span>
                </div>
                <div class="d-flex justify-content-between py-2 border-bottom" style="border-color: rgba(212,175,55,0.15) !important;">
                    <span class="text-secondary small">Monthly Installment</span>
                    <span class="text-dark" id="sumMonthly">—</span>
                </div>
                <div class="d-flex justify-content-between py-3">
                    <span class="text-gold fw-semibold">Outstanding Balance</span>
                    <span class="fs-5 fw-bold text-gold" id="sumRemaining">—</span>
                </div>
                <button type="button" class="btn btn-outline-gold btn-sm w-100 mb-2" onclick="fillMonthly()">
                    Use Monthly Installment
                </button>
                <button type="button" class="btn btn-outline-primary btn-sm w-100" onclick="fillFullBalance()">
                    Settle Full Remaining Balance
                </button>
            </div>
        </div>
    </div>
</div>

<script>
    const openPlans = <c:out value="${openPlansJson}" escapeXml="false" />;
    const curPrefix = '${cur}';
    let activePlan = null;

    function fmtMoney(n) {
        return curPrefix + Number(n || 0).toLocaleString(undefined, { minimumFractionDigits: 2, maximumFractionDigits: 2 });
    }

    function onPlanSelected() {
        const id = parseInt(document.getElementById('paymentPlanId').value, 10);
        activePlan = openPlans.find(p => p.id === id) || null;
        const emptyBox = document.getElementById('planSummaryEmpty');
        const sumBox = document.getElementById('planSummaryBox');
        const amountInput = document.getElementById('paymentAmount');
        const hint = document.getElementById('maxAmountHint');

        if (!activePlan) {
            emptyBox.classList.remove('d-none');
            sumBox.classList.add('d-none');
            amountInput.removeAttribute('max');
            hint.textContent = 'Select a plan to view maximum payable balance.';
            return;
        }

        emptyBox.classList.add('d-none');
        sumBox.classList.remove('d-none');
        document.getElementById('sumCustomer').textContent = activePlan.customerName + ' (' + activePlan.customerCode + ')';
        document.getElementById('sumGold').textContent = activePlan.goldCode + ' — ' + activePlan.goldType + ' ' + activePlan.goldModel;
        document.getElementById('sumPrincipal').textContent = fmtMoney(activePlan.principalAmount || activePlan.totalPayableAmount);
        document.getElementById('sumInterest').textContent = fmtMoney(activePlan.interestAmount || 0);
        document.getElementById('sumTotal').textContent = fmtMoney(activePlan.totalPayableAmount);
        document.getElementById('sumPaid').textContent = fmtMoney(activePlan.paidAmount);
        document.getElementById('sumMonthly').textContent = fmtMoney(activePlan.monthlyPaymentAmount);
        document.getElementById('sumRemaining').textContent = fmtMoney(activePlan.remainingBalance);

        amountInput.max = activePlan.remainingBalance;
        amountInput.value = Number(activePlan.remainingBalance).toFixed(2);
        hint.textContent = 'Payment Plan Total / Remaining Balance: ' + fmtMoney(activePlan.remainingBalance);
    }

    function fillMonthly() {
        if (!activePlan) return;
        const suggested = Math.min(activePlan.monthlyPaymentAmount, activePlan.remainingBalance);
        document.getElementById('paymentAmount').value = suggested.toFixed(2);
    }

    function fillFullBalance() {
        if (!activePlan) return;
        document.getElementById('paymentAmount').value = Number(activePlan.remainingBalance).toFixed(2);
    }

    onPlanSelected();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
