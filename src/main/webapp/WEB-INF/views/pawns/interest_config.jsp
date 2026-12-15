<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Interest Calculation Engine" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />

<div class="d-flex justify-content-between align-items-center mb-4">
    <div>
        <h4 class="font-luxury text-gold mb-1">Configurable Interest Calculation Engine</h4>
        <p class="text-secondary small mb-0">Applies to new pawn agreements. Existing pawn agreements always preserve their original snapshotted rates and terms.</p>
    </div>
</div>

<div class="row g-4">
    <div class="col-lg-8">
        <div class="luxury-card p-4">
            <form method="post" action="${pageContext.request.contextPath}/interest-config">
                <div class="row g-3">
                    <div class="col-md-4">
                        <label class="form-label">Default Interest Rate (%) *</label>
                        <input type="number" step="0.01" min="0.01" max="100" class="form-control" name="defaultInterestRate"
                               value="${config.defaultInterestRate}" required>
                    </div>

                    <div class="col-md-4">
                        <label class="form-label">Interest Rate Type *</label>
                        <select class="form-select" name="interestRateType" required>
                            <option value="MONTHLY" ${config.interestRateType == 'MONTHLY' ? 'selected' : ''}>MONTHLY</option>
                            <option value="ANNUAL" ${config.interestRateType == 'ANNUAL' ? 'selected' : ''}>ANNUAL</option>
                        </select>
                    </div>

                    <div class="col-md-4">
                        <label class="form-label">Calculation Method *</label>
                        <select class="form-select" name="calculationMethod" required>
                            <option value="SIMPLE" ${config.calculationMethod == 'SIMPLE' ? 'selected' : ''}>SIMPLE INTEREST</option>
                            <option value="COMPOUND" ${config.calculationMethod == 'COMPOUND' ? 'selected' : ''}>COMPOUND INTEREST</option>
                        </select>
                    </div>

                    <div class="col-md-4">
                        <label class="form-label">Day-Count Convention *</label>
                        <select class="form-select" name="dayCountConvention" required>
                            <option value="COMPLETE_MONTHS" ${config.dayCountConvention == 'COMPLETE_MONTHS' ? 'selected' : ''}>COMPLETE_MONTHS</option>
                            <option value="ACTUAL_30" ${config.dayCountConvention == 'ACTUAL_30' ? 'selected' : ''}>ACTUAL_30 (Daily / 30)</option>
                            <option value="ACTUAL_365" ${config.dayCountConvention == 'ACTUAL_365' ? 'selected' : ''}>ACTUAL_365 (Daily / 365)</option>
                        </select>
                    </div>

                    <div class="col-md-4">
                        <label class="form-label">Rounding Rule *</label>
                        <select class="form-select" name="roundingRule" required>
                            <option value="HALF_UP" ${config.roundingRule == 'HALF_UP' ? 'selected' : ''}>HALF_UP</option>
                            <option value="CEILING" ${config.roundingRule == 'CEILING' ? 'selected' : ''}>CEILING</option>
                            <option value="FLOOR" ${config.roundingRule == 'FLOOR' ? 'selected' : ''}>FLOOR</option>
                        </select>
                    </div>

                    <div class="col-md-4">
                        <label class="form-label">Min Interest Period (Months) *</label>
                        <input type="number" min="0" max="12" class="form-control" name="minInterestMonths"
                               value="${config.minInterestMonths}" required>
                    </div>

                    <div class="col-md-6">
                        <label class="form-label">Grace Period After Due Date (Days) *</label>
                        <input type="number" min="0" max="90" class="form-control" name="gracePeriodDays"
                               value="${config.gracePeriodDays}" required>
                    </div>

                    <div class="col-md-6">
                        <label class="form-label">Late Payment Fee Rate (% / Month) *</label>
                        <input type="number" step="0.01" min="0" max="50" class="form-control" name="lateFeeRate"
                               value="${config.lateFeeRate}" required>
                    </div>
                </div>

                <div class="mt-4">
                    <button type="submit" class="btn btn-gold px-4">
                        <i class="bi bi-save me-1"></i>Save Interest Configuration
                    </button>
                </div>
            </form>
        </div>
    </div>

    <div class="col-lg-4">
        <div class="luxury-card p-4 h-100">
            <h6 class="font-luxury text-gold mb-3">Illustrative Example</h6>
            <div class="small text-secondary">
                <p class="mb-2"><strong>Principal:</strong> Rs. 100,000<br>
                <strong>Monthly Rate:</strong> 2% (Simple, Complete Months)<br>
                <strong>Pawn Date:</strong> 01 January → <strong>Redemption:</strong> 01 April (3 Months)</p>
                <div class="p-3 rounded-3" style="background: #faf4e1; border: 1px solid #e6d298;">
                    <div>Interest = 100,000 × 0.02 × 3 = <strong>Rs. 6,000</strong></div>
                    <div class="mt-1">Total Redemption = <strong>Rs. 106,000</strong></div>
                </div>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
