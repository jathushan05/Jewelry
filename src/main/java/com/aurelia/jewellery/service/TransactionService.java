package com.aurelia.jewellery.service;

import com.aurelia.jewellery.dao.TransactionDAO;
import com.aurelia.jewellery.model.Transaction;
import com.aurelia.jewellery.util.ValidationUtil;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.Date;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.List;
import java.util.Set;

public class TransactionService {

    private static final Set<String> VALID_METHODS = Set.of("CASH", "CARD", "BANK_TRANSFER", "CHEQUE", "ONLINE");

    private final TransactionDAO transactionDAO = new TransactionDAO();

    public List<Transaction> searchTransactions(String search, String method, String fromDate, String toDate) throws SQLException {
        return transactionDAO.findAll(search, method, fromDate, toDate);
    }

    public List<Transaction> getTransactionsByCustomer(int customerId) throws SQLException {
        return transactionDAO.findByCustomerId(customerId);
    }

    public Transaction getTransactionById(int id) throws SQLException {
        return transactionDAO.findById(id);
    }

    public int recordPayment(int paymentPlanId, String paymentDateStr, BigDecimal amount,
                             String paymentMethod, String referenceNumber, String remarks, Integer recordedBy) throws SQLException {
        if (amount == null || amount.compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalArgumentException("Payment amount must be greater than zero.");
        }
        String method = ValidationUtil.requireNonBlank(paymentMethod, "Payment Method");
        if (!VALID_METHODS.contains(method)) {
            throw new IllegalArgumentException("Invalid payment method.");
        }
        LocalDate payDate = ValidationUtil.isBlank(paymentDateStr)
                ? LocalDate.now()
                : ValidationUtil.parseDate(paymentDateStr, "Payment Date");

        Transaction txn = new Transaction();
        txn.setPaymentPlanId(paymentPlanId);
        txn.setPaymentDate(Date.valueOf(payDate));
        txn.setAmount(amount.setScale(2, RoundingMode.HALF_UP));
        txn.setPaymentMethod(method);
        txn.setReferenceNumber(ValidationUtil.trimOrEmpty(referenceNumber));
        txn.setRemarks(ValidationUtil.trimOrEmpty(remarks));
        txn.setRecordedBy(recordedBy);

        return transactionDAO.recordPaymentTransaction(txn);
    }
}
