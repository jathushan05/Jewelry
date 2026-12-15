package com.aurelia.jewellery.controller;

import com.aurelia.jewellery.model.Area;
import com.aurelia.jewellery.model.AreaAnalytics;
import com.aurelia.jewellery.service.AreaService;
import com.aurelia.jewellery.util.FlashUtil;
import com.aurelia.jewellery.util.ValidationUtil;
import com.google.gson.Gson;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/areas")
public class AreaServlet extends HttpServlet {

    private final AreaService areaService = new AreaService();
    private final Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = ValidationUtil.trimOrEmpty(req.getParameter("action"));
        try {
            if ("edit".equals(action)) {
                int id = ValidationUtil.parsePositiveInt(req.getParameter("id"), "Area ID");
                Area editArea = areaService.getAreaById(id);
                if (editArea == null) {
                    FlashUtil.setError(req, "Area not found.");
                    resp.sendRedirect(req.getContextPath() + "/areas");
                    return;
                }
                req.setAttribute("editArea", editArea);
            }
            List<AreaAnalytics> analytics = areaService.getAreaAnalytics();
            req.setAttribute("areas", areaService.getAllAreas());
            req.setAttribute("areaAnalytics", analytics);
            req.setAttribute("areaAnalyticsJson", gson.toJson(analytics));
            req.getRequestDispatcher("/WEB-INF/views/areas/list.jsp").forward(req, resp);
        } catch (IllegalArgumentException ex) {
            FlashUtil.setError(req, ex.getMessage());
            resp.sendRedirect(req.getContextPath() + "/areas");
        } catch (SQLException ex) {
            throw new ServletException("Area database operation failed.", ex);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = ValidationUtil.trimOrEmpty(req.getParameter("action"));
        try {
            switch (action) {
                case "create" -> {
                    areaService.createArea(req.getParameter("areaName"), req.getParameter("description"));
                    FlashUtil.setSuccess(req, "Area added successfully.");
                }
                case "update" -> {
                    int id = ValidationUtil.parsePositiveInt(req.getParameter("id"), "Area ID");
                    areaService.updateArea(id, req.getParameter("areaName"), req.getParameter("description"));
                    FlashUtil.setSuccess(req, "Area updated successfully.");
                }
                case "delete" -> {
                    int id = ValidationUtil.parsePositiveInt(req.getParameter("id"), "Area ID");
                    areaService.deleteArea(id);
                    FlashUtil.setSuccess(req, "Area deleted successfully.");
                }
                default -> { }
            }
        } catch (IllegalArgumentException ex) {
            FlashUtil.setError(req, ex.getMessage());
        } catch (SQLException ex) {
            throw new ServletException("Area operation failed.", ex);
        }
        resp.sendRedirect(req.getContextPath() + "/areas");
    }
}
