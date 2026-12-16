<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Transactions &amp; Receipts" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />
<c:set var="cur" value="${not empty shopSettings.currencySymbol ? shopSettings.currencySymbol : 'LKR '}" />

<div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
    <div>
        <h4 class="font-luxury text-gold mb-1">Payment Transactions &amp; Overdue Tracking</h4>
        <p class="text-secondary small mb-0">Immutable transaction ledger with atomic balance updates and official receipts.</p>
    </div>
    <a href="${pageContext.request.contextPath}/transactions?action=new" class="btn btn-gold">
        <i class="bi bi-cash-coin me-2"></i>Record Payment
    </a>
</div>

<c:if test="${not empty overduePlans}">
    <div class="luxury-card p-3 mb-4" style="border-color: #fca5a5; background: #fef2f2;">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-2">
            <h6 class="text-danger mb-0 fw-bold"><i class="bi bi-exclamation-octagon me-2"></i>Overdue Payment Plans (${overduePlans.size()})</h6>
            <a href="${pageContext.request.contextPath}/payment-plans?overdue=true" class="btn btn-outline-danger btn-sm">View Overdue Plans</a>
        </div>
        <div class="row g-2">
            <c:forEach var="op" items="${overduePlans}" end="2">
                <div class="col-md-4">
                    <div class="p-2 px-3 rounded-3 d-flex justify-content-between align-items-center"
                         style="background: #ffffff; border: 1px solid #fecaca;">
                        <div>
                            <div class="small fw-semibold text-dark">${op.planCode} — <c:out value="${op.customerName}" /></div>
                            <div class="text-secondary" style="font-size: 0.75rem;">Due: ${op.endDate} • Bal: ${cur}<fmt:formatNumber value="${op.remainingBalance}" pattern="#,##0.00"/></div>
                        </div>
                        <a href="${pageContext.request.contextPath}/transactions?action=new&planId=${op.id}" class="btn btn-gold btn-sm">Pay</a>
                    </div>
                </div>
            </c:forEach>
        </div>
    </div>
</c:if>

<div class="luxury-card p-3 mb-4">
    <form method="get" action="${pageContext.request.contextPath}/transactions" class="row g-2 align-items-end">
        <div class="col-12 col-md-4">
            <label class="form-label">Search Transactions</label>
            <input type="text" class="form-control" name="search" value="<c:out value='${search}'/>"
                   placeholder="Receipt #, Customer, Plan, Reference">
        </div>
        <div class="col-12 col-md-2">
            <label class="form-label">Method</label>
            <select class="form-select" name="method">
                <option value="">All</option>
                <c:forEach var="m" items="${['CASH','CARD','BANK_TRANSFER','CHEQUE','ONLINE']}">
                    <option value="${m}" ${selectedMethod == m ? 'selected' : ''}>${m}</option>
                </c:forEach>
            </select>
        </div>
        <div class="col-6 col-md-2">
            <label class="form-label">From Date</label>
            <input type="date" class="form-control" name="fromDate" value="${fromDate}">
        </div>
        <div class="col-6 col-md-2">
            <label class="form-label">To Date</label>
            <input type="date" class="form-control" name="toDate" value="${toDate}">
        </div>
        <div class="col-12 col-md-2 d-flex gap-1">
            <button type="submit" class="btn btn-gold" title="Filter"><i class="bi bi-search"></i></button>
            <a href="${pageContext.request.contextPath}/transactions" class="btn btn-outline-gold" title="Reset"><i class="bi bi-arrow-counterclockwise"></i></a>
        </div>
    </form>
</div>

<div class="luxury-card overflow-hidden">
    <div class="table-responsive">
        <table class="table table-luxury table-hover">
            <thead>
                <tr>
                    <th>Receipt #</th>
                    <th>Date</th>
                    <th>Customer</th>
                    <th>Plan</th>
                    <th>Method</th>
                    <th>Reference</th>
                    <th class="text-end">Amount</th>
                    <th class="text-end">Plan Balance</th>
                    <th>Recorded By</th>
                    <th class="text-end">Receipt</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="t" items="${transactions}">
                    <tr>
                        <td class="fw-semibold text-gold">${t.receiptNumber}</td>
                        <td>${t.paymentDate}</td>
                        <td>
                            <div class="fw-semibold"><span class="ql-link" data-ql-customer="${t.customerId}"><c:out value="${t.customerName}" /></span></div>
                            <div class="small text-secondary">${t.customerCode} • ${t.areaName}</div>
                        </td>
                        <td><span class="badge badge-gold">${t.planCode}</span></td>
                        <td><span class="badge badge-active">${t.paymentMethod}</span></td>
                        <td class="text-secondary"><c:out value="${not empty t.referenceNumber ? t.referenceNumber : '—'}" /></td>
                        <td class="text-end fw-bold text-gold">${cur}<fmt:formatNumber value="${t.amount}" pattern="#,##0.00"/></td>
                        <td class="text-end text-secondary">${cur}<fmt:formatNumber value="${t.planRemainingAfter}" pattern="#,##0.00"/></td>
                        <td class="small text-secondary"><c:out value="${not empty t.recordedByName ? t.recordedByName : 'System'}" /></td>
                        <td class="text-end text-nowrap">
                            <a href="${pageContext.request.contextPath}/transactions?action=receipt&id=${t.id}"
                               class="btn btn-outline-gold btn-sm" title="View Receipt">
                                <i class="bi bi-receipt"></i>
                            </a>
                            <a href="${pageContext.request.contextPath}/transactions?action=receiptPdf&id=${t.id}"
                               class="btn btn-outline-primary btn-sm" title="Download PDF Receipt">
                                <i class="bi bi-file-earmark-pdf"></i>
                            </a>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty transactions}">
                    <tr><td colspan="10" class="text-center text-secondary py-5">No payment transactions match your filters.</td></tr>
                </c:if>
            </tbody>
        </table>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
