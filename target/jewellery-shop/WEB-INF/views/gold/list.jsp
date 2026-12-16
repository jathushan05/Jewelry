<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Gold Management" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />
<c:set var="cur" value="${not empty shopSettings.currencySymbol ? shopSettings.currencySymbol : 'LKR '}" />

<div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
    <div>
        <h4 class="font-luxury text-gold mb-1">Gold Inventory &amp; Valuation</h4>
        <p class="text-secondary small mb-0">Manage 24K, 22K, and 18K jewellery items, start dates, and time periods.</p>
    </div>
    <a href="${pageContext.request.contextPath}/gold?action=new" class="btn btn-gold">
        <i class="bi bi-plus-circle me-2"></i>Add Gold Details
    </a>
</div>

<div class="luxury-card p-3 mb-4">
    <form method="get" action="${pageContext.request.contextPath}/gold" class="row g-2 align-items-end">
        <div class="col-12 col-md-5">
            <label class="form-label">Search Gold Items</label>
            <input type="text" class="form-control" name="search" value="<c:out value='${search}'/>"
                   placeholder="Gold Code, Customer Name, Model...">
        </div>
        <div class="col-12 col-md-4">
            <label class="form-label">Filter by Gold Type</label>
            <select class="form-select" name="goldType">
                <option value="">All Karats</option>
                <c:forEach var="kt" items="${shopSettings.allKaratLabels}">
                    <option value="${kt}" ${selectedGoldType == kt ? 'selected' : ''}>${kt}</option>
                </c:forEach>
            </select>
        </div>
        <div class="col-12 col-md-3 d-flex gap-1">
            <button type="submit" class="btn btn-gold" title="Filter"><i class="bi bi-search"></i></button>
            <a href="${pageContext.request.contextPath}/gold" class="btn btn-outline-gold" title="Reset"><i class="bi bi-arrow-counterclockwise"></i></a>
        </div>
    </form>
</div>

<div class="luxury-card overflow-hidden">
    <div class="table-responsive">
        <table class="table table-luxury table-hover">
            <thead>
                <tr>
                    <th>Gold ID</th>
                    <th>Customer</th>
                    <th>Type &amp; Model</th>
                    <th class="text-end">Weight (g)</th>
                    <th class="text-end">Rate / g</th>
                    <th>Start Date</th>
                    <th>Time Period</th>
                    <th class="text-end">Total Price</th>
                    <th class="text-end">Actions</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="g" items="${goldList}">
                    <tr>
                        <td><span class="badge badge-gold ql-link" data-ql-gold="${g.id}">${g.goldCode}</span></td>
                        <td>
                            <div class="fw-semibold"><span class="ql-link" data-ql-customer="${g.customerId}"><c:out value="${g.customerName}" /></span></div>
                            <div class="small text-secondary">${g.customerCode}</div>
                        </td>
                        <td>
                            <span class="badge badge-active me-1 ql-link" data-ql-gold="${g.id}">${g.goldType}</span>
                            <span class="ql-link" data-ql-gold="${g.id}">${g.goldModel}</span>
                        </td>
                        <td class="text-end"><fmt:formatNumber value="${g.goldWeight}" pattern="#,##0.000"/> g</td>
                        <td class="text-end">${cur}<fmt:formatNumber value="${g.pricePerGram}" pattern="#,##0.00"/></td>
                        <td class="text-secondary">${g.startDate}</td>
                        <td><span class="badge badge-gold">${g.timePeriod} Months</span></td>
                        <td class="text-end fw-bold text-gold">${cur}<fmt:formatNumber value="${g.totalGoldPrice}" pattern="#,##0.00"/></td>
                        <td class="text-end text-nowrap">
                            <a href="${pageContext.request.contextPath}/gold?action=edit&id=${g.id}"
                               class="btn btn-outline-primary btn-sm" title="Edit">
                                <i class="bi bi-pencil"></i>
                            </a>
                            <button type="button" class="btn btn-outline-danger btn-sm"
                                    data-delete-url="${pageContext.request.contextPath}/gold"
                                    data-delete-id="${g.id}"
                                    data-delete-name="${g.goldCode} (${g.goldType} ${g.goldModel})"
                                    title="Delete">
                                <i class="bi bi-trash"></i>
                            </button>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty goldList}">
                    <tr>
                        <td colspan="9" class="text-center text-secondary py-5">No gold records found.</td>
                    </tr>
                </c:if>
            </tbody>
        </table>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
