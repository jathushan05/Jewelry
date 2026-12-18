<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="isEdit" value="${not empty staff and staff.id > 0}" />
<c:set var="pageTitle" value="${isEdit ? 'Edit Staff Account' : 'Add Staff Account'}" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />

<div class="d-flex justify-content-between align-items-center mb-4">
    <div>
        <h4 class="font-luxury text-gold mb-1">${isEdit ? 'Update Staff Account' : 'Create New Staff Account'}</h4>
        <p class="text-secondary small mb-0">Passwords are encrypted with BCrypt before storage.</p>
    </div>
    <a href="${pageContext.request.contextPath}/staff" class="btn btn-outline-gold">
        <i class="bi bi-arrow-left me-1"></i>Back to Staff
    </a>
</div>

<div class="luxury-card p-4" style="max-width: 820px;">
    <form method="post" action="${pageContext.request.contextPath}/staff">
        <input type="hidden" name="action" value="${isEdit ? 'update' : 'create'}">
        <c:if test="${isEdit}">
            <input type="hidden" name="id" value="${staff.id}">
        </c:if>

        <div class="row g-3">
            <div class="col-md-6">
                <label class="form-label">Full Name *</label>
                <input type="text" class="form-control" name="fullName"
                       value="<c:out value='${staff.fullName}'/>" required>
            </div>
            <div class="col-md-6">
                <label class="form-label">Username *</label>
                <input type="text" class="form-control" name="username"
                       value="<c:out value='${staff.username}'/>" required>
            </div>
            <div class="col-md-6">
                <label class="form-label">Email</label>
                <input type="email" class="form-control" name="email"
                       value="<c:out value='${staff.email}'/>">
            </div>
            <div class="col-md-6">
                <label class="form-label">Phone</label>
                <div class="input-group">
                    <span class="input-group-text fw-semibold" style="background: #f2e8d6; color: #7a0810;">+94</span>
                    <input type="text" class="form-control" name="phone" id="staffPhoneInput"
                           value="<c:out value='${staff.phone}'/>"
                           maxlength="10" inputmode="numeric" pattern="[0-9]{9,10}"
                           title="Enter 9 or 10 digits (numbers only; +94 is added automatically)"
                           placeholder="771234567"
                           oninput="this.value = this.value.replace(/[^0-9]/g, '').slice(0, 10)">
                </div>
            </div>
            <div class="col-md-4">
                <label class="form-label">Role *</label>
                <select class="form-select" name="role" required>
                    <option value="STAFF" ${staff.role == 'STAFF' || empty staff.role ? 'selected' : ''}>STAFF</option>
                    <option value="ADMIN" ${staff.role == 'ADMIN' ? 'selected' : ''}>ADMIN</option>
                </select>
            </div>
            <div class="col-md-4">
                <label class="form-label">Status *</label>
                <select class="form-select" name="status" required>
                    <option value="ACTIVE" ${staff.status == 'ACTIVE' || empty staff.status ? 'selected' : ''}>ACTIVE</option>
                    <option value="INACTIVE" ${staff.status == 'INACTIVE' ? 'selected' : ''}>INACTIVE</option>
                </select>
            </div>
            <div class="col-md-4">
                <label class="form-label">${isEdit ? 'Reset Password (Optional)' : 'Password *'}</label>
                <input type="password" class="form-control" name="password" minlength="6"
                       ${isEdit ? '' : 'required'} placeholder="${isEdit ? 'Leave blank to keep' : 'Min 6 characters'}">
            </div>
        </div>

        <div class="mt-4 d-flex gap-2">
            <button type="submit" class="btn btn-gold px-4">
                <i class="bi bi-check-lg me-1"></i>${isEdit ? 'Save Staff Account' : 'Create Account'}
            </button>
            <a href="${pageContext.request.contextPath}/staff" class="btn btn-outline-secondary">Cancel</a>
        </div>
    </form>
</div>

<script>
    (function () {
        const phoneEl = document.getElementById('staffPhoneInput');
        if (phoneEl && phoneEl.value) {
            let v = phoneEl.value.trim();
            if (v.startsWith('+94')) v = v.substring(3).trim();
            else if (v.startsWith('94') && v.length === 11) v = v.substring(2);
            phoneEl.value = v.replace(/[^0-9]/g, '').slice(0, 10);
        }
    })();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
