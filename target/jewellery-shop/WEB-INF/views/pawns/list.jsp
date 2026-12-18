<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Pawn Agreements" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />
<c:set var="cur" value="${not empty shopSettings.currencySymbol ? shopSettings.currencySymbol : 'LKR '}" />

<div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
    <div>
        <h4 class="font-luxury text-gold mb-1">Pawn Agreements &amp; Tickets</h4>
        <p class="text-secondary small mb-0">Manage gold pledges, snapshotted interest agreements, and printable pawn tickets.</p>
    </div>
    <div class="d-flex gap-2">
        <a href="${pageContext.request.contextPath}/pawns?action=new&pawnType=${selectedType}" class="btn btn-gold">
            <i class="bi bi-plus-circle me-2"></i>New Pawn Agreement
        </a>
    </div>
</div>

<ul class="nav nav-pills mb-3 gap-2">
    <li class="nav-item">
        <a class="btn ${selectedType == 'SHOP' ? 'btn-gold' : 'btn-outline-gold'}" href="${pageContext.request.contextPath}/pawns?pawnType=SHOP&fromDate=${fromDate}&toDate=${toDate}&sortBy=${sortBy}">
            <i class="bi bi-shop me-1"></i>Shop Pawn
        </a>
    </li>
    <li class="nav-item">
        <a class="btn ${selectedType == 'BANK' ? 'btn-gold' : 'btn-outline-gold'}" href="${pageContext.request.contextPath}/pawns?pawnType=BANK&fromDate=${fromDate}&toDate=${toDate}&sortBy=${sortBy}">
            <i class="bi bi-bank me-1"></i>Bank Pawn
        </a>
    </li>
</ul>

<div class="row g-3 mb-4">
    <c:forEach var="t" items="${['SHOP','BANK']}">
        <div class="col-12 col-md-6">
            <div class="luxury-card p-3 h-100 ${selectedType == t ? 'border-gold' : ''}">
                <div class="text-secondary small text-uppercase fw-bold">${t == 'BANK' ? 'Bank Pawn' : 'Shop Pawn'} — <c:choose><c:when test="${empty selectedStatus}">Active Totals</c:when><c:otherwise>Totals (${selectedStatus})</c:otherwise></c:choose></div>
                <div class="row g-2 mt-1">
                    <div class="col-5"><div class="small text-secondary">Pawns</div><div class="fs-5 fw-bold text-nowrap" style="color:#198754;"><fmt:formatNumber value="${typeTotals[t][0]}" pattern="#,##0"/></div></div>
                    <div class="col-7"><div class="small text-secondary">Total Loan</div><div class="fs-5 fw-bold text-nowrap" style="color:#0d6efd;">${cur}<fmt:formatNumber value="${typeTotals[t][1]}" pattern="#,##0.00"/></div></div>
                </div>
            </div>
        </div>
    </c:forEach>
</div>

<div class="luxury-card p-3 mb-4">
    <form method="get" action="${pageContext.request.contextPath}/pawns" id="pawnFilterForm" class="row g-2 align-items-end">
        <input type="hidden" name="pawnType" value="${selectedType}">
        <input type="hidden" name="sortBy" id="pawnSortBy" value="${sortBy}">
        <div class="col-12 col-md-4">
            <label class="form-label">Search Pawn Ticket / Customer</label>
            <input type="text" class="form-control" name="search" value="<c:out value='${search}'/>"
                   placeholder="Ticket #, Customer Name, NIC, Contact, Gold Code">
        </div>
        <div class="col-6 col-md-2">
            <label class="form-label">From Date</label>
            <input type="date" class="form-control" name="fromDate" value="${fromDate}">
        </div>
        <div class="col-6 col-md-2">
            <label class="form-label">To Date</label>
            <input type="date" class="form-control" name="toDate" value="${toDate}">
        </div>
        <div class="col-12 col-md-2">
            <label class="form-label">Pawn Status</label>
            <select class="form-select" name="status">
                <option value="">All Statuses</option>
                <c:forEach var="st" items="${['ACTIVE','PARTIALLY_PAID','DUE_SOON','OVERDUE','REDEEMED','SHOP_OWNED']}">
                    <option value="${st}" ${selectedStatus == st ? 'selected' : ''}>${st}</option>
                </c:forEach>
            </select>
        </div>
        <div class="col-12 col-md-2 d-flex gap-1">
            <button type="submit" class="btn btn-gold" title="Filter"><i class="bi bi-search"></i></button>
            <a href="${pageContext.request.contextPath}/pawns?pawnType=${selectedType}" class="btn btn-outline-gold" title="Reset"><i class="bi bi-arrow-counterclockwise"></i></a>
        </div>
    </form>
