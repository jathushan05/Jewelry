<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="isEdit" value="${not empty gold and gold.id > 0}" />
<c:set var="pageTitle" value="${isEdit ? 'Edit Gold Item' : 'Add Gold Details'}" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />
<c:set var="cur" value="${not empty shopSettings.currencySymbol ? shopSettings.currencySymbol : 'LKR '}" />

<div class="d-flex justify-content-between align-items-center mb-4">
    <div>
        <h4 class="font-luxury text-gold mb-1">${isEdit ? 'Update Gold Valuation' : 'Record New Gold Item'}</h4>
        <p class="text-secondary small mb-0">Total Gold Price is automatically calculated from weight and rate per gram.</p>
    </div>
    <a href="${pageContext.request.contextPath}/gold" class="btn btn-outline-gold">
        <i class="bi bi-arrow-left me-1"></i>Back to Gold List
    </a>
</div>

<div class="luxury-card p-4" style="max-width: 900px;">
    <form method="post" action="${pageContext.request.contextPath}/gold" id="goldForm">
        <input type="hidden" name="action" value="${isEdit ? 'update' : 'create'}">
        <input type="hidden" name="returnTo" value="<c:out value='${not empty param.returnTo ? param.returnTo : returnTo}'/>">
        <c:if test="${isEdit}">
            <input type="hidden" name="id" value="${gold.id}">
        </c:if>

        <div class="row g-3">
            <div class="col-md-6">
                <label class="form-label">Customer *</label>
                <select class="form-select" name="customerId" required>
                    <option value="">-- Select Customer --</option>
                    <c:set var="selectedCust" value="${not empty gold ? gold.customerId : preselectedCustomerId}" />
                    <c:forEach var="c" items="${customers}">
                        <option value="${c.id}" ${selectedCust == c.id ? 'selected' : ''}>
                            ${c.customerCode} — <c:out value="${c.fullName}" />
                        </option>
                    </c:forEach>
                </select>
            </div>

            <div class="col-md-3">
                <label class="form-label">Gold Type *</label>
                <select class="form-select" name="goldType" id="goldType" required onchange="applyShopGoldRate()">
                    <option value="22K" ${gold.goldType == '22K' || empty gold.goldType ? 'selected' : ''}>22K</option>
                    <option value="24K" ${gold.goldType == '24K' ? 'selected' : ''}>24K</option>
                    <option value="18K" ${gold.goldType == '18K' ? 'selected' : ''}>18K</option>
                </select>
            </div>

            <div class="col-md-3">
                <label class="form-label">Gold Model *</label>
                <select class="form-select" name="goldModel" required>
                    <c:forEach var="mdl" items="${['Ring','Necklace','Bracelet','Chain','Bangle','Earring','Other']}">
                        <option value="${mdl}" ${gold.goldModel == mdl ? 'selected' : ''}>${mdl}</option>
                    </c:forEach>
                </select>
            </div>

            <div class="col-md-3">
                <label class="form-label">Gold Weight (grams) *</label>
                <input type="number" step="0.001" min="0.001" class="form-control calc-gold" name="goldWeight" id="goldWeight"
                       value="${gold.goldWeight}" required placeholder="0.000">
            </div>

            <div class="col-md-3">
                <label class="form-label">Price per Gram *</label>
                <input type="number" step="0.01" min="0.01" class="form-control calc-gold" name="pricePerGram" id="pricePerGram"
                       value="${not empty gold.pricePerGram ? gold.pricePerGram : shopSettings.rate22k}" required>
            </div>

            <div class="col-md-3">
                <label class="form-label">Start Date *</label>
                <input type="date" class="form-control" name="startDate"
                       value="${not empty gold.startDate ? gold.startDate : today}" required>
            </div>

            <div class="col-md-3">
                <label class="form-label">Time Period (Months) *</label>
                <input type="number" min="1" max="120" class="form-control" name="timePeriod"
                       value="${not empty gold.timePeriod && gold.timePeriod > 0 ? gold.timePeriod : 6}" required placeholder="e.g. 6">
            </div>

            <div class="col-md-8">
                <label class="form-label">Design / Purity Notes</label>
                <input type="text" class="form-control" name="notes" value="<c:out value='${gold.notes}'/>"
                       placeholder="Optional description of craftsmanship or stones">
            </div>

            <div class="col-md-4">
                <label class="form-label">Total Gold Price (Auto)</label>
                <div class="form-control fw-bold text-gold d-flex align-items-center" id="totalGoldPreview"
                     style="background: #faf4e1; border-color: var(--border-strong);">
                    ${cur}0.00
                </div>
            </div>
        </div>

        <div class="mt-4 d-flex gap-2">
            <button type="submit" class="btn btn-gold px-4">
                <i class="bi bi-check-lg me-1"></i>${isEdit ? 'Update Gold Item' : 'Save Gold Item'}
            </button>
            <a href="${pageContext.request.contextPath}/gold" class="btn btn-outline-secondary">Cancel</a>
        </div>
    </form>
</div>

<script>
    const defaultRates = {
        '24K': ${not empty shopSettings.rate24k ? shopSettings.rate24k : 29500},
        '22K': ${not empty shopSettings.rate22k ? shopSettings.rate22k : 27100},
        '18K': ${not empty shopSettings.rate18k ? shopSettings.rate18k : 22200}
    };
    const currencyPrefix = '${cur}';

    function applyShopGoldRate() {
        const type = document.getElementById('goldType').value;
        if (!${isEdit ? 'true' : 'false'}) {
            document.getElementById('pricePerGram').value = defaultRates[type] || '';
        }
        recalcGold();
    }

    function recalcGold() {
        const w = parseFloat(document.getElementById('goldWeight').value) || 0;
        const p = parseFloat(document.getElementById('pricePerGram').value) || 0;
        const total = (p / 8) * w;
        document.getElementById('totalGoldPreview').textContent =
            currencyPrefix + total.toLocaleString(undefined, { minimumFractionDigits: 2, maximumFractionDigits: 2 });
    }

    document.querySelectorAll('.calc-gold').forEach(el => el.addEventListener('input', recalcGold));
    recalcGold();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
