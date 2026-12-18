<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="shopName" value="${not empty shopSettings.shopName ? shopSettings.shopName : 'Abira Jewellery'}" />
<c:set var="shopTagline" value="${not empty shopSettings.shopTagline ? shopSettings.shopTagline : 'Crafting Timeless Elegance Since 1987'}" />
<c:set var="cur" value="${not empty shopSettings.currencySymbol ? shopSettings.currencySymbol : 'LKR '}" />
<c:set var="isStaff" value="${selectedRole == 'STAFF'}" />
<c:set var="autoOpenModal" value="${not empty error or not empty flashSuccess or param.signin == '1'}" />
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><c:out value="${shopName}" /> — Fine Gold &amp; Pawn Broking</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:ital,wght@0,400;0,500;0,600;0,700;1,400;1,600&family=Plus+Jakarta+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <style>
        :root {
            --forest: #32533a;
            --forest-dark: #243d2a;
            --forest-deep: #1b2f20;
            --lemon: #f3f8c2;
            --sage-bg: #e7e9da;
            --cream: #f8f8f2;
            --gold-soft: #d9c37a;
            --ink: #223026;
            --muted: #5a6a5e;
        }
        * { box-sizing: border-box; margin: 0; padding: 0; }
        html { scroll-behavior: smooth; overflow-x: clip; }
        body.abira-front {
            min-height: 100vh;
            background: #ffffff;
            color: var(--ink);
            font-family: 'Plus Jakarta Sans', -apple-system, BlinkMacSystemFont, sans-serif;
            overflow-x: clip;
            display: flex;
            flex-direction: column;
        }

        /* ---------- Minimal Top Bar: Gold Rate | Shop Logo | Sign In ---------- */
        .top-bar {
            position: sticky;
            top: 0;
            z-index: 1000;
            background: rgba(255, 255, 255, 0.88);
            backdrop-filter: blur(18px) saturate(160%);
            -webkit-backdrop-filter: blur(18px) saturate(160%);
            border-bottom: 1px solid rgba(50, 83, 58, 0.12);
            padding: 0.7rem 2rem;
            display: grid;
            grid-template-columns: 1fr auto 1fr;
            align-items: center;
            gap: 1rem;
        }
        .top-rates {
            display: flex;
            align-items: center;
            flex-wrap: wrap;
            gap: 0.55rem;
            font-size: 0.75rem;
            color: var(--muted);
        }
        .top-rate-chip {
            display: inline-flex;
            align-items: center;
            gap: 0.3rem;
            background: #f4f6ec;
            border: 1px solid rgba(50, 83, 58, 0.16);
            border-radius: 999px;
            padding: 0.28rem 0.7rem;
            white-space: nowrap;
        }
        .top-rate-chip b { color: var(--forest); font-weight: 700; }

        .top-brand {
            display: inline-flex;
            align-items: center;
            gap: 0.6rem;
            text-decoration: none;
            color: var(--forest-dark);
            justify-self: center;
        }
        .top-brand-logo {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            object-fit: cover;
            border: 1.5px solid rgba(50, 83, 58, 0.28);
            box-shadow: 0 3px 10px rgba(36, 61, 42, 0.14);
        }
        .top-brand-name {
            font-family: 'Cormorant Garamond', Georgia, serif;
            font-size: 1.38rem;
            font-weight: 700;
            letter-spacing: 0.06em;
            text-transform: uppercase;
            white-space: nowrap;
        }

        .top-actions {
            display: flex;
            justify-content: flex-end;
            align-items: center;
        }
        .top-signin-btn {
            display: inline-flex;
            align-items: center;
            gap: 0.45rem;
            background: var(--forest);
            color: #f8faec;
            border: 1px solid var(--forest);
            border-radius: 999px;
            padding: 0.5rem 1.25rem;
            font-size: 0.76rem;
            font-weight: 600;
            letter-spacing: 0.1em;
            text-transform: uppercase;
            cursor: pointer;
            transition: background 0.2s ease, transform 0.18s ease, box-shadow 0.2s ease;
        }
        .top-signin-btn:hover {
            background: var(--forest-dark);
            transform: translateY(-1px);
            box-shadow: 0 6px 18px rgba(36, 61, 42, 0.24);
        }

        /* ---------- Split Botanical Hero (Kartini Editorial Style) ---------- */
        .hero-split {
            display: grid;
            grid-template-columns: 1fr 1fr;
            min-height: 540px;
        }
        .hero-left {
            background:
                radial-gradient(circle at 20% 25%, rgba(243, 248, 194, 0.08) 0%, transparent 45%),
                radial-gradient(circle at 80% 80%, rgba(255, 255, 255, 0.06) 0%, transparent 42%),
                linear-gradient(150deg, #35583d 0%, #2b4732 100%);
            color: var(--lemon);
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            text-align: center;
            padding: 3.5rem 2.8rem;
            position: relative;
            overflow: hidden;
            animation: kFadeUp 0.65s cubic-bezier(0.22, 1, 0.36, 1) both;
        }
        .hero-left::before {
            content: "";
            position: absolute;
            inset: 0;
            opacity: 0.08;
            pointer-events: none;
            background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='220' height='220' viewBox='0 0 220 220' fill='none' stroke='%23f3f8c2' stroke-width='1.2'%3E%3Cpath d='M30 180 C60 120 120 70 190 40'/%3E%3Cpath d='M85 115 C60 95 65 65 95 75 C115 82 105 105 85 115Z'/%3E%3Cpath d='M135 80 C155 60 180 75 162 98 C148 114 130 98 135 80Z'/%3E%3Ccircle cx='50' cy='50' r='16'/%3E%3C/svg%3E");
        }
        .hero-kicker {
            position: relative;
            font-size: 0.72rem;
            letter-spacing: 0.22em;
            text-transform: uppercase;
            color: rgba(243, 248, 194, 0.78);
            margin-bottom: 1.15rem;
        }
        .hero-title {
            position: relative;
            font-family: 'Cormorant Garamond', Georgia, serif;
            font-weight: 500;
            font-size: clamp(2.5rem, 4.6vw, 4.1rem);
            line-height: 1.04;
            color: var(--lemon);
            margin-bottom: 1.15rem;
        }
        .hero-title em { font-style: italic; font-weight: 400; }
        .hero-sub {
            position: relative;
            max-width: 380px;
            font-size: 0.9rem;
            line-height: 1.65;
            color: rgba(244, 248, 224, 0.82);
            margin-bottom: 1.85rem;
        }
        .hero-cta-pill {
            position: relative;
            background: #ffffff;
            color: var(--forest-dark);
            border: none;
            border-radius: 999px;
            padding: 0.72rem 2rem;
            font-size: 0.76rem;
            font-weight: 700;
            letter-spacing: 0.14em;
            text-transform: uppercase;
            cursor: pointer;
            box-shadow: 0 10px 26px rgba(14, 28, 18, 0.24);
            transition: transform 0.2s ease, box-shadow 0.2s ease, background 0.2s ease;
        }
        .hero-cta-pill:hover {
            background: var(--lemon);
            transform: translateY(-2px);
            box-shadow: 0 14px 32px rgba(14, 28, 18, 0.30);
        }

        .hero-right {
            background: var(--lemon);
            display: flex;
            align-items: center;
            justify-content: center;
            overflow: hidden;
            position: relative;
            animation: kFadeUp 0.7s cubic-bezier(0.22, 1, 0.36, 1) 0.08s both;
        }
        .hero-right img {
            width: 100%;
            height: 100%;
            max-height: 580px;
            object-fit: cover;
            display: block;
            transition: transform 0.7s cubic-bezier(0.22, 1, 0.36, 1);
        }
        .hero-right:hover img { transform: scale(1.03); }

        /* ---------- Browse By Collection Band ---------- */
        .collection-band {
            background: var(--sage-bg);
            padding: 4.2rem 2rem 4.6rem;
            text-align: center;
        }
        .collection-kicker {
            font-size: 0.7rem;
            letter-spacing: 0.2em;
            text-transform: uppercase;
            color: var(--muted);
            margin-bottom: 0.85rem;
        }
        .collection-heading {
            font-family: 'Cormorant Garamond', Georgia, serif;
            font-weight: 500;
            font-size: clamp(1.8rem, 3.2vw, 2.75rem);
            line-height: 1.18;
            color: var(--ink);
            margin-bottom: 2.5rem;
        }
        .collection-heading em { font-style: italic; }

        .collection-grid {
            max-width: 1120px;
            margin: 0 auto;
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 1.4rem;
        }
        .col-card {
            text-align: center;
            cursor: pointer;
            transition: transform 0.25s cubic-bezier(0.22, 1, 0.36, 1);
        }
        .col-card:hover { transform: translateY(-5px); }
        .col-card-img-wrap {
            background: #ffffff;
            aspect-ratio: 1 / 1;
            display: flex;
            align-items: center;
            justify-content: center;
            overflow: hidden;
            margin-bottom: 0.85rem;
            box-shadow: 0 8px 24px rgba(34, 48, 38, 0.06);
        }
        .col-card-img-wrap img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.45s ease;
        }
        .col-card:hover .col-card-img-wrap img { transform: scale(1.05); }
        .col-card-icon-wrap {
            width: 100%;
            height: 100%;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            background: linear-gradient(145deg, #ffffff 0%, #f5f6ee 100%);
            color: var(--forest);
            gap: 0.5rem;
        }
        .col-card-icon-wrap i { font-size: 2.6rem; color: #9c7b38; }
        .col-card-title {
            font-family: 'Cormorant Garamond', Georgia, serif;
            font-size: 1.15rem;
            font-weight: 600;
            color: var(--ink);
        }
        .col-card-meta {
            font-size: 0.68rem;
            letter-spacing: 0.12em;
            text-transform: uppercase;
            color: var(--muted);
            margin-top: 0.15rem;
        }

        /* ---------- Shop Details Footer ---------- */
        .shop-footer {
            background: linear-gradient(180deg, #28442f 0%, #1b2f20 100%);
            color: #e6ebd8;
            padding: 3.2rem 2rem 1.8rem;
            margin-top: auto;
        }
        .footer-inner {
            max-width: 1120px;
            margin: 0 auto;
            display: grid;
            grid-template-columns: 1.4fr 1.2fr 1fr;
            gap: 2.2rem;
            padding-bottom: 2rem;
            border-bottom: 1px solid rgba(243, 248, 194, 0.16);
        }
        .footer-brand {
            display: flex;
            align-items: center;
            gap: 0.85rem;
            margin-bottom: 0.85rem;
        }
        .footer-logo {
            width: 52px;
            height: 52px;
            border-radius: 50%;
            object-fit: cover;
            border: 1.5px solid rgba(243, 248, 194, 0.55);
        }
        .footer-brand-name {
            font-family: 'Cormorant Garamond', Georgia, serif;
            font-size: 1.55rem;
            font-weight: 600;
            color: var(--lemon);
            line-height: 1.1;
        }
        .footer-tagline {
            font-size: 0.84rem;
            color: rgba(230, 235, 216, 0.78);
            line-height: 1.55;
            max-width: 320px;
        }
        .footer-heading {
            font-size: 0.72rem;
            font-weight: 700;
            letter-spacing: 0.16em;
            text-transform: uppercase;
            color: var(--lemon);
            margin-bottom: 0.9rem;
        }
        .footer-info-list {
            list-style: none;
            display: flex;
            flex-direction: column;
            gap: 0.6rem;
            font-size: 0.86rem;
            color: rgba(236, 241, 224, 0.88);
        }
        .footer-info-list li {
            display: flex;
            align-items: flex-start;
            gap: 0.55rem;
        }
        .footer-info-list i { color: var(--gold-soft); margin-top: 2px; }
        .footer-rates-box {
            display: flex;
            flex-direction: column;
            gap: 0.5rem;
        }
        .footer-rate-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            background: rgba(255, 255, 255, 0.06);
            border: 1px solid rgba(243, 248, 194, 0.14);
            border-radius: 10px;
            padding: 0.45rem 0.8rem;
            font-size: 0.82rem;
        }
        .footer-rate-row b { color: var(--lemon); }
        .footer-bottom {
            max-width: 1120px;
            margin: 1.25rem auto 0;
            display: flex;
            flex-wrap: wrap;
            justify-content: space-between;
            align-items: center;
            gap: 0.75rem;
            font-size: 0.76rem;
            color: rgba(230, 235, 216, 0.62);
        }

        /* ---------- Liquid Glass Sign-In Modal ---------- */
        .signin-modal-backdrop {
            position: fixed;
            inset: 0;
            z-index: 2000;
            background: rgba(20, 36, 24, 0.48);
            backdrop-filter: blur(12px) saturate(145%);
            -webkit-backdrop-filter: blur(12px) saturate(145%);
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 1.25rem;
            opacity: 0;
            visibility: hidden;
            transition: opacity 0.25s ease, visibility 0.25s ease;
        }
        .signin-modal-backdrop.is-open { opacity: 1; visibility: visible; }
        .signin-modal-card {
            width: 100%;
            max-width: 430px;
            background: rgba(252, 253, 248, 0.92);
            backdrop-filter: blur(28px) saturate(180%);
            -webkit-backdrop-filter: blur(28px) saturate(180%);
            border: 1px solid rgba(255, 255, 255, 0.9);
            border-radius: 24px;
            padding: 2rem 2rem 1.75rem;
            box-shadow: 0 28px 68px rgba(20, 36, 24, 0.30), inset 0 1px 0 rgba(255, 255, 255, 0.96);
            position: relative;
            transform: translateY(16px) scale(0.97);
            transition: transform 0.3s cubic-bezier(0.22, 1, 0.36, 1);
        }
        .signin-modal-backdrop.is-open .signin-modal-card { transform: translateY(0) scale(1); }
        .modal-close-btn {
            position: absolute;
            top: 1rem;
            right: 1rem;
            width: 34px;
            height: 34px;
            border-radius: 50%;
            border: 1px solid rgba(50, 83, 58, 0.18);
            background: rgba(255, 255, 255, 0.78);
            color: var(--forest);
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            transition: background 0.18s ease, color 0.18s ease;
        }
        .modal-close-btn:hover { background: var(--forest); color: #fff; }
        .modal-title {
            font-family: 'Cormorant Garamond', Georgia, serif;
            font-size: 1.85rem;
            font-weight: 700;
            color: var(--ink);
            margin-bottom: 0.2rem;
        }
        .modal-sub { font-size: 0.84rem; color: var(--muted); margin-bottom: 1.2rem; }
        .signin-alert {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            padding: 0.68rem 0.88rem;
            border-radius: 12px;
            font-size: 0.82rem;
            margin-bottom: 1rem;
        }
        .signin-alert.is-error { background: #fee2e2; color: #991b1b; border: 1px solid #fca5a5; }
        .signin-alert.is-success { background: #d1fae5; color: #065f46; border: 1px solid #6ee7b7; }

        .role-switch {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 0.35rem;
            background: rgba(50, 83, 58, 0.08);
            border-radius: 999px;
            padding: 0.25rem;
            margin-bottom: 1.1rem;
        }
        .role-toggle-btn {
            border: 0;
            background: transparent;
            color: var(--ink);
            border-radius: 999px;
            padding: 0.52rem 0.75rem;
            font-size: 0.82rem;
            font-weight: 600;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 0.4rem;
            transition: background 0.2s ease, color 0.2s ease;
        }
        .role-toggle-btn.active {
            background: var(--forest);
            color: #f8faec;
            box-shadow: 0 4px 12px rgba(36, 61, 42, 0.24);
        }
        .signin-field { margin-bottom: 0.95rem; }
        .signin-field label {
            display: block;
            font-size: 0.78rem;
            font-weight: 600;
            color: var(--ink);
            margin-bottom: 0.35rem;
        }
        .signin-input {
            display: flex;
            align-items: center;
            gap: 0.55rem;
            background: #ffffff;
            border: 1px solid rgba(50, 83, 58, 0.22);
            border-radius: 12px;
            padding: 0.58rem 0.8rem;
            transition: border-color 0.2s ease, box-shadow 0.2s ease;
        }
        .signin-input:focus-within {
            border-color: var(--forest);
            box-shadow: 0 0 0 3px rgba(50, 83, 58, 0.14);
        }
        .signin-input i { color: var(--muted); }
        .signin-input input {
            border: 0;
            outline: none;
            background: transparent;
            width: 100%;
            font-size: 0.92rem;
            color: var(--ink);
        }
        .pw-toggle { border: 0; background: transparent; color: var(--muted); cursor: pointer; }
        .signin-submit {
            width: 100%;
            margin-top: 0.4rem;
            border: 0;
            border-radius: 999px;
            padding: 0.76rem 1.2rem;
            background: linear-gradient(135deg, #35583d 0%, #243d2a 100%);
            color: #f8faec;
            font-size: 0.9rem;
            font-weight: 600;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 0.5rem;
            box-shadow: 0 10px 24px rgba(36, 61, 42, 0.26);
            transition: transform 0.18s ease, box-shadow 0.18s ease;
        }
        .signin-submit:hover { transform: translateY(-1px); box-shadow: 0 14px 28px rgba(36, 61, 42, 0.34); }
        .signin-demo {
            margin-top: 1rem;
            font-size: 0.78rem;
            color: var(--muted);
            border-top: 1px solid rgba(50, 83, 58, 0.14);
            padding-top: 0.75rem;
        }
        .signin-demo summary { cursor: pointer; font-weight: 600; color: var(--forest); }
        .signin-demo dl { display: grid; grid-template-columns: auto 1fr; gap: 0.25rem 0.85rem; margin-top: 0.5rem; }
        .signin-demo code { background: rgba(50, 83, 58, 0.08); padding: 1px 6px; border-radius: 5px; color: var(--forest-dark); }

        @keyframes kFadeUp { from { opacity: 0; transform: translateY(18px); } to { opacity: 1; transform: translateY(0); } }

        /* ---------- Responsive / Mobile Phone Optimisation ---------- */
        @media (max-width: 992px) {
            .top-bar { grid-template-columns: auto 1fr auto; padding: 0.6rem 1rem; }
            .top-rates { grid-column: 1 / -1; order: 3; justify-content: center; padding-top: 0.35rem; border-top: 1px solid rgba(50, 83, 58, 0.08); }
            .top-brand { justify-self: start; }
            .hero-split { grid-template-columns: 1fr; min-height: auto; }
            .hero-left { padding: 2.6rem 1.5rem; }
            .hero-right img { max-height: 380px; }
            .collection-grid { grid-template-columns: repeat(2, 1fr); gap: 1rem; }
            .footer-inner { grid-template-columns: 1fr; gap: 1.6rem; }
        }
        @media (max-width: 576px) {
            .top-bar { padding: 0.55rem 0.85rem; gap: 0.45rem; }
            .top-brand-logo { width: 34px; height: 34px; }
            .top-brand-name { font-size: 1.05rem; }
            .top-signin-btn { padding: 0.42rem 0.9rem; font-size: 0.7rem; }
            .top-rate-chip { font-size: 0.68rem; padding: 0.22rem 0.55rem; }
            .collection-band { padding: 2.8rem 1rem 3rem; }
            .signin-modal-backdrop { padding: 0.75rem; align-items: flex-end; }
            .signin-modal-card {
                padding: 1.45rem 1.25rem 1.35rem;
                border-radius: 22px;
                max-height: 92dvh;
                overflow-y: auto;
                -webkit-overflow-scrolling: touch;
            }
            .signin-input input { font-size: 16px; }
            .role-toggle-btn, .signin-submit { min-height: 44px; }
        }
    </style>
</head>
<body class="abira-front">
    <!-- Top Bar ONLY: Gold Rates | Shop Logo | Sign In -->
    <header class="top-bar">
        <div class="top-rates">
            <c:if test="${not empty shopSettings}">
                <span class="top-rate-chip">24K <b>${cur}<fmt:formatNumber value="${shopSettings.rate24k}" pattern="#,##0"/></b></span>
                <span class="top-rate-chip">22K <b>${cur}<fmt:formatNumber value="${shopSettings.rate22k}" pattern="#,##0"/></b></span>
                <span class="top-rate-chip">18K <b>${cur}<fmt:formatNumber value="${shopSettings.rate18k}" pattern="#,##0"/></b></span>
            </c:if>
        </div>

        <a href="${pageContext.request.contextPath}/login" class="top-brand">
            <img src="${pageContext.request.contextPath}/assets/images/abira-logo.jpg"
                 alt="<c:out value='${shopName}'/> Logo" class="top-brand-logo">
            <span class="top-brand-name"><c:out value="${shopName}" /></span>
        </a>

        <div class="top-actions">
            <button type="button" class="top-signin-btn" onclick="openSignInModal()">
                <span>Sign In</span>
                <i class="bi bi-box-arrow-in-right"></i>
            </button>
        </div>
    </header>

    <!-- Split Botanical Hero -->
    <section class="hero-split">
        <div class="hero-left">
            <div class="hero-kicker"><c:out value="${shopName}" /></div>
            <h1 class="hero-title">Where Heritage<br>Meets <em>Elegance</em></h1>
            <p class="hero-sub">
                Jewellery is more than adornment, it's a keepsake of cherished times, fine gold craftsmanship, and trusted pawn broking.
            </p>
            <button type="button" class="hero-cta-pill" onclick="openSignInModal()">
                Sign In to Portal
            </button>
        </div>

        <div class="hero-right">
            <img src="${pageContext.request.contextPath}/assets/images/hero-botanical.jpg"
                 alt="<c:out value='${shopName}'/> Botanical Luxury Jewellery">
        </div>
    </section>

    <!-- Browse by Collection Section -->
    <section class="collection-band">
        <div class="collection-kicker">Browse by Collection</div>
        <h2 class="collection-heading">
            Weave tales of magic.<br>
            Discover the <em>extraordinary</em> in every detail.
        </h2>

        <div class="collection-grid">
            <div class="col-card" onclick="openSignInModal()">
                <div class="col-card-img-wrap">
                    <img src="${pageContext.request.contextPath}/assets/images/hero-ring.jpg" alt="Gold Rings">
                </div>
                <div class="col-card-title">Rings</div>
                <div class="col-card-meta">24K &amp; 22K Fine Gold</div>
            </div>

            <div class="col-card" onclick="openSignInModal()">
                <div class="col-card-img-wrap">
                    <img src="${pageContext.request.contextPath}/assets/images/hero-portrait.jpg" alt="Gold Necklaces">
                </div>
                <div class="col-card-title">Necklaces</div>
                <div class="col-card-meta">Bridal &amp; Heritage</div>
            </div>

            <div class="col-card" onclick="openSignInModal()">
                <div class="col-card-img-wrap">
                    <div class="col-card-icon-wrap">
                        <i class="bi bi-gem"></i>
                    </div>
                </div>
                <div class="col-card-title">Bracelets &amp; Bangles</div>
                <div class="col-card-meta">Handcrafted Purity</div>
            </div>

            <div class="col-card" onclick="openSignInModal()">
                <div class="col-card-img-wrap">
                    <div class="col-card-icon-wrap">
                        <i class="bi bi-shield-check"></i>
                    </div>
                </div>
                <div class="col-card-title">Trusted Pawn Broking</div>
                <div class="col-card-meta">Shop &amp; Bank Vault</div>
            </div>
        </div>
    </section>

    <!-- Shop Details Footer -->
    <footer class="shop-footer">
        <div class="footer-inner">
            <div>
                <div class="footer-brand">
                    <img src="${pageContext.request.contextPath}/assets/images/abira-logo.jpg"
                         alt="<c:out value='${shopName}'/>" class="footer-logo">
                    <div>
                        <div class="footer-brand-name"><c:out value="${shopName}" /></div>
                    </div>
                </div>
                <p class="footer-tagline"><c:out value="${shopTagline}" /></p>
            </div>

            <div>
                <div class="footer-heading">Shop Details</div>
                <ul class="footer-info-list">
                    <c:if test="${not empty shopSettings.shopAddress}">
                        <li><i class="bi bi-geo-alt-fill"></i><span><c:out value="${shopSettings.shopAddress}" /></span></li>
                    </c:if>
                    <c:if test="${not empty shopSettings.shopPhone}">
                        <li><i class="bi bi-telephone-fill"></i><span><c:out value="${shopSettings.shopPhone}" /></span></li>
                    </c:if>
                    <c:if test="${not empty shopSettings.shopEmail}">
                        <li><i class="bi bi-envelope-fill"></i><span><c:out value="${shopSettings.shopEmail}" /></span></li>
                    </c:if>
                    <c:if test="${empty shopSettings.shopAddress and empty shopSettings.shopPhone and empty shopSettings.shopEmail}">
                        <li><i class="bi bi-shop"></i><span>Configure your shop address, phone, and email in Settings &rarr; Shop Details.</span></li>
                    </c:if>
                </ul>
            </div>

            <div>
                <div class="footer-heading">Today's Gold Rates</div>
                <c:if test="${not empty shopSettings}">
                    <div class="footer-rates-box">
                        <div class="footer-rate-row"><span>24K Gold</span><b>${cur}<fmt:formatNumber value="${shopSettings.rate24k}" pattern="#,##0"/></b></div>
                        <div class="footer-rate-row"><span>22K Gold</span><b>${cur}<fmt:formatNumber value="${shopSettings.rate22k}" pattern="#,##0"/></b></div>
                        <div class="footer-rate-row"><span>18K Gold</span><b>${cur}<fmt:formatNumber value="${shopSettings.rate18k}" pattern="#,##0"/></b></div>
                    </div>
                </c:if>
            </div>
        </div>

        <div class="footer-bottom">
            <span>&copy; <c:out value="${shopName}" />. All rights reserved.</span>
            <span>Fine Jewellery &amp; Pawn Broking Suite</span>
        </div>
    </footer>

    <!-- Liquid Glass Sign-In Modal -->
    <div class="signin-modal-backdrop ${autoOpenModal ? 'is-open' : ''}" id="signinModal" role="dialog" aria-modal="true" aria-labelledby="signinModalTitle" onclick="if(event.target===this) closeSignInModal()">
        <div class="signin-modal-card">
            <button type="button" class="modal-close-btn" onclick="closeSignInModal()" aria-label="Close sign in">
                <i class="bi bi-x-lg"></i>
            </button>
            <div style="display:flex;align-items:center;gap:.65rem;margin-bottom:.45rem;">
                <img src="${pageContext.request.contextPath}/assets/images/abira-logo.jpg"
                     alt="<c:out value='${shopName}'/>" style="width:40px;height:40px;border-radius:50%;object-fit:cover;border:1.5px solid rgba(50,83,58,.35);">
                <span style="font-family:'Cormorant Garamond',Georgia,serif;font-size:1.3rem;font-weight:700;color:var(--forest);"><c:out value="${shopName}" /></span>
            </div>
            <h2 class="modal-title" id="signinModalTitle">Welcome Back</h2>
            <p class="modal-sub">Sign in to manage customers, gold stock and pawn broking.</p>

            <c:if test="${not empty flashSuccess}">
                <div class="signin-alert is-success" role="status">
                    <i class="bi bi-check-circle"></i>
                    <span><c:out value="${flashSuccess}" /></span>
                </div>
            </c:if>
            <c:if test="${not empty error}">
                <div class="signin-alert is-error" role="alert">
                    <i class="bi bi-exclamation-circle"></i>
                    <span><c:out value="${error}" /></span>
                </div>
            </c:if>

            <div class="role-switch" id="roleSwitch" role="group" aria-label="Sign in as">
                <button type="button" id="btnAdminTab" class="role-toggle-btn ${isStaff ? '' : 'active'}"
                        aria-pressed="${isStaff ? 'false' : 'true'}" onclick="selectPortalRole('ADMIN')">
                    <i class="bi bi-shield-lock"></i>Administrator
                </button>
                <button type="button" id="btnStaffTab" class="role-toggle-btn ${isStaff ? 'active' : ''}"
                        aria-pressed="${isStaff ? 'true' : 'false'}" onclick="selectPortalRole('STAFF')">
                    <i class="bi bi-person-badge"></i>Staff
                </button>
            </div>

            <form method="post" action="${pageContext.request.contextPath}/login" autocomplete="off" onsubmit="markLoading()">
                <input type="hidden" name="portalRole" id="portalRoleInput" value="${isStaff ? 'STAFF' : 'ADMIN'}">

                <div class="signin-field">
                    <label for="username">Username</label>
                    <div class="signin-input">
                        <i class="bi bi-person" aria-hidden="true"></i>
                        <input type="text" id="username" name="username"
                               value="<c:out value='${usernameValue}'/>" placeholder="Your username" required>
                    </div>
                </div>

                <div class="signin-field">
                    <label for="password">Password</label>
                    <div class="signin-input">
                        <i class="bi bi-key" aria-hidden="true"></i>
                        <input type="password" id="password" name="password" placeholder="Your password" required>
                        <button type="button" class="pw-toggle" id="pwToggle" aria-label="Show password" onclick="togglePassword()">
                            <i class="bi bi-eye"></i>
                        </button>
                    </div>
                </div>

                <button type="submit" class="signin-submit" id="signinSubmit">
                    <i class="bi bi-box-arrow-in-right"></i>
                    <span id="loginBtnLabel">${isStaff ? 'Sign in as staff' : 'Sign in as administrator'}</span>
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
    </div>

    <script>
        function openSignInModal() {
            var m = document.getElementById('signinModal');
            m.classList.add('is-open');
            setTimeout(function () {
                var u = document.getElementById('username');
                if (u) u.focus();
            }, 180);
        }
        function closeSignInModal() {
            document.getElementById('signinModal').classList.remove('is-open');
        }
        document.addEventListener('keydown', function (e) {
            if (e.key === 'Escape') closeSignInModal();
        });
        function selectPortalRole(role) {
            var isStaff = role === 'STAFF';
            document.getElementById('portalRoleInput').value = isStaff ? 'STAFF' : 'ADMIN';
            var admin = document.getElementById('btnAdminTab');
            var staff = document.getElementById('btnStaffTab');
            admin.classList.toggle('active', !isStaff);
            staff.classList.toggle('active', isStaff);
            admin.setAttribute('aria-pressed', String(!isStaff));
            staff.setAttribute('aria-pressed', String(isStaff));
            document.getElementById('loginBtnLabel').textContent =
                isStaff ? 'Sign in as staff' : 'Sign in as administrator';
        }
        function markLoading() {
            document.getElementById('loginBtnLabel').textContent = 'Signing in…';
        }
        function togglePassword() {
            var input = document.getElementById('password');
            var btn = document.getElementById('pwToggle');
            var show = input.type === 'password';
            input.type = show ? 'text' : 'password';
            btn.setAttribute('aria-label', show ? 'Hide password' : 'Show password');
            btn.querySelector('i').className = show ? 'bi bi-eye-slash' : 'bi bi-eye';
        }
    </script>
</body>
</html>
