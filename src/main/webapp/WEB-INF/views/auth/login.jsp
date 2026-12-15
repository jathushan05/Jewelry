<%@ page contentType="text/html;charset=UTF-8" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <c:set var="shopName" value="${not empty shopSettings.shopName ? shopSettings.shopName : 'Abir Jewels'}" />
        <c:set var="isStaff" value="${selectedRole == 'STAFF'}" />
        <!DOCTYPE html>
        <html lang="en">

        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <title>Sign in —
                <c:out value="${shopName}" />
            </title>
            <link rel="preconnect" href="https://fonts.googleapis.com">
            <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
            <link
                href="https://fonts.googleapis.com/css2?family=Cinzel:wght@600;700&family=Cormorant+Garamond:ital,wght@0,600;1,500&family=Plus+Jakarta+Sans:wght@400;500;600;700&display=swap"
                rel="stylesheet">
            <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css"
                rel="stylesheet">
            <link href="${pageContext.request.contextPath}/assets/css/theme.css?v=signin-3" rel="stylesheet">
        </head>

        <body class="login-page">
            <main class="signin">

                <!-- Brand panel -->
                <section class="signin-brand" aria-label="Shop brand">
                    <div class="signin-logo">
                        <img src="${pageContext.request.contextPath}/Users/jathurshan/Downloads/jewllery/src/main/webapp/assets/images/shop-logo.jpeg"
                            alt="<c:out value='${shopName}'/> logo">
                    </div>
                    <p class="signin-tagline">
                        <c:out
                            value="${not empty shopSettings.shopTagline ? shopSettings.shopTagline : 'Crafting Timeless Elegance Since 1987'}" />
                    </p>
                </section>

                <!-- Form panel -->
                <section class="signin-form-wrap">
                    <div class="signin-form">
                        <p class="signin-shop">
                            <c:out value="${shopName}" />
                        </p>
                        <h1 class="signin-title">Welcome back</h1>
                        <p class="signin-lede">Sign in to manage customers, gold stock and payments.</p>

                        <c:if test="${not empty flashSuccess}">
                            <div class="signin-alert is-success" role="status">
                                <i class="bi bi-check-circle"></i><span>
                                    <c:out value="${flashSuccess}" />
                                </span>
                            </div>
                        </c:if>
                        <c:if test="${not empty error}">
                            <div class="signin-alert is-error" role="alert">
                                <i class="bi bi-exclamation-circle"></i><span>
                                    <c:out value="${error}" />
                                </span>
                            </div>
                        </c:if>

                        <div class="role-switch ${isStaff ? 'is-staff' : ''}" id="roleSwitch" role="group"
                            aria-label="Sign in as">
                            <button type="button" id="btnAdminTab" class="role-toggle-btn ${isStaff ? '' : 'active'}"
                                aria-pressed="${isStaff ? 'false' : 'true'}" onclick="selectPortalRole('ADMIN')">
                                <i class="bi bi-shield-lock"></i>Administrator
                            </button>
                            <button type="button" id="btnStaffTab" class="role-toggle-btn ${isStaff ? 'active' : ''}"
                                aria-pressed="${isStaff ? 'true' : 'false'}" onclick="selectPortalRole('STAFF')">
                                <i class="bi bi-person-badge"></i>Staff
                            </button>
                        </div>

                        <form method="post" action="${pageContext.request.contextPath}/login" autocomplete="off"
                            onsubmit="markLoading()">
                            <input type="hidden" name="portalRole" id="portalRoleInput"
                                value="${isStaff ? 'STAFF' : 'ADMIN'}">

                            <div class="signin-field">
                                <label for="username">Username</label>
                                <div class="signin-input">
                                    <i class="bi bi-person" aria-hidden="true"></i>
                                    <input type="text" id="username" name="username"
                                        value="<c:out value='${usernameValue}'/>" placeholder="Your username" required
                                        autofocus>
                                </div>
                            </div>

                            <div class="signin-field">
                                <label for="password">Password</label>
                                <div class="signin-input">
                                    <i class="bi bi-key" aria-hidden="true"></i>
                                    <input type="password" id="password" name="password" placeholder="Your password"
                                        required>
                                    <button type="button" class="pw-toggle" id="pwToggle" aria-label="Show password"
                                        onclick="togglePassword()">
                                        <i class="bi bi-eye"></i>
                                    </button>
                                </div>
                            </div>

                            <button type="submit" class="signin-submit" id="signinSubmit">
                                <i class="bi bi-box-arrow-in-right"></i>
                                <span id="loginBtnLabel">${isStaff ? 'Sign in as staff' : 'Sign in as
                                    administrator'}</span>
                            </button>
                        </form>

                        <details class="signin-demo">
                            <summary>Default accounts</summary>
                            <dl>
                                <dt>Admin</dt>
                                <dd><code>admin</code> / <code>admin123</code></dd>
                                <dt>Staff</dt>
                                <dd><code>priya.staff</code> / <code>staff123</code></dd>
                            </dl>
                        </details>
                    </div>
                </section>
            </main>

            <script>
                function selectPortalRole(role) {
                    var isStaff = role === "STAFF";
                    document.getElementById("portalRoleInput").value = isStaff ? "STAFF" : "ADMIN";
                    var admin = document.getElementById("btnAdminTab");
                    var staff = document.getElementById("btnStaffTab");
                    admin.classList.toggle("active", !isStaff);
                    staff.classList.toggle("active", isStaff);
                    admin.setAttribute("aria-pressed", String(!isStaff));
                    staff.setAttribute("aria-pressed", String(isStaff));
                    document.getElementById("roleSwitch").classList.toggle("is-staff", isStaff);
                    var label = document.getElementById("loginBtnLabel");
                    var text = isStaff ? "Sign in as staff" : "Sign in as administrator";
                    if (label.textContent !== text) {
                        label.textContent = text;
                        label.classList.remove("signin-label-swap");
                        void label.offsetWidth;            /* restart the animation */
                        label.classList.add("signin-label-swap");
                    }
                }

                function markLoading() {
                    var btn = document.getElementById("signinSubmit");
                    btn.classList.add("is-loading");
                    document.getElementById("loginBtnLabel").textContent = "Signing in…";
                }

                function togglePassword() {
                    var input = document.getElementById("password");
                    var btn = document.getElementById("pwToggle");
                    var show = input.type === "password";
                    input.type = show ? "text" : "password";
                    btn.setAttribute("aria-label", show ? "Hide password" : "Show password");
                    btn.querySelector("i").className = show ? "bi bi-eye-slash" : "bi bi-eye";
                }
            </script>
        </body>

        </html>