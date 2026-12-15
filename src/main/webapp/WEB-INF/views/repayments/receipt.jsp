<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Pawn Repayment Receipt" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />
<c:set var="cur" value="${not empty shopSettings.currencySymbol ? shopSettings.currencySymbol : 'LKR '}" />

<div class="d-flex justify-content-between align-items-center mb-4 no-print">
    <div>
        <h4 class="font-luxury text-gold mb-1">Pawn Repayment Receipt</h4>
        <p class="text-secondary small mb-0">${repayment.receiptNumber}</p>
    </div>
    <div class="d-flex gap-2">
        <button type="button" class="btn btn-gold" onclick="window.print()">
            <i class="bi bi-printer me-1"></i>Print Receipt
        </button>
        <a href="${pageContext.request.contextPath}/repayments" class="btn btn-outline-secondary">Back</a>
    </div>
</div>

<div class="luxury-card p-4 p-md-5 mx-auto" style="max-width: 760px;">
    <div class="d-flex justify-content-between align-items-start border-bottom pb-3 mb-4" style="border-color: var(--border-strong) !important;">
        <div>
            <h3 class="font-luxury text-gold mb-1">${not empty shopSettings.shopName ? shopSettings.shopName : 'Abir Jewels'}</h3>
            <div class="small text-secondary">${shopSettings.shopAddress} • ${shopSettings.shopPhone}</div>
        </div>
        <div class="text-end">
            <span class="badge badge-gold mb-1">REPAYMENT RECEIPT</span>
            <div class="fw-bold text-dark">${repayment.receiptNumber}</div>
            <div class="small text-secondary">Date: ${repayment.paymentDate} &nbsp;Time: <fmt:formatDate value="${repayment.createdAt}" pattern="hh:mm a" timeZone="Asia/Colombo"/></div>
        </div>
    </div>

    <div class="row g-3 mb-4 small">
        <div class="col-sm-6">
            <div><span class="text-secondary">Customer:</span> <strong><c:out value="${repayment.customerName}" /></strong> (${repayment.customerCode})</div>
            <div><span class="text-secondary">Pawn Ticket:</span> <strong class="text-gold">${repayment.pawnTicketNumber}</strong></div>
        </div>
        <div class="col-sm-6 text-sm-end">
            <div><span class="text-secondary">Payment Type:</span> <strong>${repayment.paymentType}</strong></div>
            <div><span class="text-secondary">Method:</span> <strong>${repayment.paymentMethod}</strong></div>
        </div>
    </div>

    <div class="p-4 rounded-3 mb-4" style="background: #faf4e1; border: 1px solid #e6d298;">
        <div class="d-flex justify-content-between mb-2 small">
            <span>Principal Paid</span>
            <strong>${cur}<fmt:formatNumber value="${repayment.principalPaid}" pattern="#,##0.00"/></strong>
        </div>
        <div class="d-flex justify-content-between mb-2 small">
            <span>Interest Paid</span>
            <strong>${cur}<fmt:formatNumber value="${repayment.interestPaid}" pattern="#,##0.00"/></strong>
        </div>
        <div class="d-flex justify-content-between mb-3 small">
            <span>Late Charges</span>
            <strong>${cur}<fmt:formatNumber value="${repayment.lateCharges}" pattern="#,##0.00"/></strong>
        </div>
        <div class="d-flex justify-content-between pt-2 border-top" style="border-color: #e6d298 !important;">
            <span class="fw-bold">Total Amount Paid</span>
            <span class="fs-4 fw-bold text-gold">${cur}<fmt:formatNumber value="${repayment.totalAmountPaid}" pattern="#,##0.00"/></span>
        </div>
        <c:if test="${not empty pawn}">
            <div class="d-flex justify-content-between small mt-2 text-secondary">
                <span>Remaining Outstanding Principal</span>
                <strong>${cur}<fmt:formatNumber value="${pawn.outstandingPrincipal}" pattern="#,##0.00"/></strong>
            </div>
        </c:if>
    </div>

    <div class="d-flex justify-content-between small text-secondary pt-3 border-top" style="border-color: var(--border-subtle) !important;">
        <div>Received By: <strong class="text-dark"><c:out value="${not empty repayment.receivedByName ? repayment.receivedByName : 'Staff'}" /></strong></div>
        <div>Thank you.</div>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
