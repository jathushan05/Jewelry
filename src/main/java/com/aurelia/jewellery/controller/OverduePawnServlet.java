package com.aurelia.jewellery.controller;

import com.aurelia.jewellery.model.User;
import com.aurelia.jewellery.service.PawnService;
import com.aurelia.jewellery.util.FlashUtil;
import com.aurelia.jewellery.util.ValidationUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/overdue-pawns")
public class OverduePawnServlet extends HttpServlet {

    private final PawnService pawnService = new PawnService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            String search = req.getParameter("search");
            String sortBy = req.getParameter("sortBy");
            String pawnType = "BANK".equalsIgnoreCase(req.getParameter("pawnType")) ? "BANK" : "SHOP";
            req.setAttribute("overduePawns", pawnService.searchOverduePawns(search, null, pawnType, sortBy));
            req.setAttribute("selectedType", pawnType);
            req.setAttribute("search", search);
            req.setAttribute("sortBy", sortBy);
            req.getRequestDispatcher("/WEB-INF/views/overdue/list.jsp").forward(req, resp);
        } catch (SQLException ex) {
            throw new ServletException("Overdue pawn query failed.", ex);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User currentUser = (User) req.getSession(false).getAttribute("currentUser");
        if (currentUser == null || !currentUser.isAdmin()) {
            FlashUtil.setError(req, "Only authorized Admin users can finalize overdue pledges as shop-owned.");
            resp.sendRedirect(req.getContextPath() + "/overdue-pawns");
            return;
        }

        try {
            int pawnId = ValidationUtil.parsePositiveInt(req.getParameter("pawnId"), "Pawn ID");
            pawnService.finalizeOverdueAsShopOwned(pawnId, currentUser.getId());
            FlashUtil.setSuccess(req, "Overdue pledge finalized. Gold is now shop-owned.");
            resp.sendRedirect(req.getContextPath() + "/owned-items");
        } catch (IllegalArgumentException ex) {
            FlashUtil.setError(req, ex.getMessage());
            resp.sendRedirect(req.getContextPath() + "/overdue-pawns");
        } catch (SQLException ex) {
            throw new ServletException("Unable to finalize overdue pledge.", ex);
        }
    }
}
