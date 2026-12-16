<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Shop Owned Items" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />
<c:set var="cur" value="${not empty shopSettings.currencySymbol ? shopSettings.currencySymbol : 'LKR '}" />

<div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
    <div>
        <h4 class="font-luxury text-gold mb-1">Shop Owned Gold</h4>
        <p class="text-secondary small mb-0">Overdue pledges finalized by the shop. These items now belong to the shop.</p>
    </div>
    <a href="${pageContext.request.contextPath}/overdue-pawns" class="btn btn-outline-gold">
        <i class="bi bi-arrow-left me-1"></i>Back to Overdue
    </a>
</div>

<div class="luxury-card p-3 mb-4">
    <form method="get" action="${pageContext.request.contextPath}/owned-items" class="row g-2 align-items-end">
        <div class="col-md-8">
            <label class="form-label">Search Ticket / Customer / Gold</label>
            <input type="text" class="form-control" name="search" value="<c:out value='${search}'/>" placeholder="Ticket #, Customer, Gold Code">
        </div>
        <div class="col-md-4 d-flex gap-1">
            <button type="submit" class="btn btn-gold" title="Filter"><i class="bi bi-search"></i></button>
            <a href="${pageContext.request.contextPath}/owned-items" class="btn btn-outline-gold" title="Reset"><i class="bi bi-arrow-counterclockwise"></i></a>
        </div>
    </form>
</div>

<div class="luxury-card overflow-hidden">
    <div class="table-responsive">
        <table class="table table-luxury table-hover">
            <thead>
                <tr>
                    <th>Ticket #</th>
                    <th>Customer</th>
                    <th>Gold Item</th>
                    <th class="text-end">Weight</th>
                    <th class="text-end">Loan Amount</th>
                    <th>Due Date</th>
                    <th>Owned Date</th>
                    <th>Status</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="item" items="${ownedItems}">
                    <tr>
                        <td><span class="badge badge-gold">${item.pawnTicketNumber}</span></td>
                        <td>
                            <div class="fw-semibold"><span class="ql-link" data-ql-customer="${item.customerId}"><c:out value="${item.customerName}" /></span></div>
                            <div class="small text-secondary">${item.customerCode}</div>
                        </td>
                        <td>
                            <div class="fw-semibold"><span class="ql-link" data-ql-gold="${item.goldId}">${item.goldCode}</span></div>
                            <div class="small text-secondary"><span class="ql-link" data-ql-gold="${item.goldId}">${item.goldType} ${item.goldModel}</span></div>
                        </td>
                        <td class="text-end"><fmt:formatNumber value="${item.goldWeight}" pattern="#,##0.000"/> g</td>
                        <td class="text-end">${cur}<fmt:formatNumber value="${item.loanAmount}" pattern="#,##0.00"/></td>
                        <td class="small">${item.dueDate}</td>
                        <td class="small">${item.handoverDate}</td>
                        <td><span class="badge badge-gold">SHOP OWNED</span></td>
                    </tr>
                </c:forEach>
                <c:if test="${empty ownedItems}">
                    <tr><td colspan="8" class="text-center text-secondary py-5">No shop-owned items yet. Finalize an overdue pledge to add one.</td></tr>
                </c:if>
            </tbody>
        </table>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
