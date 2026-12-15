<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Gold Redemption" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />
<c:set var="cur" value="${not empty shopSettings.currencySymbol ? shopSettings.currencySymbol : 'LKR '}" />

<div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4 no-print">
    <div>
        <h4 class="font-luxury text-gold mb-1">Gold Redemption &amp; Handover</h4>
        <p class="text-secondary small mb-0">Search by Pawn Ticket Number, NIC, or Phone Number. Full repayment automatically records gold handover below.</p>
    </div>
</div>

<div class="luxury-card p-3 mb-4 no-print">
    <form method="get" action="${pageContext.request.contextPath}/redemption" class="row g-2 align-items-end">
        <div class="col-md-6">
            <label class="form-label">Search Pawn Ticket / NIC / Phone Number</label>
            <input type="text" class="form-control" name="query" value="<c:out value='${query}'/>"
                   placeholder="e.g. PWN-2026-0001, 199065409988, +94 77..." required>
        </div>
        <div class="col-md-3">
            <label class="form-label">Redemption Date</label>
            <input type="date" class="form-control" name="redemptionDate" value="${redemptionDate}">
        </div>
        <div class="col-md-3">
            <button type="submit" class="btn btn-gold w-100"><i class="bi bi-search me-1"></i>Lookup Pledge</button>
        </div>
    </form>
</div>

<c:if test="${paidJustNow}">
    <div class="luxury-card p-3 mb-4 no-print d-flex flex-wrap justify-content-between align-items-center gap-2"
         style="background: #dcfce7; border-color: #86efac; color: #166534;">
        <div class="d-flex align-items-center gap-2">
            <i class="bi bi-check-circle-fill fs-5"></i>
            <div>
                <strong>Full Payment Paid!</strong> Gold custody has been updated to <strong>Handed Over to Customer</strong> and saved below.
            </div>
        </div>
        <c:if test="${not empty repayId}">
            <a href="${pageContext.request.contextPath}/repayments?action=receipt&id=${repayId}"
               class="btn btn-outline-success btn-sm">
                <i class="bi bi-printer me-1"></i>Print Payment Receipt
            </a>
        </c:if>
    </div>
</c:if>

