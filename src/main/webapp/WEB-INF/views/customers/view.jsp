<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Customer Portfolio" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />
<c:set var="cur" value="${not empty shopSettings.currencySymbol ? shopSettings.currencySymbol : 'LKR '}" />

<div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">
    <div>
        <span class="badge badge-gold mb-1">${customer.customerCode}</span>
        <h4 class="font-luxury text-gold mb-0"><c:out value="${customer.fullName}" /></h4>
    </div>
    <div class="d-flex gap-2">
        <a href="${pageContext.request.contextPath}/customers?action=edit&id=${customer.id}" class="btn btn-outline-gold btn-sm">
            <i class="bi bi-pencil me-1"></i>Edit Profile
        </a>
        <c:if test="${currentUser.admin}">
            <a href="${pageContext.request.contextPath}/gold?action=new&customerId=${customer.id}" class="btn btn-gold btn-sm">
                <i class="bi bi-plus-circle me-1"></i>Add Gold Item
            </a>
        </c:if>
        <a href="${pageContext.request.contextPath}/customers" class="btn btn-outline-secondary btn-sm">Back</a>
    </div>
</div>

<div class="luxury-card p-4 mb-4">
    <div class="row g-3">
        <div class="col-md-3">
            <div class="small text-secondary">NIC Number</div>
            <div class="fw-semibold">${customer.nicNumber}</div>
        </div>
        <div class="col-md-3">
            <div class="small text-secondary">Contact Number</div>
            <div class="fw-semibold">${customer.contactNumber}</div>
        </div>
        <div class="col-md-3">
            <div class="small text-secondary">Area</div>
            <div><span class="badge badge-active">${customer.areaName}</span></div>
        </div>
        <div class="col-md-3">
            <div class="small text-secondary">Registration Date</div>
            <div class="fw-semibold">${customer.registrationDate}</div>
        </div>
        <div class="col-12">
            <div class="small text-secondary">Address</div>
            <div><c:out value="${customer.address}" /></div>
        </div>
    </div>
</div>

<div class="row g-3 mb-4">
    <div class="col-lg-6">
        <div class="luxury-card overflow-hidden h-100">
            <div class="p-3 px-4 border-bottom" style="border-color: rgba(212,175,55,0.16) !important;">
                <h6 class="font-luxury text-gold mb-0">Gold Portfolio</h6>
            </div>
            <div class="table-responsive">
                <table class="table table-luxury">
                    <thead>
                        <tr>
                            <th>Code</th>
                            <th>Item</th>
                            <th>Weight</th>
                            <th class="text-end">Total Price</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="g" items="${goldItems}">
                            <tr>
                                <td><span class="badge badge-gold ql-link" data-ql-gold="${g.id}">${g.goldCode}</span></td>
                                <td><span class="ql-link" data-ql-gold="${g.id}">${g.goldType} ${g.goldModel}</span></td>
                                <td><fmt:formatNumber value="${g.goldWeight}" pattern="#,##0.000"/> g</td>
                                <td class="text-end fw-semibold text-gold">${cur}<fmt:formatNumber value="${g.totalGoldPrice}" pattern="#,##0.00"/></td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty goldItems}">
                            <tr><td colspan="4" class="text-center text-secondary py-4">No gold items recorded.</td></tr>
                        </c:if>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <div class="col-lg-6">
        <div class="luxury-card overflow-hidden h-100">
            <div class="p-3 px-4 border-bottom" style="border-color: rgba(212,175,55,0.16) !important;">
                <h6 class="font-luxury text-gold mb-0">Payment Plans</h6>
            </div>
            <div class="table-responsive">
                <table class="table table-luxury">
                    <thead>
                        <tr>
                            <th>Plan</th>
                            <th>Payable</th>
                            <th>Balance</th>
                            <th>Status</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="p" items="${plans}">
                            <tr>
                                <td><span class="badge badge-gold">${p.planCode}</span></td>
                                <td>${cur}<fmt:formatNumber value="${p.totalPayableAmount}" pattern="#,##0.00"/></td>
                                <td class="fw-semibold">${cur}<fmt:formatNumber value="${p.remainingBalance}" pattern="#,##0.00"/></td>
                                <td>
                                    <span class="badge ${p.paymentStatus == 'COMPLETED' ? 'badge-completed' : (p.paymentStatus == 'OVERDUE' ? 'badge-overdue' : 'badge-active')}">
                                        ${p.paymentStatus}
                                    </span>
                                </td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty plans}">
                            <tr><td colspan="4" class="text-center text-secondary py-4">No payment plans found.</td></tr>
                        </c:if>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<div class="luxury-card overflow-hidden">
    <div class="p-3 px-4 border-bottom" style="border-color: rgba(212,175,55,0.16) !important;">
        <h6 class="font-luxury text-gold mb-0">Payment History</h6>
    </div>
    <div class="table-responsive">
        <table class="table table-luxury">
            <thead>
                <tr>
                    <th>Receipt #</th>
                    <th>Plan</th>
                    <th>Date</th>
                    <th>Method</th>
                    <th>Reference</th>
                    <th class="text-end">Amount</th>
                    <th class="text-end">Receipt</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="t" items="${transactions}">
                    <tr>
                        <td class="fw-semibold text-gold">${t.receiptNumber}</td>
                        <td>${t.planCode}</td>
                        <td>${t.paymentDate}</td>
                        <td><span class="badge badge-gold">${t.paymentMethod}</span></td>
                        <td class="text-secondary"><c:out value="${t.referenceNumber}" /></td>
                        <td class="text-end fw-bold">${cur}<fmt:formatNumber value="${t.amount}" pattern="#,##0.00"/></td>
                        <td class="text-end">
                            <a href="${pageContext.request.contextPath}/transactions?action=receipt&id=${t.id}" class="btn btn-outline-gold btn-sm">
                                <i class="bi bi-printer"></i>
                            </a>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty transactions}">
                    <tr><td colspan="7" class="text-center text-secondary py-4">No payments recorded yet.</td></tr>
                </c:if>
            </tbody>
        </table>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
