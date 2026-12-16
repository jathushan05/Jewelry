<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Customer Management" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />

<div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
    <div>
        <h4 class="font-luxury text-gold mb-1">Clientele Directory</h4>
        <p class="text-secondary small mb-0">Register, search, filter by area, and maintain customer profiles.</p>
    </div>
    <a href="${pageContext.request.contextPath}/customers?action=new" class="btn btn-gold">
        <i class="bi bi-person-plus me-2"></i>Register Customer
    </a>
</div>

<div class="luxury-card p-3 mb-4">
    <form method="get" action="${pageContext.request.contextPath}/customers" class="row g-2 align-items-end">
        <div class="col-12 col-md-5">
            <label class="form-label">Search Customer</label>
            <input type="text" class="form-control" name="search" value="<c:out value='${search}'/>"
                   placeholder="Search by Name, NIC, Contact, or Code">
        </div>
        <div class="col-12 col-md-4">
            <label class="form-label">Filter by Area</label>
            <select class="form-select" name="areaId">
                <option value="">All Areas</option>
                <c:forEach var="area" items="${areas}">
                    <option value="${area.id}" ${selectedAreaId == area.id ? 'selected' : ''}>
                        <c:out value="${area.areaName}" />
                    </option>
                </c:forEach>
            </select>
        </div>
        <div class="col-12 col-md-3 d-flex gap-1">
            <button type="submit" class="btn btn-gold" title="Filter"><i class="bi bi-search"></i></button>
            <a href="${pageContext.request.contextPath}/customers" class="btn btn-outline-gold" title="Reset"><i class="bi bi-arrow-counterclockwise"></i></a>
        </div>
    </form>
</div>

<div class="luxury-card overflow-hidden">
    <div class="table-responsive">
        <table class="table table-luxury table-hover">
            <thead>
                <tr>
                    <th>Code</th>
                    <th>Full Name</th>
                    <th>NIC Number</th>
                    <th>Contact</th>
                    <th>Area</th>
                    <th>Reg. Date</th>
                    <th class="text-end">Actions</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="c" items="${customers}">
                    <tr>
                        <td><span class="badge badge-gold ql-link" data-ql-customer="${c.id}">${c.customerCode}</span></td>
                        <td>
                            <div class="fw-semibold text-dark"><span class="ql-link" data-ql-customer="${c.id}"><c:out value="${c.fullName}" /></span></div>
                            <div class="small text-secondary text-truncate" style="max-width: 240px;"><c:out value="${c.address}" /></div>
                        </td>
                        <td><c:out value="${c.nicNumber}" /></td>
                        <td><c:out value="${c.contactNumber}" /></td>
                        <td><span class="badge badge-active">${c.areaName}</span></td>
                        <td class="text-secondary">${c.registrationDate}</td>
                        <td class="text-end text-nowrap">
                            <a href="${pageContext.request.contextPath}/customers?action=view&id=${c.id}"
                               class="btn btn-outline-gold btn-sm" title="View Portfolio">
                                <i class="bi bi-eye"></i>
                            </a>
                            <a href="${pageContext.request.contextPath}/customers?action=edit&id=${c.id}"
                               class="btn btn-outline-primary btn-sm" title="Edit">
                                <i class="bi bi-pencil"></i>
                            </a>
                            <c:if test="${currentUser.admin}">
                                <button type="button" class="btn btn-outline-danger btn-sm"
                                        data-delete-url="${pageContext.request.contextPath}/customers"
                                        data-delete-id="${c.id}"
                                        data-delete-name="${c.fullName} (${c.customerCode})"
                                        title="Delete">
                                    <i class="bi bi-trash"></i>
                                </button>
                            </c:if>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty customers}">
                    <tr>
                        <td colspan="7" class="text-center text-secondary py-5">
                            <i class="bi bi-people fs-3 d-block mb-2 text-gold"></i>
                            No customers match your filter criteria.
                        </td>
                    </tr>
                </c:if>
            </tbody>
        </table>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
