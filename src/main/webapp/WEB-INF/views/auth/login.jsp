<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="shopName" value="${not empty shopSettings.shopName ? shopSettings.shopName : 'Abira Jewellery'}" />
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
    <link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:ital,wght@0,400;0,500;0,600;0,700;1,400;1,600&family=Great+Vibes&family=Plus+Jakarta+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <style>
        :root {
            --ivory: #f4efe4;
            --ivory-deep: #ebe3d3;
            --burgundy: #7a0810;
            --burgundy-dark: #57040a;
            --burgundy-soft: #96222a;
            --gold-seal: #d4a442;
            --gold-bright: #f2cf78;
            --ink: #3c1518;
        }
        * { box-sizing: border-box; margin: 0; padding: 0; }
        html { scroll-behavior: smooth; }
        body.abira-front {
            min-height: 100vh;
            background: var(--ivory);
            color: var(--burgundy);
            font-family: 'Plus Jakarta Sans', -apple-system, BlinkMacSystemFont, sans-serif;
            overflow-x: hidden;
            position: relative;
        }
        /* Subtle embossed floral background texture on left & right edges */
        body.abira-front::before,
        body.abira-front::after {
            content: "";
            position: fixed;
            top: 0;
            bottom: 0;
            width: 320px;
            pointer-events: none;
            z-index: 0;
            opacity: 0.42;
            background-repeat: no-repeat;
            background-size: contain;
        }
        body.abira-front::before {
            left: 0;
            background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 320 900' fill='none'%3E%3Cg stroke='%23dfd6c3' stroke-width='2'%3E%3Cpath d='M-20 120 C70 150 120 260 80 390 C40 520 130 620 60 760'/%3E%3Ccircle cx='78' cy='180' r='54' fill='%23ede6d7' fill-opacity='.55'/%3E%3Ccircle cx='120' cy='250' r='36' fill='%23ede6d7' fill-opacity='.45'/%3E%3Cpath d='M40 310 C120 280 185 330 155 410 C125 490 35 450 40 310Z' fill='%23ece5d5' fill-opacity='.5'/%3E%3Ccircle cx='64' cy='580' r='62' fill='%23ede6d7' fill-opacity='.5'/%3E%3Cpath d='M95 480 C160 460 190 520 140 570'/%3E%3C/g%3E%3C/svg%3E");
        }
        body.abira-front::after {
            right: 0;
            background-position: right center;
            background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 320 900' fill='none'%3E%3Cg stroke='%23dfd6c3' stroke-width='2'%3E%3Cpath d='M340 160 C250 210 210 340 260 470 C300 580 210 690 280 820'/%3E%3Ccircle cx='250' cy='290' r='58' fill='%23ede6d7' fill-opacity='.5'/%3E%3Cpath d='M280 430 C200 410 160 470 195 540 C230 610 295 570 280 430Z' fill='%23ece5d5' fill-opacity='.5'/%3E%3Ccircle cx='240' cy='690' r='52' fill='%23ede6d7' fill-opacity='.45'/%3E%3C/g%3E%3C/svg%3E");
        }

        .abira-page {
            position: relative;
            z-index: 1;
            max-width: 1320px;
            margin: 0 auto;
            padding: 1.5rem 2.5rem 2.5rem;
            min-height: 100vh;
            display: flex;
            flex-direction: column;
        }

        /* ---------- Top Editorial Navigation ---------- */
        .abira-nav {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 1.5rem;
            padding: 0.4rem 0 1.4rem;
            animation: abiraFade 0.6s cubic-bezier(0.22, 1, 0.36, 1) both;
        }
        .abira-brand-wrap {
            display: inline-flex;
            align-items: center;
            gap: 0.7rem;
            text-decoration: none;
        }
        .abira-brand-logo {
            width: 44px;
            height: 44px;
            border-radius: 50%;
            object-fit: cover;
            border: 1.5px solid rgba(122, 8, 16, 0.28);
            box-shadow: 0 4px 12px rgba(72, 16, 20, 0.14);
        }
        .abira-brand-script {
            font-family: 'Great Vibes', cursive;
            font-size: 2.15rem;
            color: var(--burgundy);
            text-decoration: none;
            line-height: 1;
            letter-spacing: 0.01em;
            white-space: nowrap;
        }
        .abira-nav-links {
            display: flex;
            align-items: center;
            gap: 2.2rem;
            list-style: none;
        }
        .abira-nav-links a {
            text-decoration: none;
            color: var(--burgundy);
            font-size: 0.84rem;
            font-weight: 500;
            letter-spacing: 0.02em;
            position: relative;
            padding-bottom: 3px;
            transition: opacity 0.2s ease;
        }
        .abira-nav-links a::after {
            content: "";
            position: absolute;
            left: 0;
            bottom: 0;
            width: 0;
            height: 1px;
            background: var(--burgundy);
            transition: width 0.25s ease;
        }
        .abira-nav-links a:hover::after { width: 100%; }

        .abira-signin-top {
            display: inline-flex;
            align-items: center;
            gap: 0.55rem;
            background: transparent;
            color: var(--burgundy);
            border: 1px solid rgba(122, 8, 16, 0.28);
            border-radius: 999px;
            padding: 0.5rem 1.25rem;
            font-size: 0.78rem;
            font-weight: 700;
            letter-spacing: 0.12em;
            text-transform: uppercase;
            cursor: pointer;
            transition: background 0.22s ease, color 0.22s ease, transform 0.18s ease, box-shadow 0.22s ease;
        }
        .abira-signin-top:hover {
            background: var(--burgundy);
            color: #fffaf2;
            border-color: var(--burgundy);
            transform: translateY(-1px);
            box-shadow: 0 8px 20px rgba(122, 8, 16, 0.22);
        }

        /* ---------- Hero Upper Section ---------- */
        .abira-hero-top {
            display: grid;
            grid-template-columns: 245px 1fr;
            align-items: start;
            gap: 3.2rem;
            margin-top: 1.2rem;
        }
        .collection-card {
            background: linear-gradient(160deg, #8b0b14 0%, #68040b 100%);
            padding: 1.15rem 1.15rem 1.3rem;
            color: #f8f1e5;
            box-shadow: 0 18px 40px rgba(104, 4, 11, 0.22);
            animation: abiraFadeUp 0.7s cubic-bezier(0.22, 1, 0.36, 1) 0.08s both;
            transition: transform 0.3s cubic-bezier(0.22, 1, 0.36, 1), box-shadow 0.3s ease;
        }
        .collection-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 24px 48px rgba(104, 4, 11, 0.28);
        }
        .collection-card-kicker {
            font-family: 'Cormorant Garamond', Georgia, serif;
            font-size: 1.2rem;
            line-height: 1.05;
            letter-spacing: 0.04em;
            text-transform: uppercase;
            margin-bottom: 0.85rem;
            color: #fff6e8;
        }
        .collection-card-img {
            width: 100%;
            aspect-ratio: 1 / 1;
            object-fit: cover;
            display: block;
            border-radius: 2px;
        }

        .editorial-headline {
            position: relative;
            padding-top: 0.2rem;
            animation: abiraFadeUp 0.75s cubic-bezier(0.22, 1, 0.36, 1) 0.14s both;
        }
        .editorial-headline h1 {
            font-family: 'Cormorant Garamond', Georgia, serif;
            font-weight: 500;
            font-size: clamp(2.8rem, 6.4vw, 5.55rem);
            line-height: 0.94;
            letter-spacing: -0.015em;
            color: var(--burgundy);
            text-transform: uppercase;
        }
        .editorial-y-wrap {
            display: inline-flex;
            align-items: baseline;
            position: relative;
        }
        .editorial-script-y {
            font-family: 'Great Vibes', cursive;
            text-transform: none;
            font-size: 1.45em;
            line-height: 0.6;
            margin-left: -0.04em;
            color: var(--burgundy);
            display: inline-block;
            transform: translateY(0.14em);
        }
        .wax-seal {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 78px;
            height: 78px;
            border-radius: 52% 48% 54% 46% / 48% 54% 46% 52%;
            background: radial-gradient(circle at 32% 28%, #f8dc8c 0%, #d8a53d 48%, #9d6d18 100%);
            box-shadow:
                0 10px 24px rgba(122, 82, 12, 0.36),
                inset 0 2px 6px rgba(255, 248, 220, 0.75),
                inset 0 -4px 8px rgba(105, 68, 8, 0.55);
            margin-left: 0.35rem;
            vertical-align: middle;
            transform: translateY(0.26em) rotate(-8deg);
            position: relative;
        }
        .wax-seal::before {
            content: "";
            position: absolute;
            inset: 8px;
            border-radius: 50%;
            border: 1.5px solid rgba(112, 74, 10, 0.45);
            box-shadow: inset 0 1px 2px rgba(255, 244, 200, 0.55);
        }
        .wax-seal span {
            font-family: 'Cormorant Garamond', Georgia, serif;
            font-style: italic;
            font-weight: 700;
            font-size: 1.9rem;
            color: #7c5209;
            text-shadow: 0 1px 0 rgba(255, 242, 195, 0.7);
            line-height: 1;
        }

        /* ---------- Hero Lower Editorial 3-Column Grid ---------- */
        .abira-hero-bottom {
            display: grid;
            grid-template-columns: 1fr 1.35fr 1fr;
            align-items: end;
            gap: 2.5rem;
            margin-top: 2.6rem;
            flex: 1;
        }
        .heritage-block {
            display: flex;
            flex-direction: column;
            align-items: center;
            text-align: center;
            padding-bottom: 1rem;
            animation: abiraFadeUp 0.75s cubic-bezier(0.22, 1, 0.36, 1) 0.22s both;
        }
        .quatrefoil {
            width: 44px;
            height: 44px;
            margin-bottom: 1.1rem;
            color: var(--burgundy);
        }
        .heritage-logo-badge {
            width: 88px;
            height: 88px;
            border-radius: 50%;
            object-fit: cover;
            border: 2px solid rgba(212, 164, 66, 0.75);
            box-shadow: 0 10px 26px rgba(72, 16, 20, 0.18);
            margin-bottom: 1rem;
        }
        .heritage-year {
            font-family: 'Cormorant Garamond', Georgia, serif;
            font-size: clamp(2.8rem, 4.5vw, 3.85rem);
            font-weight: 500;
            line-height: 1;
            color: var(--burgundy);
            letter-spacing: 0.02em;
            margin-bottom: 0.85rem;
        }
        .heritage-caption {
            font-size: 0.92rem;
            line-height: 1.45;
            color: var(--burgundy);
            margin-bottom: 1.2rem;
        }
        .live-rates-strip {
            display: flex;
            flex-wrap: wrap;
            justify-content: center;
            gap: 0.45rem;
            max-width: 280px;
        }
        .rate-pill {
            background: rgba(255, 255, 255, 0.62);
            border: 1px solid rgba(122, 8, 16, 0.16);
            backdrop-filter: blur(10px);
            -webkit-backdrop-filter: blur(10px);
            border-radius: 999px;
            padding: 0.3rem 0.72rem;
            font-size: 0.72rem;
            color: var(--ink);
        }
        .rate-pill b { color: var(--burgundy); }

        .portrait-frame {
            position: relative;
            overflow: hidden;
            background: #e5dfd1;
            box-shadow: 0 22px 50px rgba(72, 22, 26, 0.16);
            animation: abiraFadeUp 0.8s cubic-bezier(0.22, 1, 0.36, 1) 0.26s both;
        }
        .portrait-frame img {
            width: 100%;
            height: 360px;
            object-fit: cover;
            object-position: center top;
            display: block;
            transition: transform 0.6s cubic-bezier(0.22, 1, 0.36, 1);
        }
        .portrait-frame:hover img { transform: scale(1.03); }

        .cta-block {
            display: flex;
            flex-direction: column;
            align-items: flex-start;
            justify-content: flex-end;
            padding-bottom: 1.4rem;
            gap: 1.6rem;
            animation: abiraFadeUp 0.8s cubic-bezier(0.22, 1, 0.36, 1) 0.32s both;
        }
        .cta-copy {
            font-size: 0.98rem;
            line-height: 1.55;
            color: var(--burgundy);
            max-width: 260px;
        }
        .cta-square-btn {
            width: 112px;
            height: 112px;
            background: linear-gradient(155deg, #8b0b14 0%, #6b040c 100%);
            color: #fff6e8;
            border: none;
            display: flex;
            align-items: center;
            justify-content: center;
            font-family: 'Great Vibes', cursive;
            font-size: 2.05rem;
            cursor: pointer;
            box-shadow: 0 14px 32px rgba(107, 4, 12, 0.28);
            transition: transform 0.25s cubic-bezier(0.22, 1, 0.36, 1), box-shadow 0.25s ease;
        }
        .cta-square-btn:hover {
            transform: translateY(-4px) scale(1.03);
            box-shadow: 0 20px 42px rgba(107, 4, 12, 0.36);
        }

        /* ---------- Liquid Glass Sign-In Modal ---------- */
        .signin-modal-backdrop {
            position: fixed;
            inset: 0;
            z-index: 2000;
            background: rgba(34, 8, 12, 0.45);
            backdrop-filter: blur(12px) saturate(140%);
            -webkit-backdrop-filter: blur(12px) saturate(140%);
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 1.25rem;
            opacity: 0;
            visibility: hidden;
            transition: opacity 0.26s ease, visibility 0.26s ease;
        }
        .signin-modal-backdrop.is-open {
            opacity: 1;
            visibility: visible;
        }
        .signin-modal-card {
            width: 100%;
            max-width: 430px;
            background: rgba(252, 249, 242, 0.90);
            backdrop-filter: blur(28px) saturate(185%);
            -webkit-backdrop-filter: blur(28px) saturate(185%);
            border: 1px solid rgba(255, 255, 255, 0.88);
            border-radius: 24px;
            padding: 2rem 2rem 1.75rem;
            box-shadow: 0 28px 68px rgba(42, 8, 12, 0.32), inset 0 1px 0 rgba(255, 255, 255, 0.96);
            position: relative;
            transform: translateY(16px) scale(0.97);
            transition: transform 0.3s cubic-bezier(0.22, 1, 0.36, 1);
        }
        .signin-modal-backdrop.is-open .signin-modal-card {
            transform: translateY(0) scale(1);
        }
        .modal-close-btn {
            position: absolute;
            top: 1rem;
            right: 1rem;
            width: 34px;
            height: 34px;
            border-radius: 50%;
            border: 1px solid rgba(122, 8, 16, 0.16);
            background: rgba(255, 255, 255, 0.7);
            color: var(--burgundy);
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 1rem;
            transition: background 0.18s ease, color 0.18s ease;
        }
        .modal-close-btn:hover { background: var(--burgundy); color: #fff; }
        .modal-shop-kicker {
            font-family: 'Great Vibes', cursive;
            font-size: 1.75rem;
            color: var(--burgundy);
            line-height: 1.1;
            margin-bottom: 0.25rem;
        }
        .modal-title {
            font-family: 'Cormorant Garamond', Georgia, serif;
            font-size: 1.85rem;
            font-weight: 700;
            color: var(--ink);
            margin-bottom: 0.25rem;
        }
        .modal-sub {
            font-size: 0.84rem;
            color: #6b5254;
            margin-bottom: 1.25rem;
        }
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
            background: rgba(122, 8, 16, 0.07);
            border-radius: 999px;
            padding: 0.25rem;
            margin-bottom: 1.15rem;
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
            transition: background 0.2s ease, color 0.2s ease, box-shadow 0.2s ease;
        }
        .role-toggle-btn.active {
            background: var(--burgundy);
            color: #fffaf2;
            box-shadow: 0 4px 12px rgba(122, 8, 16, 0.25);
        }
        .signin-field { margin-bottom: 0.95rem; }
        .signin-field label {
            display: block;
            font-size: 0.78rem;
            font-weight: 600;
            color: #4f2c2f;
            margin-bottom: 0.35rem;
        }
        .signin-input {
            display: flex;
            align-items: center;
            gap: 0.55rem;
            background: rgba(255, 255, 255, 0.88);
            border: 1px solid rgba(122, 8, 16, 0.18);
            border-radius: 12px;
            padding: 0.58rem 0.8rem;
            transition: border-color 0.2s ease, box-shadow 0.2s ease;
        }
        .signin-input:focus-within {
            border-color: var(--burgundy);
            box-shadow: 0 0 0 3px rgba(122, 8, 16, 0.14);
        }
        .signin-input i { color: #8c5a5e; }
        .signin-input input {
            border: 0;
            outline: none;
            background: transparent;
            width: 100%;
            font-size: 0.92rem;
            color: var(--ink);
        }
        .pw-toggle {
            border: 0;
            background: transparent;
            color: #8c5a5e;
            cursor: pointer;
            padding: 0 2px;
        }
        .signin-submit {
            width: 100%;
            margin-top: 0.4rem;
            border: 0;
            border-radius: 999px;
            padding: 0.76rem 1.2rem;
            background: linear-gradient(135deg, #8b0b14 0%, #63040b 100%);
            color: #fff8ed;
            font-size: 0.9rem;
            font-weight: 600;
            letter-spacing: 0.03em;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 0.5rem;
            box-shadow: 0 10px 24px rgba(122, 8, 16, 0.28);
            transition: transform 0.18s ease, box-shadow 0.18s ease;
        }
        .signin-submit:hover {
            transform: translateY(-1px);
            box-shadow: 0 14px 28px rgba(122, 8, 16, 0.34);
        }
        .signin-demo {
            margin-top: 1rem;
            font-size: 0.78rem;
            color: #6b5254;
            border-top: 1px solid rgba(122, 8, 16, 0.12);
            padding-top: 0.75rem;
        }
        .signin-demo summary { cursor: pointer; font-weight: 600; color: var(--burgundy); }
        .signin-demo dl { display: grid; grid-template-columns: auto 1fr; gap: 0.25rem 0.85rem; margin-top: 0.5rem; }
        .signin-demo code { background: rgba(122, 8, 16, 0.08); padding: 1px 6px; border-radius: 5px; color: var(--burgundy); }

        @keyframes abiraFade { from { opacity: 0; } to { opacity: 1; } }
        @keyframes abiraFadeUp { from { opacity: 0; transform: translateY(20px); } to { opacity: 1; transform: translateY(0); } }

        @media (max-width: 992px) {
            .abira-page { padding: 1.1rem 1.25rem 2rem; }
            .abira-nav-links { display: none; }
            .abira-hero-top { grid-template-columns: 1fr; gap: 1.4rem; margin-top: 0.6rem; }
            .editorial-headline { order: 1; text-align: center; }
            .collection-card { order: 2; max-width: 230px; margin: 0 auto; }
            .abira-hero-bottom { grid-template-columns: 1fr; gap: 1.6rem; margin-top: 1.8rem; }
            .cta-block { align-items: center; text-align: center; padding-bottom: 0.5rem; }
            .portrait-frame { max-width: 380px; width: 100%; margin: 0 auto; }
            .portrait-frame img { height: 300px; }
        }
        @media (max-width: 576px) {
            body.abira-front::before,
            body.abira-front::after { display: none; }
            .abira-page { padding: 0.85rem 1rem 2rem; }
            .abira-nav { padding: 0.2rem 0 0.85rem; gap: 0.6rem; }
            .abira-brand-logo { width: 36px; height: 36px; }
            .abira-brand-script { font-size: 1.5rem; }
            .abira-signin-top { padding: 0.42rem 0.9rem; font-size: 0.7rem; letter-spacing: 0.08em; }
            .editorial-headline h1 { font-size: clamp(2.15rem, 10.5vw, 3.1rem); line-height: 0.98; }
            .wax-seal { width: 52px; height: 52px; margin-left: 0.2rem; }
            .wax-seal::before { inset: 5px; }
            .wax-seal span { font-size: 1.3rem; }
            .collection-card { max-width: 210px; padding: 0.9rem; }
            .collection-card-kicker { font-size: 1rem; margin-bottom: 0.6rem; }
            .heritage-logo-badge { width: 72px; height: 72px; }
            .heritage-year { font-size: 2.4rem; }
            .portrait-frame img { height: 260px; }
            .cta-square-btn { width: 94px; height: 94px; font-size: 1.75rem; }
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
    <div class="abira-page">
        <!-- Top Editorial Header with Sign In Button on Top Right -->
        <header class="abira-nav">
            <a href="${pageContext.request.contextPath}/login" class="abira-brand-wrap">
                <img src="${pageContext.request.contextPath}/assets/images/abira-logo.jpg"
                     alt="<c:out value='${shopName}'/> Logo" class="abira-brand-logo">
                <span class="abira-brand-script"><c:out value="${shopName}" /></span>
            </a>
            <ul class="abira-nav-links">
                <li><a href="#collection">New collection</a></li>
                <li><a href="#rates">Gold rates</a></li>
                <li><a href="#heritage">Heritage</a></li>
                <li><a href="#" onclick="openSignInModal(); return false;">Pawn Portal</a></li>
            </ul>
            <button type="button" class="abira-signin-top" onclick="openSignInModal()">
                <span>Sign In</span>
                <i class="bi bi-box-arrow-in-right"></i>
            </button>
        </header>

        <!-- Upper Editorial Hero -->
        <section class="abira-hero-top" id="collection">
            <div class="collection-card">
                <div class="collection-card-kicker">New<br>Collection</div>
                <img class="collection-card-img"
                     src="${pageContext.request.contextPath}/assets/images/hero-ring.jpg"
                     alt="<c:out value='${shopName}'/> 22K Royal Gold Ring">
            </div>

            <div class="editorial-headline">
                <h1>
                    The Art Of<br>
                    Crafted Luxury<br>
                    Jewelr<span class="editorial-y-wrap"><span class="editorial-script-y">Y</span><span class="wax-seal" aria-hidden="true"><span>A</span></span></span>
                </h1>
            </div>
        </section>

        <!-- Lower Editorial 3-Column Showcase -->
        <section class="abira-hero-bottom" id="heritage">
            <div class="heritage-block" id="rates">
                <img src="${pageContext.request.contextPath}/assets/images/abira-logo.jpg"
                     alt="<c:out value='${shopName}'/> Crest" class="heritage-logo-badge">
                <div class="heritage-year">1987</div>
                <div class="heritage-caption">
                    <c:out value="${not empty shopSettings.shopTagline ? shopSettings.shopTagline : 'Crafting elegance since'}" />
                </div>
                <c:if test="${not empty shopSettings}">
                    <div class="live-rates-strip">
                        <span class="rate-pill">24K <b>${cur}<fmt:formatNumber value="${shopSettings.rate24k}" pattern="#,##0"/></b></span>
                        <span class="rate-pill">22K <b>${cur}<fmt:formatNumber value="${shopSettings.rate22k}" pattern="#,##0"/></b></span>
                        <span class="rate-pill">18K <b>${cur}<fmt:formatNumber value="${shopSettings.rate18k}" pattern="#,##0"/></b></span>
                    </div>
                </c:if>
            </div>

            <div class="portrait-frame">
                <img src="${pageContext.request.contextPath}/assets/images/hero-portrait.jpg"
                     alt="<c:out value='${shopName}'/> Fine Gold Editorial">
            </div>

            <div class="cta-block">
                <p class="cta-copy">
                    Gold and heritage gemstones united in creation of timeless elegance
                </p>
                <button type="button" class="cta-square-btn" onclick="openSignInModal()">
                    sign in
                </button>
            </div>
        </section>
    </div>

    <!-- Liquid Glass Sign-In Modal -->
    <div class="signin-modal-backdrop ${autoOpenModal ? 'is-open' : ''}" id="signinModal" role="dialog" aria-modal="true" aria-labelledby="signinModalTitle" onclick="if(event.target===this) closeSignInModal()">
        <div class="signin-modal-card">
            <button type="button" class="modal-close-btn" onclick="closeSignInModal()" aria-label="Close sign in">
                <i class="bi bi-x-lg"></i>
            </button>
            <div class="d-flex align-items-center gap-2 mb-1" style="display:flex;align-items:center;gap:.65rem;margin-bottom:.35rem;">
                <img src="${pageContext.request.contextPath}/assets/images/abira-logo.jpg"
                     alt="<c:out value='${shopName}'/>" style="width:40px;height:40px;border-radius:50%;object-fit:cover;border:1.5px solid rgba(212,164,66,.7);">
                <div class="modal-shop-kicker" style="margin:0;"><c:out value="${shopName}" /></div>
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
