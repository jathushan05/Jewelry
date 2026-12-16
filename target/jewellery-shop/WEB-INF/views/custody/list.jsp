<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Gold Custody &amp; Vault" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />

<div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
    <div>
        <h4 class="font-luxury text-gold mb-1">Gold Inventory &amp; Custody Management</h4>
        <p class="text-secondary small mb-0">Track physical jewellery packets, vault lockers, and photographs. Gold cannot be released without completed redemption or authorized legal disposition.</p>
    </div>
</div>

<div class="luxury-card p-3 mb-4">
    <form method="get" action="${pageContext.request.contextPath}/custody" class="row g-2 align-items-end">
        <div class="col-md-5">
            <label class="form-label">Search Packet / Ticket / Locker</label>
            <input type="text" class="form-control" name="search" value="<c:out value='${search}'/>" placeholder="Packet #, Ticket #, Customer, Locker">
        </div>
        <div class="col-md-4">
            <label class="form-label">Packet Status</label>
            <select class="form-select" name="status">
                <option value="">All Statuses</option>
                <option value="IN_CUSTODY" ${selectedStatus == 'IN_CUSTODY' ? 'selected' : ''}>IN_CUSTODY</option>
                <option value="RELEASED" ${selectedStatus == 'RELEASED' ? 'selected' : ''}>RELEASED</option>
                <option value="AUCTION_DISPOSED" ${selectedStatus == 'AUCTION_DISPOSED' ? 'selected' : ''}>AUCTION_DISPOSED</option>
            </select>
        </div>
        <div class="col-md-3 d-flex gap-1">
            <button type="submit" class="btn btn-gold" title="Filter"><i class="bi bi-search"></i></button>
            <a href="${pageContext.request.contextPath}/custody" class="btn btn-outline-gold" title="Reset"><i class="bi bi-arrow-counterclockwise"></i></a>
        </div>
    </form>
</div>

<div class="luxury-card overflow-hidden">
    <div class="table-responsive">
        <table class="table table-luxury table-hover">
            <thead>
                <tr>
                    <th>Packet #</th>
                    <th>Pawn Ticket</th>
                    <th>Customer &amp; Gold Description</th>
                    <th>Photo</th>
                    <th class="text-end">Weight</th>
                    <th>Vault / Locker</th>
                    <th>Status</th>
                    <th>Custody Chain</th>
                    <th class="text-end">Edit</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="gc" items="${packets}">
                    <tr>
                        <td><span class="badge badge-gold">${gc.packetNumber}</span></td>
                        <td>
                            <a href="${pageContext.request.contextPath}/pawns?action=ticket&id=${gc.pawnId}" class="text-gold fw-semibold text-decoration-none">
                                ${gc.pawnTicketNumber}
                            </a>
                            <div class="small text-secondary">${gc.pawnStatus}</div>
                        </td>
                        <td>
                            <div class="fw-semibold"><span class="ql-link" data-ql-customer="${gc.customerId}"><c:out value="${gc.customerName}" /></span></div>
                            <div class="small text-secondary"><span class="ql-link" data-ql-gold="${gc.goldId}"><c:out value="${gc.goldDescription}" /></span></div>
                        </td>
                        <td>
                            <c:choose>
                                <c:when test="${not empty gc.goldPhotoPath}">
                                    <img src="${pageContext.request.contextPath}${gc.goldPhotoPath}" alt="Gold"
                                         style="width:44px;height:44px;object-fit:cover;border-radius:8px;border:1px solid var(--border-strong);">
                                </c:when>
                                <c:otherwise><span class="small text-muted">—</span></c:otherwise>
                            </c:choose>
                        </td>
                        <td class="text-end"><fmt:formatNumber value="${gc.goldWeight}" pattern="#,##0.000"/> g</td>
                        <td>
                            <div class="fw-semibold"><c:out value="${gc.storageLocation}" /></div>
                            <div class="small text-secondary">Locker: <c:out value="${gc.lockerNumber}" /></div>
                        </td>
                        <td>
                            <span class="badge ${gc.packetStatus == 'IN_CUSTODY' ? 'badge-active' : (gc.packetStatus == 'RELEASED' ? 'badge-completed' : 'badge-overdue')}">
                                ${gc.packetStatus == 'RELEASED' ? 'HANDED OVER TO CUSTOMER' : gc.packetStatus}
                            </span>
                        </td>
                        <td class="small text-secondary">
                            <div>In: <c:out value="${gc.receivedByName}" /></div>
                            <c:if test="${not empty gc.handoverDate}">
                                <div>Out: ${gc.handoverDate} (<c:out value="${gc.releasedByName}" />)</div>
                            </c:if>
                        </td>
                        <td class="text-end">
                            <a href="${pageContext.request.contextPath}/custody?action=edit&id=${gc.id}" class="btn btn-outline-primary btn-sm">
                                <i class="bi bi-pencil"></i>
                            </a>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty packets}">
                    <tr><td colspan="9" class="text-center text-secondary py-5">No custody packets found.</td></tr>
                </c:if>
            </tbody>
        </table>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
