<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Today Stats" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />
<c:set var="cur" value="${not empty shopSettings.currencySymbol ? shopSettings.currencySymbol : 'LKR '}" />

<div class="mb-4">
    <h4 class="font-luxury text-gold mb-1">Today Stats</h4>
    <p class="text-secondary small mb-0">Pawn broking activity for ${today}.</p>
</div>

<div class="row g-3 mb-4">
    <div class="col-6 col-lg-3"><div class="luxury-card p-3 h-100">
        <div class="text-secondary small">Today's Pawns</div>
        <div class="fs-2 fw-bold text-gold">${todayPawns.size()}</div>
    </div></div>
    <div class="col-6 col-lg-3"><div class="luxury-card p-3 h-100">
        <div class="text-secondary small">Today's Overdue Items</div>
        <div class="fs-2 fw-bold text-danger">${overduePawns.size()}</div>
        <div class="small text-secondary">became overdue today</div>
    </div></div>
    <div class="col-6 col-lg-3"><div class="luxury-card p-3 h-100">
        <div class="text-secondary small">Pawns Handled Today</div>
        <div class="fs-2 fw-bold text-gold">${handledToday}</div>
        <div class="small text-secondary">new + repaid + redeemed</div>
    </div></div>
    <div class="col-6 col-lg-3"><div class="luxury-card p-3 h-100">
        <div class="text-secondary small">Repayments / Redemptions</div>
        <div class="fs-2 fw-bold text-gold">${repaymentsToday} / ${redemptionsToday}</div>
    </div></div>
</div>

<div class="luxury-card overflow-hidden mb-4">
    <div class="p-3 border-bottom"><h6 class="font-luxury text-gold mb-0">Pawns Created Today</h6></div>
    <div class="table-responsive">
        <table class="table table-luxury table-hover mb-0">
            <thead><tr><th>Ticket #</th><th>Customer</th><th>Gold</th><th class="text-end">Loan</th><th>Pawn Date &amp; Time</th><th>Due Date</th></tr></thead>
            <tbody>
            <c:forEach var="p" items="${todayPawns}">
                <tr>
                    <td><a href="${pageContext.request.contextPath}/pawns?action=ticket&id=${p.id}"><span class="badge badge-gold">${p.pawnTicketNumber}</span></a></td>
                    <td><span class="ql-link fw-semibold" data-ql-customer="${p.customerId}"><c:out value="${p.customerName}" /></span></td>
                    <td><span class="ql-link" data-ql-gold="${p.goldId}">${p.goldType} ${p.goldModel} (${p.goldWeight}g)</span></td>
                    <td class="text-end">${cur}<fmt:formatNumber value="${p.loanAmount}" pattern="#,##0.00"/></td>
                    <td class="small text-nowrap">${p.pawnDate}<c:if test="${not empty p.createdTimeFormatted}"> <span class="text-muted">(${p.createdTimeFormatted})</span></c:if></td>
                    <td>${p.dueDate}</td>
                </tr>
            </c:forEach>
            <c:if test="${empty todayPawns}"><tr><td colspan="6" class="text-center text-secondary py-4">No pawns created today.</td></tr></c:if>
            </tbody>
        </table>
    </div>
</div>

<div class="luxury-card overflow-hidden mb-4">
    <div class="p-3 border-bottom"><h6 class="font-luxury text-gold mb-0">Items Overdue Today</h6></div>
    <div class="table-responsive">
        <table class="table table-luxury table-hover mb-0">
            <thead><tr><th>Ticket #</th><th>Customer</th><th>Gold</th><th>Pawn Date</th><th>Due Date</th><th class="text-end">Overdue Days</th><th class="text-end">Principal</th></tr></thead>
            <tbody>
            <c:forEach var="p" items="${overduePawns}">
                <tr>
                    <td><a href="${pageContext.request.contextPath}/pawns?action=ticket&id=${p.id}"><span class="badge badge-gold">${p.pawnTicketNumber}</span></a></td>
                    <td><span class="ql-link fw-semibold" data-ql-customer="${p.customerId}"><c:out value="${p.customerName}" /></span></td>
                    <td><span class="ql-link" data-ql-gold="${p.goldId}">${p.goldType} ${p.goldModel} (${p.goldWeight}g)</span></td>
                    <td class="small text-nowrap">${p.pawnDate}<c:if test="${not empty p.createdTimeFormatted}"> <span class="text-muted">(${p.createdTimeFormatted})</span></c:if></td>
                    <td>${p.dueDate} <c:if test="${p.dueDateIso == yesterdayIso}"><span class="badge badge-overdue">New today</span></c:if></td>
                    <td class="text-end">${p.overdueDays}</td>
                    <td class="text-end">${cur}<fmt:formatNumber value="${p.outstandingPrincipal}" pattern="#,##0.00"/></td>
                </tr>
            </c:forEach>
            <c:if test="${empty overduePawns}"><tr><td colspan="7" class="text-center text-secondary py-4">No items became overdue today.</td></tr></c:if>
            </tbody>
        </table>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
