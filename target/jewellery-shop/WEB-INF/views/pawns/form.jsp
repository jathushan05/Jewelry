<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="isEdit" value="${not empty pawn and pawn.id > 0}" />
<c:set var="pageTitle" value="${isEdit ? 'Edit Pawn Agreement' : 'New Pawn Agreement'}" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />
<c:set var="cur" value="${not empty shopSettings.currencySymbol ? shopSettings.currencySymbol : 'LKR '}" />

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
    <div class="col-lg-8">
        <div class="luxury-card p-4">
            <form method="post" action="${pageContext.request.contextPath}/pawns" id="pawnForm">
                <input type="hidden" name="action" value="${isEdit ? 'update' : 'create'}">
                <c:if test="${isEdit}">
                    <input type="hidden" name="id" value="${pawn.id}">
                </c:if>
                <input type="hidden" name="customerId" id="selectedCustomerId" value="${preselectedCustomerId}" required>

                <div class="row g-3">
                    <div class="col-md-4">
                        <label class="form-label">Pawn Type *</label>
                        <c:set var="selType" value="${isEdit ? pawn.pawnType : (not empty param.pawnType ? param.pawnType : '')}" />
                        <select class="form-select" name="pawnType" id="pawnType" required>
                            <option value="" ${empty selType ? 'selected' : ''} disabled>Select Pawn Type</option>
                            <option value="BANK" ${selType == 'BANK' ? 'selected' : ''}>Bank Pawn</option>
                            <option value="SHOP" ${selType == 'SHOP' ? 'selected' : ''}>Shop Pawn</option>
                        </select>
                        <div class="form-text">Bank Pawn: pawned at a bank for money. Shop Pawn: customer pawns at our shop.</div>
                    </div>

                    <div class="col-md-4">
                        <label class="form-label">Pawn ID (Ticket #) *</label>
                        <input type="text" class="form-control fw-semibold" name="pawnTicketNumber"
                               value="<c:out value='${isEdit ? pawn.pawnTicketNumber : param.pawnTicketNumber}'/>"
                               placeholder="e.g. 2001" required>
                    </div>

                    <div class="col-md-4 position-relative">
                        <label class="form-label">Customer *</label>
                        <div class="input-group">
                            <span class="input-group-text bg-light"><i class="bi bi-search text-gold"></i></span>
                            <input type="text" class="form-control" id="customerComboInput"
                                   placeholder="Search by Name, NIC, Phone, or Code..."
                                   autocomplete="off"
                                   onfocus="openCustomerMenu()" oninput="onCustomerSearchInput()">
                            <a href="${pageContext.request.contextPath}/customers?action=new&returnTo=pawn"
                               class="btn btn-gold" title="Add New Customer">
                                <i class="bi bi-plus-lg"></i> Add It
                            </a>
                        </div>
                        <div id="customerDropdownMenu" class="list-group shadow-lg position-absolute w-100 d-none"
                             style="z-index: 1050; max-height: 230px; overflow-y: auto; top: 100%; left: 0; border: 1px solid var(--border-strong);">
                        </div>
                        <div class="form-text text-danger d-none" id="noCustomerMatchHint">
                            No matching customer found. Click <strong>+ Add It</strong> to register a new customer.
                        </div>
                    </div>

                    <!-- Inline New Pledged Gold Item Details (Create only) -->
                    <c:if test="${!isEdit}">
                    <div class="col-12 mt-2">
                        <div class="p-3 rounded-3" style="background: #fdfbf7; border: 1px solid var(--border-subtle);">
                            <div class="small fw-bold text-gold text-uppercase mb-3">
                                <i class="bi bi-gem me-1"></i>New Pledged Gold Item Details
                            </div>
                            <div class="row g-3">
                                <div class="col-md-3">
                                    <label class="form-label">Gold Type *</label>
                                    <select class="form-select" name="goldType" id="goldType" required onchange="applyShopRate()">
                                        <option value="22K" ${param.goldType == '22K' || empty param.goldType ? 'selected' : ''}>22K</option>
                                        <option value="24K" ${param.goldType == '24K' ? 'selected' : ''}>24K</option>
                                        <option value="18K" ${param.goldType == '18K' ? 'selected' : ''}>18K</option>
                                    </select>
                                </div>

                                <div class="col-md-3">
                                    <label class="form-label">Gold Model *</label>
                                    <select class="form-select" name="goldModel" required>
                                        <c:forEach var="mdl" items="${['Ring','Necklace','Bracelet','Chain','Bangle','Earring','Other']}">
                                            <option value="${mdl}" ${param.goldModel == mdl ? 'selected' : ''}>${mdl}</option>
                                        </c:forEach>
                                    </select>
                                </div>

                                <div class="col-md-3">
                                    <label class="form-label">Weight (grams) *</label>
                                    <input type="number" step="0.001" min="0.001" class="form-control calc-pawn-gold"
                                           name="goldWeight" id="goldWeight" value="<c:out value='${param.goldWeight}'/>"
                                           placeholder="0.000" required>
                                </div>

                                <div class="col-md-3">
                                    <label class="form-label">Price / 8g *</label>
                                    <input type="number" step="0.01" min="0.01" class="form-control calc-pawn-gold"
                                           name="pricePerGram" id="pricePerGram"
                                           value="${not empty param.pricePerGram ? param.pricePerGram : shopSettings.pawnRate22k}" required>
                                </div>

                                <div class="col-md-8">
                                    <label class="form-label">Gold Description / Notes</label>
                                    <input type="text" class="form-control" name="goldNotes" value="<c:out value='${param.goldNotes}'/>"
                                           placeholder="Optional description or hallmark details">
                                </div>

                                <div class="col-md-4">
                                    <label class="form-label">Gold Valuation (Auto)</label>
                                    <div class="form-control fw-bold text-gold d-flex align-items-center" id="goldValPreview"
                                         style="background: #faf4e1; border-color: var(--border-strong);">
                                        ${cur}0.00
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                    </c:if>

                    <div class="col-md-3">
                        <label class="form-label">Loan Amount *</label>
                        <input type="number" step="0.01" min="0.01" class="form-control" name="loanAmount" id="loanAmount"
                               value="<c:out value='${isEdit ? pawn.loanAmount : param.loanAmount}'/>" required placeholder="0.00">
                    </div>

                    <div class="col-md-3">
                        <label class="form-label">Pawn Date *</label>
                        <input type="date" class="form-control" name="pawnDate" id="pawnDate"
                               value="${isEdit ? pawn.pawnDate : (not empty param.pawnDate ? param.pawnDate : today)}" required onchange="calcDueDate()">
                    </div>

                    <div class="col-md-3">
                        <label class="form-label">Duration (Months) *</label>
                        <input type="number" min="1" max="60" class="form-control" name="loanDurationMonths" id="loanDurationMonths"
                               value="${isEdit ? pawn.loanDurationMonths : (not empty param.loanDurationMonths ? param.loanDurationMonths : 6)}" required oninput="calcDueDate()">
                    </div>

                    <div class="col-md-3">
                        <label class="form-label">Due Date (Auto)</label>
                        <input type="date" class="form-control" id="dueDateDisplay" readonly style="background: #faf4e1;">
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

    <div class="col-lg-4">
        <div class="luxury-card p-4 h-100">
            <h6 class="font-luxury text-gold mb-3"><i class="bi bi-percent me-2"></i>Applicable Interest Terms</h6>
            <div class="small text-secondary mb-3">These configured terms will be permanently snapshotted onto this agreement.</div>
            <div class="d-flex justify-content-between py-2 border-bottom" style="border-color: var(--border-subtle) !important;">
                <span class="text-secondary small">Interest Rate</span>
                <span class="fw-bold text-gold">${interestConfig.defaultInterestRate}% (${interestConfig.interestRateType})</span>
            </div>
            <div class="d-flex justify-content-between py-2 border-bottom" style="border-color: var(--border-subtle) !important;">
                <span class="text-secondary small">Method</span>
                <span class="fw-semibold">${interestConfig.calculationMethod}</span>
            </div>
            <div class="d-flex justify-content-between py-2 border-bottom" style="border-color: var(--border-subtle) !important;">
                <span class="text-secondary small">Day-Count</span>
                <span>${interestConfig.dayCountConvention}</span>
            </div>
            <div class="d-flex justify-content-between py-2 border-bottom" style="border-color: var(--border-subtle) !important;">
                <span class="text-secondary small">Min Interest Period</span>
                <span>${interestConfig.minInterestMonths} Month(s)</span>
            </div>
            <div class="d-flex justify-content-between py-2 border-bottom" style="border-color: var(--border-subtle) !important;">
                <span class="text-secondary small">Grace Period</span>
                <span>${interestConfig.gracePeriodDays} Days</span>
            </div>
            <div class="d-flex justify-content-between py-2">
                <span class="text-secondary small">Late Fee Rate</span>
                <span>${interestConfig.lateFeeRate}% / mo</span>
            </div>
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
        '24K': ${not empty shopSettings.pawnRate24k ? shopSettings.pawnRate24k : 29500},
        '22K': ${not empty shopSettings.pawnRate22k ? shopSettings.pawnRate22k : 27100},
        '18K': ${not empty shopSettings.pawnRate18k ? shopSettings.pawnRate18k : 22200}
    };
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
        const type = document.getElementById('goldType').value;
        document.getElementById('pricePerGram').value = shopRates[type] || '';
        recalcGoldVal();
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
            const d = new Date(pDate + 'T00:00:00');
            d.setMonth(d.getMonth() + months);
            document.getElementById('dueDateDisplay').value = d.toISOString().split('T')[0];
        }
    }

    if (preselectedCustomerId) {
        const found = allCustomers.find(c => String(c.id) === String(preselectedCustomerId));
        if (found) {
            selectCustomer(found);
        }
    }
    recalcGoldVal();
    calcDueDate();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
