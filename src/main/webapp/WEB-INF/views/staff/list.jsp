<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Staff Management" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />

<div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
    <div>
        <h4 class="font-luxury text-gold mb-1">Staff &amp; Administrator Accounts</h4>
        <p class="text-secondary small mb-0">Manage staff credentials, assign roles, and activate or deactivate access.</p>
    </div>
    <a href="${pageContext.request.contextPath}/staff?action=new" class="btn btn-gold">
        <i class="bi bi-person-plus me-2"></i>Add Staff Account
    </a>
</div>

<div class="luxury-card p-3 mb-4">
    <form method="get" action="${pageContext.request.contextPath}/staff" class="row g-2 align-items-end">
        <div class="col-12 col-md-4">
            <label class="form-label">Search Staff</label>
            <input type="text" class="form-control" name="search" value="<c:out value='${search}'/>"
                   placeholder="Name, Username, Code, Email">
        </div>
        <div class="col-6 col-md-2">
            <label class="form-label">Role</label>
            <select class="form-select" name="role">
                <option value="">All Roles</option>
                <option value="ADMIN" ${selectedRole == 'ADMIN' ? 'selected' : ''}>ADMIN</option>
                <option value="STAFF" ${selectedRole == 'STAFF' ? 'selected' : ''}>STAFF</option>
            </select>
        </div>
        <div class="col-6 col-md-2">
            <label class="form-label">Status</label>
            <select class="form-select" name="status">
                <option value="">All</option>
                <option value="ACTIVE" ${selectedStatus == 'ACTIVE' ? 'selected' : ''}>ACTIVE</option>
                <option value="INACTIVE" ${selectedStatus == 'INACTIVE' ? 'selected' : ''}>INACTIVE</option>
            </select>
        </div>
        <div class="col-12 col-md-4 d-flex gap-1">
            <button type="submit" class="btn btn-gold" title="Filter"><i class="bi bi-search"></i></button>
            <a href="${pageContext.request.contextPath}/staff" class="btn btn-outline-gold" title="Reset"><i class="bi bi-arrow-counterclockwise"></i></a>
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
                    <th>Username</th>
                    <th>Contact</th>
                    <th>Role</th>
                    <th>Status</th>
                    <th class="text-end">Actions</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="s" items="${staffList}">
                    <tr>
                        <td><span class="badge badge-gold">${s.staffCode}</span></td>
                        <td class="fw-semibold text-dark"><c:out value="${s.fullName}" /></td>
                        <td><code><c:out value="${s.username}" /></code></td>
                        <td>
                            <div class="small"><c:out value="${s.phone}" /></div>
                            <div class="small text-secondary"><c:out value="${s.email}" /></div>
                        </td>
                        <td><span class="badge ${s.admin ? 'badge-gold' : 'badge-completed'}">${s.role}</span></td>
                        <td>
                            <span class="badge ${s.active ? 'badge-active' : 'badge-inactive'}">${s.status}</span>
                        </td>
                        <td class="text-end text-nowrap">
                            <c:if test="${s.id != currentUser.id}">
                                <form method="post" action="${pageContext.request.contextPath}/staff" class="d-inline">
                                    <input type="hidden" name="action" value="toggleStatus">
                                    <input type="hidden" name="id" value="${s.id}">
                                    <button type="submit" class="btn btn-outline-warning btn-sm"
                                            title="${s.active ? 'Deactivate' : 'Activate'}">
                                        <i class="bi ${s.active ? 'bi-person-slash' : 'bi-person-check'}"></i>
                                    </button>
                                </form>
                            </c:if>
                            <a href="${pageContext.request.contextPath}/staff?action=edit&id=${s.id}"
                               class="btn btn-outline-primary btn-sm" title="Edit">
                                <i class="bi bi-pencil"></i>
                            </a>
                            <c:if test="${s.id != currentUser.id}">
                                <button type="button" class="btn btn-outline-danger btn-sm"
                                        data-delete-url="${pageContext.request.contextPath}/staff"
                                        data-delete-id="${s.id}"
                                        data-delete-name="${s.fullName} (${s.username})"
                                        title="Delete">
                                    <i class="bi bi-trash"></i>
                                </button>
                            </c:if>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty staffList}">
                    <tr><td colspan="7" class="text-center text-secondary py-5">No staff accounts found.</td></tr>
                </c:if>
            </tbody>
        </table>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
