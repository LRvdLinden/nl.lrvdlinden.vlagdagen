// Vlagdagen-websites: live antwoord, aftellen, agenda, wapperende vlag en scroll-animaties.
// De gegevens staan als JSON in de pagina (#config), zodat de site zonder server werkt.
(function () {
  "use strict";
  const C = JSON.parse(document.getElementById("config").textContent);
  const S = C.strings;
  const $ = (s, el = document) => el.querySelector(s);
  const reduce = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  const store = {
    get(k) { try { return localStorage.getItem(k); } catch (e) { return null; } },
    set(k, v) { try { localStorage.setItem(k, v); } catch (e) { /* privémodus */ } },
  };
  const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]));

  // ---- Datum in de tijdzone van het land ----
  const ymd = (date) => new Intl.DateTimeFormat("en-CA", { timeZone: C.tz, year: "numeric", month: "2-digit", day: "2-digit" }).format(date);
  function offsetAt(t) {
    const p = {};
    new Intl.DateTimeFormat("en-US", { timeZone: C.tz, hourCycle: "h23", year: "numeric", month: "2-digit", day: "2-digit", hour: "2-digit", minute: "2-digit", second: "2-digit" })
      .formatToParts(new Date(t)).forEach((x) => { p[x.type] = x.value; });
    return Date.UTC(+p.year, +p.month - 1, +p.day, +p.hour % 24, +p.minute, +p.second) - t;
  }
  function midnight(dstr) { // middernacht van dstr in de tijdzone, als tijdstip
    const [y, m, d] = dstr.split("-").map(Number);
    const guess = Date.UTC(y, m - 1, d);
    let t = guess - offsetAt(guess);
    return guess - offsetAt(t);
  }
  const asDate = (dstr) => new Date(dstr + "T00:00:00Z");
  const fmt = (dstr, opts) => new Intl.DateTimeFormat(C.locale, Object.assign({ timeZone: "UTC" }, opts)).format(asDate(dstr));

  // ---- Regio (alleen België) ----
  let region = C.regions ? (store.get("vlagdagen.region") || "all") : null;
  if (C.regions && !C.regions[region]) region = "all";
  const allowed = (k) => !C.regions || !C.kinds[k].r || C.regions[region].includes(k);
  const days = () => C.days.filter((x) => allowed(x.k));

  // ---- Wapperende vlag op canvas ----
  const canvas = $("#flag");
  let pennant = false, frame = 0;
  function drawFlag(t) {
    if (!canvas) return;
    const g = canvas.getContext("2d"), W = canvas.width, H = canvas.height;
    g.clearRect(0, 0, W, H);
    const be = C.site === "be";
    const fw = be ? 430 : 500, fh = be ? Math.round(430 * 13 / 15) : 333;
    const top = be ? 0 : (pennant ? 58 : 0);
    const step = 2;
    if (!be && pennant) { // oranje wimpel boven de vlag
      for (let x = 0; x < 520; x += step) {
        const a = 10 * (x / 520), dy = a * Math.sin((x / 520) * Math.PI * 2.2 - t * 2.6);
        const h = 44 - 38 * (x / 520);
        g.fillStyle = "#FF6600"; g.fillRect(x, 4 + dy + (44 - h) / 2, step + 0.6, h);
      }
    }
    for (let x = 0; x < fw; x += step) {
      const p = x / fw, a = 16 * p;
      const phase = p * Math.PI * 2.4 - t * 2.4;
      const dy = a * Math.sin(phase);
      const y0 = top + dy;
      if (be) {
        g.fillStyle = p < 1 / 3 ? "#1A1A1A" : p < 2 / 3 ? "#FDDA24" : "#EF3340";
        g.fillRect(x, y0, step + 0.6, fh);
      } else {
        const s = fh / 3;
        g.fillStyle = "#AE1C28"; g.fillRect(x, y0, step + 0.6, s + 0.5);
        g.fillStyle = "#FFFFFF"; g.fillRect(x, y0 + s, step + 0.6, s + 0.5);
        g.fillStyle = "#21468B"; g.fillRect(x, y0 + 2 * s, step + 0.6, s);
      }
      const shade = Math.cos(phase) * 0.16 * Math.min(1, p * 3);
      g.fillStyle = shade > 0 ? `rgba(255,255,255,${shade * 0.6})` : `rgba(0,0,0,${-shade})`;
      g.fillRect(x, y0, step + 0.6, fh);
    }
  }
  function loop(ts) { drawFlag(ts / 1000); frame = requestAnimationFrame(loop); }

  // ---- Vandaag ----
  let firstRender = true;
  function renderToday() {
    const today = ymd(new Date());
    const list = days().filter((x) => x.d === today);
    const yes = list.length > 0;
    const k = yes ? C.kinds[list[0].k] : null;
    $("#answer").innerHTML = `<span class="word">${esc(yes ? S.yes : S.no)}</span><span class="dot" aria-hidden="true"></span>`;
    const pole = $(".flagpole");
    pennant = !!(k && k.p);
    pole.classList.toggle("halfmast", !!(k && k.h));
    setTimeout(() => pole.classList.toggle("hoisted", yes), firstRender && !reduce ? 450 : 0);
    firstRender = false;
    if (reduce) drawFlag(0.4);
    const line = $("#today-line"), badges = $("#today-badges");
    if (yes) {
      line.innerHTML = list.map((x) => `${S.todayIs.replace("{title}", `<strong>${esc(C.kinds[x.k].t)}</strong>`)} ${esc(C.kinds[x.k].i)}`).join("<br>");
      badges.innerHTML = list.map((x) => badgeHtml(x.k)).join("");
    } else {
      line.textContent = S.none.replace("{date}", fmt(today, { weekday: "long", day: "numeric", month: "long" }));
      badges.innerHTML = "";
    }
    $("#today-date").textContent = fmt(today, { weekday: "long", day: "numeric", month: "long", year: "numeric" });
  }
  function badgeHtml(kind) {
    const k = C.kinds[kind], out = [];
    if (k.h) out.push(S.badgeHalf);
    if (k.p) out.push(S.badgePennant);
    if (k.l) out.push(S.badgeLocal);
    if (k.r) out.push(S.badgeRegional);
    return out.map((b) => `<span class="badge">${esc(b)}</span>`).join("");
  }

  // ---- Volgende vlagdag + aftellen ----
  let target = 0, last = [];
  function renderNext() {
    const today = ymd(new Date());
    const next = days().filter((x) => x.d > today);
    if (!next.length) return;
    const first = next[0].d, same = next.filter((x) => x.d === first);
    target = midnight(first);
    $("#next-title").textContent = same.map((x) => C.kinds[x.k].t).join(" · ");
    $("#next-date").textContent = fmt(first, { weekday: "long", day: "numeric", month: "long", year: "numeric" }) + " — " + C.kinds[same[0].k].i;
    $("#next-badges").innerHTML = same.map((x) => badgeHtml(x.k)).join("");
  }
  function tick() {
    let s = Math.max(0, Math.floor((target - Date.now()) / 1000));
    if (s === 0) { renderToday(); renderNext(); renderAgenda(); return; }
    const parts = [Math.floor(s / 86400), Math.floor((s % 86400) / 3600), Math.floor((s % 3600) / 60), s % 60];
    document.querySelectorAll(".countdown b").forEach((b, i) => {
      const v = i === 0 ? String(parts[0]) : String(parts[i]).padStart(2, "0");
      if (last[i] !== v) {
        b.textContent = v;
        if (!reduce && last[i] !== undefined) { b.classList.remove("tick"); void b.offsetWidth; b.classList.add("tick"); }
        last[i] = v;
      }
    });
  }

  // ---- Agenda ----
  function renderAgenda() {
    const today = ymd(new Date());
    const end = ymd(new Date(Date.now() + 366 * 86400000));
    const list = days().filter((x) => x.d >= today && x.d <= end);
    $("#days").innerHTML = list.map((x) => {
      const k = C.kinds[x.k];
      return `<li class="day reveal in"><time datetime="${x.d}">${fmt(x.d, { day: "numeric" })}<small>${esc(fmt(x.d, { month: "short" }))}</small></time>` +
        `<div><h3>${esc(k.t)}</h3><p>${esc(fmt(x.d, { weekday: "long", day: "numeric", month: "long", year: "numeric" }))} · ${esc(k.i)}</p>` +
        `${badgeHtml(x.k) ? `<div class="badges">${badgeHtml(x.k)}</div>` : ""}</div></li>`;
    }).join("");
    if (C.regions) {
      const sub = $("#ics-subscribe"), dl = $("#ics-download");
      const file = `${C.icsBase}${region}.ics`;
      sub.href = "webcal://" + C.host + file;
      dl.href = file;
    }
  }

  // ---- Start ----
  if (C.regions) {
    const sel = $("#region");
    sel.value = region;
    sel.addEventListener("change", () => {
      region = sel.value; store.set("vlagdagen.region", region);
      renderToday(); renderNext(); renderAgenda(); last = []; tick();
    });
  }
  renderToday(); renderNext(); renderAgenda(); tick();
  setInterval(tick, 1000);
  if (canvas) { if (reduce) drawFlag(0.4); else frame = requestAnimationFrame(loop); }

  // Scroll-animaties
  const els = document.querySelectorAll(".reveal:not(.in)");
  if ("IntersectionObserver" in window && !reduce) {
    const io = new IntersectionObserver((entries) => entries.forEach((e) => {
      if (e.isIntersecting) { e.target.classList.add("in"); io.unobserve(e.target); }
    }), { rootMargin: "0px 0px -8% 0px", threshold: 0.08 });
    els.forEach((el, i) => { el.style.transitionDelay = `${Math.min(i % 4, 3) * 70}ms`; io.observe(el); });
  } else els.forEach((el) => el.classList.add("in"));
})();
