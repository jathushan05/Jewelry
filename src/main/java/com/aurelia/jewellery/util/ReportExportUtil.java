package com.aurelia.jewellery.util;

import com.aurelia.jewellery.model.ShopSettings;
import com.aurelia.jewellery.model.Transaction;
import com.lowagie.text.Document;
import com.lowagie.text.DocumentException;
import com.lowagie.text.Element;
import com.lowagie.text.Font;
import com.lowagie.text.FontFactory;
import com.lowagie.text.PageSize;
import com.lowagie.text.Paragraph;
import com.lowagie.text.Phrase;
import com.lowagie.text.pdf.PdfPCell;
import com.lowagie.text.pdf.PdfPTable;
import com.lowagie.text.pdf.PdfWriter;
import org.apache.poi.ss.usermodel.BorderStyle;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.CellStyle;
import org.apache.poi.ss.usermodel.FillPatternType;
import org.apache.poi.ss.usermodel.IndexedColors;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;

import java.awt.Color;
import java.io.IOException;
import java.io.OutputStream;
import java.math.BigDecimal;
import java.text.DecimalFormat;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Map;

/**
 * Generates styled PDF and Excel (.xlsx) exports for all shop reports and payment receipts.
 */
public final class ReportExportUtil {

    private static final Color DARK_BG = new Color(18, 18, 24);
    private static final Color GOLD_COLOR = new Color(212, 175, 55);
    private static final Color ALT_ROW = new Color(248, 246, 239);
    private static final DecimalFormat MONEY_FMT = new DecimalFormat("#,##0.00");

    private ReportExportUtil() {
    }

    public record ColumnDef(String key, String label, boolean numeric) {}

    public static String getReportTitle(String type) {
        return switch (type) {
            case "daily" -> "Daily Revenue Report";
            case "monthly" -> "Monthly Revenue Report";
            case "yearly" -> "Yearly Revenue Report";
            case "customers" -> "Customer Portfolio Report";
            case "areas" -> "Area-Wise Analytics Report";
            case "gold" -> "Gold Type Inventory & Valuation Report";
            case "transactions" -> "Payment History Report";
            case "pending" -> "Pending & Overdue Payments Report";
            default -> "Shop Report";
        };
    }

    public static List<ColumnDef> getReportColumns(String type) {
        return switch (type) {
            case "daily" -> List.of(
                    new ColumnDef("date", "Payment Date", false),
                    new ColumnDef("transactions", "Transactions", true),
                    new ColumnDef("customers", "Customers", true),
                    new ColumnDef("totalAmount", "Total Revenue", true)
            );
            case "monthly" -> List.of(
                    new ColumnDef("monthLabel", "Month", false),
                    new ColumnDef("transactions", "Transactions", true),
                    new ColumnDef("customers", "Unique Customers", true),
                    new ColumnDef("totalAmount", "Monthly Revenue", true)
            );
            case "yearly" -> List.of(
                    new ColumnDef("year", "Year", false),
                    new ColumnDef("transactions", "Transactions", true),
                    new ColumnDef("customers", "Unique Customers", true),
                    new ColumnDef("totalAmount", "Annual Revenue", true)
            );
            case "customers" -> List.of(
                    new ColumnDef("customerCode", "Code", false),
                    new ColumnDef("fullName", "Customer Name", false),
                    new ColumnDef("nicNumber", "NIC", false),
                    new ColumnDef("contactNumber", "Contact", false),
                    new ColumnDef("areaName", "Area", false),
                    new ColumnDef("registrationDate", "Registered", false),
                    new ColumnDef("goldValue", "Gold Value", true),
                    new ColumnDef("totalPayable", "Total Payable", true),
                    new ColumnDef("totalPaid", "Total Paid", true),
                    new ColumnDef("balance", "Balance", true)
            );
            case "areas" -> List.of(
                    new ColumnDef("areaName", "Area Name", false),
                    new ColumnDef("description", "Description", false),
                    new ColumnDef("customers", "Customers", true),
                    new ColumnDef("transactions", "Transactions", true),
                    new ColumnDef("monthlyRevenue", "Current Month Revenue", true),
                    new ColumnDef("totalRevenue", "Total Revenue", true)
            );
            case "gold" -> List.of(
                    new ColumnDef("goldType", "Gold Karat", false),
                    new ColumnDef("itemCount", "Items", true),
                    new ColumnDef("totalWeight", "Total Weight (g)", true),
                    new ColumnDef("avgRate", "Avg Rate / g", true),
                    new ColumnDef("avgPeriod", "Avg Time Period (Mo)", true),
                    new ColumnDef("totalValue", "Total Gold Value", true)
            );
            case "transactions" -> List.of(
                    new ColumnDef("receiptNumber", "Receipt #", false),
                    new ColumnDef("paymentDate", "Date", false),
                    new ColumnDef("customerName", "Customer", false),
                    new ColumnDef("planCode", "Plan", false),
                    new ColumnDef("paymentMethod", "Method", false),
                    new ColumnDef("referenceNumber", "Reference", false),
                    new ColumnDef("amount", "Amount", true),
                    new ColumnDef("recordedBy", "Recorded By", false)
            );
            case "pending" -> List.of(
                    new ColumnDef("planCode", "Plan #", false),
                    new ColumnDef("customerName", "Customer", false),
                    new ColumnDef("contactNumber", "Contact", false),
                    new ColumnDef("areaName", "Area", false),
                    new ColumnDef("goldItem", "Gold Item", false),
                    new ColumnDef("monthlyAmount", "Monthly", true),
                    new ColumnDef("paidAmount", "Paid", true),
                    new ColumnDef("remainingBalance", "Remaining", true),
                    new ColumnDef("endDate", "Due Date", false),
                    new ColumnDef("status", "Status", false)
            );
            default -> List.of();
        };
    }

