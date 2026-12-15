<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Area Management &amp; Analytics" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />
<c:set var="cur" value="${not empty shopSettings.currencySymbol ? shopSettings.currencySymbol : 'LKR '}" />

<div class="row g-4 mb-4">
    <div class="col-lg-5">
        <div class="luxury-card p-4 h-100">
            <h5 class="font-luxury text-gold mb-3">
                <i class="bi bi-geo-alt me-2"></i>${not empty editArea ? 'Update Area' : 'Add New Area'}
            </h5>
            <form method="post" action="${pageContext.request.contextPath}/areas">
                <input type="hidden" name="action" value="${not empty editArea ? 'update' : 'create'}">
                <c:if test="${not empty editArea}">
                    <input type="hidden" name="id" value="${editArea.id}">
                </c:if>
                <div class="mb-3">
                    <label class="form-label">Area Name *</label>
                    <input type="text" class="form-control" name="areaName"
                           value="<c:out value='${editArea.areaName}'/>" required placeholder="e.g. Borella">
                </div>
                <div class="mb-3">
                    <label class="form-label">Description</label>
                    <textarea class="form-control" name="description" rows="3"
                              placeholder="Branch coverage or regional notes"><c:out value="${editArea.description}" /></textarea>
                </div>
                <div class="d-flex gap-2">
                    <button type="submit" class="btn btn-gold">
                        <i class="bi bi-check-lg me-1"></i>${not empty editArea ? 'Update Area' : 'Add Area'}
                    </button>
                    <c:if test="${not empty editArea}">
                        <a href="${pageContext.request.contextPath}/areas" class="btn btn-outline-secondary">Cancel</a>
                    </c:if>
                </div>
            </form>
        </div>
    </div>

    <div class="col-lg-7">
        <div class="luxury-card p-4 h-100">
            <h5 class="font-luxury text-gold mb-1">Area Revenue &amp; Activity</h5>
            <p class="text-secondary small mb-3">Monthly vs Total Revenue across customer regions</p>
            <div style="height: 250px;">
                <canvas id="areaModuleChart"></canvas>
            </div>
        </div>
    </div>
</div>

<div class="luxury-card overflow-hidden">
    <div class="p-3 px-4 border-bottom" style="border-color: rgba(212,175,55,0.16) !important;">
        <h6 class="font-luxury text-gold mb-0">Area Performance &amp; Directory</h6>
    </div>
    <div class="table-responsive">
        <table class="table table-luxury table-hover">
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Area Name</th>
                    <th>Description</th>
                    <th class="text-end">Customers</th>
                    <th class="text-end">Transactions</th>
                    <th class="text-end">Monthly Revenue</th>
                    <th class="text-end">Total Revenue</th>
                    <th class="text-end">Actions</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="aa" items="${areaAnalytics}">
                    <tr>
                        <td><span class="badge badge-gold">#${aa.areaId}</span></td>
                        <td class="fw-semibold text-dark"><c:out value="${aa.areaName}" /></td>
                        <td class="text-secondary small"><c:out value="${aa.description}" /></td>
                        <td class="text-end"><span class="badge badge-active">${aa.customerCount}</span></td>
                        <td class="text-end">${aa.transactionCount}</td>
                        <td class="text-end">${cur}<fmt:formatNumber value="${aa.monthlyRevenue}" pattern="#,##0.00"/></td>
                        <td class="text-end fw-bold text-gold">${cur}<fmt:formatNumber value="${aa.totalRevenue}" pattern="#,##0.00"/></td>
                        <td class="text-end text-nowrap">
                            <a href="${pageContext.request.contextPath}/areas?action=edit&id=${aa.areaId}"
                               class="btn btn-outline-primary btn-sm" title="Edit">
                                <i class="bi bi-pencil"></i>
                            </a>
                            <button type="button" class="btn btn-outline-danger btn-sm"
                                    data-delete-url="${pageContext.request.contextPath}/areas"
                                    data-delete-id="${aa.areaId}"
                                    data-delete-name="${aa.areaName}"
                                    title="Delete">
                                <i class="bi bi-trash"></i>
                            </button>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty areaAnalytics}">
                    <tr><td colspan="8" class="text-center text-secondary py-5">No areas configured yet.</td></tr>
                </c:if>
            </tbody>
        </table>
    </div>
</div>

<script>
    (function () {
        const data = <c:out value="${areaAnalyticsJson}" escapeXml="false" />;
        Chart.defaults.color = '#5c5344';
        Chart.defaults.borderColor = 'rgba(156, 118, 21, 0.12)';
        new Chart(document.getElementById('areaModuleChart'), {
            type: 'bar',
            data: {
                labels: data.map(d => d.areaName),
                datasets: [
                    {
                        label: 'Total Revenue',
                        data: data.map(d => d.totalRevenue),
                        backgroundColor: '#c59b27',
                        borderRadius: 5
                    },
                    {
                        label: 'Current Month',
                        data: data.map(d => d.monthlyRevenue),
                        backgroundColor: '#ebd288',
                        borderRadius: 5
                    }
                ]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                scales: { y: { beginAtZero: true } }
            }
        });
    })();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
