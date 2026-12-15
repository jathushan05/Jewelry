<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Overdue &amp; Legal Pawn Management" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />
<c:set var="cur" value="${not empty shopSettings.currencySymbol ? shopSettings.currencySymbol : 'LKR '}" />

<div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
    <div>
        <h4 class="font-luxury text-gold mb-1">Overdue &amp; Expired Pawn Management</h4>
        <p class="text-secondary small mb-0">Ownership never transfers automatically. All overdue pledges require formal notice, legal review, and Admin approval.</p>
    </div>
</div>

<div class="luxury-card p-3 mb-4">
    <form method="get" action="${pageContext.request.contextPath}/overdue-pawns" class="row g-2 align-items-end">
        <div class="col-md-5">
            <label class="form-label">Search Ticket / Customer / NIC</label>
            <input type="text" class="form-control" name="search" value="<c:out value='${search}'/>" placeholder="Ticket #, Customer Name, NIC, Phone">
        </div>
        <div class="col-md-4">
            <label class="form-label">Legal Status</label>
            <select class="form-select" name="status">
                <option value="">All Overdue / Legal Statuses</option>
                <c:forEach var="st" items="${['OVERDUE','NOTICE_SENT','AUCTION_ELIGIBLE','AUCTION_PENDING']}">
                    <option value="${st}" ${selectedStatus == st ? 'selected' : ''}>${st}</option>
                </c:forEach>
            </select>
        </div>
        <div class="col-md-3 d-flex gap-2">
            <button type="submit" class="btn btn-gold flex-fill"><i class="bi bi-search me-1"></i>Filter</button>
            <a href="${pageContext.request.contextPath}/overdue-pawns" class="btn btn-outline-gold">Reset</a>
        </div>
    </form>
</div>

<div class="luxury-card overflow-hidden mb-4">
    <div class="table-responsive">
        <table class="table table-luxury table-hover">
            <thead>
                <tr>
                    <th>Ticket #</th>
                    <th>Customer &amp; Gold</th>
                    <th>Due Date / Overdue</th>
                    <th class="text-end">Principal</th>
                    <th class="text-end">Interest + Late</th>
                    <th class="text-end">Total Outstanding</th>
                    <th>Status</th>
                    <th class="text-end">Actions</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="p" items="${overduePawns}">
                    <tr>
                        <td><span class="badge badge-gold">${p.pawnTicketNumber}</span></td>
                        <td>
                            <div class="fw-semibold"><c:out value="${p.customerName}" /> (${p.customerContact})</div>
                            <div class="small text-secondary">${p.goldCode} • ${p.goldType} ${p.goldModel} (${p.goldWeight}g)</div>
                        </td>
                        <td class="small">
                            <div>Due: ${p.dueDate}</div>
                            <span class="badge badge-overdue">${p.overdueDays} days overdue</span>
                        </td>
                        <td class="text-end">${cur}<fmt:formatNumber value="${p.outstandingPrincipal}" pattern="#,##0.00"/></td>
                        <td class="text-end">${cur}<fmt:formatNumber value="${p.outstandingInterest + p.lateChargesDue}" pattern="#,##0.00"/></td>
                        <td class="text-end fw-bold text-danger">${cur}<fmt:formatNumber value="${p.totalRedemptionDue}" pattern="#,##0.00"/></td>
                        <td><span class="badge badge-overdue">${p.pawnStatus}</span></td>
                        <td class="text-end text-nowrap">
                            <c:if test="${currentUser.admin}">
                                <form method="post" action="${pageContext.request.contextPath}/overdue-pawns" class="d-inline">
                                    <input type="hidden" name="action" value="finalize">
                                    <input type="hidden" name="pawnId" value="${p.id}">
                                    <button type="submit" class="btn btn-gold btn-sm"
                                            onclick="return confirm('Finalize this overdue pledge as shop-owned gold?');">
                                        <i class="bi bi-check2-circle me-1"></i>Finalize
                                    </button>
                                </form>
                            </c:if>
                            <a href="${pageContext.request.contextPath}/overdue-pawns?action=manage&id=${p.id}"
                               class="btn btn-outline-gold btn-sm">
                                <i class="bi bi-journal-check me-1"></i>${currentUser.admin ? 'Legal / Notice' : 'View'}
                            </a>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty overduePawns}">
                    <tr><td colspan="8" class="text-center text-secondary py-5">No overdue pawn pledges found.</td></tr>
                </c:if>
            </tbody>
        </table>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
