<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Executive Dashboard" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />
<link href="${pageContext.request.contextPath}/assets/css/dashboard-colors.css?v=6" rel="stylesheet">

<c:set var="cur" value="${not empty shopSettings.currencySymbol ? shopSettings.currencySymbol : 'LKR '}" />

<section class="vault dash-in">
    <div>
        <div class="vault-label">Total gold value in vault and plans</div>
        <div class="vault-value" data-count>${cur}<fmt:formatNumber value="${stats.totalGoldValue}" pattern="#,##0.00"/></div>
    </div>
    <c:if test="${not empty shopSettings}">
        <div class="vault-rates">
            <div class="vault-rate">24K per gram<b>${cur}<fmt:formatNumber value="${shopSettings.rate24k}" pattern="#,##0"/></b></div>
            <div class="vault-rate">22K per gram<b>${cur}<fmt:formatNumber value="${shopSettings.rate22k}" pattern="#,##0"/></b></div>
            <div class="vault-rate">18K per gram<b>${cur}<fmt:formatNumber value="${shopSettings.rate18k}" pattern="#,##0"/></b></div>
        </div>
    </c:if>
</section>

<!-- Top KPI Cards -->
<div class="row g-3 mb-4 dash-in d1">
    <div class="col-12 col-md-4">
        <div class="luxury-card kpi-card h-100 accent-blue">
            <div class="d-flex justify-content-between align-items-start">
                <div>
                    <div class="kpi-label">Total Customers</div>
                    <div data-count class="kpi-value">${stats.totalCustomers}</div>
                    <div class="small text-secondary mt-1">Registered clientele</div>
                </div>
                <div class="kpi-icon"><i class="bi bi-people"></i></div>
            </div>
        </div>
    </div>

    <div class="col-12 col-md-4">
        <div class="luxury-card kpi-card h-100 accent-gold">
            <div class="d-flex justify-content-between align-items-start">
                <div>
                    <div class="kpi-label">Total Revenue (Interest)</div>
                    <div data-count class="kpi-value text-gold">${cur}<fmt:formatNumber value="${stats.totalRevenue}" pattern="#,##0.00"/></div>
                    <div class="small text-secondary mt-1">All-time interest earned</div>
                </div>
                <div class="kpi-icon"><i class="bi bi-cash-stack"></i></div>
            </div>
        </div>
    </div>

    <div class="col-12 col-md-4">
        <div class="luxury-card kpi-card h-100 ">
            <div class="d-flex justify-content-between align-items-start">
                <div>
                    <div class="kpi-label">Monthly Revenue</div>
                    <div data-count class="kpi-value">${cur}<fmt:formatNumber value="${stats.monthlyRevenue}" pattern="#,##0.00"/></div>
                    <div class="small text-secondary mt-1">Current calendar month</div>
                </div>
                <div class="kpi-icon"><i class="bi bi-graph-up-arrow"></i></div>
            </div>
        </div>
    </div>
</div>

<div class="row g-3 mb-4 dash-in d2">
    <div class="col-12 col-md-4">
        <div class="luxury-card kpi-card h-100 ">
            <div class="d-flex justify-content-between align-items-start">
                <div>
                    <div class="kpi-label">Payments Received</div>
                    <div data-count class="kpi-value" style="color: #16a34a;">${cur}<fmt:formatNumber value="${stats.paymentsReceived}" pattern="#,##0.00"/></div>
                    <div class="small text-secondary mt-1">${stats.paymentsReceivedCount} verified transactions</div>
                </div>
                <div class="kpi-icon"><i class="bi bi-check2-circle"></i></div>
            </div>
        </div>
    </div>

    <div class="col-12 col-md-4">
        <div class="luxury-card kpi-card h-100 accent-gold">
            <div class="d-flex justify-content-between align-items-start">
                <div>
                    <div class="kpi-label">Pending Payments</div>
                    <div data-count class="kpi-value" style="color: #b0871d;">${cur}<fmt:formatNumber value="${stats.pendingPaymentsAmount}" pattern="#,##0.00"/></div>
                    <div class="small text-secondary mt-1">${stats.pendingPlansCount} open plans (${stats.overduePlansCount} overdue)</div>
                </div>
                <div class="kpi-icon"><i class="bi bi-hourglass-split"></i></div>
            </div>
        </div>
    </div>

    <div class="col-12 col-md-4">
        <div class="luxury-card kpi-card h-100 accent-ruby">
            <div class="d-flex justify-content-between align-items-start">
                <div>
                    <div class="kpi-label">Overdue Gold Amount</div>
                    <div data-count class="kpi-value" style="color: #dc2626;">${cur}<fmt:formatNumber value="${stats.overdueGoldAmount}" pattern="#,##0.00"/></div>
                    <div class="small text-secondary mt-1">Principal of overdue / finalized gold</div>
                </div>
                <div class="kpi-icon"><i class="bi bi-exclamation-diamond"></i></div>
            </div>
        </div>
    </div>
