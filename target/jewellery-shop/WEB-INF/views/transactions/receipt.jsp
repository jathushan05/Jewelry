<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Official Receipt" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />
<c:set var="cur" value="${not empty shopSettings.currencySymbol ? shopSettings.currencySymbol : 'LKR '}" />

<div class="d-flex justify-content-between align-items-center mb-4 no-print">
    <div>
        <h4 class="font-luxury text-gold mb-1">Payment Receipt</h4>
        <p class="text-secondary small mb-0">Receipt #${txn.receiptNumber}</p>
    </div>
    <div class="d-flex gap-2">
        <button type="button" class="btn btn-outline-gold" onclick="window.print()">
            <i class="bi bi-printer me-1"></i>Print Receipt
        </button>
        <a href="${pageContext.request.contextPath}/transactions?action=receiptPdf&id=${txn.id}" class="btn btn-gold">
            <i class="bi bi-file-earmark-pdf me-1"></i>Download PDF
        </a>
        <a href="${pageContext.request.contextPath}/transactions" class="btn btn-outline-secondary">Back</a>
    </div>
</div>

<div class="luxury-card p-4 p-md-5 mx-auto" style="max-width: 760px;">
    <div class="d-flex flex-wrap justify-content-between align-items-start border-bottom pb-4 mb-4"
         style="border-color: rgba(212,175,55,0.28) !important;">
        <div>
            <h3 class="font-luxury text-gold mb-1">${not empty shopSettings.shopName ? shopSettings.shopName : 'Aurelia Royal Jewellers'}</h3>
            <div class="small text-secondary">${shopSettings.shopAddress}</div>
            <div class="small text-secondary">${shopSettings.shopPhone} • ${shopSettings.shopEmail}</div>
        </div>
        <div class="text-md-end mt-3 mt-md-0">
            <div class="badge badge-gold px-3 py-2 mb-2">OFFICIAL RECEIPT</div>
            <div class="fw-bold text-dark">${txn.receiptNumber}</div>
            <div class="small text-secondary">Date: ${txn.paymentDate}</div>
        </div>
    </div>

    <div class="row g-3 mb-4">
        <div class="col-sm-6">
            <div class="small text-secondary text-uppercase">Received From</div>
            <div class="fw-bold fs-6 text-dark"><span class="ql-link" data-ql-customer="${txn.customerId}"><c:out value="${txn.customerName}" /></span></div>
            <div class="small text-secondary">${txn.customerCode} • ${txn.areaName}</div>
            <div class="small text-secondary">${txn.customerContact}</div>
        </div>
        <div class="col-sm-6 text-sm-end">
            <div class="small text-secondary text-uppercase">Payment Plan</div>
            <div class="fw-bold fs-6 text-gold">${txn.planCode}</div>
            <div class="small text-secondary">Method: ${txn.paymentMethod}</div>
            <div class="small text-secondary">Ref: <c:out value="${not empty txn.referenceNumber ? txn.referenceNumber : 'N/A'}" /></div>
        </div>
    </div>

    <div class="p-4 rounded-3 mb-4" style="background: #faf4e1; border: 1px solid #e6d298;">
        <div class="d-flex justify-content-between align-items-center mb-2">
            <span class="text-secondary">Installment Amount Paid</span>
            <span class="fs-3 fw-bold text-gold">${cur}<fmt:formatNumber value="${txn.amount}" pattern="#,##0.00"/></span>
        </div>
        <div class="d-flex justify-content-between align-items-center small pt-2 border-top"
             style="border-color: #e6d298 !important;">
            <span class="text-secondary">Plan Total Payable: ${cur}<fmt:formatNumber value="${txn.planTotalAmount}" pattern="#,##0.00"/></span>
            <span class="fw-semibold text-dark">Remaining Balance: ${cur}<fmt:formatNumber value="${txn.planRemainingAfter}" pattern="#,##0.00"/></span>
        </div>
    </div>

    <c:if test="${not empty txn.remarks}">
        <div class="mb-4 small">
            <span class="text-secondary">Remarks:</span> <span class="text-dark"><c:out value="${txn.remarks}" /></span>
        </div>
    </c:if>

    <div class="d-flex justify-content-between align-items-end pt-3 border-top small text-secondary"
         style="border-color: rgba(212,175,55,0.16) !important;">
        <div>Recorded By: <strong class="text-dark"><c:out value="${not empty txn.recordedByName ? txn.recordedByName : 'Staff'}" /></strong></div>
        <div>Thank you for your patronage.</div>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
