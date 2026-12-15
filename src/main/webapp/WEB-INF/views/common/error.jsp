<%@ page contentType="text/html;charset=UTF-8" isErrorPage="true" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Error — Aurelia Royal Jewellers</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/assets/css/theme.css?v=pale-gold-1" rel="stylesheet">
</head>
<body class="login-page">
<div class="luxury-card login-card text-center">
    <div class="brand-emblem mx-auto mb-3"><i class="bi bi-exclamation-triangle"></i></div>
    <h3 class="font-luxury text-gold mb-2">Unexpected System Event</h3>
    <p class="text-secondary small mb-4">
        <c:choose>
            <c:when test="${not empty pageContext.exception}">
                <c:out value="${pageContext.exception.message}" />
            </c:when>
            <c:otherwise>
                The requested page could not be processed (HTTP ${pageContext.errorData.statusCode}).
            </c:otherwise>
        </c:choose>
    </p>
    <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-gold px-4">
        <i class="bi bi-arrow-left me-2"></i>Return to Dashboard
    </a>
</div>
</body>
</html>
