<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Pawn Ticket" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />
<c:set var="cur" value="${not empty shopSettings.currencySymbol ? shopSettings.currencySymbol : 'LKR '}" />

<div class="d-flex justify-content-between align-items-center mb-4 no-print">
    <div>
        <h4 class="font-luxury text-gold mb-1">Official Pawn Ticket</h4>
        <p class="text-secondary small mb-0">Ticket #${pawn.pawnTicketNumber} • ${pawn.pawnTypeLabel}</p>
    </div>
    <div class="d-flex gap-2">
        <button type="button" class="btn btn-gold" onclick="window.print()">
            <i class="bi bi-printer me-1"></i>Print Pawn Ticket
        </button>
        <a href="${pageContext.request.contextPath}/pawns" class="btn btn-outline-secondary">Back</a>
    </div>
</div>

<div class="luxury-card p-4 p-md-5 mx-auto" style="max-width: 860px;">
    <div class="d-flex flex-wrap justify-content-between align-items-start border-bottom pb-3 mb-4" style="border-color: var(--border-strong) !important;">
        <div>
            <h3 class="font-luxury text-gold mb-1">${not empty shopSettings.shopName ? shopSettings.shopName : 'Abir Jewels'}</h3>
            <div class="small text-secondary">${shopSettings.shopAddress} • ${shopSettings.shopPhone}</div>
        </div>
        <div class="text-md-end mt-2 mt-md-0">
            <span class="badge badge-gold px-3 py-2 mb-1">PAWN TICKET</span>
            <div class="fw-bold fs-5 text-dark">${pawn.pawnTicketNumber}</div>
            <div class="small text-secondary">Status: <strong>${pawn.pawnStatus}</strong></div>
        </div>
    </div>

    <div class="row g-4 mb-4">
        <div class="col-md-6">
            <h6 class="text-gold text-uppercase small fw-bold mb-2">Customer Details</h6>
            <div class="fw-semibold text-dark"><span class="ql-link" data-ql-customer="${pawn.customerId}"><c:out value="${pawn.customerName}" /> (${pawn.customerCode})</span></div>
            <div class="small text-secondary">NIC: ${pawn.customerNic}</div>
            <div class="small text-secondary">Phone: ${pawn.customerContact}</div>
            <div class="small text-secondary">Address: <c:out value="${pawn.customerAddress}" /></div>
        </div>
        <div class="col-md-6">
            <h6 class="text-gold text-uppercase small fw-bold mb-2">Pledged Gold Details</h6>
            <div class="fw-semibold text-dark"><span class="ql-link" data-ql-gold="${pawn.goldId}">${pawn.goldCode} — ${pawn.goldType} ${pawn.goldModel}</span></div>
            <div class="small text-secondary">Weight: <fmt:formatNumber value="${pawn.goldWeight}" pattern="#,##0.000"/> g</div>
            <div class="small text-secondary">Assessed Valuation: ${cur}<fmt:formatNumber value="${pawn.totalGoldPrice}" pattern="#,##0.00"/></div>
        </div>
    </div>

    <div class="p-3 rounded-3 mb-4" style="background: #faf4e1; border: 1px solid #e6d298;">
        <h6 class="text-gold text-uppercase small fw-bold mb-3">Loan &amp; Agreement Terms</h6>
        <div class="row g-2 small">
            <div class="col-sm-4"><strong>Pawn Date:</strong> ${pawn.pawnDate}<c:if test="${not empty pawn.createdTimeFormatted}"> <span class="text-secondary">(${pawn.createdTimeFormatted})</span></c:if></div>
            <div class="col-sm-4"><strong>Duration:</strong> ${pawn.loanDurationMonths} Months</div>
            <div class="col-sm-4"><strong>Due Date:</strong> ${pawn.dueDate}</div>
            <div class="col-sm-4"><strong>Loan Amount:</strong> ${cur}<fmt:formatNumber value="${pawn.loanAmount}" pattern="#,##0.00"/></div>
            <div class="col-sm-4"><strong>Interest Rate:</strong> ${pawn.interestRate}% (${pawn.interestRateType})</div>
            <div class="col-sm-4"><strong>Method:</strong> ${pawn.interestMethod} / ${pawn.dayCountConvention}</div>
            <div class="col-sm-4"><strong>Grace Period:</strong> ${pawn.gracePeriodDays} Days</div>
            <div class="col-sm-4"><strong>Min Period:</strong> ${pawn.minInterestMonths} Month(s)</div>
            <div class="col-sm-4"><strong>Late Fee:</strong> ${pawn.lateFeeRate}% / mo</div>
        </div>
    </div>

    <div class="mb-4 small">
        <div class="fw-bold text-dark mb-1">Agreed Terms &amp; Conditions:</div>
        <p class="text-secondary mb-0"><c:out value="${pawn.agreedTerms}" /></p>
    </div>

    <c:if test="${not empty repayments}">
        <div class="mb-4">
            <h6 class="text-gold text-uppercase small fw-bold mb-3">Repayment History</h6>
            <div class="table-responsive">
                <table class="table table-sm table-luxury mb-0">
                    <thead>
                        <tr>
                            <th>Date</th>
                            <th>Receipt</th>
                            <th class="text-end">Principal (Original)</th>
                            <th class="text-end">Interest to Pay Date</th>
                            <th class="text-end">Redeemed / Paid</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="r" items="${repayments}">
                            <tr>
                                <td>${r.paymentDate}</td>
                                <td class="small">${r.receiptNumber}</td>
                                <td class="text-end">${cur}<fmt:formatNumber value="${pawn.loanAmount}" pattern="#,##0.00"/></td>
                                <td class="text-end">${cur}<fmt:formatNumber value="${r.interestPaid + r.lateCharges}" pattern="#,##0.00"/></td>
                                <td class="text-end fw-semibold text-gold">${cur}<fmt:formatNumber value="${r.totalAmountPaid}" pattern="#,##0.00"/></td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
    </c:if>

    <div class="d-flex justify-content-between pt-3 border-top small text-secondary" style="border-color: var(--border-subtle) !important;">
        <div>Created By: <strong class="text-dark"><c:out value="${not empty pawn.createdByName ? pawn.createdByName : 'Staff'}" /></strong></div>
        <div>Customer Signature: _______________________</div>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