<c:if test="${not empty pawn}">
    <div class="row g-4">
        <div class="col-lg-6">
            <div class="luxury-card p-4 h-100">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h6 class="font-luxury text-gold mb-0">Agreement &amp; Pledged Gold</h6>
                    <span class="badge ${pawn.pawnStatus == 'REDEEMED' ? 'badge-completed' : 'badge-gold'}">${pawn.pawnStatus}</span>
                </div>
                <div class="small">
                    <div class="mb-2"><strong>Ticket #:</strong> <span class="text-gold">${pawn.pawnTicketNumber}</span></div>
                    <div class="mb-2"><strong>Customer:</strong> <c:out value="${pawn.customerName}" /> (${pawn.customerNic})</div>
                    <div class="mb-2"><strong>Phone:</strong> ${pawn.customerContact}</div>
                    <div class="mb-2"><strong>Gold Item:</strong> ${pawn.goldCode} — ${pawn.goldType} ${pawn.goldModel} (${pawn.goldWeight}g)</div>
                    <div class="mb-2"><strong>Pawn Date:</strong> ${pawn.pawnDate} <fmt:formatDate value="${pawn.createdAt}" pattern="hh:mm a" timeZone="Asia/Colombo"/> | <strong>Due Date:</strong> ${pawn.dueDate}</div>
                    <div class="mb-2"><strong>Agreement Terms:</strong> ${pawn.interestRate}% (${pawn.interestRateType}) • ${pawn.interestMethod} • ${pawn.dayCountConvention}</div>
                    <c:if test="${not empty repayments}">
                        <div class="mt-3 pt-2 border-top" style="border-color: var(--border-subtle) !important;">
                            <a href="${pageContext.request.contextPath}/repayments?action=receipt&id=${repayments[0].id}"
                               class="btn btn-outline-gold btn-sm no-print">
                                <i class="bi bi-printer me-1"></i>Print Latest Payment Receipt (${repayments[0].receiptNumber})
                            </a>
                        </div>
                    </c:if>
                </div>
            </div>
        </div>

        <div class="col-lg-6">
            <c:choose>
                <c:when test="${not empty redemption}">
                    <div class="luxury-card p-4 h-100">
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <h6 class="font-luxury text-gold mb-0">Redemption Receipt</h6>
                            <button type="button" class="btn btn-outline-gold btn-sm no-print" onclick="window.print()">
                                <i class="bi bi-printer me-1"></i>Print
                            </button>
                        </div>
                        <div class="p-3 rounded-3 small" style="background: #dcfce7; border: 1px solid #86efac; color: #166534;">
                            <i class="bi bi-check-circle-fill me-1"></i><strong>REDEEMED &amp; GOLD HANDED OVER</strong>
                        </div>
                        <div class="mt-3 small">
                            <div class="d-flex justify-content-between py-1"><span>Redemption Date</span><strong>${redemption.redemptionDate}</strong></div>
                            <div class="d-flex justify-content-between py-1"><span>Final Principal Paid</span><strong>${cur}<fmt:formatNumber value="${redemption.finalPrincipalPaid}" pattern="#,##0.00"/></strong></div>
                            <div class="d-flex justify-content-between py-1"><span>Final Interest Paid</span><strong>${cur}<fmt:formatNumber value="${redemption.finalInterestPaid}" pattern="#,##0.00"/></strong></div>
                            <div class="d-flex justify-content-between py-2 border-top mt-2"><span class="fw-bold">Total Settlement</span><strong class="text-gold fs-6">${cur}<fmt:formatNumber value="${redemption.totalSettlement}" pattern="#,##0.00"/></strong></div>
                            <div class="d-flex justify-content-between py-1"><span>Handed Over By</span><strong><c:out value="${redemption.handedOverByName}" /></strong></div>
                            <div class="d-flex justify-content-between py-1"><span>Received By</span><strong><c:out value="${redemption.receivedByName}" /></strong></div>
                        </div>
                    </div>
                </c:when>
                <c:when test="${not empty breakdown}">
                    <div class="luxury-card p-4 h-100">
                        <h6 class="font-luxury text-gold mb-3">Interest &amp; Settlement Breakdown</h6>
                        <div class="small text-secondary mb-2">${breakdown.formulaSummary()}</div>
                        <div class="d-flex justify-content-between py-1 small"><span>Outstanding Principal</span><strong>${cur}<fmt:formatNumber value="${breakdown.principal()}" pattern="#,##0.00"/></strong></div>
                        <div class="d-flex justify-content-between py-1 small"><span>Accrued Interest (${breakdown.elapsedDays()} days)</span><strong>${cur}<fmt:formatNumber value="${breakdown.accruedInterest()}" pattern="#,##0.00"/></strong></div>
                        <div class="d-flex justify-content-between py-1 small"><span>Less: Interest Already Paid</span><strong style="color:#16a34a;">- ${cur}<fmt:formatNumber value="${breakdown.interestAlreadyPaid()}" pattern="#,##0.00"/></strong></div>
                        <div class="d-flex justify-content-between py-1 small"><span>Outstanding Interest</span><strong>${cur}<fmt:formatNumber value="${breakdown.outstandingInterest()}" pattern="#,##0.00"/></strong></div>
                        <div class="d-flex justify-content-between py-1 small"><span>Late Charges</span><strong>${cur}<fmt:formatNumber value="${breakdown.lateChargesDue()}" pattern="#,##0.00"/></strong></div>
                        <div class="d-flex justify-content-between py-2 border-top mt-2 mb-3" style="border-color: var(--border-strong) !important;">
                            <span class="fw-bold text-gold">Total Redemption Amount</span>
                            <span class="fs-5 fw-bold text-gold">${cur}<fmt:formatNumber value="${breakdown.totalRedemptionDue()}" pattern="#,##0.00"/></span>
                        </div>

                        <form method="post" action="${pageContext.request.contextPath}/redemption">
                            <input type="hidden" name="pawnId" value="${pawn.id}">
                            <input type="hidden" name="redemptionDate" value="${redemptionDate}">
                            <div class="row g-2 mb-2">
                                <div class="col-md-6">
                                    <label class="form-label">Final Payment Amount *</label>
                                    <input type="number" step="0.01" class="form-control" name="paymentAmount" value="${breakdown.totalRedemptionDue()}" required>
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label">Payment Method *</label>
                                    <select class="form-select" name="paymentMethod" required>
                                        <option value="CASH">CASH</option>
                                        <option value="CARD">CARD</option>
                                        <option value="BANK_TRANSFER">BANK_TRANSFER</option>
                                        <option value="ONLINE">ONLINE</option>
                                    </select>
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label">Gold Received By *</label>
                                    <input type="text" class="form-control" name="receivedByName" value="<c:out value='${pawn.customerName}'/>" required>
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label">Reference / Notes</label>
                                    <input type="text" class="form-control" name="confirmationNotes" placeholder="NIC verified, seal intact">
                                </div>
                            </div>
                            <div class="form-check mb-3">
                                <input class="form-check-input" type="checkbox" name="handoverConfirmed" value="true" id="handoverCheck" required>
                                <label class="form-check-label small fw-semibold" for="handoverCheck">
                                    I confirm full payment is received and physical gold has been handed over to the customer.
                                </label>
                            </div>
                            <button type="submit" class="btn btn-gold w-100">
                                <i class="bi bi-shield-check me-1"></i>Complete Redemption &amp; Release Custody
                            </button>
                        </form>
                    </div>
                </c:when>
            </c:choose>
        </div>
    </div>
