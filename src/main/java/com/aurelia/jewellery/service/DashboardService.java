package com.aurelia.jewellery.service;

import com.aurelia.jewellery.dao.DashboardDAO;
import com.aurelia.jewellery.model.DashboardStats;

import java.sql.SQLException;

public class DashboardService {

    private final DashboardDAO dashboardDAO = new DashboardDAO();

    public DashboardStats getDashboardStats() throws SQLException {
        return dashboardDAO.loadDashboardStats();
    }
}
