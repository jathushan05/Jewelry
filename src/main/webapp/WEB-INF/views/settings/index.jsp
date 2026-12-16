<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Settings" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />

<div class="row g-4">
    <c:if test="${currentUser.admin}">
        <div class="col-12">
            <div class="luxury-card p-4 d-flex flex-wrap justify-content-between align-items-center gap-3">
                <div>
                    <h5 class="font-luxury text-gold mb-1"><i class="bi bi-percent me-2"></i>Interest Engine</h5>
                    <p class="text-secondary small mb-0">Set the interest rules for pawn agreements.</p>
                </div>
                <a href="${pageContext.request.contextPath}/interest-config" class="btn btn-gold">Open Interest Engine</a>
            </div>
        </div>
    </c:if>
    <div class="col-lg-5">
        <div class="luxury-card p-4 h-100">
            <h5 class="font-luxury text-gold mb-1"><i class="bi bi-shield-lock me-2"></i>Account Security</h5>
            <p class="text-secondary small mb-4">Signed in as <strong>${currentUser.fullName}</strong> (${currentUser.role}).</p>

            <form method="post" action="${pageContext.request.contextPath}/settings">
                <input type="hidden" name="action" value="password">
                <div class="mb-3">
                    <label class="form-label">Current Password *</label>
                    <input type="password" class="form-control" name="currentPassword" required>
                </div>
                <div class="mb-3">
                    <label class="form-label">New Password *</label>
                    <input type="password" class="form-control" name="newPassword" minlength="6" required>
                </div>
                <div class="mb-4">
                    <label class="form-label">Confirm New Password *</label>
                    <input type="password" class="form-control" name="confirmPassword" minlength="6" required>
                </div>
                <button type="submit" class="btn btn-gold">
                    <i class="bi bi-key me-1"></i>Update Password
                </button>
            </form>
        </div>
    </div>

    <div class="col-lg-7">
        <div class="luxury-card p-4 h-100">
            <h5 class="font-luxury text-gold mb-1"><i class="bi bi-shop me-2"></i>Shop Profile &amp; Daily Gold Rates</h5>
            <p class="text-secondary small mb-4">Used on receipts, exports, and default valuation rates.</p>

            <c:choose>
                <c:when test="${currentUser.admin}">
                    <form method="post" action="${pageContext.request.contextPath}/settings">
                        <input type="hidden" name="action" value="shop">
                        <div class="row g-3">
                            <div class="col-md-6">
                                <label class="form-label">Shop Name *</label>
                                <input type="text" class="form-control" name="shopName"
                                       value="<c:out value='${settings.shopName}'/>" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Currency Symbol *</label>
                                <input type="text" class="form-control" name="currencySymbol"
                                       value="<c:out value='${settings.currencySymbol}'/>" required>
                            </div>
                            <div class="col-12">
                                <label class="form-label">Tagline</label>
                                <input type="text" class="form-control" name="shopTagline"
                                       value="<c:out value='${settings.shopTagline}'/>">
                            </div>
                            <div class="col-12">
                                <label class="form-label">Address</label>
                                <input type="text" class="form-control" name="shopAddress"
                                       value="<c:out value='${settings.shopAddress}'/>">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Phone</label>
                                <input type="text" class="form-control" name="shopPhone"
                                       value="<c:out value='${settings.shopPhone}'/>">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Email</label>
                                <input type="email" class="form-control" name="shopEmail"
                                       value="<c:out value='${settings.shopEmail}'/>">
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">24K Rate *</label>
                                <input type="number" step="0.01" min="0.01" class="form-control" name="rate24k" id="rate24k"
                                       value="${settings.rate24k}" required oninput="autoCalcGoldRates()">
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">22K Rate *</label>
                                <input type="number" step="0.01" min="0.01" class="form-control" name="rate22k" id="rate22k"
                                       value="${settings.rate22k}" required>
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">18K Rate *</label>
                                <input type="number" step="0.01" min="0.01" class="form-control" name="rate18k" id="rate18k"
                                       value="${settings.rate18k}" required>
                            </div>
                            <div class="col-12">
                                <hr class="my-1">
                                <h6 class="text-gold mb-0 mt-2"><i class="bi bi-gem me-1"></i>Pawn Broking Gold Rates</h6>
                                <small class="text-secondary">Used only in the Pawn Broking section (separate from the shop rates above).</small>
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">Pawn 24K Rate *</label>
                                <input type="number" step="0.01" min="0.01" class="form-control" name="pawnRate24k" id="pawnRate24k"
                                       value="${settings.pawnRate24k}" required oninput="autoCalcPawnRates()">
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">Pawn 22K Rate *</label>
                                <input type="number" step="0.01" min="0.01" class="form-control" name="pawnRate22k" id="pawnRate22k"
                                       value="${settings.pawnRate22k}" required>
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">Pawn 18K Rate *</label>
                                <input type="number" step="0.01" min="0.01" class="form-control" name="pawnRate18k" id="pawnRate18k"
                                       value="${settings.pawnRate18k}" required>
                            </div>

                            <div class="col-12">
                                <hr class="my-1">
                                <h6 class="text-gold mb-0 mt-2"><i class="bi bi-sliders me-1"></i>Custom Karat Options</h6>
                                <small class="text-secondary">Add any extra karats (e.g. 21, 20, 19, 16, 14). Rate is auto-calculated as <strong>(Karat / 24) &times; 24K Rate</strong>.</small>
                            </div>
                            <div class="col-12">
                                <input type="hidden" name="customKarats" id="customKaratsInput" value="<c:out value='${settings.customKarats}'/>">
                                <div class="input-group" style="max-width: 340px;">
                                    <input type="number" step="0.5" min="1" max="23.9" class="form-control" id="newKaratVal" placeholder="Enter Karat (e.g. 21)">
                                    <span class="input-group-text">K</span>
                                    <button type="button" class="btn btn-gold" onclick="addCustomKarat()"><i class="bi bi-plus-lg me-1"></i>Add Karat</button>
                                </div>
                                <div id="customKaratListWrap" class="mt-3"></div>
                            </div>
                        </div>
                        <div class="mt-4">
                            <button type="submit" class="btn btn-gold px-4">
                                <i class="bi bi-save me-1"></i>Save Shop Configuration
                            </button>
                        </div>
                    </form>
                </c:when>
                <c:otherwise>
                    <div class="alert border-0 small" style="background: #faf4e1; color: var(--gold-dark);">
                        <i class="bi bi-lock me-1"></i>Only administrators can modify shop details and gold rates.
                    </div>
                    <div class="row g-3 mt-2">
                        <div class="col-md-6"><small class="text-secondary d-block">Shop Name</small><strong>${settings.shopName}</strong></div>
                        <div class="col-md-6"><small class="text-secondary d-block">Phone</small><strong>${settings.shopPhone}</strong></div>
                        <c:forEach var="entry" items="${settings.shopRatesMap}">
                            <div class="col-md-4"><small class="text-secondary d-block">Shop ${entry.key} Rate</small><strong class="text-gold">${settings.currencySymbol}${entry.value}</strong></div>
                        </c:forEach>
                        <c:forEach var="entry" items="${settings.pawnRatesMap}">
                            <div class="col-md-4"><small class="text-secondary d-block">Pawn ${entry.key} Rate</small><strong class="text-gold">${settings.currencySymbol}${entry.value}</strong></div>
                        </c:forEach>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</div>

