package com.aurelia.jewellery.controller;

import com.aurelia.jewellery.service.PawnService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/owned-items")
public class OwnedItemsServlet extends HttpServlet {

    private final PawnService pawnService = new PawnService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            String search = req.getParameter("search");
            req.setAttribute("ownedItems", pawnService.getShopOwnedItems(search));
            req.setAttribute("search", search);
            req.getRequestDispatcher("/WEB-INF/views/owned/list.jsp").forward(req, resp);
        } catch (SQLException ex) {
            throw new ServletException("Owned items query failed.", ex);
        }
    }
}
