(() => {
    const $ = (id) => document.getElementById(id);
    const lock = $('lock'), dial = lock.querySelector('.dial'), pick = $('pick'), zone = $('zone');
    const R = 104, C = 150;
    const preview = typeof GetParentResourceName === 'undefined';
    let g = null, raf = 0;

    const pt = (deg) => {
        const a = (deg - 90) * Math.PI / 180;
        return [C + R * Math.cos(a), C + R * Math.sin(a)];
    };
    function drawZone(start, size) {
        const [x1, y1] = pt(start), [x2, y2] = pt(start + size);
        zone.setAttribute('d', `M ${x1} ${y1} A ${R} ${R} 0 ${size > 180 ? 1 : 0} 1 ${x2} ${y2}`);
    }
    function drawTicks() {
        let s = '';
        for (let i = 0; i < 36; i++) {
            const a = i * 10, [x1, y1] = pt(a);
            const r2 = i % 3 ? 118 : 122, rad = (a - 90) * Math.PI / 180;
            s += `<line x1="${x1}" y1="${y1}" x2="${C + r2 * Math.cos(rad)}" y2="${C + r2 * Math.sin(rad)}" stroke="#ffffff${i % 3 ? '22' : '44'}" stroke-width="2"/>`;
        }
        $('ticks').innerHTML = s;
    }
    function renderPins() {
        $('pins').innerHTML = Array.from({ length: g.pins }, (_, i) => `<div class="pin ${i < g.set ? 'set' : ''}"></div>`).join('');
        $('misses').innerHTML = Array.from({ length: g.misses + 1 }, (_, i) => `<i class="${i < g.missed ? 'lost' : ''}"></i>`).join('');
    }
    function newZone() {
        g.zoneStart = Math.random() * 360;
        drawZone(g.zoneStart, g.zone);
    }
    function applyLocale(lang) {
        const t = (window.KD_LOCALES || {})[lang] || window.KD_LOCALES.en;
        document.querySelectorAll('[data-l]').forEach((el) => { el.textContent = t[el.dataset.l] || el.textContent; });
    }

    function finish(success) {
        cancelAnimationFrame(raf);
        g = null;
        setTimeout(() => lock.classList.add('hidden'), success ? 350 : 200);
        if (!preview) fetch(`https://${GetParentResourceName()}/done`, { method: 'POST', body: JSON.stringify({ success }) });
    }

    function flash(cls) {
        dial.classList.remove('hit', 'miss');
        void dial.offsetWidth;
        dial.classList.add(cls);
    }

    function press() {
        if (!g) return;
        const a = ((g.angle % 360) + 360) % 360;
        const d = ((a - g.zoneStart) % 360 + 360) % 360;
        if (d <= g.zone) {
            g.set++;
            flash('hit');
            if (g.set >= g.pins) { renderPins(); return finish(true); }
            g.dir *= -1;
            g.speed *= 1.08;
            newZone();
        } else {
            g.missed++;
            flash('miss');
            if (g.missed > g.misses) { renderPins(); return finish(false); }
        }
        renderPins();
    }

    function loop(t) {
        if (!g) return;
        const dt = Math.min(0.05, (t - (g.t || t)) / 1000);
        g.t = t;
        g.angle += g.dir * g.speed * dt;
        pick.style.transform = `rotate(${g.angle}deg)`;
        raf = requestAnimationFrame(loop);
    }

    function start(game, lang) {
        applyLocale(lang || 'da');
        g = { ...game, set: 0, missed: 0, angle: 0, dir: 1 };
        drawTicks();
        newZone();
        renderPins();
        lock.classList.remove('hidden');
        raf = requestAnimationFrame(loop);
    }

    window.addEventListener('message', (e) => {
        if (e.data && e.data.action === 'start') start(e.data.game, e.data.locale);
    });
    window.addEventListener('keydown', (e) => {
        if (!g) return;
        if (e.code === 'Space' || e.code === 'KeyE') { e.preventDefault(); if (!e.repeat) press(); }
        else if (e.code === 'Escape' || e.code === 'Backspace') finish(false);
    });
    lock.addEventListener('mousedown', press);

    if (preview) {
        const lang = new URLSearchParams(location.search).get('lang') || 'da';
        document.body.classList.add('preview');
        start({ pins: 5, zone: 34, speed: 0, misses: 2 }, lang);
        g.set = 2; g.missed = 1; g.angle = 228; g.zoneStart = 205; drawZone(205, 34);
        pick.style.transform = 'rotate(228deg)';
        renderPins();
    }
})();
