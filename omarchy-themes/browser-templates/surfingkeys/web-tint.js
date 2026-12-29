// omarchy-web-tint: краски Dark Reader — под палитру темы. Dark Reader хранит каждый пересчитанный цвет в переменной
// --darkreader-<вид>-<исходный цвет>, но тёмные сайты оставляет почти как есть: свой чёрный фон, свой синий. Здесь эти
// переменные получают новые значения: фон страницы становится фоном темы (карточки остаются светлее или темнее него),
// серые — серыми темы, синие — акцентом. Красный, зелёный, жёлтый не трогаются: это статусы, графики и подсветка кода.
(function () {
    if (window.top !== window || !/^https?:$/.test(location.protocol)) return;
    const P = __PALETTE__;
    const rgb = (h) => [1, 3, 5].map((i) => parseInt(h.slice(i, i + 2), 16));
    const base = rgb(P.base), text = rgb(P.text), accent = rgb(P.accent);
    const light = (c) => (Math.max(...c) + Math.min(...c)) / 510;
    const lum = (c) => c.map((x) => x / 255).map((x) => (x <= 0.04045 ? x / 12.92 : ((x + 0.055) / 1.055) ** 2.4))
        .reduce((s, x, i) => s + x * [0.2126, 0.7152, 0.0722][i], 0);
    const contrast = (a, b) => { const [x, y] = [lum(a), lum(b)]; return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05); };
    const mix = (a, b, k) => a.map((x, i) => x + (b[i] - x) * k);
    const clamp = (x, a, b) => Math.min(b, Math.max(a, x));
    const hue = ([r, g, b]) => {
        const M = Math.max(r, g, b), d = M - Math.min(r, g, b);
        return d ? 60 * (M === r ? ((g - b) / d + 6) % 6 : M === g ? (b - r) / d + 2 : (r - g) / d + 4) : 0;
    };
    const parse = (v) => {
        let m = /^#([0-9a-f]{6})([0-9a-f]{2})?$/i.exec(v);
        if (m) return [rgb("#" + m[1]), m[2] ? parseInt(m[2], 16) / 255 : 1];
        m = /^rgba?\(\s*([\d.]+)[, ]+([\d.]+)[, ]+([\d.]+)(?:\s*[,/]\s*([\d.]+)(%?))?\s*\)$/.exec(v);
        return m && [[+m[1], +m[2], +m[3]], m[4] === undefined ? 1 : m[4] / (m[5] ? 100 : 1)];
    };
    const L = light(base), dark = L < 0.5;
    // Кнопка акцентом: текст на ней остаётся цветом темы, поэтому акцент темнеет, пока текст не станет читаться.
    let fill = accent;
    for (let k = 0; dark && k < 0.7 && contrast(fill, text) < 4.5; k += 0.05) fill = mix(accent, [0, 0, 0], k);
    let word = accent;
    for (let k = 0; k < 0.8 && contrast(word, base) < 4.5; k += 0.05) word = mix(accent, text, k);

    function tint(kind, c, page) {
        const chroma = (Math.max(...c) - Math.min(...c)) / 255, h = hue(c), l = light(c);
        const blue = chroma >= 0.14 && h >= 185 && h <= 280;
        if (!blue && chroma >= 0.14) return null;
        if (kind === "text") return blue ? (dark && l > 0.66 ? text : word) : !dark || l < 0.4 ? null : mix(base, text, clamp((l - L) / (light(text) - L), 0.55, 1));
        if (kind === "border") return blue ? mix(base, accent, 0.7) : dark ? mix(base, text, clamp(Math.abs(l - page) * 0.6 + 0.06, 0.08, 0.35)) : null;
        if (!dark) return blue && l < 0.7 ? mix(base, accent, 0.35) : null;
        if (blue) return l < 0.22 ? mix(base, accent, 0.14) : fill;
        if (l > 0.55) return null;
        const d = clamp(l - page, -0.035, 0.4) * 255;   // шаг слоя от фона страницы сохраняется
        return base.map((x) => clamp(x + d, 0, 255));
    }

    const own = document.createElement("style");
    own.className = "stylus";   // такой <style> Dark Reader не перекрашивает
    own.dataset.omarchy = "web-tint";
    // Плавная смена фона (Хабр) отдавала бы при замере промежуточный цвет.
    const still = document.createElement("style");
    still.className = "stylus";
    let seen = "", last = "", shown = "", page = L;
    const back = () => [document.body, document.documentElement].map((el) => (el ? getComputedStyle(el).backgroundColor : "")).join();
    const vars = () => {
        const out = [];
        for (const s of document.querySelectorAll("style.darkreader--root-vars, style.darkreader--variables")) {
            try { for (const r of s.sheet.cssRules) if (r.style) out.push(r.style); } catch (e) { /* лист ещё не готов */ }
        }
        return out;
    };
    function pageLight() {
        own.disabled = true;   // до вставки листа ничего не меняет
        let found = L;
        for (const el of [document.body, document.documentElement]) {
            const c = el && parse(getComputedStyle(el).backgroundColor);
            if (c && c[1] > 0.9) { found = light(c[0]); break; }
        }
        own.disabled = false;
        return found;
    }
    const done = new Set();
    const drop = () => { own.remove(); still.remove(); done.clear(); };
    let waits = 0;
    function run() {
        const list = vars(), key = list.map((s) => s.length).join(), now = back();
        // Каждая правка переменных пересчитывает стили всей страницы, поэтому работа идёт, только когда есть что менять:
        // появились новые краски или фон сменился сам (догрузились стили сайта, он переключил тему).
        const moved = now !== shown;
        if (key === seen && !moved) return;
        if (own.isConnected && !moved && key !== last && waits++ < 5) { last = key; return; }   // краски ещё прибывают
        last = seen = key;
        waits = 0;
        if (!list.length) { drop(); shown = back(); return; }
        if (!own.isConnected || moved) {
            page = pageLight();
            if (!dark && page < 0.5) { drop(); shown = back(); return; }   // тёмный сайт в светлой теме — как есть
            page = Math.min(page, 0.5);
            drop();
            document.documentElement.append(still, own);
            still.sheet.insertRule("html,body{transition:none!important}");
        }
        const css = [];
        for (const s of list) for (const n of s) {
            if (done.has(n)) continue;
            const m = /^--darkreader-(background|text|border)-[0-9a-f]{6,8}$/.exec(n), v = m && parse(s.getPropertyValue(n).trim());
            done.add(n);
            const c = v && tint(m[1], v[0], page);
            if (c) css.push(`${n}:rgb(${c.map(Math.round).join(" ")}${v[1] < 1 ? " / " + v[1].toFixed(3) : ""})!important`);
        }
        // Через CSSOM: текст в <style> запретила бы защита содержимого (CSP) части сайтов.
        if (css.length || !own.sheet.cssRules.length) own.sheet.insertRule(`:root{${css.join(";")}}`, own.sheet.cssRules.length);
        shown = back();
    }
    // Правила Dark Reader добавляет через CSSOM, наблюдатель их не видит: первые секунды смотрим часто, дальше раз в секунду.
    let n = 0;
    (function tick() {
        if (!document.hidden && document.documentElement) run();
        setTimeout(tick, n++ < 40 ? 100 : 1000);
    })();
})();
