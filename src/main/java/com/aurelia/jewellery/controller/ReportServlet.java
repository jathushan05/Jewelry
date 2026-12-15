package com.aurelia.jewellery.controller;

import com.aurelia.jewellery.model.ShopSettings;
import com.aurelia.jewellery.service.ReportService;
import com.aurelia.jewellery.service.SettingsService;
import com.aurelia.jewellery.util.FlashUtil;
import com.aurelia.jewellery.util.ReportExportUtil;
import com.aurelia.jewellery.util.ValidationUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import java.util.Map;

@WebServlet("/reports")
public class ReportServlet extends HttpServlet {

    private final ReportService reportService = new ReportService();
    private final SettingsService settingsService = new SettingsService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String reportType = ValidationUtil.isBlank(req.getParameter("type")) ? "daily" : req.getParameter("type").trim();
        String fromDate = req.getParameter("fromDate");
        String toDate = req.getParameter("toDate");
        String export = req.getParameter("export");

        try {
            List<Map<String, Object>> rows = reportService.generateReport(reportType, fromDate, toDate);
            ShopSettings settings = settingsService.getSettings();

            if ("pdf".equalsIgnoreCase(export)) {
                resp.setContentType("application/pdf");
                resp.setHeader("Content-Disposition",
                        "attachment; filename=\"aurelia-" + reportType + "-report.pdf\"");
                ReportExportUtil.writeReportPdf(reportType, rows, settings, resp.getOutputStream());
                return;
            }
            if ("excel".equalsIgnoreCase(export)) {
                resp.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
                resp.setHeader("Content-Disposition",
                        "attachment; filename=\"aurelia-" + reportType + "-report.xlsx\"");
                ReportExportUtil.writeReportExcel(reportType, rows, settings, resp.getOutputStream());
                return;
            }

            req.setAttribute("reportType", reportType);
            req.setAttribute("reportTitle", ReportExportUtil.getReportTitle(reportType));
            req.setAttribute("columns", ReportExportUtil.getReportColumns(reportType));
            req.setAttribute("rows", rows);
            req.setAttribute("fromDate", fromDate);
            req.setAttribute("toDate", toDate);
            req.getRequestDispatcher("/WEB-INF/views/reports/index.jsp").forward(req, resp);
        } catch (IllegalArgumentException ex) {
            FlashUtil.setError(req, ex.getMessage());
            resp.sendRedirect(req.getContextPath() + "/reports");
        } catch (SQLException ex) {
            throw new ServletException("Report generation failed.", ex);
        }
    }
}
