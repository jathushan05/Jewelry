<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="isEdit" value="${not empty customer and customer.id > 0}" />
<c:set var="pageTitle" value="${isEdit ? 'Edit Customer' : 'Register Customer'}" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />

<div class="d-flex justify-content-between align-items-center mb-4">
    <div>
        <h4 class="font-luxury text-gold mb-1">${isEdit ? 'Update Customer Profile' : 'Register New Customer'}</h4>
        <p class="text-secondary small mb-0">Customer ID is generated automatically upon registration.</p>
    </div>
    <a href="${pageContext.request.contextPath}/customers" class="btn btn-outline-gold">
        <i class="bi bi-arrow-left me-1"></i>Back to Customers
    </a>
</div>

<div class="luxury-card p-4" style="max-width: 820px;">
    <form method="post" action="${pageContext.request.contextPath}/customers">
        <input type="hidden" name="action" value="${isEdit ? 'update' : 'create'}">
        <input type="hidden" name="returnTo" value="<c:out value='${not empty param.returnTo ? param.returnTo : returnTo}'/>">
        <c:if test="${isEdit}">
            <input type="hidden" name="id" value="${customer.id}">
        </c:if>

        <div class="row g-3">
            <c:if test="${isEdit and not empty customer.customerCode}">
                <div class="col-12">
                    <span class="badge badge-gold px-3 py-2">Customer Code: ${customer.customerCode}</span>
                </div>
            </c:if>

            <div class="col-md-6">
                <label class="form-label">Full Name *</label>
                <input type="text" class="form-control" name="fullName"
                       value="<c:out value='${customer.fullName}'/>" required placeholder="e.g. Nirmala Jayawardena">
            </div>

            <div class="col-md-6">
                <label class="form-label">NIC Number *</label>
                <input type="text" class="form-control" name="nicNumber"
                       value="<c:out value='${customer.nicNumber}'/>" required placeholder="e.g. 199065409988">
            </div>

            <div class="col-md-6">
                <label class="form-label">Contact Number *</label>
                <input type="text" class="form-control" name="contactNumber"
                       value="<c:out value='${customer.contactNumber}'/>" required placeholder="e.g. +94 77 123 4567">
            </div>

            <div class="col-md-6">
                <label class="form-label">Area *</label>
                <select class="form-select" name="areaId" required>
                    <option value="">-- Select Area --</option>
                    <c:forEach var="area" items="${areas}">
                        <option value="${area.id}" ${customer.areaId == area.id ? 'selected' : ''}>
                            <c:out value="${area.areaName}" />
                        </option>
                    </c:forEach>
                </select>
            </div>

            <div class="col-md-8">
                <label class="form-label">Address *</label>
                <input type="text" class="form-control" name="address"
                       value="<c:out value='${customer.address}'/>" required placeholder="Street address">
            </div>

            <div class="col-md-4">
                <label class="form-label">Registration Date *</label>
                <input type="date" class="form-control" name="registrationDate"
                       value="${not empty customer.registrationDate ? customer.registrationDate : (not empty regDateStr ? regDateStr : today)}" required>
            </div>
        </div>

        <div class="mt-4 d-flex gap-2">
            <button type="submit" class="btn btn-gold px-4">
                <i class="bi bi-check-lg me-1"></i>${isEdit ? 'Save Changes' : 'Register Customer'}
            </button>
            <a href="${pageContext.request.contextPath}/customers" class="btn btn-outline-secondary">Cancel</a>
        </div>
    </form>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