</c:if>

<div class="luxury-card overflow-hidden mt-4 no-print">
    <div class="p-3 px-4 border-bottom d-flex justify-content-between align-items-center"
         style="border-color: var(--border-subtle) !important;">
        <h6 class="font-luxury text-gold mb-0"><i class="bi bi-check2-all me-2"></i>Gold Handover &amp; Redemption Records</h6>
        <span class="badge badge-gold">${not empty handoverHistory ? handoverHistory.size() : 0}</span>
    </div>
    <div class="table-responsive">
        <table class="table table-luxury table-hover">
            <thead>
                <tr>
                    <th>Ticket #</th>
                    <th>Customer Name</th>
                    <th>Gold Details</th>
                    <th class="text-end">Gold (g)</th>
                    <th>Pawn Date</th>
                    <th>Repayment Date</th>
                    <th class="text-end">Interest Paid</th>
                    <th class="text-end">Total Paid</th>
                    <th>Status</th>
                    <th class="text-end">Receipt</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="h" items="${handoverHistory}">
                    <tr>
                        <td><span class="badge badge-gold">${h.pawnTicketNumber}</span></td>
                        <td>
                            <div class="fw-semibold"><c:out value="${h.customerName}" /></div>
                            <div class="small text-secondary">${h.customerCode}</div>
                        </td>
                        <td>
                            <div class="fw-semibold">${h.goldCode}</div>
                            <div class="small text-secondary">${h.goldType} ${h.goldModel}</div>
                        </td>
                        <td class="text-end"><fmt:formatNumber value="${h.goldWeight}" pattern="#,##0.000"/> g</td>
                        <td class="small text-secondary">${h.pawnDate}</td>
                        <td class="small fw-semibold">${h.redemptionDate}<div class="text-secondary fw-normal"><fmt:formatDate value="${h.createdAt}" pattern="hh:mm a" timeZone="Asia/Colombo"/></div></td>
                        <td class="text-end">${cur}<fmt:formatNumber value="${h.finalInterestPaid}" pattern="#,##0.00"/></td>
                        <td class="text-end fw-bold text-gold">${cur}<fmt:formatNumber value="${h.totalSettlement}" pattern="#,##0.00"/></td>
                        <td><span class="badge badge-completed">HAND OVER</span></td>
                        <td class="text-end">
                            <a href="${pageContext.request.contextPath}/redemption?pawnId=${h.pawnId}" class="btn btn-outline-gold btn-sm" title="View &amp; Print Receipt">
                                <i class="bi bi-printer"></i>
                            </a>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty handoverHistory}">
                    <tr><td colspan="10" class="text-center text-secondary py-4">No gold handovers recorded yet.</td></tr>
                </c:if>
            </tbody>
        </table>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
