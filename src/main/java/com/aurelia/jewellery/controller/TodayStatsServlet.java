package com.aurelia.jewellery.controller;

import com.aurelia.jewellery.dao.PawnAgreementDAO;
import com.aurelia.jewellery.model.PawnAgreement;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.List;

/** Pawn broking "Today Stats": today's pawns, overdue items and handled count. */
@WebServlet("/today-stats")
public class TodayStatsServlet extends HttpServlet {

    private final PawnAgreementDAO pawnDAO = new PawnAgreementDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            List<PawnAgreement> todayPawns = pawnDAO.findByPawnDateToday();
            List<PawnAgreement> overdue = pawnDAO.findOpenOverdue();
            LocalDate yesterday = LocalDate.now().minusDays(1);
            long newlyOverdue = overdue.stream()
                    .filter(p -> p.getDueDate() != null && p.getDueDate().toLocalDate().equals(yesterday))
                    .count();

            req.setAttribute("today", LocalDate.now().toString());
            req.setAttribute("yesterdayIso", yesterday.toString());
            req.setAttribute("todayPawns", todayPawns);
            req.setAttribute("overduePawns", overdue.stream()
                    .filter(p -> p.getDueDate() != null && p.getDueDate().toLocalDate().equals(yesterday))
                    .toList());
            req.setAttribute("newlyOverdueCount", newlyOverdue);
            req.setAttribute("repaymentsToday", pawnDAO.countRepaymentsToday());
            req.setAttribute("redemptionsToday", pawnDAO.countRedemptionsToday());
            req.setAttribute("handledToday", pawnDAO.countPawnsHandledToday());
            req.getRequestDispatcher("/WEB-INF/views/today/index.jsp").forward(req, resp);
        } catch (SQLException ex) {
            throw new ServletException("Unable to load today's pawn stats.", ex);
        }
    }
}
