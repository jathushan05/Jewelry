<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Overdue Pawns" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />
<c:set var="cur" value="${not empty shopSettings.currencySymbol ? shopSettings.currencySymbol : 'LKR '}" />

<div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
    <div>
        <h4 class="font-luxury text-gold mb-1">Overdue Pawn Management</h4>
        <p class="text-secondary small mb-0">Finalize an overdue pledge to transfer the gold to shop-owned stock.</p>
    </div>
    <a href="${pageContext.request.contextPath}/owned-items" class="btn btn-outline-gold">
        <i class="bi bi-box-seam me-1"></i>Owned Items
    </a>
</div>

<ul class="nav nav-pills mb-3 gap-2">
    <li class="nav-item"><a class="btn ${selectedType == 'SHOP' ? 'btn-gold' : 'btn-outline-gold'}" href="${pageContext.request.contextPath}/overdue-pawns?pawnType=SHOP&sortBy=${sortBy}"><i class="bi bi-shop me-1"></i>Shop Pawn</a></li>
    <li class="nav-item"><a class="btn ${selectedType == 'BANK' ? 'btn-gold' : 'btn-outline-gold'}" href="${pageContext.request.contextPath}/overdue-pawns?pawnType=BANK&sortBy=${sortBy}"><i class="bi bi-bank me-1"></i>Bank Pawn</a></li>
</ul>

<div class="luxury-card p-3 mb-3">
    <form method="get" action="${pageContext.request.contextPath}/overdue-pawns" id="overdueFilterForm" class="row g-2 align-items-end">
        <input type="hidden" name="pawnType" value="${selectedType}">
        <input type="hidden" name="sortBy" id="overdueSortBy" value="${sortBy}">
        <div class="col-md-9">
            <label class="form-label">Search Ticket / Customer / NIC</label>
            <input type="text" class="form-control" name="search" value="<c:out value='${search}'/>" placeholder="Ticket #, Customer Name, NIC, Phone">
        </div>
        <div class="col-md-3 d-flex gap-1">
            <button type="submit" class="btn btn-gold" title="Filter"><i class="bi bi-search"></i></button>
            <a href="${pageContext.request.contextPath}/overdue-pawns?pawnType=${selectedType}" class="btn btn-outline-gold" title="Reset"><i class="bi bi-arrow-counterclockwise"></i></a>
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
            <li><a class="dropdown-item ${empty sortBy || sortBy == 'due_asc' ? 'active' : ''}" href="#" onclick="applyOverdueSort('due_asc');return false;"><i class="bi bi-sort-up me-2"></i>Due Date (Oldest Overdue First)</a></li>
            <li><a class="dropdown-item ${sortBy == 'due_desc' ? 'active' : ''}" href="#" onclick="applyOverdueSort('due_desc');return false;"><i class="bi bi-sort-down me-2"></i>Due Date (Newest Overdue First)</a></li>
            <li><hr class="dropdown-divider"></li>
            <li><a class="dropdown-item ${sortBy == 'pawn_desc' ? 'active' : ''}" href="#" onclick="applyOverdueSort('pawn_desc');return false;"><i class="bi bi-sort-down me-2"></i>Pawn Date (Newest First)</a></li>
            <li><a class="dropdown-item ${sortBy == 'pawn_asc' ? 'active' : ''}" href="#" onclick="applyOverdueSort('pawn_asc');return false;"><i class="bi bi-sort-up me-2"></i>Pawn Date (Oldest First)</a></li>
        </ul>
    </div>
</div>
<script>
    function applyOverdueSort(v) {
        document.getElementById('overdueSortBy').value = v;
        document.getElementById('overdueFilterForm').submit();
    }
</script>

