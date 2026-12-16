<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${not empty pageTitle ? pageTitle : 'Dashboard'} — ${not empty shopSettings.shopName ? shopSettings.shopName : 'Aurelia Royal Jewellers'}</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Cinzel:wght@600;700&family=Plus+Jakarta+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/assets/css/theme.css?v=pale-gold-1" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/assets/css/emerald.css?v=3" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.4/dist/chart.umd.min.js"></script>
</head>
<body>
<div class="sidebar-backdrop" id="sidebarBackdrop"></div>
<div class="app-shell">
    <jsp:include page="/WEB-INF/views/common/sidebar.jsp" />
    <div class="main-wrapper">
        <header class="topbar no-print">
            <div class="d-flex align-items-center gap-3">
                <button class="btn btn-outline-gold btn-sm px-2 py-1" id="sidebarToggle" type="button" aria-label="Toggle Menu">
                    <i class="bi bi-list fs-5"></i>
                </button>
                <div>
                    <h5 class="mb-0 font-luxury text-gold">${not empty pageTitle ? pageTitle : 'Dashboard'}</h5>
                </div>
            </div>
            <div class="d-flex align-items-center gap-3">
                <div class="d-flex align-items-center gap-1 small px-3 py-1 rounded-pill fw-semibold text-gold"
                     id="liveClock" style="background: #faf4e1; border: 1px solid #e6d298;">
                    <i class="bi bi-clock me-1"></i><span id="liveClockText">--:--:--</span>
                </div>
                <c:if test="${not empty shopSettings}">
                    <div class="d-none d-xl-flex align-items-center gap-2 small px-3 py-1 rounded-pill"
                         style="background: #faf4e1; border: 1px solid #e6d298;">
                        <span class="text-gold fw-semibold"><i class="bi bi-gem me-1"></i>Today's Gold/g:</span>
                        <span class="text-secondary">24K: <strong class="text-dark">${shopSettings.currencySymbol}<fmt:formatNumber value="${shopSettings.rate24k}" pattern="#,##0"/></strong></span>
                        <span class="text-muted">|</span>
                        <span class="text-secondary">22K: <strong class="text-dark">${shopSettings.currencySymbol}<fmt:formatNumber value="${shopSettings.rate22k}" pattern="#,##0"/></strong></span>
                        <span class="text-muted">|</span>
                        <span class="text-secondary">18K: <strong class="text-dark">${shopSettings.currencySymbol}<fmt:formatNumber value="${shopSettings.rate18k}" pattern="#,##0"/></strong></span>
                    </div>
                </c:if>
                <c:set var="notifCount" value="${(not empty termFinishedPlans ? termFinishedPlans.size() : 0) + (not empty dueSoonPawns ? dueSoonPawns.size() : 0)}" />
                <div class="dropdown">
                    <button class="btn btn-outline-gold btn-sm position-relative px-2 py-1" type="button"
                            data-bs-toggle="dropdown" aria-expanded="false" title="Notifications">
                        <i class="bi bi-bell fs-6"></i>
                        <c:if test="${notifCount > 0}">
                            <span class="position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger"
                                  style="font-size: 0.65rem;">
                                ${notifCount}
                            </span>
                        </c:if>
                    </button>
                    <div class="dropdown-menu dropdown-menu-end shadow-lg p-0" style="width: 360px; border: 1px solid var(--border-subtle);">
                        <div class="p-3 border-bottom d-flex justify-content-between align-items-center"
                             style="background: #faf4e1; border-color: var(--border-subtle) !important;">
                            <span class="fw-bold text-gold small"><i class="bi bi-bell-fill me-1"></i>Notifications</span>
                            <span class="badge badge-gold">${notifCount}</span>
                        </div>
                        <div style="max-height: 320px; overflow-y: auto;">
                            <c:if test="${not empty dueSoonPawns}">
                                <div class="px-3 pt-2 pb-1 small fw-semibold text-gold">Pawn due within 1 month</div>
                                <c:forEach var="dp" items="${dueSoonPawns}">
                                    <a href="${pageContext.request.contextPath}/overdue-pawns?search=${dp.pawnTicketNumber}"
                                       class="dropdown-item py-2 px-3 border-bottom text-wrap" style="border-color: #f3eee2 !important;">
                                        <div class="d-flex justify-content-between align-items-center">
                                            <span class="fw-semibold small text-dark">${dp.pawnTicketNumber} — <c:out value="${dp.customerName}" /></span>
                                            <c:choose>
                                                <c:when test="${dp.overdueDays > 0}">
                                                    <span class="badge badge-overdue" style="font-size: 0.65rem;">${dp.overdueDays}d overdue</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge badge-gold" style="font-size: 0.65rem;">Due ${dp.dueDate}</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </div>
                                        <div class="text-secondary" style="font-size: 0.75rem;">
                                            ${dp.goldCode} • Due: ${dp.dueDate}
                                        </div>
                                    </a>
                                </c:forEach>
                            </c:if>
                            <c:forEach var="tp" items="${termFinishedPlans}">
                                <a href="${pageContext.request.contextPath}/payment-plans"
                                   class="dropdown-item py-2 px-3 border-bottom text-wrap" style="border-color: #f3eee2 !important;">
                                    <div class="d-flex justify-content-between align-items-center">
                                        <span class="fw-semibold small text-dark">${tp.planCode} — <c:out value="${tp.customerName}" /></span>
                                        <span class="badge ${tp.remainingBalance > 0 ? 'badge-overdue' : 'badge-completed'}" style="font-size: 0.65rem;">
                                            ${tp.numberOfMonths}M Finished
                                        </span>
                                    </div>
                                    <div class="text-secondary" style="font-size: 0.75rem;">
                                        Ended: ${tp.endDate} •
                                        <c:choose>
                                            <c:when test="${tp.remainingBalance > 0}">
                                                <span class="text-danger fw-semibold">Bal: ${shopSettings.currencySymbol}<fmt:formatNumber value="${tp.remainingBalance}" pattern="#,##0.00"/></span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="text-success fw-semibold">Fully Paid</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                </a>
                            </c:forEach>
                            <c:if test="${empty termFinishedPlans and empty dueSoonPawns}">
                                <div class="p-3 text-center text-secondary small">No pawn due or plan notifications.</div>
                            </c:if>
                        </div>
                    </div>
                </div>
                <div class="d-flex align-items-center gap-2">
                    <span class="badge badge-gold px-2 py-1">${currentUser.role}</span>
                    <span class="small fw-semibold d-none sm-inline d-sm-inline">${currentUser.fullName}</span>
                </div>
            </div>
        </header>

        <main class="page-content">
            <c:if test="${not empty flashSuccess}">
                <div class="alert alert-success alert-dismissible fade show alert-auto-dismiss border-0 shadow-sm mb-4"
                     style="background: #dcfce7; color: #166534; border-left: 4px solid #16a34a !important;" role="alert">
                    <i class="bi bi-check-circle-fill me-2"></i><c:out value="${flashSuccess}" />
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            </c:if>
            <c:if test="${not empty flashError}">
                <div class="alert alert-danger alert-dismissible fade show alert-auto-dismiss border-0 shadow-sm mb-4"
                     style="background: #fee2e2; color: #991b1b; border-left: 4px solid #dc2626 !important;" role="alert">
                    <i class="bi bi-exclamation-triangle-fill me-2"></i><c:out value="${flashError}" />
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            </c:if>
            <c:if test="${not empty error}">
                <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm mb-4"
                     style="background: #fee2e2; color: #991b1b; border-left: 4px solid #dc2626 !important;" role="alert">
                    <i class="bi bi-exclamation-triangle-fill me-2"></i><c:out value="${error}" />
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            </c:if>