<script>
    const curSym = '${settings.currencySymbol}';
    let customKarats = ('<c:out value="${settings.customKarats}"/>' || '')
        .split(/[,\s]+/).map(s => s.replace(/K$/i, '').trim()).filter(Boolean);

    function syncCustomKarats() {
        document.getElementById('customKaratsInput').value = customKarats.join(',');
        const wrap = document.getElementById('customKaratListWrap');
        if (!wrap) return;
        if (!customKarats.length) {
            wrap.innerHTML = '<div class="small text-secondary">No extra karats added yet (standard 24K, 22K, 18K active).</div>';
            return;
        }
        const shop24 = parseFloat(document.getElementById('rate24k').value) || 0;
        const pawn24 = parseFloat(document.getElementById('pawnRate24k').value) || 0;
        let html = '<div class="table-responsive"><table class="table table-sm table-luxury mb-0"><thead><tr><th>Karat</th><th>Formula</th><th class="text-end">Shop Rate</th><th class="text-end">Pawn Rate</th><th class="text-end">Remove</th></tr></thead><tbody>';
        customKarats.slice().sort((a, b) => parseFloat(b) - parseFloat(a)).forEach(k => {
            const kn = parseFloat(k);
            const sRate = ((kn / 24) * shop24).toFixed(2);
            const pRate = ((kn / 24) * pawn24).toFixed(2);
            html += '<tr><td><span class="badge badge-gold">' + k + 'K</span></td>'
                + '<td class="small text-secondary">(' + k + ' / 24) &times; 24K</td>'
                + '<td class="text-end fw-semibold">' + curSym + Number(sRate).toLocaleString(undefined, {minimumFractionDigits:2}) + '</td>'
                + '<td class="text-end fw-semibold text-gold">' + curSym + Number(pRate).toLocaleString(undefined, {minimumFractionDigits:2}) + '</td>'
                + '<td class="text-end"><button type="button" class="btn btn-outline-danger btn-sm py-0 px-2" style="min-height:26px;" onclick="removeCustomKarat(\'' + k + '\')"><i class="bi bi-x-lg"></i></button></td></tr>';
        });
        html += '</tbody></table></div>';
        wrap.innerHTML = html;
    }

    function addCustomKarat() {
        const inp = document.getElementById('newKaratVal');
        const val = parseFloat(inp.value);
        if (isNaN(val) || val <= 0 || val >= 24) {
            alert('Please enter a karat value between 1 and 23.9 (24K is already built-in).');
            return;
        }
        const norm = String(Number(val.toFixed(2)));
        if (['24', '22', '18'].includes(norm)) {
            alert(norm + 'K is already available as a standard karat.');
            inp.value = '';
            return;
        }
        if (!customKarats.includes(norm)) {
            customKarats.push(norm);
        }
        inp.value = '';
        syncCustomKarats();
    }

    function removeCustomKarat(k) {
        customKarats = customKarats.filter(x => x !== k);
        syncCustomKarats();
    }

    function autoCalcGoldRates() {
        const r24 = parseFloat(document.getElementById('rate24k').value);
        if (!isNaN(r24) && r24 > 0) {
            document.getElementById('rate22k').value = (r24 * (22 / 24)).toFixed(2);
            document.getElementById('rate18k').value = (r24 * (18 / 24)).toFixed(2);
        }
        syncCustomKarats();
    }

    function autoCalcPawnRates() {
        const r24 = parseFloat(document.getElementById('pawnRate24k').value);
        if (!isNaN(r24) && r24 > 0) {
            document.getElementById('pawnRate22k').value = (r24 * (22 / 24)).toFixed(2);
            document.getElementById('pawnRate18k').value = (r24 * (18 / 24)).toFixed(2);
        }
        syncCustomKarats();
    }

    if (document.getElementById('customKaratListWrap')) {
        document.getElementById('newKaratVal').addEventListener('keydown', function (e) {
            if (e.key === 'Enter') { e.preventDefault(); addCustomKarat(); }
        });
        syncCustomKarats();
    }
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
