package com.aurelia.jewellery.controller;

import com.aurelia.jewellery.model.Customer;
import com.aurelia.jewellery.model.User;
import com.aurelia.jewellery.service.AreaService;
import com.aurelia.jewellery.service.CustomerService;
import com.aurelia.jewellery.service.GoldService;
import com.aurelia.jewellery.service.PaymentPlanService;
import com.aurelia.jewellery.service.TransactionService;
import com.aurelia.jewellery.util.FlashUtil;
import com.aurelia.jewellery.util.ValidationUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.time.LocalDate;

@WebServlet("/customers")
public class CustomerServlet extends HttpServlet {

    private final CustomerService customerService = new CustomerService();
    private final AreaService areaService = new AreaService();
    private final GoldService goldService = new GoldService();
    private final PaymentPlanService planService = new PaymentPlanService();
    private final TransactionService transactionService = new TransactionService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = ValidationUtil.trimOrEmpty(req.getParameter("action"));
        try {
            req.setAttribute("areas", areaService.getAllAreas());
            switch (action) {
                case "new" -> {
                    req.setAttribute("today", LocalDate.now().toString());
                    req.setAttribute("returnTo", req.getParameter("returnTo"));
                    req.getRequestDispatcher("/WEB-INF/views/customers/form.jsp").forward(req, resp);
                }
                case "edit" -> {
                    int id = ValidationUtil.parsePositiveInt(req.getParameter("id"), "Customer ID");
                    Customer customer = customerService.getCustomerById(id);
                    if (customer == null) {
                        FlashUtil.setError(req, "Customer not found.");
                        resp.sendRedirect(req.getContextPath() + "/customers");
                        return;
                    }
                    req.setAttribute("customer", customer);
                    req.getRequestDispatcher("/WEB-INF/views/customers/form.jsp").forward(req, resp);
                }
                case "view" -> {
                    int id = ValidationUtil.parsePositiveInt(req.getParameter("id"), "Customer ID");
                    Customer customer = customerService.getCustomerById(id);
                    if (customer == null) {
                        FlashUtil.setError(req, "Customer not found.");
                        resp.sendRedirect(req.getContextPath() + "/customers");
                        return;
                    }
                    req.setAttribute("customer", customer);
                    req.setAttribute("goldItems", goldService.getGoldByCustomer(id));
                    req.setAttribute("plans", planService.getPlansByCustomer(id));
                    req.setAttribute("transactions", transactionService.getTransactionsByCustomer(id));
                    req.getRequestDispatcher("/WEB-INF/views/customers/view.jsp").forward(req, resp);
                }
                default -> {
                    String search = req.getParameter("search");
                    String areaParam = req.getParameter("areaId");
                    Integer areaId = !ValidationUtil.isBlank(areaParam) ? Integer.parseInt(areaParam) : null;
                    req.setAttribute("customers", customerService.searchCustomers(search, areaId));
                    req.setAttribute("search", search);
                    req.setAttribute("selectedAreaId", areaId);
                    req.getRequestDispatcher("/WEB-INF/views/customers/list.jsp").forward(req, resp);
                }
            }
        } catch (IllegalArgumentException ex) {
            FlashUtil.setError(req, ex.getMessage());
            resp.sendRedirect(req.getContextPath() + "/customers");
        } catch (SQLException ex) {
            throw new ServletException("Customer database operation failed.", ex);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = ValidationUtil.trimOrEmpty(req.getParameter("action"));
        User currentUser = (User) req.getSession(false).getAttribute("currentUser");

        try {
            switch (action) {
                case "create" -> {
                    int areaId = ValidationUtil.parsePositiveInt(req.getParameter("areaId"), "Area");
                    int newCustId = customerService.createCustomer(
                            req.getParameter("fullName"),
                            req.getParameter("nicNumber"),
                            req.getParameter("contactNumber"),
                            req.getParameter("address"),
                            areaId,
                            req.getParameter("registrationDate"),
                            currentUser != null ? currentUser.getId() : null
                    );
                    FlashUtil.setSuccess(req, "Customer created successfully.");
                    if ("pawn".equalsIgnoreCase(req.getParameter("returnTo"))) {
                        resp.sendRedirect(req.getContextPath() + "/pawns?action=new&customerId=" + newCustId);
                    } else {
                        resp.sendRedirect(req.getContextPath() + "/customers");
                    }
                }
                case "update" -> {
                    int id = ValidationUtil.parsePositiveInt(req.getParameter("id"), "Customer ID");
                    int areaId = ValidationUtil.parsePositiveInt(req.getParameter("areaId"), "Area");
                    customerService.updateCustomer(
                            id,
                            req.getParameter("fullName"),
                            req.getParameter("nicNumber"),
                            req.getParameter("contactNumber"),
                            req.getParameter("address"),
                            areaId,
                            req.getParameter("registrationDate")
                    );
                    FlashUtil.setSuccess(req, "Customer details updated successfully.");
                    resp.sendRedirect(req.getContextPath() + "/customers");
                }
                case "delete" -> {
                    int id = ValidationUtil.parsePositiveInt(req.getParameter("id"), "Customer ID");
                    customerService.deleteCustomer(id);
                    FlashUtil.setSuccess(req, "Customer deleted successfully.");
                    resp.sendRedirect(req.getContextPath() + "/customers");
                }
                default -> resp.sendRedirect(req.getContextPath() + "/customers");
            }
        } catch (IllegalArgumentException ex) {
            if ("create".equals(action) || "update".equals(action)) {
                try {
                    req.setAttribute("areas", areaService.getAllAreas());
                } catch (SQLException ignored) {
                }
                req.setAttribute("error", ex.getMessage());
                req.setAttribute("today", LocalDate.now().toString());
                Customer draft = new Customer();
                if (!ValidationUtil.isBlank(req.getParameter("id"))) {
                    draft.setId(Integer.parseInt(req.getParameter("id")));
                }
                draft.setFullName(req.getParameter("fullName"));
                draft.setNicNumber(req.getParameter("nicNumber"));
                draft.setContactNumber(req.getParameter("contactNumber"));
                draft.setAddress(req.getParameter("address"));
                if (!ValidationUtil.isBlank(req.getParameter("areaId"))) {
                    draft.setAreaId(Integer.parseInt(req.getParameter("areaId")));
                }
                req.setAttribute("customer", draft);
                req.setAttribute("regDateStr", req.getParameter("registrationDate"));
                req.getRequestDispatcher("/WEB-INF/views/customers/form.jsp").forward(req, resp);
            } else {
                FlashUtil.setError(req, ex.getMessage());
                resp.sendRedirect(req.getContextPath() + "/customers");
            }
        } catch (SQLException ex) {
            throw new ServletException("Customer operation failed.", ex);
        }
    }
}