</div>

<!-- Charts Row 1 -->
<div class="row g-3 mb-4 dash-in d3">
    <div class="col-12 col-lg-8">
        <div class="luxury-card p-3 p-md-4 h-100">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <div>
                    <h6 class="font-luxury text-gold mb-0">Monthly Revenue Trend</h6>
                    <small class="text-secondary">Collections across recent months</small>
                </div>
                
            </div>
            <div style="height: 290px;">
                <canvas id="monthlyRevenueChart"></canvas>
            </div>
        </div>
    </div>

    <div class="col-12 col-lg-4">
        <div class="luxury-card p-3 p-md-4 h-100">
            <div class="mb-3">
                <h6 class="font-luxury text-gold mb-0">Gold Type Distribution</h6>
                <small class="text-secondary">Inventory value by karat (22K, 24K, 18K)</small>
            </div>
            <div style="height: 290px;">
                <canvas id="goldTypeChart"></canvas>
            </div>
        </div>
    </div>
</div>

<!-- Charts Row 2 -->
<div class="row g-3 mb-4 dash-in d4">
    <div class="col-12 col-lg-4">
        <div class="luxury-card p-3 p-md-4 h-100">
            <div class="mb-3">
                <h6 class="font-luxury text-gold mb-0">Area-Wise Customer Distribution</h6>
                <small class="text-secondary">Customers grouped by area</small>
            </div>
            <div style="height: 270px;">
                <canvas id="areaCustomerChart"></canvas>
            </div>
        </div>
    </div>

    <div class="col-12 col-lg-4">
        <div class="luxury-card p-3 p-md-4 h-100">
            <div class="mb-3">
                <h6 class="font-luxury text-gold mb-0">Area-Wise Revenue Comparison</h6>
                <small class="text-secondary">Total collections per area</small>
            </div>
            <div style="height: 270px;">
                <canvas id="areaRevenueChart"></canvas>
            </div>
        </div>
    </div>

    <div class="col-12 col-lg-4">
        <div class="luxury-card p-3 p-md-4 h-100">
            <div class="mb-3">
                <h6 class="font-luxury text-gold mb-0">Monthly Paid vs Pending</h6>
                <small class="text-secondary">Collected vs scheduled pending amount</small>
            </div>
            <div style="height: 270px;">
                <canvas id="paidVsPendingChart"></canvas>
            </div>
        </div>
    </div>
</div>