    public static void writeReportPdf(String reportType, List<Map<String, Object>> rows,
                                      ShopSettings settings, OutputStream out) throws IOException {
        List<ColumnDef> cols = getReportColumns(reportType);
        boolean landscape = cols.size() > 6;
        Document document = new Document(landscape ? PageSize.A4.rotate() : PageSize.A4, 28, 28, 32, 32);

        try {
            PdfWriter.getInstance(document, out);
            document.open();

            Font shopFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 16, GOLD_COLOR);
            Font titleFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 13, DARK_BG);
            Font metaFont = FontFactory.getFont(FontFactory.HELVETICA, 9, Color.DARK_GRAY);
            Font headFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 9, Color.WHITE);
            Font cellFont = FontFactory.getFont(FontFactory.HELVETICA, 8.5f, Color.BLACK);

            Paragraph shopHeading = new Paragraph(settings.getShopName(), shopFont);
            document.add(shopHeading);

            Paragraph title = new Paragraph(getReportTitle(reportType), titleFont);
            title.setSpacingBefore(4);
            document.add(title);

            Paragraph meta = new Paragraph(
                    "Generated: " + LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm"))
                    + "   |   Records: " + rows.size()
                    + "   |   Currency: " + settings.getCurrencySymbol().trim(), metaFont);
            meta.setSpacingAfter(12);
            document.add(meta);

            PdfPTable table = new PdfPTable(cols.size());
            table.setWidthPercentage(100);
            table.setHeaderRows(1);

            for (ColumnDef col : cols) {
                PdfPCell cell = new PdfPCell(new Phrase(col.label(), headFont));
                cell.setBackgroundColor(DARK_BG);
                cell.setBorderColor(GOLD_COLOR);
                cell.setPadding(6);
                cell.setHorizontalAlignment(col.numeric() ? Element.ALIGN_RIGHT : Element.ALIGN_LEFT);
                table.addCell(cell);
            }

            int idx = 0;
            for (Map<String, Object> row : rows) {
                Color bg = (idx++ % 2 == 1) ? ALT_ROW : Color.WHITE;
                for (ColumnDef col : cols) {
                    Object val = row.get(col.key());
                    String text = formatValue(val);
                    PdfPCell cell = new PdfPCell(new Phrase(text, cellFont));
                    cell.setBackgroundColor(bg);
                    cell.setBorderColor(new Color(225, 220, 205));
                    cell.setPadding(5);
                    cell.setHorizontalAlignment(col.numeric() ? Element.ALIGN_RIGHT : Element.ALIGN_LEFT);
                    table.addCell(cell);
                }
            }

            if (rows.isEmpty()) {
                PdfPCell empty = new PdfPCell(new Phrase("No records found for the selected criteria.", cellFont));
                empty.setColspan(cols.size());
                empty.setPadding(12);
                empty.setHorizontalAlignment(Element.ALIGN_CENTER);
                table.addCell(empty);
            }

            document.add(table);
        } catch (DocumentException ex) {
            throw new IOException("PDF generation error", ex);
        } finally {
            document.close();
        }
    }

    public static void writeReportExcel(String reportType, List<Map<String, Object>> rows,
                                        ShopSettings settings, OutputStream out) throws IOException {
        List<ColumnDef> cols = getReportColumns(reportType);
        try (Workbook wb = new XSSFWorkbook()) {
            Sheet sheet = wb.createSheet(getReportTitle(reportType).replaceAll("[\\\\/?*\\[\\]]", ""));

            org.apache.poi.ss.usermodel.Font titleFont = wb.createFont();
            titleFont.setBold(true);
            titleFont.setFontHeightInPoints((short) 13);

            org.apache.poi.ss.usermodel.Font headerFont = wb.createFont();
            headerFont.setBold(true);
            headerFont.setColor(IndexedColors.WHITE.getIndex());

            CellStyle titleStyle = wb.createCellStyle();
            titleStyle.setFont(titleFont);

            CellStyle headerStyle = wb.createCellStyle();
            headerStyle.setFont(headerFont);
            headerStyle.setFillForegroundColor(IndexedColors.BLACK.getIndex());
            headerStyle.setFillPattern(FillPatternType.SOLID_FOREGROUND);
            headerStyle.setBorderBottom(BorderStyle.MEDIUM);

            CellStyle numStyle = wb.createCellStyle();
            numStyle.setDataFormat(wb.createDataFormat().getFormat("#,##0.00"));

            Row r0 = sheet.createRow(0);
            Cell c0 = r0.createCell(0);
            c0.setCellValue(settings.getShopName() + " — " + getReportTitle(reportType));
            c0.setCellStyle(titleStyle);

            Row headerRow = sheet.createRow(2);
            for (int i = 0; i < cols.size(); i++) {
                Cell cell = headerRow.createCell(i);
                cell.setCellValue(cols.get(i).label());
                cell.setCellStyle(headerStyle);
            }

            int rowNum = 3;
            for (Map<String, Object> data : rows) {
                Row row = sheet.createRow(rowNum++);
                for (int i = 0; i < cols.size(); i++) {
                    ColumnDef col = cols.get(i);
                    Object val = data.get(col.key());
                    Cell cell = row.createCell(i);
                    if (val instanceof BigDecimal bd) {
                        cell.setCellValue(bd.doubleValue());
                        cell.setCellStyle(numStyle);
                    } else if (val instanceof Number num) {
                        cell.setCellValue(num.doubleValue());
                    } else {
                        cell.setCellValue(val != null ? val.toString() : "");
                    }
                }
            }

            for (int i = 0; i < cols.size(); i++) {
                sheet.autoSizeColumn(i);
            }
            wb.write(out);
        }
    }

    public static void writeReceiptPdf(Transaction txn, ShopSettings settings, OutputStream out) throws IOException {
        Document document = new Document(PageSize.A5.rotate(), 28, 28, 26, 26);
        try {
            PdfWriter.getInstance(document, out);
            document.open();

            Font brandFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 16, GOLD_COLOR);
            Font subFont = FontFactory.getFont(FontFactory.HELVETICA, 9, Color.DARK_GRAY);
            Font headingFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 12, DARK_BG);
            Font labelFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 9.5f, Color.DARK_GRAY);
            Font valFont = FontFactory.getFont(FontFactory.HELVETICA, 9.5f, Color.BLACK);
            Font amountFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 12, DARK_BG);

            document.add(new Paragraph(settings.getShopName(), brandFont));
            document.add(new Paragraph(settings.getShopAddress() + "  |  " + settings.getShopPhone(), subFont));

            Paragraph title = new Paragraph("OFFICIAL PAYMENT RECEIPT", headingFont);
            title.setSpacingBefore(10);
            title.setSpacingAfter(10);
            document.add(title);

            PdfPTable table = new PdfPTable(2);
            table.setWidthPercentage(100);
            table.setWidths(new float[]{36f, 64f});

            addReceiptRow(table, "Receipt Number", txn.getReceiptNumber(), labelFont, valFont);
            addReceiptRow(table, "Payment Date", txn.getPaymentDate().toString(), labelFont, valFont);
            addReceiptRow(table, "Customer", txn.getCustomerName() + " (" + txn.getCustomerCode() + ")", labelFont, valFont);
            addReceiptRow(table, "Area / Contact", txn.getAreaName() + "  |  " + txn.getCustomerContact(), labelFont, valFont);
            addReceiptRow(table, "Payment Plan", txn.getPlanCode(), labelFont, valFont);
            addReceiptRow(table, "Payment Method", txn.getPaymentMethod(), labelFont, valFont);
            addReceiptRow(table, "Reference #", txn.getReferenceNumber() != null && !txn.getReferenceNumber().isBlank() ? txn.getReferenceNumber() : "—", labelFont, valFont);
            addReceiptRow(table, "Amount Paid", settings.getCurrencySymbol() + MONEY_FMT.format(txn.getAmount()), labelFont, amountFont);
            addReceiptRow(table, "Remaining Plan Balance", settings.getCurrencySymbol() + MONEY_FMT.format(txn.getPlanRemainingAfter()), labelFont, valFont);
            addReceiptRow(table, "Recorded By", txn.getRecordedByName() != null ? txn.getRecordedByName() : "Staff", labelFont, valFont);

            document.add(table);

            Paragraph footer = new Paragraph("Thank you for your patronage. Computer-generated official receipt.", subFont);
            footer.setSpacingBefore(14);
            document.add(footer);
        } catch (DocumentException ex) {
            throw new IOException("Receipt PDF error", ex);
        } finally {
            document.close();
        }
    }

    private static void addReceiptRow(PdfPTable table, String label, String value, Font labelFont, Font valFont) {
        PdfPCell c1 = new PdfPCell(new Phrase(label, labelFont));
        c1.setBackgroundColor(ALT_ROW);
        c1.setBorderColor(new Color(220, 212, 188));
        c1.setPadding(6);

        PdfPCell c2 = new PdfPCell(new Phrase(value, valFont));
        c2.setBorderColor(new Color(220, 212, 188));
        c2.setPadding(6);

        table.addCell(c1);
        table.addCell(c2);
    }

    private static String formatValue(Object val) {
        if (val == null) {
            return "";
        }
        if (val instanceof BigDecimal bd) {
            return MONEY_FMT.format(bd);
        }
        return val.toString();
    }
}
