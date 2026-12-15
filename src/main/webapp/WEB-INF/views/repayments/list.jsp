<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Pawn Repayments" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />
<c:set var="cur" value="${not empty shopSettings.currencySymbol ? shopSettings.currencySymbol : 'LKR '}" />

<div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
    <div>
        <h4 class="font-luxury text-gold mb-1">Pawn Repayment Management</h4>
        <p class="text-secondary small mb-0">Record full, partial, interest-only, principal-only, or renewal payments atomically.</p>
    </div>
    <a href="${pageContext.request.contextPath}/repayments?action=new" class="btn btn-gold">
        <i class="bi bi-cash-coin me-2"></i>Record Repayment
    </a>
</div>

<div class="luxury-card p-3 mb-4">
    <form method="get" action="${pageContext.request.contextPath}/repayments" class="row g-2 align-items-end">
        <div class="col-md-5">
            <label class="form-label">Search Receipt / Ticket / Customer</label>
            <input type="text" class="form-control" name="search" value="<c:out value='${search}'/>" placeholder="Receipt #, Ticket #, Name, NIC">
        </div>
        <div class="col-md-2">
            <label class="form-label">From</label>
            <input type="date" class="form-control" name="fromDate" value="${fromDate}">
        </div>
        <div class="col-md-2">
            <label class="form-label">To</label>
            <input type="date" class="form-control" name="toDate" value="${toDate}">
        </div>
        <div class="col-md-3 d-flex gap-2">
            <button type="submit" class="btn btn-gold flex-fill"><i class="bi bi-search me-1"></i>Filter</button>
            <a href="${pageContext.request.contextPath}/repayments" class="btn btn-outline-gold">Reset</a>
        </div>
    </form>
</div>

<div class="luxury-card overflow-hidden">
    <div class="table-responsive">
        <table class="table table-luxury table-hover">
            <thead>
                <tr>
                    <th>Receipt #</th>
                    <th>Pawn Ticket</th>
                    <th>Customer</th>
                    <th>Date</th>
                    <th>Type</th>
                    <th class="text-end">Principal</th>
                    <th class="text-end">Interest + Late</th>
                    <th class="text-end">Total Paid</th>
                    <th>Method</th>
                    <th class="text-end">Actions</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="r" items="${repayments}">
                    <tr>
                        <td class="fw-semibold text-gold">${r.receiptNumber}</td>
                        <td><span class="badge badge-gold">${r.pawnTicketNumber}</span></td>
                        <td><c:out value="${r.customerName}" /></td>
                        <td>${r.paymentDate}<div class="small text-secondary"><fmt:formatDate value="${r.createdAt}" pattern="hh:mm a" timeZone="Asia/Colombo"/></div></td>
                        <td><span class="badge badge-active">${r.paymentType}</span></td>
                        <td class="text-end">${cur}<fmt:formatNumber value="${r.principalPaid}" pattern="#,##0.00"/></td>
                        <td class="text-end">${cur}<fmt:formatNumber value="${r.interestPaid + r.lateCharges}" pattern="#,##0.00"/></td>
                        <td class="text-end fw-bold text-gold">${cur}<fmt:formatNumber value="${r.totalAmountPaid}" pattern="#,##0.00"/></td>
                        <td>${r.paymentMethod}</td>
                        <td class="text-end text-nowrap">
                            <a href="${pageContext.request.contextPath}/repayments?action=receipt&id=${r.id}" class="btn btn-outline-gold btn-sm" title="Print receipt">
                                <i class="bi bi-printer"></i>
                            </a>
                            <c:if test="${r.paymentType == 'FULL'}">
                                <button type="button" class="btn btn-outline-danger btn-sm"
                                        data-delete-url="${pageContext.request.contextPath}/repayments"
                                        data-delete-id="${r.id}"
                                        data-delete-name="gold redemption for ${r.receiptNumber} (repayment receipt will be kept)"
                                        title="Delete gold redemption only">
                                    <i class="bi bi-trash"></i>
                                </button>
                            </c:if>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty repayments}">
                    <tr><td colspan="10" class="text-center text-secondary py-5">No pawn repayments recorded yet.</td></tr>
                </c:if>
            </tbody>
        </table>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
