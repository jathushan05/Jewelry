<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Monthly Payment Plans" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />
<c:set var="cur" value="${not empty shopSettings.currencySymbol ? shopSettings.currencySymbol : 'LKR '}" />

<div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
    <div>
        <h4 class="font-luxury text-gold mb-1">Installment &amp; Payment Plans</h4>
        <p class="text-secondary small mb-0">Synced with Gold Management details — track monthly installments, balances, and term-end notifications.</p>
    </div>
    <c:if test="${currentUser.admin}">
        <a href="${pageContext.request.contextPath}/payment-plans?action=new" class="btn btn-gold">
            <i class="bi bi-calendar-plus me-2"></i>Create Payment Plan
        </a>
    </c:if>
</div>

<!-- Term-End / 6-Month Maturity Notification Banner -->
<c:if test="${not empty termFinishedPlans}">
    <div class="luxury-card p-3 mb-4" style="border-color: #e6d298; background: #faf4e1;">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-2">
            <h6 class="text-gold mb-0 fw-bold">
                <i class="bi bi-bell-fill me-2"></i>Time Period Finished Notifications (${termFinishedPlans.size()})
            </h6>
            <span class="badge badge-gold">Term Completed</span>
        </div>
        <div class="row g-2">
            <c:forEach var="tp" items="${termFinishedPlans}" end="5">
                <div class="col-md-6 col-xl-4">
                    <div class="p-2 px-3 rounded-3 d-flex justify-content-between align-items-center"
                         style="background: #ffffff; border: 1px solid ${tp.remainingBalance > 0 ? '#fca5a5' : '#86efac'};">
                        <div class="me-2">
                            <div class="small fw-semibold text-dark">
                                ${tp.planCode} — <c:out value="${tp.customerName}" />
                                <span class="badge ${tp.remainingBalance > 0 ? 'badge-overdue' : 'badge-completed'} ms-1" style="font-size: 0.65rem;">
                                    ${tp.numberOfMonths}M Finished
                                </span>
                            </div>
                            <div class="text-secondary" style="font-size: 0.75rem;">
                                ${tp.goldCode} (${tp.goldType} ${tp.goldModel}) • Ended: ${tp.endDate}
                            </div>
                            <div style="font-size: 0.75rem;">
                                <c:choose>
                                    <c:when test="${tp.remainingBalance > 0}">
                                        <span class="text-danger fw-semibold">Pending Bal: ${cur}<fmt:formatNumber value="${tp.remainingBalance}" pattern="#,##0.00"/></span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="text-success fw-semibold">Completed &amp; Settled</span>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </div>
                        <c:if test="${tp.remainingBalance > 0}">
                            <a href="${pageContext.request.contextPath}/transactions?action=new&planId=${tp.id}" class="btn btn-gold btn-sm">Pay</a>
                        </c:if>
                    </div>
                </div>
            </c:forEach>
        </div>
    </div>
</c:if>

<div class="luxury-card p-3 mb-4">
    <form method="get" action="${pageContext.request.contextPath}/payment-plans" class="row g-2 align-items-end">
        <div class="col-12 col-md-4">
            <label class="form-label">Search Plan / Customer</label>
            <input type="text" class="form-control" name="search" value="<c:out value='${search}'/>"
                   placeholder="Plan Code, Customer Name, Gold Code">
        </div>
        <div class="col-12 col-md-3">
            <label class="form-label">Payment Status</label>
            <select class="form-select" name="status">
                <option value="">All Statuses</option>
                <option value="ACTIVE" ${selectedStatus == 'ACTIVE' ? 'selected' : ''}>ACTIVE</option>
                <option value="OVERDUE" ${selectedStatus == 'OVERDUE' ? 'selected' : ''}>OVERDUE</option>
                <option value="COMPLETED" ${selectedStatus == 'COMPLETED' ? 'selected' : ''}>COMPLETED</option>
                <option value="CANCELLED" ${selectedStatus == 'CANCELLED' ? 'selected' : ''}>CANCELLED</option>
            </select>
        </div>
        <div class="col-12 col-md-2">
            <div class="form-check mb-2">
                <input class="form-check-input" type="checkbox" name="overdue" value="true" id="overdueCheck"
                       ${overdueOnly ? 'checked' : ''}>
                <label class="form-check-label small text-dark" for="overdueCheck">Overdue Only</label>
            </div>
        </div>
        <div class="col-12 col-md-3 d-flex gap-1">
            <button type="submit" class="btn btn-gold" title="Filter"><i class="bi bi-search"></i></button>
            <a href="${pageContext.request.contextPath}/payment-plans" class="btn btn-outline-gold" title="Reset"><i class="bi bi-arrow-counterclockwise"></i></a>
        </div>
    </form>