<!-- Recent Tables -->
<div class="row g-3 dash-in d4">
    <div class="col-12 col-xl-6">
        <div class="luxury-card overflow-hidden h-100">
            <div class="p-3 px-4 border-bottom d-flex justify-content-between align-items-center"
                 style="border-color: rgba(212,175,55,0.16) !important;">
                <h6 class="font-luxury text-gold mb-0"><i class="bi bi-person-plus me-2"></i>Recent Customers</h6>
                <a href="${pageContext.request.contextPath}/customers" class="btn btn-outline-gold btn-sm">View All</a>
            </div>
            <div class="table-responsive">
                <table class="table table-luxury table-hover">
                    <thead>
                        <tr>
                            <th>Code</th>
                            <th>Customer</th>
                            <th>Area</th>
                            <th>Registered</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="cust" items="${stats.recentCustomers}">
                            <tr>
                                <td><span class="badge badge-gold">${cust.customerCode}</span></td>
                                <td>
                                    <span class="ql-link text-dark fw-semibold" data-ql-customer="${cust.id}">
                                        <c:out value="${cust.fullName}" />
                                    </span>
                                    <div class="small text-secondary">${cust.contactNumber}</div>
                                </td>
                                <td><c:out value="${cust.areaName}" /></td>
                                <td class="text-secondary">${cust.registrationDate}</td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty stats.recentCustomers}">
                            <tr><td colspan="4" class="text-center text-secondary py-4">No customers registered yet.</td></tr>
                        </c:if>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <div class="col-12 col-xl-6">
        <div class="luxury-card overflow-hidden h-100">
            <div class="p-3 px-4 border-bottom d-flex justify-content-between align-items-center"
                 style="border-color: rgba(212,175,55,0.16) !important;">
                <h6 class="font-luxury text-gold mb-0"><i class="bi bi-receipt me-2"></i>Recent Transactions</h6>
                <a href="${pageContext.request.contextPath}/transactions" class="btn btn-outline-gold btn-sm">View All</a>
            </div>
            <div class="table-responsive">
                <table class="table table-luxury table-hover">
                    <thead>
                        <tr>
                            <th>Receipt</th>
                            <th>Customer</th>
                            <th>Method</th>
                            <th class="text-end">Amount</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="txn" items="${stats.recentTransactions}">
                            <tr>
                                <td>
                                    <a href="${pageContext.request.contextPath}/transactions?action=receipt&id=${txn.id}"
                                       class="text-gold text-decoration-none fw-semibold">
                                        ${txn.receiptNumber}
                                    </a>
                                    <div class="small text-secondary">${txn.paymentDate}</div>
                                </td>
                                <td>
                                    <div class="fw-semibold"><span class="ql-link" data-ql-customer="${txn.customerId}"><c:out value="${txn.customerName}" /></span></div>
                                    <div class="small text-secondary">${txn.planCode}</div>
                                </td>
                                <td><span class="badge badge-gold">${txn.paymentMethod}</span></td>
                                <td class="text-end fw-bold text-gold">${cur}<fmt:formatNumber value="${txn.amount}" pattern="#,##0.00"/></td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty stats.recentTransactions}">
                            <tr><td colspan="4" class="text-center text-secondary py-4">No transactions recorded yet.</td></tr>
                        </c:if>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<script>
    (function () {
        const monthlyRevData = <c:out value="${monthlyRevenueJson}" escapeXml="false" />;
        const areaData = <c:out value="${areaAnalyticsJson}" escapeXml="false" />;
        const goldData = <c:out value="${goldDistributionJson}" escapeXml="false" />;
        const paidVsPendingData = <c:out value="${paidVsPendingJson}" escapeXml="false" />;

        Chart.defaults.color = '#5c5344';
        Chart.defaults.borderColor = 'rgba(14, 59, 51, 0.1)';
        const goldPalette = ['#6d28a8', '#d9b45a', '#be123c', '#1d4ed8', '#047857'];

        // count the figures up once, then restore the server-formatted text
        if (!window.matchMedia('(prefers-reduced-motion: reduce)').matches) {
            document.querySelectorAll('[data-count]').forEach(function (el) {
                const text = el.textContent.trim();
                const match = text.match(/\d[\d,]*(\.\d+)?$/);
                if (!match) return;
                const end = Number(match[0].replace(/,/g, ''));
                const places = match[1] ? match[1].length - 1 : 0;
                const prefix = text.slice(0, match.index);
                let start;
                requestAnimationFrame(function step(now) {
                    start = start || now;
                    const t = Math.min((now - start) / 1200, 1);
                    el.textContent = t === 1 ? text : prefix + (end * (1 - Math.pow(1 - t, 3)))
                        .toLocaleString('en-US', { minimumFractionDigits: places, maximumFractionDigits: places });
                    if (t < 1) requestAnimationFrame(step);
                });
            });
        }

        new Chart(document.getElementById('monthlyRevenueChart'), {
            type: 'line',
            data: {
                labels: monthlyRevData.map(r => r.label),
                datasets: [{
                    label: 'Revenue',
                    data: monthlyRevData.map(r => r.revenue),
                    borderColor: '#6d28a8',
                    backgroundColor: 'rgba(109, 40, 168, 0.14)',
                    borderWidth: 2.5,
                    fill: true,
                    tension: 0.35,
                    pointBackgroundColor: '#d9b45a',
                    pointRadius: 4
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: { legend: { display: false } },
                scales: { y: { beginAtZero: true } }
            }
        });

        new Chart(document.getElementById('goldTypeChart'), {
            type: 'doughnut',
            data: {
                labels: goldData.map(g => g.goldType + ' (' + g.count + ')'),
                datasets: [{
                    data: goldData.map(g => g.value),
                    backgroundColor: ['#d9b45a', '#6d28a8', '#be123c'],
                    borderColor: '#ffffff',
                    borderWidth: 2
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: { legend: { position: 'bottom' } }
            }
        });

        new Chart(document.getElementById('areaCustomerChart'), {
            type: 'doughnut',
            data: {
                labels: areaData.map(a => a.areaName),
                datasets: [{
                    data: areaData.map(a => a.customerCount),
                    backgroundColor: goldPalette,
                    borderColor: '#ffffff',
                    borderWidth: 2
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: { legend: { position: 'bottom' } }
            }
        });

        new Chart(document.getElementById('areaRevenueChart'), {
            type: 'bar',
            data: {
                labels: areaData.map(a => a.areaName),
                datasets: [{
                    label: 'Total Revenue',
                    data: areaData.map(a => a.totalRevenue),
                    backgroundColor: '#6d28a8',
                    borderRadius: 6
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: { legend: { display: false } },
                scales: { y: { beginAtZero: true } }
            }
        });

        new Chart(document.getElementById('paidVsPendingChart'), {
            type: 'bar',
            data: {
                labels: paidVsPendingData.map(p => p.label),
                datasets: [
                    {
                        label: 'Paid',
                        data: paidVsPendingData.map(p => p.paid),
                        backgroundColor: '#6d28a8',
                        borderRadius: 4
                    },
                    {
                        label: 'Pending',
                        data: paidVsPendingData.map(p => p.pending),
                        backgroundColor: '#d9b45a',
                        borderRadius: 4
                    }
                ]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: { legend: { position: 'bottom' } },
                scales: { y: { beginAtZero: true } }
            }
        });
    })();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
