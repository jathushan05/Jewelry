package com.aurelia.jewellery.controller;

import com.aurelia.jewellery.model.GoldDetail;
import com.aurelia.jewellery.service.CustomerService;
import com.aurelia.jewellery.service.GoldService;
import com.aurelia.jewellery.util.FlashUtil;
import com.aurelia.jewellery.util.ValidationUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.time.LocalDate;

@WebServlet("/gold")
public class GoldServlet extends HttpServlet {

    private final GoldService goldService = new GoldService();
    private final CustomerService customerService = new CustomerService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = ValidationUtil.trimOrEmpty(req.getParameter("action"));
        try {
            req.setAttribute("customers", customerService.searchCustomers(null, null));
            switch (action) {
                case "new" -> {
                    String custId = req.getParameter("customerId");
                    if (!ValidationUtil.isBlank(custId)) {
                        req.setAttribute("preselectedCustomerId", Integer.parseInt(custId));
                    }
                    req.setAttribute("returnTo", req.getParameter("returnTo"));
                    req.setAttribute("today", LocalDate.now().toString());
                    req.getRequestDispatcher("/WEB-INF/views/gold/form.jsp").forward(req, resp);
                }
                case "edit" -> {
                    int id = ValidationUtil.parsePositiveInt(req.getParameter("id"), "Gold ID");
                    GoldDetail gold = goldService.getGoldById(id);
                    if (gold == null) {
                        FlashUtil.setError(req, "Gold record not found.");
                        resp.sendRedirect(req.getContextPath() + "/gold");
                        return;
                    }
                    req.setAttribute("gold", gold);
                    req.getRequestDispatcher("/WEB-INF/views/gold/form.jsp").forward(req, resp);
                }
                default -> {
                    String search = req.getParameter("search");
                    String goldType = req.getParameter("goldType");
                    req.setAttribute("goldList", goldService.searchGoldDetails(search, goldType));
                    req.setAttribute("search", search);
                    req.setAttribute("selectedGoldType", goldType);
                    req.getRequestDispatcher("/WEB-INF/views/gold/list.jsp").forward(req, resp);
                }
            }
        } catch (IllegalArgumentException ex) {
            FlashUtil.setError(req, ex.getMessage());
            resp.sendRedirect(req.getContextPath() + "/gold");
        } catch (SQLException ex) {
            throw new ServletException("Gold database operation failed.", ex);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = ValidationUtil.trimOrEmpty(req.getParameter("action"));
        try {
            switch (action) {
                case "create" -> {
                    int customerId = ValidationUtil.parsePositiveInt(req.getParameter("customerId"), "Customer");
                    BigDecimal weight = ValidationUtil.parsePositiveDecimal(req.getParameter("goldWeight"), "Gold Weight");
                    BigDecimal pricePerGram = ValidationUtil.parsePositiveDecimal(req.getParameter("pricePerGram"), "Price per Gram");
                    int timePeriod = ValidationUtil.parsePositiveInt(req.getParameter("timePeriod"), "Time Period (Months)");

                    String resolvedModel = "Other".equalsIgnoreCase(req.getParameter("goldModel"))
                            && !ValidationUtil.isBlank(req.getParameter("customGoldModel"))
                            ? req.getParameter("customGoldModel").trim()
                            : req.getParameter("goldModel");

                    int newGoldId = goldService.createGoldDetail(
                            customerId,
                            req.getParameter("goldType"),
                            resolvedModel,
                            weight, pricePerGram, timePeriod,
                            req.getParameter("startDate"),
                            req.getParameter("notes")
                    );
                    FlashUtil.setSuccess(req, "Gold item recorded successfully.");
                    if ("pawn".equalsIgnoreCase(req.getParameter("returnTo"))) {
                        resp.sendRedirect(req.getContextPath() + "/pawns?action=new&customerId=" + customerId + "&goldId=" + newGoldId);
                    } else {
                        resp.sendRedirect(req.getContextPath() + "/gold");
                    }
                }
                case "update" -> {
                    int id = ValidationUtil.parsePositiveInt(req.getParameter("id"), "Gold ID");
                    int customerId = ValidationUtil.parsePositiveInt(req.getParameter("customerId"), "Customer");
                    BigDecimal weight = ValidationUtil.parsePositiveDecimal(req.getParameter("goldWeight"), "Gold Weight");
                    BigDecimal pricePerGram = ValidationUtil.parsePositiveDecimal(req.getParameter("pricePerGram"), "Price per Gram");
                    int timePeriod = ValidationUtil.parsePositiveInt(req.getParameter("timePeriod"), "Time Period (Months)");

                    String resolvedModel = "Other".equalsIgnoreCase(req.getParameter("goldModel"))
                            && !ValidationUtil.isBlank(req.getParameter("customGoldModel"))
                            ? req.getParameter("customGoldModel").trim()
                            : req.getParameter("goldModel");

                    goldService.updateGoldDetail(
                            id, customerId,
                            req.getParameter("goldType"),
                            resolvedModel,
                            weight, pricePerGram, timePeriod,
                            req.getParameter("startDate"),
                            req.getParameter("notes")
                    );
                    FlashUtil.setSuccess(req, "Gold item updated successfully.");
                    resp.sendRedirect(req.getContextPath() + "/gold");
                }
                case "delete" -> {
                    int id = ValidationUtil.parsePositiveInt(req.getParameter("id"), "Gold ID");
                    goldService.deleteGoldDetail(id);
                    FlashUtil.setSuccess(req, "Gold item deleted successfully.");
                    resp.sendRedirect(req.getContextPath() + "/gold");
                }
                default -> resp.sendRedirect(req.getContextPath() + "/gold");
            }
        } catch (IllegalArgumentException ex) {
            if ("create".equals(action) || "update".equals(action)) {
                try {
                    req.setAttribute("customers", customerService.searchCustomers(null, null));
                } catch (SQLException ignored) {
                }
                req.setAttribute("error", ex.getMessage());
                req.setAttribute("today", LocalDate.now().toString());
                GoldDetail draft = new GoldDetail();
                if (!ValidationUtil.isBlank(req.getParameter("id"))) {
                    draft.setId(Integer.parseInt(req.getParameter("id")));
                }
                if (!ValidationUtil.isBlank(req.getParameter("customerId"))) {
                    draft.setCustomerId(Integer.parseInt(req.getParameter("customerId")));
                }
                draft.setGoldType(req.getParameter("goldType"));
                draft.setGoldModel(req.getParameter("goldModel"));
                draft.setNotes(req.getParameter("notes"));
                req.setAttribute("gold", draft);
                req.getRequestDispatcher("/WEB-INF/views/gold/form.jsp").forward(req, resp);
            } else {
                FlashUtil.setError(req, ex.getMessage());
                resp.sendRedirect(req.getContextPath() + "/gold");
            }
        } catch (SQLException ex) {
            throw new ServletException("Gold operation failed.", ex);
        }
    }
}