</div>

<c:set var="cntRedeemed" value="0" />
<c:set var="cntOverdue" value="0" />
<c:set var="cntActive" value="0" />
<c:forEach var="q" items="${pawns}">
    <c:choose>
        <c:when test="${q.pawnStatus == 'REDEEMED' || q.pawnStatus == 'CLOSED_AFTER_SETTLEMENT' || q.pawnStatus == 'AUCTIONED' || q.pawnStatus == 'SHOP_OWNED'}"><c:set var="cntRedeemed" value="${cntRedeemed + 1}" /></c:when>
        <c:when test="${q.pawnStatus == 'OVERDUE'}"><c:set var="cntOverdue" value="${cntOverdue + 1}" /><c:set var="cntActive" value="${cntActive + 1}" /></c:when>
        <c:otherwise><c:set var="cntActive" value="${cntActive + 1}" /></c:otherwise>
    </c:choose>
</c:forEach>
<style>
    .pawn-table thead th { padding: .45rem .6rem; font-size: .7rem; letter-spacing: .03em; white-space: nowrap; position: sticky; top: 0; z-index: 2; }
</style>
<div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-2 small">
    <div class="d-flex flex-wrap align-items-center gap-2">
        <span class="badge rounded-pill text-bg-dark fs-6 fw-semibold">All Pawns: ${pawns.size()}</span>
        <span class="badge rounded-pill badge-active">Active: ${cntActive}</span>
        <span class="badge rounded-pill badge-overdue">Overdue: ${cntOverdue}</span>
        <span class="badge rounded-pill badge-completed">Closed / Redeemed: ${cntRedeemed}</span>
    </div>
    <div class="dropdown">
        <button type="button" class="sort-icon-btn"
                data-bs-toggle="dropdown" aria-expanded="false" title="Sort by Date">
            <i class="bi bi-arrow-down-up"></i>
        </button>
        <ul class="dropdown-menu dropdown-menu-end shadow-sm small" style="border-radius: 12px;">
            <li><h6 class="dropdown-header text-gold">Sort by Date</h6></li>
            <li><a class="dropdown-item ${empty sortBy || sortBy == 'pawn_desc' ? 'active' : ''}" href="#" onclick="applyPawnSort('pawn_desc');return false;"><i class="bi bi-sort-down me-2"></i>Pawn Date (Newest First)</a></li>
            <li><a class="dropdown-item ${sortBy == 'pawn_asc' ? 'active' : ''}" href="#" onclick="applyPawnSort('pawn_asc');return false;"><i class="bi bi-sort-up me-2"></i>Pawn Date (Oldest First)</a></li>
            <li><hr class="dropdown-divider"></li>
            <li><a class="dropdown-item ${sortBy == 'due_asc' ? 'active' : ''}" href="#" onclick="applyPawnSort('due_asc');return false;"><i class="bi bi-sort-up me-2"></i>Due Date (Soonest First)</a></li>
            <li><a class="dropdown-item ${sortBy == 'due_desc' ? 'active' : ''}" href="#" onclick="applyPawnSort('due_desc');return false;"><i class="bi bi-sort-down me-2"></i>Due Date (Latest First)</a></li>
        </ul>
    </div>
</div>
<script>
    function applyPawnSort(v) {
        document.getElementById('pawnSortBy').value = v;
        document.getElementById('pawnFilterForm').submit();
    }
</script>

