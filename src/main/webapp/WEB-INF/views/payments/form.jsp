<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="isEdit" value="${not empty plan and plan.id > 0}" />
<c:set var="pageTitle" value="${isEdit ? 'Edit Payment Plan' : 'Create Payment Plan'}" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />
<c:set var="cur" value="${not empty shopSettings.currencySymbol ? shopSettings.currencySymbol : 'LKR '}" />

<div class="d-flex justify-content-between align-items-center mb-4">
    <div>
        <h4 class="font-luxury text-gold mb-1">${isEdit ? 'Edit Monthly Payment Plan' : 'New Monthly Payment Plan'}</h4>
        <p class="text-secondary small mb-0">Start Date &amp; End Date calculate Time Period, 2% Monthly Interest, and Total Payment Amount.</p>
    </div>
    <a href="${pageContext.request.contextPath}/payment-plans" class="btn btn-outline-gold">
        <i class="bi bi-arrow-left me-1"></i>Back to Plans
    </a>
</div>

<div class="row g-4">
    <div class="col-lg-8">
        <div class="luxury-card p-4">
            <form method="post" action="${pageContext.request.contextPath}/payment-plans">
                <input type="hidden" name="action" value="${isEdit ? 'update' : 'create'}">
                <c:if test="${isEdit}">
                    <input type="hidden" name="id" value="${plan.id}">
                </c:if>

                <div class="row g-3">
                    <div class="col-md-6">
                        <label class="form-label">Customer *</label>
                        <select class="form-select" name="customerId" id="planCustomerId" required onchange="filterGoldOptions(true)">
                            <option value="">-- Select Customer --</option>
                            <c:forEach var="c" items="${customers}">
                                <option value="${c.id}" ${plan.customerId == c.id ? 'selected' : ''}>
                                    ${c.customerCode} — <c:out value="${c.fullName}" />
                                </option>
                            </c:forEach>
                        </select>
                    </div>

                    <div class="col-md-6">
                        <label class="form-label">Gold Item *</label>
                        <select class="form-select" name="goldId" id="planGoldId" required onchange="onGoldSelected(true)">
                            <option value="">-- Select Gold Item --</option>
                        </select>
                    </div>

                    <div class="col-md-4">
                        <label class="form-label">Start Date *</label>
                        <input type="date" class="form-control" name="startDate" id="startDate"
                               value="${not empty plan.startDate ? plan.startDate : today}" required onchange="onDateRangeChanged()">
                    </div>

                    <div class="col-md-4">
                        <label class="form-label">End Date *</label>
                        <input type="date" class="form-control" name="endDate" id="endDate"
                               value="${plan.endDate}" required onchange="onDateRangeChanged()">
                    </div>

                    <div class="col-md-4">
                        <label class="form-label">Time Period (Months) *</label>
                        <input type="number" min="1" max="120" class="form-control" name="numberOfMonths" id="numberOfMonths"
                               value="${not empty plan.numberOfMonths ? plan.numberOfMonths : 6}" required oninput="onMonthsChanged()">
                    </div>

                    <div class="col-md-4">
                        <label class="form-label">Amount *</label>
                        <input type="number" step="0.01" min="0.01" class="form-control" name="amount" id="principalAmount"
                               value="${not empty plan.principalAmount ? plan.principalAmount : plan.totalPayableAmount}"
                               required oninput="recalcTotals()">
                    </div>

                    <div class="col-md-4">
                        <label class="form-label">Interest Amount (2% × Months)</label>
                        <input type="text" class="form-control fw-semibold" id="interestAmountDisplay" readonly
                               style="background: #fdfbf7; color: #9c7615;">
                    </div>

                    <div class="col-md-4">
                        <label class="form-label">Total Payment Amount</label>
                        <input type="text" class="form-control fw-bold text-gold" id="totalPaymentDisplay" readonly
                               style="background: #faf4e1; border-color: var(--border-strong);">
                    </div>

                    <div class="col-md-6">
                        <label class="form-label">Monthly Payment Amount *</label>
                        <input type="number" step="0.01" min="0.01" class="form-control" name="monthlyPaymentAmount" id="monthlyPaymentAmount"
                               value="${plan.monthlyPaymentAmount}" required>
                    </div>

                    <c:if test="${isEdit}">
                        <div class="col-md-6">
                            <label class="form-label">Status</label>
                            <select class="form-select" name="paymentStatus">
                                <option value="ACTIVE" ${plan.paymentStatus == 'ACTIVE' ? 'selected' : ''}>ACTIVE</option>
                                <option value="OVERDUE" ${plan.paymentStatus == 'OVERDUE' ? 'selected' : ''}>OVERDUE</option>
                                <option value="COMPLETED" ${plan.paymentStatus == 'COMPLETED' ? 'selected' : ''}>COMPLETED</option>
                                <option value="CANCELLED" ${plan.paymentStatus == 'CANCELLED' ? 'selected' : ''}>CANCELLED</option>
                            </select>
                        </div>
                    </c:if>
                </div>

                <div class="mt-4 d-flex gap-2">
                    <button type="submit" class="btn btn-gold px-4">
                        <i class="bi bi-check-lg me-1"></i>${isEdit ? 'Save Payment Plan' : 'Create Plan'}
                    </button>
                    <a href="${pageContext.request.contextPath}/payment-plans" class="btn btn-outline-secondary">Cancel</a>
                </div>
            </form>
        </div>
    </div>

    <!-- Gold Management Details Reference Card -->
    <div class="col-lg-4">
        <div class="luxury-card p-4 h-100">
            <h6 class="font-luxury text-gold mb-3"><i class="bi bi-gem me-2"></i>Gold Management Details</h6>
            <div id="goldRefEmpty" class="text-secondary small">
                Select a customer and gold item to view its weight, rate, start date, time period, and total gold price.
            </div>
            <div id="goldRefBox" class="d-none">
                <div class="d-flex justify-content-between py-2 border-bottom" style="border-color: var(--border-subtle) !important;">
                    <span class="text-secondary small">Gold Code</span>
                    <span class="badge badge-gold" id="refGoldCode">—</span>
                </div>
                <div class="d-flex justify-content-between py-2 border-bottom" style="border-color: var(--border-subtle) !important;">
                    <span class="text-secondary small">Type &amp; Model</span>
                    <span class="fw-semibold" id="refGoldTypeModel">—</span>
                </div>
                <div class="d-flex justify-content-between py-2 border-bottom" style="border-color: var(--border-subtle) !important;">
                    <span class="text-secondary small">Gold Weight</span>
                    <span class="fw-semibold" id="refGoldWeight">—</span>
                </div>
                <div class="d-flex justify-content-between py-2 border-bottom" style="border-color: var(--border-subtle) !important;">
                    <span class="text-secondary small">Price per Gram</span>
                    <span id="refGoldRate">—</span>
                </div>
                <div class="d-flex justify-content-between py-2 border-bottom" style="border-color: var(--border-subtle) !important;">
                    <span class="text-secondary small">Start Date</span>
                    <span id="refGoldStart">—</span>
                </div>
                <div class="d-flex justify-content-between py-2 border-bottom" style="border-color: var(--border-subtle) !important;">
                    <span class="text-secondary small">Time Period</span>
                    <span class="badge badge-gold" id="refGoldPeriod">—</span>
                </div>
                <div class="d-flex justify-content-between py-3">
                    <span class="text-gold fw-semibold">Total Gold Price</span>
                    <span class="fs-5 fw-bold text-gold" id="refGoldTotal">—</span>
                </div>
                <button type="button" class="btn btn-outline-gold btn-sm w-100" onclick="syncFromGold()">
                    <i class="bi bi-arrow-repeat me-1"></i>Sync Plan from Gold Details
                </button>
            </div>
        </div>
    </div>
