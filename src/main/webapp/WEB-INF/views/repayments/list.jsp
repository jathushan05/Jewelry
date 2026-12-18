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

<div class="luxury-card p-3 mb-3">
    <form method="get" action="${pageContext.request.contextPath}/repayments" id="repayFilterForm" class="row g-2 align-items-end">
        <input type="hidden" name="sortBy" id="repaySortBy" value="${sortBy}">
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
        <div class="col-md-2 d-flex gap-1">
            <button type="submit" class="btn btn-gold" title="Filter"><i class="bi bi-search"></i></button>
            <a href="${pageContext.request.contextPath}/repayments" class="btn btn-outline-gold" title="Reset"><i class="bi bi-arrow-counterclockwise"></i></a>
        </div>
    </form>
</div>

<div class="d-flex justify-content-end mb-1">
    <div class="dropdown">
        <button type="button" class="sort-icon-btn"
                data-bs-toggle="dropdown" aria-expanded="false" title="Sort by Date">
            <i class="bi bi-arrow-down-up"></i>
        </button>
        <ul class="dropdown-menu dropdown-menu-end shadow-sm small" style="border-radius: 12px;">
            <li><h6 class="dropdown-header text-gold">Sort by Date</h6></li>
            <li><a class="dropdown-item ${empty sortBy || sortBy == 'date_desc' ? 'active' : ''}" href="#" onclick="applyRepaySort('date_desc');return false;"><i class="bi bi-sort-down me-2"></i>Newest First</a></li>
            <li><a class="dropdown-item ${sortBy == 'date_asc' ? 'active' : ''}" href="#" onclick="applyRepaySort('date_asc');return false;"><i class="bi bi-sort-up me-2"></i>Oldest First</a></li>
        </ul>
    </div>
</div>
<script>
    function applyRepaySort(v) {
        document.getElementById('repaySortBy').value = v;
        document.getElementById('repayFilterForm').submit();
    }
</script>

<div class="luxury-card overflow-hidden" data-sort-corner-added="1">
    <div class="table-responsive">
        <table class="table table-luxury table-hover" data-has-custom-sort="1">
            <thead>
                <tr>
                    <th>Receipt #</th>
                    <th>Pawn Ticket</th>
                    <th>Customer</th>
                    <th>Pawn Date</th>
                    <th style="cursor: pointer;" onclick="applyRepaySort('${empty sortBy || sortBy == 'date_desc' ? 'date_asc' : 'date_desc'}')" title="Click to sort by Payment Date">Payment Date <i class="bi bi-arrow-down-up ms-1"></i></th>
                    <th>Type</th>
                    <th class="text-end">Principal</th>
                    <th class="text-end">Interest</th>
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
                        <td><span class="ql-link fw-semibold" data-ql-customer="${r.customerId}"><c:out value="${r.customerName}" /></span></td>
                        <td class="text-nowrap">${r.pawnDate}</td>
                        <td class="text-nowrap">${r.paymentDate}</td>
                        <td><span class="badge badge-active">${r.paymentType}</span></td>
                        <td class="text-end">${cur}<fmt:formatNumber value="${r.principalPaid}" pattern="#,##0.00"/></td>
                        <td class="text-end">${cur}<fmt:formatNumber value="${r.interestPaid}" pattern="#,##0.00"/></td>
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
                    <tr><td colspan="11" class="text-center text-secondary py-5">No pawn repayments recorded yet.</td></tr>
                </c:if>
            </tbody>
        </table>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
