package com.aurelia.jewellery.controller;

import com.aurelia.jewellery.model.GoldCustody;
import com.aurelia.jewellery.service.PawnService;
import com.aurelia.jewellery.util.FlashUtil;
import com.aurelia.jewellery.util.ValidationUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.sql.SQLException;
import java.util.UUID;

@WebServlet("/custody")
@MultipartConfig(maxFileSize = 5 * 1024 * 1024)
public class CustodyServlet extends HttpServlet {

    private final PawnService pawnService = new PawnService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = ValidationUtil.trimOrEmpty(req.getParameter("action"));
        try {
            if ("edit".equals(action)) {
                int id = ValidationUtil.parsePositiveInt(req.getParameter("id"), "Custody Packet ID");
                GoldCustody packet = pawnService.getCustodyById(id);
                if (packet == null) {
                    FlashUtil.setError(req, "Custody packet not found.");
                    resp.sendRedirect(req.getContextPath() + "/custody");
                    return;
                }
                req.setAttribute("packet", packet);
                req.getRequestDispatcher("/WEB-INF/views/custody/form.jsp").forward(req, resp);
                return;
            }
            String search = req.getParameter("search");
            String status = req.getParameter("status");
            req.setAttribute("packets", pawnService.searchCustody(search, status));
            req.setAttribute("search", search);
            req.setAttribute("selectedStatus", status);
            req.getRequestDispatcher("/WEB-INF/views/custody/list.jsp").forward(req, resp);
        } catch (IllegalArgumentException ex) {
            FlashUtil.setError(req, ex.getMessage());
            resp.sendRedirect(req.getContextPath() + "/custody");
        } catch (SQLException ex) {
            throw new ServletException("Custody query failed.", ex);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            int id = ValidationUtil.parsePositiveInt(req.getParameter("id"), "Custody Packet ID");
            String photoPath = null;
            Part photoPart = req.getPart("goldPhoto");
            if (photoPart != null && photoPart.getSize() > 0) {
                String submitted = Paths.get(photoPart.getSubmittedFileName()).getFileName().toString();
                String ext = submitted.contains(".") ? submitted.substring(submitted.lastIndexOf('.')).toLowerCase() : ".jpg";
                if (!ext.equals(".jpg") && !ext.equals(".jpeg") && !ext.equals(".png") && !ext.equals(".webp")) {
                    throw new IllegalArgumentException("Only JPG, PNG, or WEBP images are allowed for gold photographs.");
                }
                String fileName = "custody-" + UUID.randomUUID().toString().substring(0, 8) + ext;
                String realUploadDir = getServletContext().getRealPath("/assets/uploads/custody");
                if (realUploadDir != null) {
                    Path dir = Paths.get(realUploadDir);
                    Files.createDirectories(dir);
                    Files.copy(photoPart.getInputStream(), dir.resolve(fileName), StandardCopyOption.REPLACE_EXISTING);
                    photoPath = "/assets/uploads/custody/" + fileName;
                }
            }

            pawnService.updateCustody(
                    id,
                    req.getParameter("storageLocation"),
                    req.getParameter("lockerNumber"),
                    req.getParameter("goldDescription"),
                    photoPath
            );
            FlashUtil.setSuccess(req, "Custody storage details updated.");
        } catch (IllegalArgumentException ex) {
            FlashUtil.setError(req, ex.getMessage());
        } catch (SQLException ex) {
            throw new ServletException("Custody update failed.", ex);
        }
        resp.sendRedirect(req.getContextPath() + "/custody");
    }
}
