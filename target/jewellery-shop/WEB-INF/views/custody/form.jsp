<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Edit Gold Custody Packet" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />

<div class="d-flex justify-content-between align-items-center mb-4">
    <div>
        <h4 class="font-luxury text-gold mb-1">Update Custody Storage — ${packet.packetNumber}</h4>
        <p class="text-secondary small mb-0">Linked Ticket: ${packet.pawnTicketNumber} • Status: ${packet.packetStatus}</p>
    </div>
    <a href="${pageContext.request.contextPath}/custody" class="btn btn-outline-gold">Back to Custody</a>
</div>

<div class="luxury-card p-4" style="max-width: 720px;">
    <form method="post" action="${pageContext.request.contextPath}/custody" enctype="multipart/form-data">
        <input type="hidden" name="id" value="${packet.id}">
        <div class="row g-3">
            <div class="col-md-6">
                <label class="form-label">Storage Location *</label>
                <input type="text" class="form-control" name="storageLocation" value="<c:out value='${packet.storageLocation}'/>" required>
            </div>
            <div class="col-md-6">
                <label class="form-label">Locker Number *</label>
                <input type="text" class="form-control" name="lockerNumber" value="<c:out value='${packet.lockerNumber}'/>" required>
            </div>
            <div class="col-12">
                <label class="form-label">Gold Description *</label>
                <input type="text" class="form-control" name="goldDescription" value="<c:out value='${packet.goldDescription}'/>" required>
            </div>
            <div class="col-12">
                <label class="form-label">Gold Photograph (Optional JPG/PNG/WEBP)</label>
                <input type="file" class="form-control" name="goldPhoto" accept="image/jpeg,image/png,image/webp">
            </div>
        </div>
        <div class="mt-4 d-flex gap-2">
            <button type="submit" class="btn btn-gold px-4">Save Custody Details</button>
            <a href="${pageContext.request.contextPath}/custody" class="btn btn-outline-secondary">Cancel</a>
        </div>
    </form>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