<div class="luxury-card overflow-hidden" data-sort-corner-added="1">
    <div class="table-responsive" style="max-height: 70vh;">
        <table class="table table-luxury table-hover pawn-table" data-has-custom-sort="1">
            <thead>
                <tr>
                    <th>Ticket #</th>
                    <th>Customer</th>
                    <th>Pledged Gold</th>
                    <th>Gold Description</th>
                    <th class="text-end">Principal Amount</th>
                    <th class="text-end">Original Price</th>
                    <th class="text-end">Interest</th>
                    <th class="text-end">Redeemed</th>
                    <th class="text-nowrap" style="min-width: 120px; cursor: pointer;" onclick="applyPawnSort('${sortBy == 'pawn_asc' ? 'pawn_desc' : 'pawn_asc'}')" title="Click to sort by Pawn Date">
                        Pawn Date <i class="bi bi-arrow-down-up ms-1"></i>
                    </th>
                    <th class="text-nowrap" style="min-width: 150px; cursor: pointer;" onclick="applyPawnSort('${sortBy == 'due_asc' ? 'due_desc' : 'due_asc'}')" title="Click to sort by Due Date">
                        Due Date <i class="bi bi-arrow-down-up ms-1"></i>
                    </th>
                    <th>Status</th>
                    <th class="text-end">Actions</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="p" items="${pawns}">
                    <tr id="pawn-row-${p.id}">
                        <td><span class="badge badge-gold">${p.pawnTicketNumber}</span>
                            <div class="small text-secondary">${p.pawnTypeLabel}</div></td>
                        <td>
                            <div class="fw-semibold"><span class="ql-link" data-ql-customer="${p.customerId}"><c:out value="${p.customerName}" /></span></div>
                            <div class="small text-secondary">${p.customerNic} • ${p.customerContact}</div>
                        </td>
                        <td>
                            <div class="fw-semibold"><span class="ql-link" data-ql-gold="${p.goldId}">${p.goldCode}</span></div>
                            <div class="small text-secondary"><span class="ql-link" data-ql-gold="${p.goldId}">${p.goldType} ${p.goldModel} (${p.goldWeight}g)</span></div>
                        </td>
                        <td class="small text-secondary">
                            <c:out value="${not empty p.goldDescription ? p.goldDescription : '—'}" />
                        </td>
                        <td class="text-end fw-semibold">
                            ${cur}<fmt:formatNumber value="${p.loanAmount}" pattern="#,##0.00"/>
                        </td>
                        <td class="text-end">
                            ${cur}<fmt:formatNumber value="${p.totalGoldPrice}" pattern="#,##0.00"/>
                        </td>
                        <td class="text-end fw-semibold text-gold">
                            ${cur}<fmt:formatNumber value="${p.accruedInterest + p.lateChargesDue}" pattern="#,##0.00"/>
                            <c:if test="${p.pawnStatus == 'REDEEMED' and not empty p.redemptionDate}">
                                <div class="small text-secondary">Upto ${p.redemptionDate}</div>
                            </c:if>
                        </td>
                        <td class="text-end">
                            <c:choose>
                                <c:when test="${p.pawnStatus == 'REDEEMED'}">
                                    ${cur}<fmt:formatNumber value="${p.redeemedAmount}" pattern="#,##0.00"/>
                                </c:when>
                                <c:otherwise>
                                    ${cur}0.00
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td class="small text-secondary text-nowrap">
                            <div>${p.pawnDate}</div>
                            <c:if test="${not empty p.createdTimeFormatted}">
                                <div class="text-muted" style="font-size: 0.72rem;"><i class="bi bi-clock me-1"></i>${p.createdTimeFormatted}</div>
                            </c:if>
                        </td>
                        <td class="small fw-semibold text-nowrap">${p.dueDate}</td>
                        <td>
                            <span class="badge ${p.pawnStatus == 'REDEEMED' || p.pawnStatus == 'CLOSED_AFTER_SETTLEMENT' ? 'badge-completed' : (p.pawnStatus == 'OVERDUE' || p.pawnStatus == 'SHOP_OWNED' || p.pawnStatus == 'AUCTIONED' ? 'badge-overdue' : 'badge-active')}">
                                ${p.pawnStatus}
                            </span>
                        </td>
                        <td class="text-end text-nowrap">
                            <a href="${pageContext.request.contextPath}/pawns?action=ticket&id=${p.id}"
                               class="btn btn-outline-gold btn-sm" title="Printable Pawn Ticket">
                                <i class="bi bi-printer"></i>
                            </a>
                            <c:if test="${p.pawnStatus != 'REDEEMED' and p.pawnStatus != 'AUCTIONED' and p.pawnStatus != 'CLOSED_AFTER_SETTLEMENT' and p.pawnStatus != 'SHOP_OWNED'}">
                                <a href="${pageContext.request.contextPath}/repayments?action=new&pawnId=${p.id}"
                                   class="btn btn-gold btn-sm" title="Record Repayment">
                                    <i class="bi bi-cash-coin"></i>
                                </a>
                            </c:if>
                            <c:if test="${currentUser.admin}">
                                <a href="${pageContext.request.contextPath}/pawns?action=edit&id=${p.id}"
                                   class="btn btn-outline-primary btn-sm" title="Edit Pawn Agreement">
                                    <i class="bi bi-pencil"></i>
                                </a>
                                <button type="button" class="btn btn-outline-danger btn-sm"
                                        data-delete-url="${pageContext.request.contextPath}/pawns"
                                        data-delete-id="${p.id}"
                                        data-delete-name="Pawn ${p.pawnTicketNumber} (${p.customerName})"
                                        title="Delete Pawn Agreement">
                                    <i class="bi bi-trash"></i>
                                </button>
                            </c:if>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty pawns}">
                    <tr><td colspan="12" class="text-center text-secondary py-5">No ${selectedType == 'BANK' ? 'Bank' : 'Shop'} Pawn agreements found.</td></tr>
                </c:if>
            </tbody>
        </table>
    </div>
