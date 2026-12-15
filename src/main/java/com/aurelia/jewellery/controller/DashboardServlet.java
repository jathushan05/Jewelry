package com.aurelia.jewellery.controller;

import com.aurelia.jewellery.model.DashboardStats;
import com.aurelia.jewellery.service.DashboardService;
import com.google.gson.Gson;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {

    private final DashboardService dashboardService = new DashboardService();
    private final Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            DashboardStats stats = dashboardService.getDashboardStats();
            req.setAttribute("stats", stats);
            req.setAttribute("monthlyRevenueJson", gson.toJson(stats.getMonthlyRevenueSeries()));
            req.setAttribute("areaAnalyticsJson", gson.toJson(stats.getAreaAnalytics()));
            req.setAttribute("goldDistributionJson", gson.toJson(stats.getGoldTypeDistribution()));
            req.setAttribute("paidVsPendingJson", gson.toJson(stats.getMonthlyPaidVsPending()));
            req.getRequestDispatcher("/WEB-INF/views/dashboard/index.jsp").forward(req, resp);
        } catch (SQLException ex) {
            throw new ServletException("Unable to load dashboard analytics.", ex);
        }
    }
}
