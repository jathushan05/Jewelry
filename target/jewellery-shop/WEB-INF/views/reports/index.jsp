<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Reports &amp; Exports" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />

<div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
    <div>
        <h4 class="font-luxury text-gold mb-1"><c:out value="${reportTitle}" /></h4>
        <p class="text-secondary small mb-0">Live MySQL reports with instant PDF and Excel (.xlsx) export.</p>
    </div>
    <div class="d-flex gap-2">
        <a href="${pageContext.request.contextPath}/reports?type=${reportType}&fromDate=${fromDate}&toDate=${toDate}&export=pdf"
           class="btn btn-outline-gold">
            <i class="bi bi-file-earmark-pdf me-1"></i>Export PDF
        </a>
        <a href="${pageContext.request.contextPath}/reports?type=${reportType}&fromDate=${fromDate}&toDate=${toDate}&export=excel"
           class="btn btn-gold">
            <i class="bi bi-file-earmark-excel me-1"></i>Export Excel
        </a>
    </div>
</div>

<!-- Report Selector Tabs -->
<div class="luxury-card p-3 mb-4">
    <div class="d-flex flex-wrap gap-2 mb-3">
        <a href="${pageContext.request.contextPath}/reports?type=daily" class="btn btn-sm ${reportType == 'daily' ? 'btn-gold' : 'btn-outline-gold'}">Daily Revenue</a>
        <a href="${pageContext.request.contextPath}/reports?type=monthly" class="btn btn-sm ${reportType == 'monthly' ? 'btn-gold' : 'btn-outline-gold'}">Monthly Revenue</a>
        <a href="${pageContext.request.contextPath}/reports?type=yearly" class="btn btn-sm ${reportType == 'yearly' ? 'btn-gold' : 'btn-outline-gold'}">Yearly Revenue</a>
        <a href="${pageContext.request.contextPath}/reports?type=customers" class="btn btn-sm ${reportType == 'customers' ? 'btn-gold' : 'btn-outline-gold'}">Customer Report</a>
        <a href="${pageContext.request.contextPath}/reports?type=areas" class="btn btn-sm ${reportType == 'areas' ? 'btn-gold' : 'btn-outline-gold'}">Area-Wise Report</a>
        <a href="${pageContext.request.contextPath}/reports?type=gold" class="btn btn-sm ${reportType == 'gold' ? 'btn-gold' : 'btn-outline-gold'}">Gold Type Report</a>
        <a href="${pageContext.request.contextPath}/reports?type=transactions" class="btn btn-sm ${reportType == 'transactions' ? 'btn-gold' : 'btn-outline-gold'}">Payment History</a>
        <a href="${pageContext.request.contextPath}/reports?type=pending" class="btn btn-sm ${reportType == 'pending' ? 'btn-gold' : 'btn-outline-gold'}">Pending Payments</a>
    </div>

    <c:if test="${reportType == 'daily' || reportType == 'monthly' || reportType == 'transactions'}">
        <form method="get" action="${pageContext.request.contextPath}/reports" class="row g-2 align-items-end pt-2 border-top"
              style="border-color: rgba(212,175,55,0.16) !important;">
            <input type="hidden" name="type" value="${reportType}">
            <div class="col-6 col-md-3">
                <label class="form-label">From Date</label>
                <input type="date" class="form-control" name="fromDate" value="${fromDate}">
            </div>
            <div class="col-6 col-md-3">
                <label class="form-label">To Date</label>
                <input type="date" class="form-control" name="toDate" value="${toDate}">
            </div>
            <div class="col-12 col-md-4 d-flex gap-1">
                <button type="submit" class="btn btn-gold" title="Filter"><i class="bi bi-search"></i></button>
                <a href="${pageContext.request.contextPath}/reports?type=${reportType}" class="btn btn-outline-gold" title="Reset"><i class="bi bi-arrow-counterclockwise"></i></a>
            </div>
        </form>
    </c:if>
</div>

<div class="luxury-card overflow-hidden">
    <div class="table-responsive">
        <table class="table table-luxury table-hover">
            <thead>
                <tr>
                    <c:forEach var="col" items="${columns}">
                        <th class="${col.numeric() ? 'text-end' : ''}">${col.label()}</th>
                    </c:forEach>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="row" items="${rows}">
                    <tr>
                        <c:forEach var="col" items="${columns}">
                            <c:set var="cellVal" value="${row[col.key()]}" />
                            <td class="${col.numeric() ? 'text-end fw-semibold' : ''}">
                                <c:choose>
                                    <c:when test="${col.numeric() and cellVal != null and cellVal.getClass().simpleName == 'BigDecimal'}">
                                        <fmt:formatNumber value="${cellVal}" pattern="#,##0.00"/>
                                    </c:when>
                                    <c:otherwise>
                                        <c:out value="${cellVal}" />
                                    </c:otherwise>
                                </c:choose>
                            </td>
                        </c:forEach>
                    </tr>
                </c:forEach>
                <c:if test="${empty rows}">
                    <tr>
                        <td colspan="${columns.size()}" class="text-center text-secondary py-5">
                            No records available for this report.
                        </td>
                    </tr>
                </c:if>
            </tbody>
        </table>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
