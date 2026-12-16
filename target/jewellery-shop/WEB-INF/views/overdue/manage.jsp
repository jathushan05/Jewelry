<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Legal Review &amp; Audit" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />
<c:set var="cur" value="${not empty shopSettings.currencySymbol ? shopSettings.currencySymbol : 'LKR '}" />

<div class="d-flex justify-content-between align-items-center mb-4">
    <div>
        <h4 class="font-luxury text-gold mb-1">Pledge Legal Workflow — ${pawn.pawnTicketNumber}</h4>
        <p class="text-secondary small mb-0"><span class="ql-link fw-semibold" data-ql-customer="${pawn.customerId}"><c:out value="${pawn.customerName}" /></span> • <span class="ql-link" data-ql-gold="${pawn.goldId}">${pawn.goldCode} (${pawn.goldType} ${pawn.goldModel})</span> • Pawned: ${pawn.pawnDate} • Due: ${pawn.dueDate}</p>
    </div>
    <a href="${pageContext.request.contextPath}/overdue-pawns" class="btn btn-outline-gold">Back to Overdue</a>
</div>

<div class="row g-4 mb-4">
    <div class="col-lg-5">
        <div class="luxury-card p-4 h-100">
            <h6 class="font-luxury text-gold mb-3">Outstanding Summary</h6>
            <div class="d-flex justify-content-between py-2 border-bottom small"><span>Current Status</span><span class="badge badge-overdue">${pawn.pawnStatus}</span></div>
            <div class="d-flex justify-content-between py-2 border-bottom small"><span>Overdue Duration</span><strong>${pawn.overdueDays} Days</strong></div>
            <div class="d-flex justify-content-between py-2 border-bottom small"><span>Outstanding Principal</span><strong>${cur}<fmt:formatNumber value="${pawn.outstandingPrincipal}" pattern="#,##0.00"/></strong></div>
            <div class="d-flex justify-content-between py-2 border-bottom small"><span>Outstanding Interest</span><strong>${cur}<fmt:formatNumber value="${pawn.outstandingInterest}" pattern="#,##0.00"/></strong></div>
            <div class="d-flex justify-content-between py-2 border-bottom small"><span>Late Charges</span><strong>${cur}<fmt:formatNumber value="${pawn.lateChargesDue}" pattern="#,##0.00"/></strong></div>
            <div class="d-flex justify-content-between py-3"><span class="fw-bold text-gold">Total Outstanding</span><strong class="fs-5 text-danger">${cur}<fmt:formatNumber value="${pawn.totalRedemptionDue}" pattern="#,##0.00"/></strong></div>
        </div>
    </div>

    <div class="col-lg-7">
        <div class="luxury-card p-4 h-100">
            <h6 class="font-luxury text-gold mb-3">Admin Legal Action &amp; Notice Update</h6>
            <c:choose>
                <c:when test="${currentUser.admin}">
                    <form method="post" action="${pageContext.request.contextPath}/overdue-pawns">
                        <input type="hidden" name="pawnId" value="${pawn.id}">
                        <div class="row g-3">
                            <div class="col-md-6">
                                <label class="form-label">New Legal Status *</label>
                                <select class="form-select" name="newStatus" required>
                                    <c:forEach var="st" items="${['OVERDUE','NOTICE_SENT','AUCTION_ELIGIBLE','AUCTION_PENDING','CLOSED_AFTER_SETTLEMENT','AUCTIONED']}">
                                        <option value="${st}" ${pawn.pawnStatus == st ? 'selected' : ''}>${st}</option>
                                    </c:forEach>
                                </select>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Notice Date</label>
                                <input type="date" class="form-control" name="noticeDate" value="${today}">
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">Notice Type</label>
                                <select class="form-select" name="noticeType">
                                    <option value="">-- Select --</option>
                                    <option value="REMINDER_NOTICE">Reminder Notice</option>
                                    <option value="REGISTERED_DEMAND">Registered Demand</option>
                                    <option value="FINAL_AUCTION_NOTICE">Final Auction Notice</option>
                                </select>
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">Notice Reference</label>
                                <input type="text" class="form-control" name="noticeReference" placeholder="Reg Post / Ref #">
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">Delivery Status</label>
                                <select class="form-select" name="noticeDeliveryStatus">
                                    <option value="">-- Select --</option>
                                    <option value="DISPATCHED">DISPATCHED</option>
                                    <option value="DELIVERED">DELIVERED</option>
                                    <option value="RETURNED">RETURNED</option>
                                </select>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Legal Review Status</label>
                                <select class="form-select" name="legalReviewStatus">
                                    <option value="UNDER_REVIEW">UNDER_REVIEW</option>
                                    <option value="APPROVED_FOR_NOTICE">APPROVED_FOR_NOTICE</option>
                                    <option value="APPROVED_FOR_AUCTION">APPROVED_FOR_AUCTION</option>
                                    <option value="SETTLED">SETTLED</option>
                                </select>
                            </div>
                            <div class="col-md-6 d-flex align-items-end">
                                <div class="form-check mb-2">
                                    <input class="form-check-input" type="checkbox" name="auctionApproved" value="true" id="auctionApprovedCheck">
                                    <label class="form-check-label small fw-semibold" for="auctionApprovedCheck">Admin Auction Approval</label>
                                </div>
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">Auction Date</label>
                                <input type="date" class="form-control" name="auctionDate">
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">Auction Amount</label>
                                <input type="number" step="0.01" class="form-control" name="auctionAmount">
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">Settlement Details</label>
                                <input type="text" class="form-control" name="settlementDetails" placeholder="Surplus/settlement note">
                            </div>
                            <div class="col-12">
                                <label class="form-label">Audit Remarks</label>
                                <input type="text" class="form-control" name="actionNotes" placeholder="Reason for status change">
                            </div>
                        </div>
                        <div class="mt-3">
                            <button type="submit" class="btn btn-gold px-4">Record Legal Action</button>
                        </div>
                    </form>
                </c:when>
                <c:otherwise>
                    <div class="alert border-0 small" style="background: #faf4e1; color: var(--gold-dark);">
                        <i class="bi bi-lock me-1"></i>Only authorized Administrators can approve notices, legal reviews, or auctions.
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</div>

