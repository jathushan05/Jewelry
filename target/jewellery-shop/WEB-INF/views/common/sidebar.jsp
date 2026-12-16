<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<aside class="sidebar no-print">
    <div class="sidebar-brand">
        <div class="brand-emblem">
            <img src="${pageContext.request.contextPath}/assets/images/shop-logo.jpeg" alt="Logo">
        </div>
        <div>
            <div class="brand-title font-luxury">ABIR JEWELS</div>
            <div class="brand-subtitle">Jewellery Suite</div>
        </div>
    </div>

    <nav class="sidebar-nav">
        <div class="nav-section-label">Core</div>
        <a href="${pageContext.request.contextPath}/dashboard"
           class="sidebar-link ${activePath == '/dashboard' ? 'active' : ''}">
            <i class="bi bi-speedometer2"></i>
            <span>Dashboard</span>
        </a>

        <a href="${pageContext.request.contextPath}/customers"
           class="sidebar-link ${activePath == '/customers' ? 'active' : ''}">
            <i class="bi bi-people"></i>
            <span>Customers</span>
        </a>

        <a href="${pageContext.request.contextPath}/today-stats"
           class="sidebar-link ${activePath == '/today-stats' ? 'active' : ''}">
            <i class="bi bi-calendar-check"></i>
            <span>Today Stats</span>
        </a>



        <div class="nav-section-label">Pawnbroking</div>

        <a href="${pageContext.request.contextPath}/pawns"
           class="sidebar-link ${activePath == '/pawns' ? 'active' : ''}">
            <i class="bi bi-file-earmark-text"></i>
            <span>Pawn Agreements</span>
        </a>

        <a href="${pageContext.request.contextPath}/repayments"
           class="sidebar-link ${activePath == '/repayments' || activePath == '/redemption' ? 'active' : ''}">
            <i class="bi bi-cash-stack"></i>
            <span>Repayments</span>
        </a>

        <a href="${pageContext.request.contextPath}/overdue-pawns"
           class="sidebar-link ${activePath == '/overdue-pawns' ? 'active' : ''}">
            <i class="bi bi-exclamation-octagon"></i>
            <span>Overdue</span>
        </a>

        <a href="${pageContext.request.contextPath}/owned-items"
           class="sidebar-link ${activePath == '/owned-items' ? 'active' : ''}">
            <i class="bi bi-box-seam"></i>
            <span>Owned Items</span>
        </a>


        <c:if test="${currentUser.admin}">
            <div class="nav-section-label">Administration</div>
            <a href="${pageContext.request.contextPath}/areas"
               class="sidebar-link ${activePath == '/areas' ? 'active' : ''}">
                <i class="bi bi-geo-alt"></i>
                <span>Area Management</span>
            </a>

            <a href="${pageContext.request.contextPath}/staff"
               class="sidebar-link ${activePath == '/staff' ? 'active' : ''}">
                <i class="bi bi-person-badge"></i>
                <span>Staff Management</span>
            </a>

            <a href="${pageContext.request.contextPath}/reports"
               class="sidebar-link ${activePath == '/reports' ? 'active' : ''}">
                <i class="bi bi-file-earmark-bar-graph"></i>
                <span>Reports</span>
            </a>
        </c:if>

        <div class="nav-section-label">System</div>
        <a href="${pageContext.request.contextPath}/settings"
           class="sidebar-link ${activePath == '/settings' || activePath == '/interest-config' ? 'active' : ''}">
            <i class="bi bi-gear"></i>
            <span>Settings</span>
        </a>

        <a href="${pageContext.request.contextPath}/logout"
           class="sidebar-link logout-link">
            <i class="bi bi-box-arrow-right"></i>
            <span>Logout</span>
        </a>
    </nav>

    <div class="sidebar-footer">
        <div class="d-flex align-items-center justify-content-between">
            <div class="text-truncate">
                <div class="small fw-semibold text-dark text-truncate">${currentUser.fullName}</div>
                <div class="text-muted" style="font-size: 0.72rem;">${currentUser.staffCode} • ${currentUser.role}</div>
            </div>
            <span class="badge badge-active rounded-pill" style="font-size: 0.65rem;">ONLINE</span>
        </div>
    </div>
</aside>
