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
    <link href="${pageContext.request.contextPath}/assets/css/light.css?v=16" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/assets/css/motion.css?v=1" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.4/dist/chart.umd.min.js"></script>
</head>
<body>
<style>
    .notif-item.read { opacity: .5; }
    .notif-item.read .notif-tick i::before { content: "\f26b"; }
    .notif-item.read .notif-tick { pointer-events: none; }
    .flip-clock { display: flex; align-items: center; gap: 4px; padding: 4px 8px; border-radius: 8px;
        background: #efe9cf; border: 1px solid #d8cfa6; box-shadow: 0 2px 6px rgba(0,0,0,.15); }
    .flip-clock .fc-card { position: relative; width: 22px; height: 32px; line-height: 32px; text-align: center;
        background: #4a2c4f; color: #f5a800; font: 600 22px Georgia, 'Times New Roman', serif; border-radius: 4px; overflow: hidden; }
    .flip-clock .fc-card::after { content: ''; position: absolute; left: 0; right: 0; top: 50%; height: 1px; background: rgba(0,0,0,.55); }
    .flip-clock .fc-card.flip { animation: fcFlip .45s ease-in-out; }
    @keyframes fcFlip { 0% { transform: rotateX(0); } 50% { transform: rotateX(90deg); } 100% { transform: rotateX(0); } }
    .flip-clock .fc-sep { width: 3px; height: 14px; background: #8b7a9a; border-radius: 1px; margin: 0 1px; }
    .flip-clock .fc-side { display: flex; flex-direction: column; align-items: center; margin-left: 4px; font-size: 9px; line-height: 1.2; color: #4a2c4f; }
    .flip-clock .fc-side b { font-weight: 700; }
    .flip-clock .fc-side i { font-style: normal; color: #d9531e; }
</style>
<div class="sidebar-backdrop" id="sidebarBackdrop"></div>
<div class="jewellery-bg-layer no-print" aria-hidden="true">
    <i class="bi bi-gem jbg-item is-diamond"></i>
    <i class="bi bi-stars jbg-item"></i>
    <i class="bi bi-coin jbg-item"></i>
    <i class="bi bi-gem jbg-item"></i>
    <i class="bi bi-award jbg-item is-diamond"></i>
    <i class="bi bi-stars jbg-item"></i>
</div>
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
                <div class="flip-clock" id="flipClock" title="Current time">
                    <span class="fc-card" data-d="0">0</span><span class="fc-card" data-d="1">0</span>
                    <span class="fc-sep"></span>
                    <span class="fc-card" data-d="2">0</span><span class="fc-card" data-d="3">0</span>
                    <span class="fc-side"><b id="fcAmPm">AM</b><i id="fcSec">00</i></span>
                </div>
                <c:if test="${not empty shopSettings}">
                    <div class="d-none d-xl-flex align-items-center gap-2 small px-3 py-1 rounded-pill"
                         style="background: rgba(255, 255, 255, 0.72); backdrop-filter: blur(14px); -webkit-backdrop-filter: blur(14px); border: 1px solid rgba(255, 255, 255, 0.9); box-shadow: 0 3px 10px rgba(15, 58, 79, 0.06), inset 0 1px 0 rgba(255,255,255,0.95);">
                        <span class="text-gold fw-semibold"><i class="bi bi-gem me-1"></i>Today's Gold/g:</span>
                        <span class="text-secondary">24K: <strong class="text-dark" id="hdrRate24k">${shopSettings.currencySymbol}<fmt:formatNumber value="${shopSettings.rate24k}" pattern="#,##0"/></strong></span>
                        <span class="text-muted">|</span>
                        <span class="text-secondary">22K: <strong class="text-dark" id="hdrRate22k">${shopSettings.currencySymbol}<fmt:formatNumber value="${shopSettings.rate22k}" pattern="#,##0"/></strong></span>
                        <span class="text-muted">|</span>
                        <span class="text-secondary">18K: <strong class="text-dark" id="hdrRate18k">${shopSettings.currencySymbol}<fmt:formatNumber value="${shopSettings.rate18k}" pattern="#,##0"/></strong></span>
                    </div>
                </c:if>
                <c:set var="notifCount" value="${(not empty termFinishedPlans ? termFinishedPlans.size() : 0) + (not empty dueSoonPawns ? dueSoonPawns.size() : 0)}" />
                <div class="dropdown">
                    <button class="btn btn-outline-gold btn-sm position-relative px-2 py-1" type="button"
                            data-bs-toggle="dropdown" aria-expanded="false" title="Notifications">
                        <i class="bi bi-bell fs-6"></i>
                        <c:if test="${notifCount > 0}">
                            <span class="notif-badge position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger"
                                  style="font-size: 0.65rem;">
                                ${notifCount}
                            </span>
                        </c:if>
                    </button>
                    <div class="dropdown-menu dropdown-menu-end shadow-lg p-0" style="width: 360px; border: 1px solid var(--border-subtle);">
                        <div class="p-3 border-bottom d-flex justify-content-between align-items-center"
                             style="background: #faf4e1; border-color: var(--border-subtle) !important;">
                            <span class="fw-bold text-gold small"><i class="bi bi-bell-fill me-1"></i>Notifications</span>
                            <span class="notif-badge-head d-flex align-items-center gap-2"><button type="button" class="btn btn-sm btn-outline-gold py-0 px-2" id="notifReadAll" title="Mark all as read" style="font-size:.7rem;min-height:0"><i class="bi bi-check2-all"></i> All</button><span class="badge badge-gold notif-badge">${notifCount}</span></span>
                        </div>
                        <div style="max-height: 360px; overflow-y: auto;">
                            <c:if test="${not empty dayBeforePawns}">
                                <div class="px-3 pt-2 pb-1 small fw-bold text-danger"><i class="bi bi-alarm me-1"></i>Day Before / Due Today Reminder</div>
                                <c:forEach var="dp" items="${dayBeforePawns}">
                                    <div class="notif-item d-flex align-items-stretch" data-nid="pawn-1d-${dp.id}-${dp.dueDate}">
                                    <a href="${pageContext.request.contextPath}/pawns?pawnType=${dp.pawnType}&search=${dp.pawnTicketNumber}#pawn-row-${dp.id}"
                                       class="dropdown-item py-2 px-3 border-bottom text-wrap flex-grow-1" style="border-color: #f3eee2 !important;">
                                        <div class="d-flex justify-content-between align-items-center">
                                            <span class="fw-semibold small text-dark">${dp.pawnTicketNumber} — <c:out value="${dp.customerName}" /></span>
                                            <c:choose>
                                                <c:when test="${dp.daysUntilDue == 0}">
                                                    <span class="badge badge-overdue" style="font-size: 0.65rem;">Due Today</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge badge-overdue" style="font-size: 0.65rem;">1 Day Left (Tomorrow)</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </div>
                                        <div class="text-secondary" style="font-size: 0.75rem;">
                                            ${dp.pawnTypeLabel} • ${dp.goldCode} • Due: ${dp.dueDate}
                                        </div>
                                    </a>
                                    <button type="button" class="notif-tick btn btn-link text-success px-2 border-bottom" title="Mark as read"><i class="bi bi-check-circle"></i></button>
                                    </div>
                                </c:forEach>
                            </c:if>

                            <c:if test="${not empty monthBeforePawns}">
                                <div class="px-3 pt-2 pb-1 small fw-semibold text-gold"><i class="bi bi-calendar-event me-1"></i>1 Month Before Reminder</div>
                                <c:forEach var="dp" items="${monthBeforePawns}">
                                    <div class="notif-item d-flex align-items-stretch" data-nid="pawn-1m-${dp.id}-${dp.dueDate}">
                                    <a href="${pageContext.request.contextPath}/pawns?pawnType=${dp.pawnType}&search=${dp.pawnTicketNumber}#pawn-row-${dp.id}"
                                       class="dropdown-item py-2 px-3 border-bottom text-wrap flex-grow-1" style="border-color: #f3eee2 !important;">
                                        <div class="d-flex justify-content-between align-items-center">
                                            <span class="fw-semibold small text-dark">${dp.pawnTicketNumber} — <c:out value="${dp.customerName}" /></span>
                                            <span class="badge badge-gold" style="font-size: 0.65rem;">In ${dp.daysUntilDue} days</span>
                                        </div>
                                        <div class="text-secondary" style="font-size: 0.75rem;">
                                            ${dp.pawnTypeLabel} • ${dp.goldCode} • Due: ${dp.dueDate}
                                        </div>
                                    </a>
                                    <button type="button" class="notif-tick btn btn-link text-success px-2 border-bottom" title="Mark as read"><i class="bi bi-check-circle"></i></button>
                                    </div>
                                </c:forEach>
                            </c:if>

                            <c:if test="${not empty overdueNotifPawns}">
                                <div class="px-3 pt-2 pb-1 small fw-semibold text-danger"><i class="bi bi-exclamation-octagon me-1"></i>Overdue Pawns</div>
                                <c:forEach var="dp" items="${overdueNotifPawns}">
                                    <div class="notif-item d-flex align-items-stretch" data-nid="pawn-ov-${dp.id}-${dp.dueDate}">
                                    <a href="${pageContext.request.contextPath}/overdue-pawns?pawnType=${dp.pawnType}&search=${dp.pawnTicketNumber}#overdue-row-${dp.id}"
                                       class="dropdown-item py-2 px-3 border-bottom text-wrap flex-grow-1" style="border-color: #f3eee2 !important;">
                                        <div class="d-flex justify-content-between align-items-center">
                                            <span class="fw-semibold small text-dark">${dp.pawnTicketNumber} — <c:out value="${dp.customerName}" /></span>
                                            <span class="badge badge-overdue" style="font-size: 0.65rem;">${dp.overdueDays}d overdue</span>
                                        </div>
                                        <div class="text-secondary" style="font-size: 0.75rem;">
                                            ${dp.pawnTypeLabel} • ${dp.goldCode} • Due: ${dp.dueDate}
                                        </div>
                                    </a>
                                    <button type="button" class="notif-tick btn btn-link text-success px-2 border-bottom" title="Mark as read"><i class="bi bi-check-circle"></i></button>
                                    </div>
                                </c:forEach>
                            </c:if>

                            <c:if test="${not empty termFinishedPlans}">
                                <div class="px-3 pt-2 pb-1 small fw-semibold text-gold"><i class="bi bi-card-checklist me-1"></i>Payment Plan Reminders</div>
                                <c:forEach var="tp" items="${termFinishedPlans}">
                                    <div class="notif-item d-flex align-items-stretch" data-nid="plan-${tp.planCode}-${tp.endDate}">
                                    <a href="${pageContext.request.contextPath}/payment-plans?search=${tp.planCode}#plan-row-${tp.id}"
                                       class="dropdown-item py-2 px-3 border-bottom text-wrap flex-grow-1" style="border-color: #f3eee2 !important;">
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
                                    <button type="button" class="notif-tick btn btn-link text-success px-2 border-bottom" title="Mark as read"><i class="bi bi-check-circle"></i></button>
                                    </div>
                                </c:forEach>
                            </c:if>
                            <c:if test="${empty termFinishedPlans and empty dueSoonPawns}">
                                <div class="p-3 text-center text-secondary small">No pawn due or plan notifications.</div>
                            </c:if>
                        </div>
                    </div>
                </div>
                <a href="${pageContext.request.contextPath}/settings" class="d-flex align-items-center gap-2 text-decoration-none text-dark" title="Profile &amp; Settings">
                    <c:if test="${not empty currentUser.profilePhoto}">
                        <img src="${currentUser.profilePhoto}" alt="Profile" class="rounded-circle"
                             style="width: 30px; height: 30px; object-fit: cover; border: 1.5px solid var(--amber);">
                    </c:if>
                    <span class="badge badge-gold px-2 py-1">${currentUser.role}</span>
                    <span class="small fw-semibold d-none sm-inline d-sm-inline"><c:out value="${currentUser.fullName}" /></span>
                </a>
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