</div>

<div class="luxury-card overflow-hidden">
    <div class="table-responsive">
        <table class="table table-luxury table-hover">
            <thead>
                <tr>
                    <th>Plan ID</th>
                    <th>Customer &amp; Gold Details</th>
                    <th>Period</th>
                    <th class="text-end">Monthly</th>
                    <th class="text-end">Amount &amp; Interest</th>
                    <th class="text-end">Total Payment</th>
                    <th class="text-end">Paid</th>
                    <th class="text-end">Remaining</th>
                    <th>Duration</th>
                    <th>Status</th>
                    <th class="text-end">Actions</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="p" items="${plans}">
                    <tr id="plan-row-${p.id}">
                        <td><span class="badge badge-gold">${p.planCode}</span></td>
                        <td>
                            <div class="fw-semibold"><span class="ql-link" data-ql-customer="${p.customerId}"><c:out value="${p.customerName}" /></span></div>
                            <div class="small text-secondary">
                                <span class="ql-link" data-ql-gold="${p.goldId}">${p.goldCode} • ${p.goldType} ${p.goldModel}</span>
                                <c:if test="${not empty p.goldWeight}">
                                    (<fmt:formatNumber value="${p.goldWeight}" pattern="#,##0.000"/> g)
                                </c:if>
                            </div>
                        </td>
                        <td>
                            <span class="badge badge-gold">${p.numberOfMonths} Months</span>
                            <c:if test="${p.termFinished}">
                                <div class="mt-1">
                                    <span class="badge ${p.remainingBalance > 0 ? 'badge-overdue' : 'badge-completed'}" style="font-size: 0.68rem;">
                                        <i class="bi bi-bell me-1"></i>${p.numberOfMonths}M Finished
                                    </span>
                                </div>
                            </c:if>
                        </td>
                        <td class="text-end">${cur}<fmt:formatNumber value="${p.monthlyPaymentAmount}" pattern="#,##0.00"/></td>
                        <td class="text-end">
                            <div>${cur}<fmt:formatNumber value="${p.principalAmount}" pattern="#,##0.00"/></div>
                            <div class="small text-secondary">+ Int: ${cur}<fmt:formatNumber value="${p.interestAmount}" pattern="#,##0.00"/></div>
                        </td>
                        <td class="text-end fw-semibold">${cur}<fmt:formatNumber value="${p.totalPayableAmount}" pattern="#,##0.00"/></td>
                        <td class="text-end" style="color: #16a34a;">${cur}<fmt:formatNumber value="${p.paidAmount}" pattern="#,##0.00"/></td>
                        <td class="text-end fw-bold text-gold">${cur}<fmt:formatNumber value="${p.remainingBalance}" pattern="#,##0.00"/></td>
                        <td class="small text-secondary">
                            <div>${p.startDate} → ${p.endDate}</div>
                            <div class="progress mt-1" style="height: 4px; background: #e2e8f0;">
                                <div class="progress-bar" style="width: ${p.progressPercent}%; background: var(--gold-primary);"></div>
                            </div>
                        </td>
                        <td>
                            <span class="badge ${p.paymentStatus == 'COMPLETED' ? 'badge-completed' : (p.paymentStatus == 'OVERDUE' ? 'badge-overdue' : (p.paymentStatus == 'CANCELLED' ? 'badge-inactive' : 'badge-active'))}">
                                ${p.paymentStatus}
                            </span>
                        </td>
                        <td class="text-end text-nowrap">
                            <c:if test="${p.remainingBalance > 0 and p.paymentStatus != 'CANCELLED'}">
                                <a href="${pageContext.request.contextPath}/transactions?action=new&planId=${p.id}"
                                   class="btn btn-gold btn-sm" title="Record Payment">
                                    <i class="bi bi-cash-coin"></i>
                                </a>
                            </c:if>
                            <c:if test="${currentUser.admin}">
                                <a href="${pageContext.request.contextPath}/payment-plans?action=edit&id=${p.id}"
                                   class="btn btn-outline-primary btn-sm" title="Edit Payment Plan">
                                    <i class="bi bi-pencil"></i>
                                </a>
                                <button type="button" class="btn btn-outline-danger btn-sm"
                                        data-delete-url="${pageContext.request.contextPath}/payment-plans"
                                        data-delete-id="${p.id}"
                                        data-delete-name="${p.planCode} for ${p.customerName}"
                                        title="Delete">
                                    <i class="bi bi-trash"></i>
                                </button>
                            </c:if>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty plans}">
                    <tr><td colspan="11" class="text-center text-secondary py-5">No payment plans found.</td></tr>
                </c:if>
            </tbody>
        </table>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
