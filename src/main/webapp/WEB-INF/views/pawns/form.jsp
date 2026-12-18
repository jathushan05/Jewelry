<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="isEdit" value="${not empty pawn and pawn.id > 0}" />
<c:set var="pageTitle" value="${isEdit ? 'Edit Pawn Agreement' : 'New Pawn Agreement'}" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />
<c:set var="cur" value="${not empty shopSettings.currencySymbol ? shopSettings.currencySymbol : 'LKR '}" />
<style>
    .btn-check:checked + .btn-outline-gold {
        background: var(--amber, #FDB813) !important;
        color: #1f2a30 !important;
        border-color: var(--amber, #FDB813) !important;
        font-weight: 700;
        box-shadow: 0 3px 10px rgba(253, 184, 19, 0.4);
    }
    .btn-check:checked + .btn-outline-primary {
        background: var(--sky, #82C8E5) !important;
        color: #12313f !important;
        border-color: #3b8fb5 !important;
        font-weight: 700;
        box-shadow: 0 3px 10px rgba(130, 200, 229, 0.45);
    }
</style>

<div class="d-flex justify-content-between align-items-center mb-4">
    <div>
        <h4 class="font-luxury text-gold mb-1">${isEdit ? 'Edit Pawn Agreement' : 'Create Pawn Agreement'}</h4>
        <p class="text-secondary small mb-0">Enter Pawn ID, search/select or add Customer, and manage pledged gold details.</p>
    </div>
    <a href="${pageContext.request.contextPath}/pawns" class="btn btn-outline-gold">
        <i class="bi bi-arrow-left me-1"></i>Back to Pawn Agreements
    </a>
</div>

<div class="row g-4">
    <div class="col-12">
        <div class="luxury-card p-4">
            <form method="post" action="${pageContext.request.contextPath}/pawns" id="pawnForm">
                <input type="hidden" name="action" value="${isEdit ? 'update' : 'create'}">
                <c:if test="${isEdit}">
                    <input type="hidden" name="id" value="${pawn.id}">
                </c:if>
                <input type="hidden" name="customerId" id="selectedCustomerId" value="${preselectedCustomerId}" required>

                <div class="row g-4">
                    <!-- LEFT COLUMN: Ticket ID, Customer, Pawn Date, Duration, Due Date (one under one) -->
                    <div class="col-lg-5">
                        <div class="p-3 rounded-3 h-100" style="background: #fdfbf7; border: 1px solid var(--border-subtle);">
                            <div class="small fw-bold text-gold text-uppercase mb-3">
                                <i class="bi bi-file-earmark-text me-1"></i>Pawn Agreement Details
                            </div>
                            <div class="d-flex flex-column gap-3">
                                <div>
                                    <label class="form-label small fw-semibold">Pawn ID (Ticket #) *</label>
                                    <input type="text" class="form-control fw-semibold" name="pawnTicketNumber"
                                           value="<c:out value='${isEdit ? pawn.pawnTicketNumber : param.pawnTicketNumber}'/>"
                                           placeholder="e.g. 2001" required>
                                </div>

                                <div class="position-relative">
                                    <label class="form-label small fw-semibold">Customer *</label>
                                    <div class="input-group">
                                        <span class="input-group-text bg-light"><i class="bi bi-search text-gold"></i></span>
                                        <input type="text" class="form-control" id="customerComboInput"
                                               placeholder="Search by Name, NIC, Phone, or Code..."
                                               autocomplete="off"
                                               onfocus="openCustomerMenu()" oninput="onCustomerSearchInput()">
                                        <a href="${pageContext.request.contextPath}/customers?action=new&returnTo=pawn"
                                           class="btn btn-gold" title="Add New Customer">
                                            <i class="bi bi-person-plus-fill"></i>
                                        </a>
                                    </div>
                                    <div id="customerDropdownMenu" class="list-group shadow-lg position-absolute w-100 d-none"
                                         style="z-index: 1050; max-height: 230px; overflow-y: auto; top: 100%; left: 0; border: 1px solid var(--border-strong);">
                                    </div>
                                    <div class="form-text text-danger d-none" id="noCustomerMatchHint">
                                        No matching customer found. Click <strong>+</strong> to register a new customer.
                                    </div>
                                </div>

                                <div>
                                    <label class="form-label small fw-semibold">Pawn Date *</label>
                                    <input type="date" class="form-control" name="pawnDate" id="pawnDate"
                                           value="${isEdit ? pawn.pawnDate : (not empty param.pawnDate ? param.pawnDate : today)}" required onchange="calcDueDate()">
                                </div>

                                <div>
                                    <label class="form-label small fw-semibold">Duration (Months) *</label>
                                    <input type="number" min="1" max="60" class="form-control" name="loanDurationMonths" id="loanDurationMonths"
                                           value="${isEdit ? pawn.loanDurationMonths : (not empty param.loanDurationMonths ? param.loanDurationMonths : 6)}" required oninput="calcDueDate()">
                                </div>

                                <div>
                                    <label class="form-label small fw-semibold">Due Date (Auto)</label>
                                    <input type="date" class="form-control" id="dueDateDisplay" readonly style="background: #faf4e1;">
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- RIGHT COLUMN: Pledged Gold Item Details & Loan Amount -->
                    <div class="col-lg-7">
                        <div class="p-3 rounded-3 h-100" style="background: #fdfbf7; border: 1px solid var(--border-subtle);">
                            <div class="small fw-bold text-gold text-uppercase mb-3">
                                <i class="bi bi-gem me-1"></i>${isEdit ? 'Loan Details' : 'Pledged Gold Item Details'}
                            </div>
                            <div class="row g-3">
                                <c:if test="${!isEdit}">
                                    <div class="col-sm-6">
                                        <label class="form-label small fw-semibold">Gold Type *</label>
                                        <c:set var="selKarat" value="${not empty param.goldType ? param.goldType : '22K'}" />
                                        <select class="form-select" name="goldType" id="goldType" required onchange="applyShopRate()">
                                            <c:forEach var="kt" items="${shopSettings.allKaratLabels}">
                                                <option value="${kt}" ${selKarat == kt ? 'selected' : ''}>${kt}</option>
                                            </c:forEach>
                                        </select>
                                    </div>

                                    <div class="col-sm-6">
                                        <label class="form-label small fw-semibold">Gold Model *</label>
                                        <select class="form-select" name="goldModel" id="goldModelSelect" required onchange="toggleCustomGoldModel()">
                                            <c:forEach var="mdl" items="${['Ring','Necklace','Bracelet','Chain','Bangle','Earring','Other']}">
                                                <option value="${mdl}" ${param.goldModel == mdl ? 'selected' : ''}>${mdl}</option>
                                            </c:forEach>
                                        </select>
                                        <div id="customGoldModelWrap" class="mt-2 d-none">
                                            <input type="text" class="form-control" name="customGoldModel" id="customGoldModel"
                                                   value="<c:out value='${param.customGoldModel}'/>"
                                                   placeholder="Type custom gold model (e.g. Anklet, Coin)...">
                                        </div>
                                    </div>

                                    <div class="col-sm-6">
                                        <label class="form-label small fw-semibold">Weight (grams) *</label>
                                        <input type="number" step="0.001" min="0.001" class="form-control calc-pawn-gold"
                                               name="goldWeight" id="goldWeight" value="<c:out value='${param.goldWeight}'/>"
                                               placeholder="0.000" required>
                                    </div>

                                    <div class="col-sm-6">
                                        <label class="form-label small fw-semibold">Price / 8g *</label>
                                        <input type="number" step="0.01" min="0.01" class="form-control calc-pawn-gold"
                                               name="pricePerGram" id="pricePerGram"
                                               value="${not empty param.pricePerGram ? param.pricePerGram : shopSettings.pawnRate22k}" required>
                                    </div>

                                    <div class="col-sm-6">
                                        <label class="form-label small fw-semibold">Gold Valuation (Auto)</label>
                                        <div class="form-control fw-bold text-gold d-flex align-items-center" id="goldValPreview"
                                             style="background: #faf4e1; border-color: var(--border-strong);">
                                            ${cur}0.00
                                        </div>
                                    </div>
                                </c:if>

                                <div class="${isEdit ? 'col-12' : 'col-sm-6'}">
                                    <label class="form-label small fw-semibold">Loan Amount *</label>
                                    <input type="number" step="0.01" min="0.01" class="form-control fw-bold" name="loanAmount" id="loanAmount"
                                           value="<c:out value='${isEdit ? pawn.loanAmount : param.loanAmount}'/>" required placeholder="0.00">
                                </div>

                                <c:if test="${!isEdit}">
                                    <div class="col-12">
                                        <label class="form-label small fw-semibold">Gold Description / Notes</label>
                                        <input type="text" class="form-control" name="goldNotes" value="<c:out value='${param.goldNotes}'/>"
                                               placeholder="Optional description or hallmark details">
                                    </div>
                                </c:if>
                            </div>
                        </div>
                    </div>

                    <!-- LASTLY: Shop Pawn / Bank Pawn Selection -->
                    <div class="col-12">
                        <c:set var="selType" value="${isEdit ? pawn.pawnType : (not empty param.pawnType ? param.pawnType : '')}" />
                        <div class="p-3 rounded-3 d-flex flex-wrap justify-content-between align-items-center gap-3"
                             style="background: #fdfbf0; border: 1px solid var(--border-strong);">
                            <div>
                                <div class="small fw-bold text-gold text-uppercase">Pawn Type *</div>
                                <div class="text-secondary" style="font-size: 0.78rem;">Select whether this gold is pawned at our shop or at a bank.</div>
                            </div>
                            <div class="d-flex flex-wrap gap-2">
                                <input type="radio" class="btn-check" name="pawnType" id="pawnTypeShop" value="SHOP"
                                       ${selType == 'SHOP' ? 'checked' : ''} required autocomplete="off">
                                <label class="btn btn-outline-gold px-4 py-2 d-flex align-items-center gap-2" for="pawnTypeShop">
                                    <i class="bi bi-shop"></i><span>Shop Pawn</span>
                                </label>

                                <input type="radio" class="btn-check" name="pawnType" id="pawnTypeBank" value="BANK"
                                       ${selType == 'BANK' ? 'checked' : ''} required autocomplete="off">
                                <label class="btn btn-outline-primary px-4 py-2 d-flex align-items-center gap-2" for="pawnTypeBank">
                                    <i class="bi bi-bank"></i><span>Bank Pawn</span>
                                </label>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="mt-4 d-flex gap-2">
                    <button type="submit" class="btn btn-gold px-4">
                        <i class="bi bi-check-circle me-1"></i>${isEdit ? 'Save Changes' : 'Create Pawn Agreement'}
                    </button>
                    <a href="${pageContext.request.contextPath}/pawns" class="btn btn-outline-secondary">Cancel</a>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
    const allCustomers = [
        <c:forEach var="c" items="${customers}" varStatus="st">
        {
            id: ${c.id},
            code: "<c:out value='${c.customerCode}'/>",
            name: "<c:out value='${c.fullName}'/>",
            nic: "<c:out value='${c.nicNumber}'/>",
            phone: "<c:out value='${c.contactNumber}'/>"
        }${!st.last ? ',' : ''}
        </c:forEach>
    ];
    const preselectedCustomerId = '${preselectedCustomerId}';
    const shopRates = {
        <c:forEach var="entry" items="${shopSettings.pawnRatesMap}" varStatus="st">
        '${entry.key}': ${entry.value}${!st.last ? ',' : ''}
        </c:forEach>
    };
    const basePawn24k = ${not empty shopSettings.pawnRate24k ? shopSettings.pawnRate24k : 29500};
    const curPrefix = '${cur}';

    const hiddenCustId = document.getElementById('selectedCustomerId');
    const comboInput = document.getElementById('customerComboInput');
    const menuEl = document.getElementById('customerDropdownMenu');
    const noMatchEl = document.getElementById('noCustomerMatchHint');

    function renderCustomerMenu(query) {
        const q = (query || '').trim().toLowerCase();
        menuEl.innerHTML = '';
        const matches = allCustomers.filter(c =>
            !q || (c.code + ' ' + c.name + ' ' + c.nic + ' ' + c.phone).toLowerCase().includes(q)
        );
        matches.forEach(c => {
            const btn = document.createElement('button');
            btn.type = 'button';
            btn.className = 'list-group-item list-group-item-action py-2 small';
            btn.innerHTML = '<strong>' + c.code + '</strong> — ' + c.name + ' <span class="text-secondary">(' + c.nic + ' • ' + c.phone + ')</span>';
            btn.onclick = function () {
                selectCustomer(c);
            };
            menuEl.appendChild(btn);
        });

        if (q && matches.length === 0) {
            noMatchEl.classList.remove('d-none');
            menuEl.classList.add('d-none');
        } else {
            noMatchEl.classList.add('d-none');
            menuEl.classList.toggle('d-none', matches.length === 0);
        }
    }

    function openCustomerMenu() {
        renderCustomerMenu(comboInput.value);
    }

    function onCustomerSearchInput() {
        hiddenCustId.value = '';
        renderCustomerMenu(comboInput.value);
    }

    function selectCustomer(c) {
        hiddenCustId.value = c.id;
        comboInput.value = c.code + ' — ' + c.name + ' (' + c.nic + ')';
        menuEl.classList.add('d-none');
        noMatchEl.classList.add('d-none');
    }

    document.addEventListener('click', function (e) {
        if (!comboInput.contains(e.target) && !menuEl.contains(e.target)) {
            menuEl.classList.add('d-none');
        }
    });

    document.getElementById('pawnForm').addEventListener('submit', function (e) {
        if (!hiddenCustId.value) {
            e.preventDefault();
            alert('Please search and select a customer from the list (or click + Add It to create one).');
            comboInput.focus();
        }
    });

    function applyShopRate() {
        const typeEl = document.getElementById('goldType');
        if (!typeEl) return;
        const type = typeEl.value;
        if (shopRates[type] !== undefined) {
            document.getElementById('pricePerGram').value = shopRates[type];
        } else {
            const kn = parseFloat(type.replace('K', ''));
            if (!isNaN(kn) && kn > 0) {
                document.getElementById('pricePerGram').value = ((kn / 24) * basePawn24k).toFixed(2);
            }
        }
        recalcGoldVal();
    }

    function toggleCustomGoldModel() {
        const sel = document.getElementById('goldModelSelect');
        const wrap = document.getElementById('customGoldModelWrap');
        const inp = document.getElementById('customGoldModel');
        if (!sel || !wrap || !inp) return;
        const isOther = sel.value === 'Other';
        wrap.classList.toggle('d-none', !isOther);
        inp.required = isOther;
        if (isOther) inp.focus();
    }

    let loanManuallyEdited = false;
    document.getElementById('loanAmount').addEventListener('input', function () {
        loanManuallyEdited = true;
    });

    function recalcGoldVal() {
        const w = parseFloat(document.getElementById('goldWeight').value) || 0;
        const p = parseFloat(document.getElementById('pricePerGram').value) || 0;
        const val = (p / 8) * w;
        document.getElementById('goldValPreview').textContent =
            curPrefix + val.toLocaleString(undefined, { minimumFractionDigits: 2, maximumFractionDigits: 2 });
        if (!loanManuallyEdited && val > 0) {
            document.getElementById('loanAmount').value = val.toFixed(2);
        }
    }

    document.querySelectorAll('.calc-pawn-gold').forEach(el => el.addEventListener('input', recalcGoldVal));

    function calcDueDate() {
        const pDate = document.getElementById('pawnDate').value;
        const months = parseInt(document.getElementById('loanDurationMonths').value, 10) || 1;
        if (pDate && months > 0) {
            // Same day-of-month, N months later (e.g. 10-12-2026 + 1 month = 10-01-2027); clamp to month end.
            const parts = pDate.split('-').map(Number);
            const total = (parts[1] - 1) + months;
            const y = parts[0] + Math.floor(total / 12);
            const m = total % 12;
            const lastDay = new Date(y, m + 1, 0).getDate();
            const day = Math.min(parts[2], lastDay);
            const pad = n => String(n).padStart(2, '0');
            document.getElementById('dueDateDisplay').value = y + '-' + pad(m + 1) + '-' + pad(day);
        }
    }

    if (preselectedCustomerId) {
        const found = allCustomers.find(c => String(c.id) === String(preselectedCustomerId));
        if (found) {
            selectCustomer(found);
        }
    }
    toggleCustomGoldModel();
    recalcGoldVal();
    calcDueDate();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
