package com.aurelia.jewellery.controller;

import com.aurelia.jewellery.dao.CustomerDAO;
import com.aurelia.jewellery.dao.GoldCustodyDAO;
import com.aurelia.jewellery.dao.GoldDAO;
import com.aurelia.jewellery.dao.PawnAgreementDAO;
import com.aurelia.jewellery.dao.PaymentPlanDAO;
import com.aurelia.jewellery.model.Customer;
import com.aurelia.jewellery.model.GoldCustody;
import com.aurelia.jewellery.model.GoldDetail;
import com.aurelia.jewellery.model.PawnAgreement;
import com.aurelia.jewellery.model.PaymentPlan;
import com.aurelia.jewellery.util.ValidationUtil;
import com.google.gson.Gson;
import com.google.gson.GsonBuilder;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Lightweight JSON endpoint for the global Quick-Look modal (customer or gold details anywhere).
 */
@WebServlet("/quick-look")
public class QuickLookServlet extends HttpServlet {

    private final CustomerDAO customerDAO = new CustomerDAO();
    private final GoldDAO goldDAO = new GoldDAO();
    private final PawnAgreementDAO pawnDAO = new PawnAgreementDAO();
    private final PaymentPlanDAO planDAO = new PaymentPlanDAO();
    private final GoldCustodyDAO custodyDAO = new GoldCustodyDAO();
    private final Gson gson = new GsonBuilder().setDateFormat("yyyy-MM-dd").create();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        resp.setContentType("application/json;charset=UTF-8");
        String type = ValidationUtil.trimOrEmpty(req.getParameter("type"));
        Map<String, Object> out = new LinkedHashMap<>();
        try {
            int id = ValidationUtil.parsePositiveInt(req.getParameter("id"), "ID");
            if ("customer".equalsIgnoreCase(type)) {
                Customer c = customerDAO.findById(id);
                if (c == null) {
                    resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
                    out.put("error", "Customer not found.");
                    resp.getWriter().write(gson.toJson(out));
                    return;
                }
                List<GoldDetail> goldItems = goldDAO.findByCustomerId(id);
                List<PawnAgreement> pawns = pawnDAO.findByCustomerId(id);
                List<PaymentPlan> plans = planDAO.findByCustomerId(id);
                out.put("type", "customer");
                out.put("customer", c);
                out.put("goldItems", goldItems);
                out.put("pawns", pawns);
                out.put("plans", plans);
            } else if ("gold".equalsIgnoreCase(type)) {
                GoldDetail g = goldDAO.findById(id);
                if (g == null) {
                    resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
                    out.put("error", "Gold item not found.");
                    resp.getWriter().write(gson.toJson(out));
                    return;
                }
                Customer c = customerDAO.findById(g.getCustomerId());
                PawnAgreement pawn = pawnDAO.findLatestByGoldId(id);
                GoldCustody custody = pawn != null ? custodyDAO.findByPawnId(pawn.getId()) : null;
                out.put("type", "gold");
                out.put("gold", g);
                out.put("customer", c);
                out.put("pawn", pawn);
                out.put("custody", custody);
            } else {
                resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                out.put("error", "Unknown quick-look type.");
            }
            resp.getWriter().write(gson.toJson(out));
        } catch (IllegalArgumentException ex) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            out.put("error", ex.getMessage());
            resp.getWriter().write(gson.toJson(out));
        } catch (SQLException ex) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.put("error", "Database error loading details.");
            resp.getWriter().write(gson.toJson(out));
        }
    }
}