<div class="luxury-card overflow-hidden">
    <div class="p-3 px-4 border-bottom" style="border-color: var(--border-subtle) !important;">
        <h6 class="font-luxury text-gold mb-0">Complete Status &amp; Notice Audit History</h6>
    </div>
    <div class="table-responsive">
        <table class="table table-luxury">
            <thead>
                <tr>
                    <th>Date</th>
                    <th>From → To</th>
                    <th>Notice</th>
                    <th>Legal Review</th>
                    <th>Auction</th>
                    <th>Notes</th>
                    <th>Admin</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="a" items="${legalHistory}">
                    <c:if test="${a.newStatus != 'REDEEMED'}">
                    <tr>
                        <td class="small text-secondary"><fmt:formatDate value="${a.createdAt}" pattern="yyyy-MM-dd"/></td>
                        <td class="small">${a.previousStatus} → <strong>${a.newStatus}</strong></td>
                        <td class="small">${a.noticeType} ${a.noticeReference} (${a.noticeDeliveryStatus})</td>
                        <td class="small">${a.legalReviewStatus}</td>
                        <td class="small">
                            <c:if test="${a.auctionApproved}"><span class="badge badge-overdue">Approved</span> ${a.auctionDate} ${a.auctionAmount}</c:if>
                        </td>
                        <td class="small"><c:out value="${a.actionNotes}" /> <c:out value="${a.settlementDetails}" /></td>
                        <td class="small"><c:out value="${a.changedByName}" /></td>
                    </tr>
                    </c:if>
                </c:forEach>
                <c:if test="${empty legalHistory}">
                    <tr><td colspan="7" class="text-center text-secondary py-4">No audit actions recorded for this pledge yet.</td></tr>
                </c:if>
            </tbody>
        </table>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
