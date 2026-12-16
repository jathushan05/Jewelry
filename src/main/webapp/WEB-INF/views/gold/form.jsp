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
                <c:set var="selGoldType" value="${not empty gold.goldType ? gold.goldType : '22K'}" />
                <select class="form-select" name="goldType" id="goldType" required onchange="applyShopGoldRate()">
                    <c:set var="foundKarat" value="false" />
                    <c:forEach var="kt" items="${shopSettings.allKaratLabels}">
                        <c:if test="${kt == selGoldType}"><c:set var="foundKarat" value="true" /></c:if>
                        <option value="${kt}" ${selGoldType == kt ? 'selected' : ''}>${kt}</option>
                    </c:forEach>
                    <c:if test="${not foundKarat and not empty gold.goldType}">
                        <option value="${gold.goldType}" selected>${gold.goldType}</option>
                    </c:if>
                </select>
            </div>

            <div class="col-md-3">
                <label class="form-label">Gold Model *</label>
                <c:set var="stdModels" value="${['Ring','Necklace','Bracelet','Chain','Bangle','Earring','Other']}" />
                <c:set var="isCustomModel" value="${not empty gold.goldModel and gold.goldModel != 'Ring' and gold.goldModel != 'Necklace' and gold.goldModel != 'Bracelet' and gold.goldModel != 'Chain' and gold.goldModel != 'Bangle' and gold.goldModel != 'Earring' and gold.goldModel != 'Other'}" />
                <select class="form-select" name="goldModel" id="goldModelSelect" required onchange="toggleCustomGoldModel()">
                    <c:forEach var="mdl" items="${stdModels}">
                        <option value="${mdl}" ${(isCustomModel and mdl == 'Other') || (!isCustomModel and gold.goldModel == mdl) ? 'selected' : ''}>${mdl}</option>
                    </c:forEach>
                </select>
                <div id="customGoldModelWrap" class="mt-2 ${isCustomModel || gold.goldModel == 'Other' ? '' : 'd-none'}">
                    <input type="text" class="form-control" name="customGoldModel" id="customGoldModel"
                           value="<c:out value='${isCustomModel ? gold.goldModel : param.customGoldModel}'/>"
                           placeholder="Type custom gold model...">
                </div>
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
        <c:forEach var="entry" items="${shopSettings.shopRatesMap}" varStatus="st">
        '${entry.key}': ${entry.value}${!st.last ? ',' : ''}
        </c:forEach>
    };
    const baseShop24k = ${not empty shopSettings.rate24k ? shopSettings.rate24k : 29500};
    const currencyPrefix = '${cur}';

    function applyShopGoldRate() {
        const type = document.getElementById('goldType').value;
        if (defaultRates[type] !== undefined) {
            document.getElementById('pricePerGram').value = defaultRates[type];
        } else {
            const kn = parseFloat(type.replace('K', ''));
            if (!isNaN(kn) && kn > 0) {
                document.getElementById('pricePerGram').value = ((kn / 24) * baseShop24k).toFixed(2);
            }
        }
        recalcGold();
    }

    function toggleCustomGoldModel() {
        const sel = document.getElementById('goldModelSelect');
        const wrap = document.getElementById('customGoldModelWrap');
        const inp = document.getElementById('customGoldModel');
        if (!sel || !wrap || !inp) return;
        const isOther = sel.value === 'Other';
        wrap.classList.toggle('d-none', !isOther);
        inp.required = isOther;
    }

    function recalcGold() {
        const w = parseFloat(document.getElementById('goldWeight').value) || 0;
        const p = parseFloat(document.getElementById('pricePerGram').value) || 0;
        const total = (p / 8) * w;
        document.getElementById('totalGoldPreview').textContent =
            currencyPrefix + total.toLocaleString(undefined, { minimumFractionDigits: 2, maximumFractionDigits: 2 });
    }

    document.querySelectorAll('.calc-gold').forEach(el => el.addEventListener('input', recalcGold));
    toggleCustomGoldModel();
    recalcGold();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
