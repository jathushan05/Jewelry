(function () {
    if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) return;

    // ripple from the point that was clicked
    document.addEventListener('pointerdown', function (e) {
        var b = e.target.closest && e.target.closest('.btn:not(.position-relative):not(.btn-close), .signin-submit');
        if (!b) return;
        var r = b.getBoundingClientRect(), s = Math.max(r.width, r.height) * 2;
        var dot = document.createElement('span');
        dot.className = 'm-ripple';
        dot.style.cssText = 'width:' + s + 'px;height:' + s + 'px;left:' + (e.clientX - r.left - s / 2) + 'px;top:' + (e.clientY - r.top - s / 2) + 'px';
        b.appendChild(dot);
        setTimeout(function () { dot.remove(); }, 650);
    });

    // slow gold dust on the sign-in brand panel
    var panel = document.querySelector('.signin-brand');
    if (!panel) return;
    if (getComputedStyle(panel).position === 'static') panel.style.position = 'relative';
    var c = document.createElement('canvas'), x = c.getContext('2d');
    c.className = 'm-dust';
    c.setAttribute('aria-hidden', 'true');
    panel.appendChild(c);
    function size() { c.width = panel.clientWidth; c.height = panel.clientHeight; }
    size();
    window.addEventListener('resize', size);
    var dots = [];
    for (var i = 0; i < 45; i++) dots.push({ x: Math.random(), y: Math.random(), r: .8 + Math.random() * 2, v: .0002 + Math.random() * .0006, p: Math.random() * 6 });
    (function draw(t) {
        x.clearRect(0, 0, c.width, c.height);
        dots.forEach(function (d) {
            d.y = (d.y - d.v + 1) % 1;
            x.globalAlpha = .25 + .6 * Math.abs(Math.sin((t || 0) / 900 + d.p));
            x.fillStyle = '#e0bd58';
            x.beginPath();
            x.arc(d.x * c.width, d.y * c.height, d.r, 0, 6.3);
            x.fill();
        });
        requestAnimationFrame(draw);
    })();
})();
