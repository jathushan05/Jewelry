<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<aside class="sidebar no-print">
    <div class="sidebar-brand">
        <div class="brand-emblem">
            <img src="${pageContext.request.contextPath}/assets/images/shop-logo.jpeg" alt="Logo">
        </div>
        <div>
            <div class="brand-title font-luxury"><c:out value="${not empty shopSettings.shopName ? shopSettings.shopName : 'ABIR JEWELS'}" /></div>
            <div class="brand-subtitle"><c:out value="${not empty shopSettings.shopTagline ? shopSettings.shopTagline : 'Jewellery Suite'}" /></div>
        </div>
    </div>

    <nav class="sidebar-nav">
        <div class="nav-section-label group-toggle" role="button" tabindex="0" data-group="coreGroup" aria-expanded="false" title="Minimize / Maximize Core">
            <span>Core</span>
            <i class="bi bi-plus-square"></i>
        </div>
        <div id="coreGroup" class="nav-group collapsed">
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
        </div>

        <div class="nav-section-label group-toggle" role="button" tabindex="0" data-group="pawnGroup" aria-expanded="false" title="Minimize / Maximize Pawnbroking">
            <span>Pawnbroking</span>
            <i class="bi bi-plus-square"></i>
        </div>
        <div id="pawnGroup" class="nav-group collapsed">
        <a href="${pageContext.request.contextPath}/today-stats"
           class="sidebar-link ${activePath == '/today-stats' ? 'active' : ''}">
            <i class="bi bi-calendar-check"></i>
            <span>Today Stats</span>
        </a>


        <a href="${pageContext.request.contextPath}/pawns"
           class="sidebar-link ${activePath == '/pawns' ? 'active' : ''}">
            <i class="bi bi-file-earmark-text"></i>
            <span>Pawn Agreements</span>
        </a>

        <a href="${pageContext.request.contextPath}/repayments"
           class="sidebar-link ${activePath == '/repayments' ? 'active' : ''}">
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
        </div>


        <c:if test="${currentUser.admin}">
            <div class="nav-section-label group-toggle" role="button" tabindex="0" data-group="adminGroup" aria-expanded="false" title="Minimize / Maximize Administration">
            <span>Administration</span>
            <i class="bi bi-plus-square"></i>
        </div>
        <div id="adminGroup" class="nav-group collapsed">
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
            </div>
        </c:if>

        <div class="nav-section-label group-toggle" role="button" tabindex="0" data-group="systemGroup" aria-expanded="false" title="Minimize / Maximize System">
            <span>System</span>
            <i class="bi bi-plus-square"></i>
        </div>
        <div id="systemGroup" class="nav-group collapsed">
        <a href="${pageContext.request.contextPath}/settings"
           class="sidebar-link ${activePath == '/settings' ? 'active' : ''}">
            <i class="bi bi-gear"></i>
            <span>Settings</span>
        </a>

        <a href="${pageContext.request.contextPath}/logout"
           class="sidebar-link logout-link">
            <i class="bi bi-box-arrow-right"></i>
            <span>Logout</span>
        </a>
        </div>
    </nav>

    <div class="sidebar-footer">
        <div class="d-flex align-items-center justify-content-between gap-2">
            <div class="d-flex align-items-center gap-2 text-truncate">
                <c:choose>
                    <c:when test="${not empty currentUser.profilePhoto}">
                        <img src="${currentUser.profilePhoto}" alt="Avatar" class="rounded-circle flex-shrink-0"
                             style="width: 32px; height: 32px; object-fit: cover; border: 1.5px solid var(--amber);">
                    </c:when>
                    <c:otherwise>
                        <div class="rounded-circle d-flex align-items-center justify-content-center flex-shrink-0"
                             style="width: 32px; height: 32px; background: #faf4e1; border: 1px solid var(--border-strong);">
                            <i class="bi bi-person-fill text-gold"></i>
                        </div>
                    </c:otherwise>
                </c:choose>
                <div class="text-truncate">
                    <div class="small fw-semibold text-dark text-truncate"><c:out value="${currentUser.fullName}" /></div>
                    <div class="text-muted" style="font-size: 0.72rem;">${currentUser.staffCode} • ${currentUser.role}</div>
                </div>
            </div>
            <span class="badge badge-active rounded-pill" style="font-size: 0.65rem;">ONLINE</span>
        </div>
    </div>
</aside>
<style>
    .group-toggle { display: flex; justify-content: space-between; align-items: center; cursor: pointer; user-select: none; }
    .group-toggle i { font-size: 1rem; }
    .nav-group.collapsed { display: none; }
</style>
<script>
    (function () {
        // On every page load all groups start minimized; only the group holding the current page is opened.
        document.querySelectorAll('.group-toggle').forEach(function (t) {
            var g = document.getElementById(t.getAttribute('data-group'));
            var ic = t.querySelector('i');
            function apply(min) {
                g.classList.toggle('collapsed', min);
                t.setAttribute('aria-expanded', String(!min));
                ic.className = min ? 'bi bi-plus-square' : 'bi bi-dash-square';
            }
            apply(g.querySelector('.sidebar-link.active') === null);
            function toggle() { apply(!g.classList.contains('collapsed')); }
            t.addEventListener('click', toggle);
            t.addEventListener('keydown', function (e) { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); toggle(); } });
        });
    })();
</script>
