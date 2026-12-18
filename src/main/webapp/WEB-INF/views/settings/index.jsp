<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Settings" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />

<style>
    .settings-tabs { display: flex; flex-wrap: wrap; gap: 0.5rem; margin-bottom: 1.25rem; }
    .settings-tab-btn {
        display: inline-flex; align-items: center; gap: 0.45rem;
        padding: 0.55rem 1.05rem; border-radius: 999px; font-size: 0.85rem; font-weight: 600;
        border: 1px solid var(--border-strong); background: #fff; color: var(--ink);
        cursor: pointer; transition: background .15s, border-color .15s;
    }
    .settings-tab-btn:hover { background: rgba(130, 200, 229, .2); border-color: var(--sky); }
    .settings-tab-btn.active { background: var(--amber); border-color: var(--amber); color: #1f2a30; box-shadow: 0 2px 8px rgba(253, 184, 19, .35); }
    .settings-panel.d-none { display: none !important; }
    .shop-preview-banner {
        background: linear-gradient(135deg, #e3f4fc 0%, #bfe6f7 60%, #82C8E5 100%);
        border: 1px solid #6ab8db; border-radius: 16px; padding: 1.25rem 1.5rem;
    }
    .slab-rate-input { min-width: 92px; padding-left: 0.45rem !important; padding-right: 0.45rem !important; -moz-appearance: textfield; }
    .slab-rate-input::-webkit-outer-spin-button,
    .slab-rate-input::-webkit-inner-spin-button { -webkit-appearance: none; margin: 0; }
</style>

<!-- Main Settings Navigation Tabs -->
<div class="settings-tabs">
    <c:if test="${currentUser.admin}">
        <button type="button" class="settings-tab-btn active" data-stab="interest" onclick="openSettingsTab('interest')">
            <i class="bi bi-percent"></i><span>Interest Settings</span>
        </button>
    </c:if>
    <button type="button" class="settings-tab-btn ${!currentUser.admin ? 'active' : ''}" data-stab="profile" onclick="openSettingsTab('profile')">
        <i class="bi bi-person-circle"></i><span>Profile Settings</span>
    </button>
    <button type="button" class="settings-tab-btn" data-stab="karat" onclick="openSettingsTab('karat')">
        <i class="bi bi-gem"></i><span>Karat &amp; Price Settings</span>
    </button>
    <button type="button" class="settings-tab-btn" data-stab="shop" onclick="openSettingsTab('shop')">
        <i class="bi bi-shop"></i><span>Shop Details</span>
    </button>
    <c:if test="${currentUser.admin}">
        <button type="button" class="settings-tab-btn" data-stab="customer" onclick="openSettingsTab('customer')">
            <i class="bi bi-person-check"></i><span>Customer Settings</span>
        </button>
    </c:if>
</div>

<!-- ===================================================================== -->
<!-- TAB 1: INTEREST SETTINGS (Admin Only)                                 -->
<!-- ===================================================================== -->
<c:if test="${currentUser.admin}">
<div id="stab-interest" class="settings-panel">
    <div class="luxury-card p-4" data-sort-corner-added="1" style="border-top: 4px solid #82C8E5;">
        <form method="post" action="${pageContext.request.contextPath}/settings" id="settingsInterestForm">
            <input type="hidden" name="action" value="interest">
            <input type="hidden" name="useFirstMonthRule" value="1">
            <input type="hidden" name="roundingRule" value="${not empty interestConfig.roundingRule ? interestConfig.roundingRule : 'HALF_UP'}">
            <input type="hidden" name="amountRangesJson" id="ieAmountRangesJson" value="<c:out value='${interestConfig.amountRangesJson}'/>">
            <input type="hidden" name="slabRatesJson" id="ieSlabRatesJson" value="<c:out value='${interestConfig.slabRatesJson}'/>">

            <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
                <div>
                    <h5 class="font-luxury text-gold mb-0"><i class="bi bi-percent me-2"></i>Interest Engine</h5>
                    <small class="text-secondary">Select calculation type below. Every rate is editable and auto-saves.</small>
                </div>
                <div class="d-flex align-items-center gap-2">
                    <span id="ieSaveBadge" class="badge rounded-pill badge-completed d-none"><i class="bi bi-check-circle me-1"></i>Auto-saved</span>
                    <select class="form-select form-select-sm fw-semibold" id="ieSectionSelect" style="width: auto; min-width: 215px;" onchange="switchIeSection()">
                        <option value="non_overdue" selected>Non-Overdue Calculation</option>
                        <option value="overdue">Overdue Calculation</option>
                        <option value="ranges">Amount Range Rates</option>
                    </select>
                </div>
            </div>

            <!-- 1A. NON-OVERDUE PANEL -->
            <div id="iePanelNonOverdue">
                <div class="row g-2 mb-3">
                    <div class="col-sm-4 col-md-3">
                        <label class="form-label small fw-semibold">Interest Rate (% / Month) *</label>
                        <div class="input-group input-group-sm">
                            <input type="number" step="0.01" min="0.01" max="100" class="form-control fw-bold"
                                   name="defaultInterestRate" id="ieNonOverdueRate"
                                   value="${not empty interestConfig.defaultInterestRate ? interestConfig.defaultInterestRate : 2.00}"
                                   required oninput="onIeInput('no')">
                            <span class="input-group-text">%</span>
                        </div>
                    </div>
                    <div class="col-sm-4 col-md-3">
                        <label class="form-label small fw-semibold">1st Month (0–7 Days) *</label>
                        <div class="input-group input-group-sm">
                            <input type="number" step="0.01" min="0" max="100" class="form-control fw-bold"
                                   name="firstMonth7dRate" id="ieFirstMonth7dRate"
                                   value="${not empty interestConfig.firstMonth7dRate ? interestConfig.firstMonth7dRate : 1.00}"
                                   required oninput="onIeInput('no')">
                            <span class="input-group-text">%</span>
                        </div>
                    </div>
                </div>
                <div class="row g-3">
                    <div class="col-md-6">
                        <div class="p-3 rounded-3" style="background: #fdfbf0; border: 1px solid var(--border-subtle);">
                            <div class="d-flex justify-content-between align-items-center mb-2">
                                <span class="small fw-bold text-gold text-uppercase">1st Month Only</span>
                                <button type="button" class="btn btn-outline-gold btn-sm py-0 px-2" style="min-height:24px;font-size:.72rem;" onclick="resetIeSlabs('fm')" title="Reset 1st Month to Formula"><i class="bi bi-arrow-counterclockwise"></i></button>
                            </div>
                            <div class="table-responsive">
                                <table class="table table-sm table-luxury mb-0 align-middle" data-has-custom-sort="1" style="font-size:0.82rem;">
                                    <thead><tr><th>Days</th><th>Formula</th><th class="text-end" style="width:155px;">Rate (%)</th></tr></thead>
                                    <tbody>
                                        <tr><td><strong>0 – 7 Days</strong></td><td class="text-secondary">Fixed 1st Mo</td><td class="text-end"><div class="input-group input-group-sm"><input type="number" step="0.001" min="0" max="100" class="form-control form-control-sm text-end fw-bold text-gold slab-rate-input" id="ieFm1" oninput="onIeSlabEdit('fm',0,this.value)"><span class="input-group-text">%</span></div></td></tr>
                                        <tr><td><strong>8 – 14 Days</strong></td><td class="text-secondary">2/4 &times; Rate</td><td class="text-end"><div class="input-group input-group-sm"><input type="number" step="0.001" min="0" max="100" class="form-control form-control-sm text-end fw-bold text-gold slab-rate-input" id="ieFm2" oninput="onIeSlabEdit('fm',1,this.value)"><span class="input-group-text">%</span></div></td></tr>
                                        <tr><td><strong>15 – 21 Days</strong></td><td class="text-secondary">3/4 &times; Rate</td><td class="text-end"><div class="input-group input-group-sm"><input type="number" step="0.001" min="0" max="100" class="form-control form-control-sm text-end fw-bold text-gold slab-rate-input" id="ieFm3" oninput="onIeSlabEdit('fm',2,this.value)"><span class="input-group-text">%</span></div></td></tr>
                                        <tr><td><strong>22 – 30 Days</strong></td><td class="text-secondary">4/4 &times; Rate</td><td class="text-end"><div class="input-group input-group-sm"><input type="number" step="0.001" min="0" max="100" class="form-control form-control-sm text-end fw-bold text-gold slab-rate-input" id="ieFm4" oninput="onIeSlabEdit('fm',3,this.value)"><span class="input-group-text">%</span></div></td></tr>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="p-3 rounded-3" style="background: #f0f9ff; border: 1px solid #bae6fd;">
                            <div class="d-flex justify-content-between align-items-center mb-2">
                                <span class="small fw-bold text-uppercase" style="color: var(--sky-d);">2nd Month Onwards</span>
                                <button type="button" class="btn btn-outline-gold btn-sm py-0 px-2" style="min-height:24px;font-size:.72rem;" onclick="resetIeSlabs('sm')" title="Reset 2nd Month to Formula"><i class="bi bi-arrow-counterclockwise"></i></button>
                            </div>
                            <div class="table-responsive">
                                <table class="table table-sm table-luxury mb-0 align-middle" data-has-custom-sort="1" style="font-size:0.82rem;">
                                    <thead><tr><th>Days</th><th>Formula</th><th class="text-end" style="width:155px;">Rate (%)</th></tr></thead>
                                    <tbody>
                                        <tr><td><strong>0 – 7 Days</strong></td><td class="text-secondary">1/4 &times; Rate</td><td class="text-end"><div class="input-group input-group-sm"><input type="number" step="0.001" min="0" max="100" class="form-control form-control-sm text-end fw-bold text-gold slab-rate-input" id="ieSm1" oninput="onIeSlabEdit('sm',0,this.value)"><span class="input-group-text">%</span></div></td></tr>
                                        <tr><td><strong>8 – 14 Days</strong></td><td class="text-secondary">2/4 &times; Rate</td><td class="text-end"><div class="input-group input-group-sm"><input type="number" step="0.001" min="0" max="100" class="form-control form-control-sm text-end fw-bold text-gold slab-rate-input" id="ieSm2" oninput="onIeSlabEdit('sm',1,this.value)"><span class="input-group-text">%</span></div></td></tr>
                                        <tr><td><strong>15 – 21 Days</strong></td><td class="text-secondary">3/4 &times; Rate</td><td class="text-end"><div class="input-group input-group-sm"><input type="number" step="0.001" min="0" max="100" class="form-control form-control-sm text-end fw-bold text-gold slab-rate-input" id="ieSm3" oninput="onIeSlabEdit('sm',2,this.value)"><span class="input-group-text">%</span></div></td></tr>
                                        <tr><td><strong>22 – 30 Days</strong></td><td class="text-secondary">4/4 &times; Rate</td><td class="text-end"><div class="input-group input-group-sm"><input type="number" step="0.001" min="0" max="100" class="form-control form-control-sm text-end fw-bold text-gold slab-rate-input" id="ieSm4" oninput="onIeSlabEdit('sm',3,this.value)"><span class="input-group-text">%</span></div></td></tr>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- 1B. OVERDUE PANEL -->
            <div id="iePanelOverdue" class="d-none">
                <div class="row g-2 mb-3">
                    <div class="col-sm-4 col-md-3">
                        <label class="form-label small fw-semibold">Overdue Rate (% / Month) *</label>
                        <div class="input-group input-group-sm">
                            <input type="number" step="0.01" min="0" max="100" class="form-control fw-bold"
                                   name="lateFeeRate" id="ieOverdueRate"
                                   value="${not empty interestConfig.lateFeeRate ? interestConfig.lateFeeRate : 2.50}"
                                   required oninput="onIeInput('ov')">
                            <span class="input-group-text">%</span>
                        </div>
                    </div>
                    <div class="col-sm-4 col-md-3">
                        <label class="form-label small fw-semibold">Grace Period (Days) *</label>
                        <div class="input-group input-group-sm">
                            <input type="number" min="0" max="90" class="form-control"
                                   name="gracePeriodDays" id="ieGraceDays"
                                   value="${not empty interestConfig.gracePeriodDays ? interestConfig.gracePeriodDays : 0}"
                                   required oninput="scheduleIeAutoSave()">
                            <span class="input-group-text">Days</span>
                        </div>
                    </div>
                </div>
                <div class="p-3 rounded-3" style="background: #fff5f5; border: 1px solid #fecaca;">
                    <div class="d-flex justify-content-between align-items-center mb-2">
                        <span class="small fw-bold text-danger text-uppercase">Overdue Day Slabs</span>
                        <button type="button" class="btn btn-outline-danger btn-sm py-0 px-2" style="min-height:24px;font-size:.72rem;" onclick="resetIeSlabs('ov')" title="Reset Overdue to Formula"><i class="bi bi-arrow-counterclockwise"></i></button>
                    </div>
                    <div class="table-responsive">
                        <table class="table table-sm table-luxury mb-0 align-middle" data-has-custom-sort="1" style="font-size:0.82rem;">
                            <thead><tr><th>Days</th><th>Formula</th><th class="text-end" style="width:155px;">Rate (%)</th></tr></thead>
                            <tbody>
                                <tr><td><strong>0 – 7 Days</strong></td><td class="text-secondary">1/4 &times; Overdue Rate</td><td class="text-end"><div class="input-group input-group-sm"><input type="number" step="0.001" min="0" max="100" class="form-control form-control-sm text-end fw-bold text-danger slab-rate-input" id="ieOv1" oninput="onIeSlabEdit('ov',0,this.value)"><span class="input-group-text">%</span></div></td></tr>
                                <tr><td><strong>8 – 14 Days</strong></td><td class="text-secondary">2/4 &times; Overdue Rate</td><td class="text-end"><div class="input-group input-group-sm"><input type="number" step="0.001" min="0" max="100" class="form-control form-control-sm text-end fw-bold text-danger slab-rate-input" id="ieOv2" oninput="onIeSlabEdit('ov',1,this.value)"><span class="input-group-text">%</span></div></td></tr>
                                <tr><td><strong>15 – 21 Days</strong></td><td class="text-secondary">3/4 &times; Overdue Rate</td><td class="text-end"><div class="input-group input-group-sm"><input type="number" step="0.001" min="0" max="100" class="form-control form-control-sm text-end fw-bold text-danger slab-rate-input" id="ieOv3" oninput="onIeSlabEdit('ov',2,this.value)"><span class="input-group-text">%</span></div></td></tr>
                                <tr><td><strong>22 – 30 Days</strong></td><td class="text-secondary">4/4 &times; Overdue Rate</td><td class="text-end"><div class="input-group input-group-sm"><input type="number" step="0.001" min="0" max="100" class="form-control form-control-sm text-end fw-bold text-danger slab-rate-input" id="ieOv4" oninput="onIeSlabEdit('ov',3,this.value)"><span class="input-group-text">%</span></div></td></tr>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

            <!-- 1C. AMOUNT RANGE PANEL -->
            <div id="iePanelRanges" class="d-none">
                <div class="d-flex justify-content-between align-items-center mb-2">
                    <div class="small text-secondary">Optional: set interest rate by loan amount range (e.g. <strong>0 – 50,000 &rarr; 3%</strong>). Click <i class="bi bi-sliders"></i> on any range to edit its 1st Month &amp; 2nd Month+ day-slab rates directly.</div>
                    <button type="button" class="btn btn-gold btn-sm" onclick="ieAddRange()" title="Add Amount Range"><i class="bi bi-plus-lg"></i></button>
                </div>
                <div class="table-responsive">
                    <table class="table table-sm table-luxury align-middle mb-0" data-has-custom-sort="1">
                        <thead>
                            <tr>
                                <th>Min Amount (${settings.currencySymbol})</th>
                                <th>Max Amount (${settings.currencySymbol})</th>
                                <th>Interest Rate (%)</th>
                                <th>Auto Formula Preview</th>
                                <th class="text-end">Actions</th>
                            </tr>
                        </thead>
                        <tbody id="ieRangeBody"></tbody>
                    </table>
                </div>
                <div id="ieRangeEmpty" class="text-center text-secondary small py-2 d-none">
                    No ranges added yet. Click <strong>+</strong> to add a range.
                </div>
            </div>

            <div class="mt-4 pt-3 border-top d-flex align-items-center gap-3" style="border-color: var(--border-subtle) !important;">
                <button type="button" class="btn btn-gold px-4" onclick="saveInterestSettingsNow()">
                    <i class="bi bi-save me-1"></i>Save Interest Settings
                </button>
            </div>
        </form>
    </div>
</div>
</c:if>

<!-- ===================================================================== -->
<!-- TAB 2: PROFILE SETTINGS (Photo, Details & Password)                   -->
<!-- ===================================================================== -->
<div id="stab-profile" class="settings-panel ${currentUser.admin ? 'd-none' : ''}">
    <div class="row g-4">
        <div class="col-lg-7">
            <div class="luxury-card p-4 h-100">
                <h5 class="font-luxury text-gold mb-1"><i class="bi bi-person-circle me-2"></i>My Profile &amp; Account Details</h5>
                <p class="text-secondary small mb-3">Update your profile photo and account information (${currentUser.role}).</p>

                <form method="post" action="${pageContext.request.contextPath}/settings" enctype="multipart/form-data">
                    <input type="hidden" name="action" value="profile">
                    <div class="d-flex align-items-center gap-3 mb-4 p-3 rounded-3" style="background: #fdfbf0; border: 1px solid var(--border-subtle);">
                        <div id="profilePhotoPreviewWrap" class="rounded-circle overflow-hidden d-flex align-items-center justify-content-center flex-shrink-0"
                             style="width: 76px; height: 76px; background: #fff; border: 2px solid var(--amber);">
                            <c:choose>
                                <c:when test="${not empty currentUser.profilePhoto}">
                                    <img id="profilePhotoPreview" src="${currentUser.profilePhoto}" alt="Profile" style="width:100%;height:100%;object-fit:cover;">
                                </c:when>
                                <c:otherwise>
                                    <i id="profilePhotoIcon" class="bi bi-person-fill text-gold" style="font-size: 2.2rem;"></i>
                                    <img id="profilePhotoPreview" src="" alt="Profile" class="d-none" style="width:100%;height:100%;object-fit:cover;">
                                </c:otherwise>
                            </c:choose>
                        </div>
                        <div class="flex-grow-1">
                            <label class="form-label small fw-semibold mb-1">Profile Photo (JPG, PNG, WEBP — max 2MB)</label>
                            <input type="file" class="form-control form-control-sm" name="profilePhoto" id="profilePhotoInput"
                                   accept="image/jpeg,image/png,image/webp" onchange="previewProfilePhoto(this)">
                            <c:if test="${not empty currentUser.profilePhoto}">
                                <div class="form-check mt-1">
                                    <input class="form-check-input" type="checkbox" name="removePhoto" value="1" id="removePhotoCheck">
                                    <label class="form-check-label small text-danger" for="removePhotoCheck">Remove current photo</label>
                                </div>
                            </c:if>
                        </div>
                    </div>

                    <div class="row g-3 mb-4">
                        <div class="col-md-6">
                            <label class="form-label small fw-semibold">Full Name *</label>
                            <input type="text" class="form-control" name="fullName"
                                   value="<c:out value='${currentUser.fullName}'/>" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label small fw-semibold">Username *</label>
                            <input type="text" class="form-control" name="username"
                                   value="<c:out value='${currentUser.username}'/>" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label small fw-semibold">Email</label>
                            <input type="email" class="form-control" name="email"
                                   value="<c:out value='${currentUser.email}'/>">
                        </div>
                        <div class="col-md-6">
                            <label class="form-label small fw-semibold">Phone</label>
                            <input type="text" class="form-control" name="phone"
                                   value="<c:out value='${currentUser.phone}'/>">
                        </div>
                    </div>
                    <button type="submit" class="btn btn-gold px-4">
                        <i class="bi bi-check2-circle me-1"></i>Save Profile
                    </button>
                </form>
            </div>
        </div>

        <div class="col-lg-5">
            <div class="luxury-card p-4 h-100">
                <h5 class="font-luxury text-gold mb-1"><i class="bi bi-shield-lock me-2"></i>Account Security</h5>
                <p class="text-secondary small mb-4">Update your login password for <strong><c:out value="${currentUser.fullName}" /></strong>.</p>

                <form method="post" action="${pageContext.request.contextPath}/settings">
                    <input type="hidden" name="action" value="password">
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Current Password *</label>
                        <input type="password" class="form-control" name="currentPassword" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">New Password *</label>
                        <input type="password" class="form-control" name="newPassword" minlength="6" required>
                    </div>
                    <div class="mb-4">
                        <label class="form-label small fw-semibold">Confirm New Password *</label>
                        <input type="password" class="form-control" name="confirmPassword" minlength="6" required>
                    </div>
                    <button type="submit" class="btn btn-gold px-4">
                        <i class="bi bi-key me-1"></i>Update Password
                    </button>
                </form>
            </div>
        </div>
    </div>
</div>

<!-- ===================================================================== -->
<!-- SHARED FORM FOR TAB 3 (KARAT & PRICE) AND TAB 4 (SHOP DETAILS)        -->
<!-- ===================================================================== -->
<c:choose>
    <c:when test="${currentUser.admin}">
        <form method="post" action="${pageContext.request.contextPath}/settings" id="shopSettingsForm">
            <input type="hidden" name="action" value="shop">

            <!-- TAB 3: KARAT & PRICE SETTINGS -->
            <div id="stab-karat" class="settings-panel d-none">
                <div class="row g-4">
                    <div class="col-lg-6">
                        <div class="luxury-card p-4 h-100" style="border-top: 4px solid #FDB813;">
                            <div class="d-flex justify-content-between align-items-center mb-2">
                                <div>
                                    <h5 class="font-luxury text-gold mb-0"><i class="bi bi-shop me-2"></i>Shop Daily Gold Rates</h5>
                                    <small class="text-secondary">Shown in header &amp; used for jewellery valuations.</small>
                                </div>
                                <span class="shop-auto-badge badge rounded-pill badge-completed d-none"><i class="bi bi-check-circle me-1"></i>Saved</span>
                            </div>
                            <div class="row g-3 mt-1">
                                <div class="col-md-4">
                                    <label class="form-label small fw-semibold">24K Rate *</label>
                                    <input type="number" step="0.01" min="0.01" class="form-control fw-bold" name="rate24k" id="rate24k"
                                           value="${settings.rate24k}" required oninput="autoCalcGoldRates()">
                                </div>
                                <div class="col-md-4">
                                    <label class="form-label small fw-semibold">22K Rate *</label>
                                    <input type="number" step="0.01" min="0.01" class="form-control" name="rate22k" id="rate22k"
                                           value="${settings.rate22k}" required>
                                </div>
                                <div class="col-md-4">
                                    <label class="form-label small fw-semibold">18K Rate *</label>
                                    <input type="number" step="0.01" min="0.01" class="form-control" name="rate18k" id="rate18k"
                                           value="${settings.rate18k}" required>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="col-lg-6">
                        <div class="luxury-card p-4 h-100" style="border-top: 4px solid #82C8E5;">
                            <div class="d-flex justify-content-between align-items-center mb-2">
                                <div>
                                    <h5 class="font-luxury text-gold mb-0"><i class="bi bi-gem me-2"></i>Pawn Broking Gold Rates</h5>
                                    <small class="text-secondary">Used exclusively in the Pawn Broking section.</small>
                                </div>
                                <span class="shop-auto-badge badge rounded-pill badge-completed d-none"><i class="bi bi-check-circle me-1"></i>Saved</span>
                            </div>
                            <div class="row g-3 mt-1">
                                <div class="col-md-4">
                                    <label class="form-label small fw-semibold">Pawn 24K Rate *</label>
                                    <input type="number" step="0.01" min="0.01" class="form-control fw-bold" name="pawnRate24k" id="pawnRate24k"
                                           value="${settings.pawnRate24k}" required oninput="autoCalcPawnRates()">
                                </div>
                                <div class="col-md-4">
                                    <label class="form-label small fw-semibold">Pawn 22K Rate *</label>
                                    <input type="number" step="0.01" min="0.01" class="form-control" name="pawnRate22k" id="pawnRate22k"
                                           value="${settings.pawnRate22k}" required>
                                </div>
                                <div class="col-md-4">
                                    <label class="form-label small fw-semibold">Pawn 18K Rate *</label>
                                    <input type="number" step="0.01" min="0.01" class="form-control" name="pawnRate18k" id="pawnRate18k"
                                           value="${settings.pawnRate18k}" required>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="col-12">
                        <div class="luxury-card p-4" data-sort-corner-added="1">
                            <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
                                <div>
                                    <h5 class="font-luxury text-gold mb-0"><i class="bi bi-sliders me-2"></i>Custom Karat Options</h5>
                                    <small class="text-secondary">Add extra karats (e.g. 21, 20, 16). Rate = <strong>(Karat / 24) &times; 24K Rate</strong>.</small>
                                </div>
                                <div class="input-group" style="max-width: 220px;">
                                    <input type="number" step="0.5" min="1" max="23.9" class="form-control form-control-sm" id="newKaratVal" placeholder="Karat (e.g. 21)">
                                    <span class="input-group-text">K</span>
                                    <button type="button" class="btn btn-gold btn-sm" onclick="addCustomKarat()" title="Add Karat"><i class="bi bi-plus-lg"></i></button>
                                </div>
                            </div>
                            <input type="hidden" name="customKarats" id="customKaratsInput" value="<c:out value='${settings.customKarats}'/>">
                            <div id="customKaratListWrap"></div>
                        </div>
                    </div>

                    <div class="col-12">
                        <div class="d-flex align-items-center gap-3">
                            <button type="button" class="btn btn-gold px-4" onclick="saveShopSettingsNow()">
                                <i class="bi bi-save me-1"></i>Save Karat &amp; Price Settings
                            </button>
                            <span class="shop-auto-badge badge rounded-pill badge-completed d-none"><i class="bi bi-check-circle me-1"></i>Saved</span>
                        </div>
                    </div>
                </div>
            </div>

            <!-- TAB 4: SHOP DETAILS REDESIGN -->
            <div id="stab-shop" class="settings-panel d-none">
                <div class="row g-4">
                    <div class="col-12">
                        <div class="shop-preview-banner d-flex flex-wrap justify-content-between align-items-center gap-3">
                            <div>
                                <div class="small text-uppercase fw-semibold" style="color: #1d4e66; letter-spacing: .05em;">Live Shop Identity Preview</div>
                                <h3 class="font-luxury mb-0" style="color: #0f3a4f;" id="shopPreviewName"><c:out value="${not empty settings.shopName ? settings.shopName : 'Abir Jewels'}" /></h3>
                                <div class="small" style="color: #23536b;" id="shopPreviewTagline"><c:out value="${not empty settings.shopTagline ? settings.shopTagline : 'Jewellery Suite'}" /></div>
                            </div>
                            <div class="text-md-end small" style="color: #1d4e66;">
                                <div><i class="bi bi-geo-alt me-1"></i><span id="shopPreviewAddress"><c:out value="${not empty settings.shopAddress ? settings.shopAddress : '—'}" /></span></div>
                                <div><i class="bi bi-telephone me-1"></i><span id="shopPreviewPhone"><c:out value="${not empty settings.shopPhone ? settings.shopPhone : '—'}" /></span> &bull; <i class="bi bi-envelope me-1"></i><span id="shopPreviewEmail"><c:out value="${not empty settings.shopEmail ? settings.shopEmail : '—'}" /></span></div>
                            </div>
                        </div>
                    </div>

                    <div class="col-12">
                        <div class="luxury-card p-4">
                            <div class="d-flex justify-content-between align-items-center mb-3">
                                <div>
                                    <h5 class="font-luxury text-gold mb-0"><i class="bi bi-building me-2"></i>Shop Information</h5>
                                    <small class="text-secondary">Updates sidebar title, receipts, and printable pawn tickets automatically.</small>
                                </div>
                                <span class="shop-auto-badge badge rounded-pill badge-completed d-none"><i class="bi bi-check-circle me-1"></i>Saved</span>
                            </div>
                            <div class="row g-3">
                                <div class="col-md-5">
                                    <label class="form-label small fw-semibold">Shop Name *</label>
                                    <input type="text" class="form-control" name="shopName" id="shopNameInput"
                                           value="<c:out value='${settings.shopName}'/>" required oninput="updateShopPreview()">
                                </div>
                                <div class="col-md-5">
                                    <label class="form-label small fw-semibold">Tagline</label>
                                    <input type="text" class="form-control" name="shopTagline" id="shopTaglineInput"
                                           value="<c:out value='${settings.shopTagline}'/>" oninput="updateShopPreview()">
                                </div>
                                <div class="col-md-2">
                                    <label class="form-label small fw-semibold">Currency *</label>
                                    <input type="text" class="form-control" name="currencySymbol"
                                           value="<c:out value='${settings.currencySymbol}'/>" required>
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label small fw-semibold">Address</label>
                                    <input type="text" class="form-control" name="shopAddress" id="shopAddressInput"
                                           value="<c:out value='${settings.shopAddress}'/>" oninput="updateShopPreview()">
                                </div>
                                <div class="col-md-3">
                                    <label class="form-label small fw-semibold">Phone</label>
                                    <input type="text" class="form-control" name="shopPhone" id="shopPhoneInput"
                                           value="<c:out value='${settings.shopPhone}'/>" oninput="updateShopPreview()">
                                </div>
                                <div class="col-md-3">
                                    <label class="form-label small fw-semibold">Email</label>
                                    <input type="email" class="form-control" name="shopEmail" id="shopEmailInput"
                                           value="<c:out value='${settings.shopEmail}'/>" oninput="updateShopPreview()">
                                </div>
                            </div>
                            <div class="mt-4 d-flex align-items-center gap-3">
                                <button type="button" class="btn btn-gold px-4" onclick="saveShopSettingsNow()">
                                    <i class="bi bi-save me-1"></i>Save Shop Details
                                </button>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- TAB 5: CUSTOMER REGISTRATION REQUIREMENTS -->
            <div id="stab-customer" class="settings-panel d-none">
                <div class="luxury-card p-4" style="max-width: 720px; border-top: 4px solid #82C8E5;">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <div>
                            <h5 class="font-luxury text-gold mb-0"><i class="bi bi-person-check me-2"></i>Customer Form Requirements</h5>
                            <small class="text-secondary">Choose which fields must be filled when registering or editing a customer.</small>
                        </div>
                        <span class="shop-auto-badge badge rounded-pill badge-completed d-none"><i class="bi bi-check-circle me-1"></i>Saved</span>
                    </div>

                    <input type="hidden" name="requireNic" id="requireNicHidden" value="${settings.requireNic ? '1' : '0'}">
                    <input type="hidden" name="requirePhone" id="requirePhoneHidden" value="${settings.requirePhone ? '1' : '0'}">
                    <input type="hidden" name="requireAddress" id="requireAddressHidden" value="${settings.requireAddress ? '1' : '0'}">

                    <div class="d-flex flex-column gap-3 mt-3">
                        <div class="d-flex justify-content-between align-items-center p-3 rounded-3" style="background: #fdfbf7; border: 1px solid var(--border-subtle);">
                            <div>
                                <div class="fw-semibold">NIC Number Must Be Required</div>
                                <div class="small text-secondary">Require a valid NIC number (digits only, optional V/v at end).</div>
                            </div>
                            <div class="form-check form-switch m-0">
                                <input class="form-check-input" type="checkbox" role="switch" id="swRequireNic"
                                       style="width: 2.8rem; height: 1.45rem; cursor: pointer;"
                                       ${settings.requireNic ? 'checked' : ''}
                                       onchange="toggleCustomerReq('requireNicHidden', this.checked)">
                            </div>
                        </div>

                        <div class="d-flex justify-content-between align-items-center p-3 rounded-3" style="background: #fdfbf7; border: 1px solid var(--border-subtle);">
                            <div>
                                <div class="fw-semibold">Phone Number Must Be Required</div>
                                <div class="small text-secondary">Require a valid Sri Lankan (+94) contact number.</div>
                            </div>
                            <div class="form-check form-switch m-0">
                                <input class="form-check-input" type="checkbox" role="switch" id="swRequirePhone"
                                       style="width: 2.8rem; height: 1.45rem; cursor: pointer;"
                                       ${settings.requirePhone ? 'checked' : ''}
                                       onchange="toggleCustomerReq('requirePhoneHidden', this.checked)">
                            </div>
                        </div>

                        <div class="d-flex justify-content-between align-items-center p-3 rounded-3" style="background: #fdfbf7; border: 1px solid var(--border-subtle);">
                            <div>
                                <div class="fw-semibold">Home Address Must Be Required</div>
                                <div class="small text-secondary">Require the customer's residential street address.</div>
                            </div>
                            <div class="form-check form-switch m-0">
                                <input class="form-check-input" type="checkbox" role="switch" id="swRequireAddress"
                                       style="width: 2.8rem; height: 1.45rem; cursor: pointer;"
                                       ${settings.requireAddress ? 'checked' : ''}
                                       onchange="toggleCustomerReq('requireAddressHidden', this.checked)">
                            </div>
                        </div>
                    </div>

                    <div class="mt-4 d-flex align-items-center gap-3">
                        <button type="button" class="btn btn-gold px-4" onclick="saveShopSettingsNow()">
                            <i class="bi bi-save me-1"></i>Save Customer Settings
                        </button>
                    </div>
                </div>
            </div>
        </form>
    </c:when>
    <c:otherwise>
        <!-- Read-only Karat & Prices for Staff -->
        <div id="stab-karat" class="settings-panel d-none">
            <div class="luxury-card p-4">
                <div class="alert border-0 small mb-3" style="background: #faf4e1; color: var(--gold-dark);">
                    <i class="bi bi-lock me-1"></i>Only administrators can modify gold rates and karats.
                </div>
                <div class="row g-3">
                    <c:forEach var="entry" items="${settings.shopRatesMap}">
                        <div class="col-6 col-md-4"><small class="text-secondary d-block">Shop ${entry.key} Rate</small><strong class="text-gold">${settings.currencySymbol}${entry.value}</strong></div>
                    </c:forEach>
                    <c:forEach var="entry" items="${settings.pawnRatesMap}">
                        <div class="col-6 col-md-4"><small class="text-secondary d-block">Pawn ${entry.key} Rate</small><strong class="text-gold">${settings.currencySymbol}${entry.value}</strong></div>
                    </c:forEach>
                </div>
            </div>
        </div>
        <!-- Read-only Shop Details for Staff -->
        <div id="stab-shop" class="settings-panel d-none">
            <div class="luxury-card p-4">
                <div class="row g-3">
                    <div class="col-md-6"><small class="text-secondary d-block">Shop Name</small><strong><c:out value="${settings.shopName}" /></strong></div>
                    <div class="col-md-6"><small class="text-secondary d-block">Phone</small><strong><c:out value="${settings.shopPhone}" /></strong></div>
                    <div class="col-md-6"><small class="text-secondary d-block">Address</small><strong><c:out value="${settings.shopAddress}" /></strong></div>
                    <div class="col-md-6"><small class="text-secondary d-block">Email</small><strong><c:out value="${settings.shopEmail}" /></strong></div>
                </div>
            </div>
        </div>
    </c:otherwise>
</c:choose>

<script>
    function openSettingsTab(tab) {
        document.querySelectorAll('.settings-panel').forEach(p => p.classList.add('d-none'));
        document.querySelectorAll('.settings-tab-btn').forEach(b => b.classList.toggle('active', b.dataset.stab === tab));
        const target = document.getElementById('stab-' + tab);
        if (target) target.classList.remove('d-none');
        try { sessionStorage.setItem('activeSettingsTab', tab); } catch (e) {}
    }

    (function restoreSettingsTab() {
        let saved = null;
        try { saved = sessionStorage.getItem('activeSettingsTab'); } catch (e) {}
        if (saved && document.getElementById('stab-' + saved)) {
            openSettingsTab(saved);
        }
    })();

    function previewProfilePhoto(input) {
        if (!input.files || !input.files[0]) return;
        const reader = new FileReader();
        reader.onload = function (e) {
            const img = document.getElementById('profilePhotoPreview');
            const icon = document.getElementById('profilePhotoIcon');
            if (img) { img.src = e.target.result; img.classList.remove('d-none'); }
            if (icon) icon.classList.add('d-none');
        };
        reader.readAsDataURL(input.files[0]);
    }

    function updateShopPreview() {
        const sn = document.getElementById('shopNameInput')?.value?.trim() || 'Abir Jewels';
        const st = document.getElementById('shopTaglineInput')?.value?.trim() || 'Jewellery Suite';
        const sa = document.getElementById('shopAddressInput')?.value?.trim() || '—';
        const sp = document.getElementById('shopPhoneInput')?.value?.trim() || '—';
        const se = document.getElementById('shopEmailInput')?.value?.trim() || '—';
        if (document.getElementById('shopPreviewName')) document.getElementById('shopPreviewName').textContent = sn;
        if (document.getElementById('shopPreviewTagline')) document.getElementById('shopPreviewTagline').textContent = st;
        if (document.getElementById('shopPreviewAddress')) document.getElementById('shopPreviewAddress').textContent = sa;
        if (document.getElementById('shopPreviewPhone')) document.getElementById('shopPreviewPhone').textContent = sp;
        if (document.getElementById('shopPreviewEmail')) document.getElementById('shopPreviewEmail').textContent = se;
    }

    const curSym = '${settings.currencySymbol}';
    let customKarats = ('<c:out value="${settings.customKarats}"/>' || '')
        .split(/[,\s]+/).map(s => s.replace(/K$/i, '').trim()).filter(Boolean);

    function syncCustomKarats() {
        const inp = document.getElementById('customKaratsInput');
        if (inp) inp.value = customKarats.join(',');
        const wrap = document.getElementById('customKaratListWrap');
        if (!wrap) return;
        if (!customKarats.length) {
            wrap.innerHTML = '<div class="small text-secondary">No extra karats added yet (standard 24K, 22K, 18K active).</div>';
            return;
        }
        const shop24 = parseFloat(document.getElementById('rate24k').value) || 0;
        const pawn24 = parseFloat(document.getElementById('pawnRate24k').value) || 0;
        let html = '<div class="table-responsive"><table class="table table-sm table-luxury mb-0" data-has-custom-sort="1"><thead><tr><th>Karat</th><th>Formula</th><th class="text-end">Shop Rate</th><th class="text-end">Pawn Rate</th><th class="text-end">Remove</th></tr></thead><tbody>';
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
        if (!customKarats.includes(norm)) customKarats.push(norm);
        inp.value = '';
        syncCustomKarats();
        scheduleShopAutoSave();
    }

    function removeCustomKarat(k) {
        customKarats = customKarats.filter(x => x !== k);
        syncCustomKarats();
        scheduleShopAutoSave();
    }

    let shopSaveTimer = null;
    function setShopSaveBadge(state, msg) {
        document.querySelectorAll('.shop-auto-badge').forEach(b => {
            b.classList.remove('d-none', 'badge-completed', 'badge-gold', 'badge-overdue');
            if (state === 'saving') {
                b.classList.add('badge-gold');
                b.innerHTML = '<i class="bi bi-arrow-repeat me-1"></i>Saving...';
            } else if (state === 'saved') {
                b.classList.add('badge-completed');
                b.innerHTML = '<i class="bi bi-check-circle me-1"></i>Auto-saved';
            } else {
                b.classList.add('badge-overdue');
                b.innerHTML = '<i class="bi bi-exclamation-triangle me-1"></i>' + (msg || 'Error');
            }
        });
    }

    function updateHeaderGoldRates(form) {
        const cur = (form.querySelector('input[name="currencySymbol"]')?.value || '${settings.currencySymbol}' || 'LKR ').trim() + ' ';
        const fmtHdr = v => {
            const n = parseFloat(v);
            return isNaN(n) ? null : cur + Math.round(n).toLocaleString();
        };
        const h24 = document.getElementById('hdrRate24k');
        const h22 = document.getElementById('hdrRate22k');
        const h18 = document.getElementById('hdrRate18k');
        const v24 = fmtHdr(document.getElementById('rate24k')?.value);
        const v22 = fmtHdr(document.getElementById('rate22k')?.value);
        const v18 = fmtHdr(document.getElementById('rate18k')?.value);
        if (h24 && v24) h24.textContent = v24;
        if (h22 && v22) h22.textContent = v22;
        if (h18 && v18) h18.textContent = v18;
    }

    function executeShopSave() {
        const form = document.getElementById('shopSettingsForm');
        if (!form) return;
        setShopSaveBadge('saving');
        const body = new URLSearchParams();
        new FormData(form).forEach(function (v, k) { body.append(k, v); });
        fetch(form.getAttribute('action'), {
            method: 'POST',
            headers: { 'X-Requested-With': 'XMLHttpRequest', 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
            body: body.toString()
        })
        .then(r => r.json())
        .then(d => {
            setShopSaveBadge(d.ok ? 'saved' : 'error', d.error);
            if (d.ok) {
                updateHeaderGoldRates(form);
                const sn = form.querySelector('input[name="shopName"]');
                const st = form.querySelector('input[name="shopTagline"]');
                const bt = document.querySelector('.sidebar .brand-title');
                const bs = document.querySelector('.sidebar .brand-subtitle');
                if (sn && bt && sn.value.trim()) bt.textContent = sn.value.trim();
                if (st && bs) bs.textContent = st.value.trim() || 'Jewellery Suite';
            }
        })
        .catch(() => setShopSaveBadge('error', 'Save failed'));
    }

    function toggleCustomerReq(hiddenId, checked) {
        const el = document.getElementById(hiddenId);
        if (el) el.value = checked ? '1' : '0';
        scheduleShopAutoSave();
    }

    function saveShopSettingsNow() {
        clearTimeout(shopSaveTimer);
        executeShopSave();
    }

    function scheduleShopAutoSave() {
        const form = document.getElementById('shopSettingsForm');
        if (!form) return;
        setShopSaveBadge('saving');
        clearTimeout(shopSaveTimer);
        shopSaveTimer = setTimeout(executeShopSave, 500);
    }

    function autoCalcGoldRates() {
        const r24 = parseFloat(document.getElementById('rate24k').value);
        if (!isNaN(r24) && r24 > 0) {
            document.getElementById('rate22k').value = (r24 * (22 / 24)).toFixed(2);
            document.getElementById('rate18k').value = (r24 * (18 / 24)).toFixed(2);
        }
        syncCustomKarats();
        scheduleShopAutoSave();
    }

    function autoCalcPawnRates() {
        const r24 = parseFloat(document.getElementById('pawnRate24k').value);
        if (!isNaN(r24) && r24 > 0) {
            document.getElementById('pawnRate22k').value = (r24 * (22 / 24)).toFixed(2);
            document.getElementById('pawnRate18k').value = (r24 * (18 / 24)).toFixed(2);
        }
        syncCustomKarats();
        scheduleShopAutoSave();
    }

    if (document.getElementById('shopSettingsForm')) {
        document.getElementById('shopSettingsForm').querySelectorAll('input:not(#newKaratVal)').forEach(function (inp) {
            inp.addEventListener('change', scheduleShopAutoSave);
            if (inp.type === 'number') inp.addEventListener('input', scheduleShopAutoSave);
        });
    }

    if (document.getElementById('customKaratListWrap')) {
        document.getElementById('newKaratVal').addEventListener('keydown', function (e) {
            if (e.key === 'Enter') { e.preventDefault(); addCustomKarat(); }
        });
        syncCustomKarats();
    }

    // ---------- Settings Interest Engine ----------
    function switchIeSection() {
        const v = document.getElementById('ieSectionSelect').value;
        document.getElementById('iePanelNonOverdue').classList.toggle('d-none', v !== 'non_overdue');
        document.getElementById('iePanelOverdue').classList.toggle('d-none', v !== 'overdue');
        document.getElementById('iePanelRanges').classList.toggle('d-none', v !== 'ranges');
    }

    function fmtIeNum(v) { return Number(Number(v || 0).toFixed(4)); }

    let ieSlabs = { fm: null, sm: null, ov: null };
    try {
        const rawS = document.getElementById('ieSlabRatesJson')?.value;
        if (rawS && rawS.trim()) {
            const p = JSON.parse(rawS);
            ieSlabs = { fm: p.fm || null, sm: p.sm || null, ov: p.ov || null };
        }
    } catch (e) {}

    function defaultSlabsFor(which) {
        const r = parseFloat(document.getElementById('ieNonOverdueRate')?.value) || 0;
        const fm7 = parseFloat(document.getElementById('ieFirstMonth7dRate')?.value) || 0;
        const ov = parseFloat(document.getElementById('ieOverdueRate')?.value) || 0;
        if (which === 'fm') return [fmtIeNum(fm7), fmtIeNum(r * 0.50), fmtIeNum(r * 0.75), fmtIeNum(r)];
        if (which === 'sm') return [fmtIeNum(r * 0.25), fmtIeNum(r * 0.50), fmtIeNum(r * 0.75), fmtIeNum(r)];
        return [fmtIeNum(ov * 0.25), fmtIeNum(ov * 0.50), fmtIeNum(ov * 0.75), fmtIeNum(ov)];
    }

    function syncIeSlabsHidden() {
        const inp = document.getElementById('ieSlabRatesJson');
        if (!inp) return;
        const obj = {};
        if (ieSlabs.fm) obj.fm = ieSlabs.fm;
        if (ieSlabs.sm) obj.sm = ieSlabs.sm;
        if (ieSlabs.ov) obj.ov = ieSlabs.ov;
        inp.value = Object.keys(obj).length ? JSON.stringify(obj) : '';
    }

    function renderIeSlabs() {
        if (!document.getElementById('ieFm1')) return;
        const fm = ieSlabs.fm || defaultSlabsFor('fm');
        const sm = ieSlabs.sm || defaultSlabsFor('sm');
        const ov = ieSlabs.ov || defaultSlabsFor('ov');
        for (let i = 0; i < 4; i++) {
            document.getElementById('ieFm' + (i + 1)).value = fm[i];
            document.getElementById('ieSm' + (i + 1)).value = sm[i];
            document.getElementById('ieOv' + (i + 1)).value = ov[i];
        }
    }

    function onIeSlabEdit(which, idx, val) {
        if (!ieSlabs[which]) ieSlabs[which] = defaultSlabsFor(which);
        const num = parseFloat(val);
        ieSlabs[which][idx] = isNaN(num) ? 0 : num;
        if (which === 'fm' && idx === 0 && !isNaN(num)) {
            document.getElementById('ieFirstMonth7dRate').value = num;
        }
        syncIeSlabsHidden();
        scheduleIeAutoSave();
    }

    function resetIeSlabs(which) {
        ieSlabs[which] = null;
        renderIeSlabs();
        syncIeSlabsHidden();
        scheduleIeAutoSave();
    }

    let ieRanges = [];
    try {
        const raw = document.getElementById('ieAmountRangesJson')?.value;
        if (raw && raw.trim()) ieRanges = JSON.parse(raw);
    } catch (e) { ieRanges = []; }

    function syncIeRangesHidden() {
        const inp = document.getElementById('ieAmountRangesJson');
        if (!inp) return;
        const clean = ieRanges
            .filter(x => x && x.rate !== null && x.rate !== '' && Number(x.rate) > 0)
            .map(x => {
                const item = {
                    min: x.min === null || x.min === '' ? 0 : Number(x.min),
                    max: x.max === null || x.max === '' ? null : Number(x.max),
                    rate: Number(x.rate)
                };
                if (Array.isArray(x.fm) && x.fm.length === 4) item.fm = x.fm.map(Number);
                if (Array.isArray(x.sm) && x.sm.length === 4) item.sm = x.sm.map(Number);
                return item;
            });
        inp.value = clean.length ? JSON.stringify(clean) : '';
    }

    function defaultRangeSlabs(rateNum, which) {
        const fm7 = parseFloat(document.getElementById('ieFirstMonth7dRate')?.value) || 1;
        if (which === 'fm') return [fmtIeNum(fm7), fmtIeNum(rateNum * 0.5), fmtIeNum(rateNum * 0.75), fmtIeNum(rateNum)];
        return [fmtIeNum(rateNum * 0.25), fmtIeNum(rateNum * 0.5), fmtIeNum(rateNum * 0.75), fmtIeNum(rateNum)];
    }

    function rangePreviewHtml(r) {
        const rateNum = parseFloat(r.rate) || 0;
        if (rateNum <= 0) return '<span class="text-secondary small">—</span>';
        const fm = (Array.isArray(r.fm) && r.fm.length === 4) ? r.fm : defaultRangeSlabs(rateNum, 'fm');
        const sm = (Array.isArray(r.sm) && r.sm.length === 4) ? r.sm : defaultRangeSlabs(rateNum, 'sm');
        return '<div style="font-size:.73rem;line-height:1.35;">'
            + '<div><span class="fw-semibold text-gold">1st Mo:</span> ' + fm.map(v => fmtIeNum(v) + '%').join(' / ') + '</div>'
            + '<div class="text-secondary"><span class="fw-semibold" style="color:var(--sky-d);">2nd Mo+:</span> ' + sm.map(v => fmtIeNum(v) + '%').join(' / ') + '</div>'
            + '</div>';
    }

    function renderIeRanges() {
        const tbody = document.getElementById('ieRangeBody');
        const empty = document.getElementById('ieRangeEmpty');
        if (!tbody) return;
        tbody.innerHTML = '';
        if (!ieRanges.length) {
            empty.classList.remove('d-none');
            return;
        }
        empty.classList.add('d-none');
        const dayLabels = ['0–7d', '8–14d', '15–21d', '22–30d'];
        ieRanges.forEach(function (r, idx) {
            const rateNum = parseFloat(r.rate) || 0;
            const fm = (Array.isArray(r.fm) && r.fm.length === 4) ? r.fm : defaultRangeSlabs(rateNum, 'fm');
            const sm = (Array.isArray(r.sm) && r.sm.length === 4) ? r.sm : defaultRangeSlabs(rateNum, 'sm');
            const tr = document.createElement('tr');
            tr.innerHTML =
                '<td><input type="number" step="0.01" min="0" class="form-control form-control-sm" value="' + (r.min ?? 0) + '" oninput="ieUpdateRange(' + idx + ',\'min\',this.value)" placeholder="0"></td>'
                + '<td><input type="number" step="0.01" min="0" class="form-control form-control-sm" value="' + (r.max ?? '') + '" oninput="ieUpdateRange(' + idx + ',\'max\',this.value)" placeholder="e.g. 50000"></td>'
                + '<td><div class="input-group input-group-sm"><input type="number" step="0.01" min="0.01" max="100" class="form-control fw-semibold" value="' + (r.rate ?? '') + '" oninput="ieUpdateRange(' + idx + ',\'rate\',this.value)" placeholder="2.00"><span class="input-group-text">%</span></div></td>'
                + '<td id="ieRangePrev_' + idx + '">' + rangePreviewHtml(r) + '</td>'
                + '<td class="text-end text-nowrap">'
                +   '<button type="button" class="btn btn-outline-gold btn-sm py-0 px-2 me-1" style="min-height:28px;" onclick="toggleIeRangeSlabs(' + idx + ')" title="Edit 1st Mo &amp; 2nd Mo+ slab rates"><i class="bi bi-sliders"></i></button>'
                +   '<button type="button" class="btn btn-outline-danger btn-sm py-0 px-2" style="min-height:28px;" onclick="ieRemoveRange(' + idx + ')" title="Remove"><i class="bi bi-trash"></i></button>'
                + '</td>';
            tbody.appendChild(tr);

            const trEdit = document.createElement('tr');
            trEdit.id = 'ieRangeEditRow_' + idx;
            trEdit.className = r._open ? '' : 'd-none';
            const makeInputs = (which, arr, accent) => dayLabels.map((lbl, i) =>
                '<div class="col-6 col-sm-3">'
                + '<label class="form-label mb-1" style="font-size:.7rem;color:#6b7280;">' + lbl + '</label>'
                + '<div class="input-group input-group-sm">'
                + '<input type="number" step="0.001" min="0" max="100" class="form-control form-control-sm text-end fw-bold slab-rate-input ' + accent + '" '
                + 'id="ieR_' + idx + '_' + which + '_' + i + '" value="' + fmtIeNum(arr[i]) + '" '
                + 'oninput="ieUpdateRangeSlab(' + idx + ',\'' + which + '\',' + i + ',this.value)">'
                + '<span class="input-group-text">%</span></div></div>'
            ).join('');
            trEdit.innerHTML =
                '<td colspan="5" class="p-2" style="background:#fdfbf0;">'
                + '<div class="row g-2">'
                +   '<div class="col-lg-6">'
                +     '<div class="p-2 rounded-3" style="background:#fff;border:1px solid var(--border-subtle);">'
                +       '<div class="d-flex justify-content-between align-items-center mb-1">'
                +         '<span class="small fw-bold text-gold">1ST MONTH ONLY (EDITABLE)</span>'
                +         '<button type="button" class="btn btn-outline-gold btn-sm py-0 px-2" style="min-height:22px;font-size:.7rem;" onclick="ieResetRangeSlabs(' + idx + ',\'fm\')" title="Reset 1st Mo to Formula"><i class="bi bi-arrow-counterclockwise"></i></button>'
                +       '</div>'
                +       '<div class="row g-2">' + makeInputs('fm', fm, 'text-gold') + '</div>'
                +     '</div>'
                +   '</div>'
                +   '<div class="col-lg-6">'
                +     '<div class="p-2 rounded-3" style="background:#fff;border:1px solid #cde8f6;">'
                +       '<div class="d-flex justify-content-between align-items-center mb-1">'
                +         '<span class="small fw-bold" style="color:var(--sky-d);">2ND MONTH ONWARDS (EDITABLE)</span>'
                +         '<button type="button" class="btn btn-outline-gold btn-sm py-0 px-2" style="min-height:22px;font-size:.7rem;" onclick="ieResetRangeSlabs(' + idx + ',\'sm\')" title="Reset 2nd Mo+ to Formula"><i class="bi bi-arrow-counterclockwise"></i></button>'
                +       '</div>'
                +       '<div class="row g-2">' + makeInputs('sm', sm, 'text-gold') + '</div>'
                +     '</div>'
                +   '</div>'
                + '</div></td>';
            tbody.appendChild(trEdit);
        });
    }

    function toggleIeRangeSlabs(idx) {
        if (!ieRanges[idx]) return;
        ieRanges[idx]._open = !ieRanges[idx]._open;
        const row = document.getElementById('ieRangeEditRow_' + idx);
        if (row) row.classList.toggle('d-none', !ieRanges[idx]._open);
    }

    function ieUpdateRangeSlab(idx, which, slabIdx, val) {
        const r = ieRanges[idx];
        if (!r) return;
        const rateNum = parseFloat(r.rate) || 0;
        if (!Array.isArray(r[which]) || r[which].length !== 4) {
            r[which] = defaultRangeSlabs(rateNum, which);
        }
        const num = parseFloat(val);
        r[which][slabIdx] = isNaN(num) ? 0 : num;
        const prev = document.getElementById('ieRangePrev_' + idx);
        if (prev) prev.innerHTML = rangePreviewHtml(r);
        scheduleIeAutoSave();
    }

    function ieResetRangeSlabs(idx, which) {
        const r = ieRanges[idx];
        if (!r) return;
        r[which] = null;
        const arr = defaultRangeSlabs(parseFloat(r.rate) || 0, which);
        for (let i = 0; i < 4; i++) {
            const el = document.getElementById('ieR_' + idx + '_' + which + '_' + i);
            if (el) el.value = arr[i];
        }
        const prev = document.getElementById('ieRangePrev_' + idx);
        if (prev) prev.innerHTML = rangePreviewHtml(r);
        scheduleIeAutoSave();
    }

    function ieAddRange() {
        const defRate = parseFloat(document.getElementById('ieNonOverdueRate')?.value) || 2.00;
        const lastMax = ieRanges.length && ieRanges[ieRanges.length - 1].max ? Number(ieRanges[ieRanges.length - 1].max) + 1 : 0;
        ieRanges.push({ min: lastMax, max: lastMax === 0 ? 50000 : '', rate: defRate, fm: null, sm: null, _open: true });
        renderIeRanges();
        scheduleIeAutoSave();
    }

    function ieUpdateRange(idx, key, val) {
        if (!ieRanges[idx]) return;
        ieRanges[idx][key] = val === '' ? null : Number(val);
        if (key === 'rate') {
            ieRanges[idx].fm = null;
            ieRanges[idx].sm = null;
            const rateNum = parseFloat(val) || 0;
            ['fm', 'sm'].forEach(w => {
                const arr = defaultRangeSlabs(rateNum, w);
                for (let i = 0; i < 4; i++) {
                    const el = document.getElementById('ieR_' + idx + '_' + w + '_' + i);
                    if (el) el.value = arr[i];
                }
            });
            const prev = document.getElementById('ieRangePrev_' + idx);
            if (prev) prev.innerHTML = rangePreviewHtml(ieRanges[idx]);
        }
        scheduleIeAutoSave();
    }

    function ieRemoveRange(idx) {
        ieRanges.splice(idx, 1);
        renderIeRanges();
        scheduleIeAutoSave();
    }

    let ieSaveTimer = null;
    function setIeBadge(state, msg) {
        const b = document.getElementById('ieSaveBadge');
        if (!b) return;
        b.classList.remove('d-none', 'badge-completed', 'badge-gold', 'badge-overdue');
        if (state === 'saving') {
            b.classList.add('badge-gold');
            b.innerHTML = '<i class="bi bi-arrow-repeat me-1"></i>Saving...';
        } else if (state === 'saved') {
            b.classList.add('badge-completed');
            b.innerHTML = '<i class="bi bi-check-circle me-1"></i>Auto-saved';
        } else {
            b.classList.add('badge-overdue');
            b.innerHTML = '<i class="bi bi-exclamation-triangle me-1"></i>' + (msg || 'Error');
        }
    }

    function executeIeSave() {
        const form = document.getElementById('settingsInterestForm');
        if (!form) return;
        syncIeRangesHidden();
        syncIeSlabsHidden();
        setIeBadge('saving');
        const body = new URLSearchParams();
        new FormData(form).forEach(function (v, k) { body.append(k, v); });
        fetch(form.getAttribute('action'), {
            method: 'POST',
            headers: { 'X-Requested-With': 'XMLHttpRequest', 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
            body: body.toString()
        })
        .then(r => r.json())
        .then(d => setIeBadge(d.ok ? 'saved' : 'error', d.error))
        .catch(() => setIeBadge('error', 'Save failed'));
    }

    function saveInterestSettingsNow() {
        clearTimeout(ieSaveTimer);
        executeIeSave();
    }

    function scheduleIeAutoSave() {
        const form = document.getElementById('settingsInterestForm');
        if (!form) return;
        syncIeRangesHidden();
        syncIeSlabsHidden();
        setIeBadge('saving');
        clearTimeout(ieSaveTimer);
        ieSaveTimer = setTimeout(executeIeSave, 450);
    }

    function onIeInput(which) {
        if (which === 'ov') {
            ieSlabs.ov = null;
        } else {
            ieSlabs.fm = null;
            ieSlabs.sm = null;
        }
        renderIeSlabs();
        syncIeSlabsHidden();
        scheduleIeAutoSave();
    }

    if (document.getElementById('settingsInterestForm')) {
        renderIeSlabs();
        renderIeRanges();
    }
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