</div>

<script>
    const allGoldItems = <c:out value="${goldJson}" escapeXml="false" />;
    const initialGoldId = '${plan.goldId}';
    const curPrefix = '${cur}';
    let selectedGoldObj = null;

    function filterGoldOptions(userChanged) {
        const custId = parseInt(document.getElementById('planCustomerId').value, 10);
        const goldSelect = document.getElementById('planGoldId');
        goldSelect.innerHTML = '<option value="">-- Select Gold Item --</option>';

        allGoldItems
            .filter(g => !custId || g.customerId === custId)
            .forEach(g => {
                const opt = document.createElement('option');
                opt.value = g.id;
                opt.textContent = g.goldCode + ' — ' + g.goldType + ' ' + g.goldModel + ' (' + g.totalGoldPrice + ')';
                if (!userChanged && String(g.id) === String(initialGoldId)) {
                    opt.selected = true;
                }
                goldSelect.appendChild(opt);
            });
        onGoldSelected(userChanged);
    }

    function onGoldSelected(applyValues) {
        const goldId = parseInt(document.getElementById('planGoldId').value, 10);
        selectedGoldObj = allGoldItems.find(g => g.id === goldId) || null;
        const emptyBox = document.getElementById('goldRefEmpty');
        const refBox = document.getElementById('goldRefBox');

        if (!selectedGoldObj) {
            emptyBox.classList.remove('d-none');
            refBox.classList.add('d-none');
            recalcTotals();
            return;
        }

        emptyBox.classList.add('d-none');
        refBox.classList.remove('d-none');
        document.getElementById('refGoldCode').textContent = selectedGoldObj.goldCode;
        document.getElementById('refGoldTypeModel').textContent = selectedGoldObj.goldType + ' ' + selectedGoldObj.goldModel;
        document.getElementById('refGoldWeight').textContent = Number(selectedGoldObj.goldWeight).toFixed(3) + ' g';
        document.getElementById('refGoldRate').textContent = curPrefix + Number(selectedGoldObj.pricePerGram).toLocaleString(undefined, { minimumFractionDigits: 2 });
        document.getElementById('refGoldStart').textContent = selectedGoldObj.startDate || '—';
        document.getElementById('refGoldPeriod').textContent = (selectedGoldObj.timePeriod || 6) + ' Months';
        document.getElementById('refGoldTotal').textContent = curPrefix + Number(selectedGoldObj.totalGoldPrice).toLocaleString(undefined, { minimumFractionDigits: 2 });

        if (applyValues) {
            syncFromGold();
        } else {
            recalcTotals();
        }
    }

    function syncFromGold() {
        if (!selectedGoldObj) return;
        const months = selectedGoldObj.timePeriod || 6;
        document.getElementById('numberOfMonths').value = months;
        if (selectedGoldObj.startDate) {
            document.getElementById('startDate').value = selectedGoldObj.startDate;
        }
        document.getElementById('principalAmount').value = parseFloat(selectedGoldObj.totalGoldPrice).toFixed(2);
        onMonthsChanged();
    }

    function onDateRangeChanged() {
        const startStr = document.getElementById('startDate').value;
        const endStr = document.getElementById('endDate').value;
        if (startStr && endStr) {
            const start = new Date(startStr + 'T00:00:00');
            const end = new Date(endStr + 'T00:00:00');
            if (end >= start) {
                let months = (end.getFullYear() - start.getFullYear()) * 12 + (end.getMonth() - start.getMonth());
                if (end.getDate() < start.getDate()) {
                    months -= 1;
                }
                document.getElementById('numberOfMonths').value = Math.max(1, months);
            }
        }
        recalcTotals();
    }

    function onMonthsChanged() {
        const startStr = document.getElementById('startDate').value;
        const months = parseInt(document.getElementById('numberOfMonths').value, 10) || 1;
        if (startStr && months > 0) {
            const d = new Date(startStr + 'T00:00:00');
            d.setMonth(d.getMonth() + months);
            document.getElementById('endDate').value = d.toISOString().split('T')[0];
        }
        recalcTotals();
    }

    function recalcTotals() {
        const amount = parseFloat(document.getElementById('principalAmount').value) || 0;
        const months = parseInt(document.getElementById('numberOfMonths').value, 10) || 1;
        const interest = ((2 / 100) * amount) * months;
        const totalPayment = interest + amount;

        document.getElementById('interestAmountDisplay').value =
            curPrefix + interest.toLocaleString(undefined, { minimumFractionDigits: 2, maximumFractionDigits: 2 });
        document.getElementById('totalPaymentDisplay').value =
            curPrefix + totalPayment.toLocaleString(undefined, { minimumFractionDigits: 2, maximumFractionDigits: 2 });

        if (totalPayment > 0 && months > 0) {
            document.getElementById('monthlyPaymentAmount').value = (totalPayment / months).toFixed(2);
        }
    }

    filterGoldOptions(false);
    if (!document.getElementById('endDate').value) {
        onMonthsChanged();
    } else {
        recalcTotals();
    }
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