<div class="luxury-card overflow-hidden mb-4" data-sort-corner-added="1">
    <div class="table-responsive">
        <table class="table table-luxury table-hover" data-has-custom-sort="1">
            <thead>
                <tr>
                    <th>Ticket #</th>
                    <th>Customer &amp; Gold</th>
                    <th style="cursor: pointer;" onclick="applyOverdueSort('${sortBy == 'pawn_asc' ? 'pawn_desc' : 'pawn_asc'}')" title="Click to sort by Pawn Date">Pawn Date <i class="bi bi-arrow-down-up ms-1"></i></th>
                    <th style="cursor: pointer;" onclick="applyOverdueSort('${empty sortBy || sortBy == 'due_asc' ? 'due_desc' : 'due_asc'}')" title="Click to sort by Due Date">Due Date / Overdue <i class="bi bi-arrow-down-up ms-1"></i></th>
                    <th class="text-end">Principal</th>
                    <th class="text-end">Interest</th>
                    <th class="text-end">Late Charges</th>
                    <th class="text-end">Total Outstanding</th>
                    <th>Status</th>
                    <th class="text-end">Action</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="p" items="${overduePawns}">
                    <tr id="overdue-row-${p.id}">
                        <td><span class="badge badge-gold">${p.pawnTicketNumber}</span></td>
                        <td>
                            <div class="fw-semibold"><span class="ql-link" data-ql-customer="${p.customerId}"><c:out value="${p.customerName}" /></span> (${p.customerContact})</div>
                            <div class="small text-secondary"><span class="ql-link" data-ql-gold="${p.goldId}">${p.goldCode} • ${p.goldType} ${p.goldModel} (${p.goldWeight}g)</span></div>
                        </td>
                        <td class="small text-nowrap">
                            <div>${p.pawnDate}</div>
                            <c:if test="${not empty p.createdTimeFormatted}">
                                <div class="text-muted" style="font-size: 0.72rem;"><i class="bi bi-clock me-1"></i>${p.createdTimeFormatted}</div>
                            </c:if>
                        </td>
                        <td class="small text-nowrap">
                            <div>Due: ${p.dueDate}</div>
                            <c:choose>
                                <c:when test="${p.gracePeriodDays > 0 and p.overdueDays <= p.gracePeriodDays}">
                                    <span class="badge badge-gold">In Grace (${p.overdueDays}/${p.gracePeriodDays}d)</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="badge badge-overdue">${p.overdueDays} days overdue</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td class="text-end">${cur}<fmt:formatNumber value="${p.outstandingPrincipal}" pattern="#,##0.00"/></td>
                        <td class="text-end">${cur}<fmt:formatNumber value="${p.outstandingInterest}" pattern="#,##0.00"/></td>
                        <td class="text-end fw-semibold ${p.lateChargesDue > 0 ? 'text-danger' : 'text-secondary'}">
                            ${cur}<fmt:formatNumber value="${p.lateChargesDue}" pattern="#,##0.00"/>
                            <div class="text-muted" style="font-size: 0.7rem;">${p.lateFeeRate}%/mo<c:if test="${p.gracePeriodDays > 0}"> (grace ${p.gracePeriodDays}d)</c:if></div>
                        </td>
                        <td class="text-end fw-bold text-danger">${cur}<fmt:formatNumber value="${p.totalRedemptionDue}" pattern="#,##0.00"/></td>
                        <td><span class="badge badge-overdue">${p.pawnStatus}</span></td>
                        <td class="text-end text-nowrap">
                            <a href="${pageContext.request.contextPath}/repayments?action=new&pawnId=${p.id}&overdue=1"
                               class="btn btn-gold btn-sm me-1" title="Record Overdue Repayment (with Late Charges)">
                                <i class="bi bi-cash-coin me-1"></i>Repay
                            </a>
                            <c:if test="${currentUser.admin}">
                                <form method="post" action="${pageContext.request.contextPath}/overdue-pawns" class="d-inline">
                                    <input type="hidden" name="pawnId" value="${p.id}">
                                    <button type="submit" class="btn btn-outline-danger btn-sm"
                                            onclick="return confirm('Finalize this overdue pledge? The gold will become shop-owned.');"
                                            title="Finalize as Shop-Owned">
                                        <i class="bi bi-check2-circle me-1"></i>Finalize
                                    </button>
                                </form>
                            </c:if>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty overduePawns}">
                    <tr><td colspan="10" class="text-center text-secondary py-5">No overdue pawn pledges found.</td></tr>
                </c:if>
            </tbody>
        </table>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