</div>

<c:if test="${param.created == '1'}">
<style>
    .pawn-created-backdrop {
        position: fixed; inset: 0; z-index: 2200;
        background: rgba(27, 47, 32, 0.56);
        backdrop-filter: blur(10px);
        -webkit-backdrop-filter: blur(10px);
        display: flex; align-items: center; justify-content: center;
        animation: fadeInBg 0.25s ease-out both;
    }
    .pawn-created-card {
        width: min(440px, 92vw);
        background: linear-gradient(155deg, #ffffff 0%, #f8f8f2 60%, #f3f8c2 100%);
        border: 2px solid #d9c37a;
        border-radius: 24px;
        padding: 2rem 1.75rem 1.75rem;
        text-align: center;
        box-shadow: 0 28px 64px rgba(27, 47, 32, 0.35);
        position: relative;
        overflow: hidden;
        animation: popInCard 0.45s cubic-bezier(0.22, 1, 0.36, 1) both;
    }
    .hand-buy-stage { position: relative; width: 240px; height: 155px; margin: 0 auto 0.9rem; }
    .hb-hand-left { position: absolute; left: 4px; bottom: 12px; animation: handSlideRight 0.75s cubic-bezier(0.22, 1, 0.36, 1) both; }
    .hb-hand-right { position: absolute; right: 4px; bottom: 12px; animation: handSlideLeft 0.75s cubic-bezier(0.22, 1, 0.36, 1) both; }
    .hb-money-bill { position: absolute; left: 26px; top: 14px; animation: hbMoneyGlide 1.15s cubic-bezier(0.22, 1, 0.36, 1) 0.1s both; }
    .hb-gold-ring { position: absolute; right: 32px; top: 44px; animation: hbGoldGlide 1.2s cubic-bezier(0.22, 1, 0.36, 1) 0.25s both; }
    .hb-check-badge {
        position: absolute; left: 50%; top: 50%; transform: translate(-50%, -50%) scale(0);
        font-size: 2rem; color: #15803d; background: #fff; border-radius: 50%;
        box-shadow: 0 4px 16px rgba(21, 128, 61, 0.35);
        animation: hbCheckPop 0.45s cubic-bezier(0.22, 1, 0.36, 1) 0.95s forwards;
    }
    .hb-sparkle { position: absolute; color: #c9a23f; font-size: 1.15rem; animation: sparkPulse 1.3s ease-in-out infinite; }
    .hb-s1 { top: 4px; left: 46%; }
    .hb-s2 { top: 38px; right: 16%; animation-delay: 0.4s; }
    @keyframes handSlideRight { from { transform: translateX(-34px); opacity: 0; } to { transform: translateX(0); opacity: 1; } }
    @keyframes handSlideLeft { from { transform: translateX(34px); opacity: 0; } to { transform: translateX(0); opacity: 1; } }
    @keyframes hbMoneyGlide {
        0%   { transform: translateX(0) rotate(-8deg) scale(0.85); opacity: 0; }
        25%  { opacity: 1; }
        100% { transform: translateX(118px) rotate(6deg) scale(1); opacity: 1; filter: drop-shadow(0 6px 12px rgba(21, 128, 61, 0.32)); }
    }
    @keyframes hbGoldGlide {
        0%   { transform: translateX(0) scale(0.75); opacity: 0; }
        25%  { opacity: 1; }
        100% { transform: translateX(-114px) scale(1.06); opacity: 1; filter: drop-shadow(0 0 14px rgba(217, 195, 122, 0.95)); }
    }
    @keyframes hbCheckPop {
        0%   { transform: translate(-50%, -50%) scale(0); }
        70%  { transform: translate(-50%, -50%) scale(1.18); }
        100% { transform: translate(-50%, -50%) scale(1); }
    }
    @keyframes sparkPulse { 0%, 100% { transform: scale(0.75) rotate(0deg); opacity: 0.45; } 50% { transform: scale(1.25) rotate(20deg); opacity: 1; } }
    @keyframes popInCard { from { opacity: 0; transform: scale(0.88) translateY(20px); } to { opacity: 1; transform: scale(1) translateY(0); } }
    @keyframes fadeInBg { from { opacity: 0; } to { opacity: 1; } }
</style>

<div class="pawn-created-backdrop" id="pawnCreatedOverlay" onclick="if(event.target===this)this.remove()">
    <div class="pawn-created-card">
        <div class="hand-buy-stage" aria-hidden="true">
            <i class="bi bi-stars hb-sparkle hb-s1"></i>
            <i class="bi bi-stars hb-sparkle hb-s2"></i>
            <i class="bi bi-check-circle-fill hb-check-badge"></i>

            <!-- Gold Ring pledged to Shop (top lane, left -> right) -->
            <svg class="hb-gold-ring" width="62" height="62" viewBox="0 0 62 62" fill="none">
                <circle cx="31" cy="36" r="15" stroke="#c9962b" stroke-width="6"/>
                <circle cx="31" cy="36" r="15" stroke="#f3f8c2" stroke-width="1.8" stroke-dasharray="10 22"/>
                <polygon points="31,8 39,18 31,24 23,18" fill="#32533a" stroke="#d9c37a" stroke-width="2"/>
            </svg>

            <!-- Loan Cash given to Customer (middle lane, right -> left) -->
            <svg class="hb-money-bill" width="66" height="40" viewBox="0 0 66 40" fill="none">
                <rect x="2" y="6" width="62" height="30" rx="6" fill="#15803d" stroke="#f3f8c2" stroke-width="2"/>
                <rect x="8" y="11" width="50" height="20" rx="3" stroke="#bbf7d0" stroke-width="1.5" stroke-dasharray="4 2"/>
                <circle cx="33" cy="21" r="6" fill="#dcfce7"/>
                <text x="33" y="25" text-anchor="middle" fill="#15803d" font-size="11" font-weight="700">$</text>
            </svg>

            <!-- Customer Hand (Left) -->
            <svg class="hb-hand-left" width="84" height="54" viewBox="0 0 84 54" fill="none">
                <path d="M4 32 H38 C46 32 52 26 58 26 H72 C76 26 78 31 74 34 L58 43 H26 L4 46 Z" fill="#e8be96" stroke="#8a5a36" stroke-width="2"/>
                <rect x="0" y="29" width="16" height="20" rx="3" fill="#32533a"/>
            </svg>

            <!-- Shop Hand (Right) -->
            <svg class="hb-hand-right" width="84" height="54" viewBox="0 0 84 54" fill="none">
                <path d="M80 32 H46 C38 32 32 26 26 26 H12 C8 26 6 31 10 34 L26 43 H58 L80 46 Z" fill="#dca97b" stroke="#7a4c2a" stroke-width="2"/>
                <rect x="68" y="29" width="16" height="20" rx="3" fill="#243d2a"/>
            </svg>
        </div>
        <span class="badge rounded-pill badge-gold px-3 py-1 mb-2">
            <i class="bi bi-check-circle-fill me-1"></i>Gold Pledged &amp; Loan Issued
        </span>
        <h4 class="font-luxury mb-1" style="color:#243d2a;">Gold Received &amp; Loan Given!</h4>
        <p class="small mb-3" style="color:#5a6a5e;">
            Pawn Ticket <strong>#<c:out value="${param.ticket}"/></strong> has been created and the pledged gold is safely stored in custody.
        </p>
        <button type="button" class="btn btn-gold px-4 rounded-pill"
                onclick="document.getElementById('pawnCreatedOverlay').remove()">
            Continue
        </button>
    </div>
</div>
<script>
    if (window.history && window.history.replaceState) {
        const u = new URL(window.location.href);
        u.searchParams.delete('created');
        u.searchParams.delete('ticket');
        window.history.replaceState({}, document.title, u.toString());
    }
</script>
</c:if>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
