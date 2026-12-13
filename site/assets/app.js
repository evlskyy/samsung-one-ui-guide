(function () {
  "use strict";

  /* ---------- OS tabs (Linux / macOS / Windows) ---------- */
  var tabBtns = Array.prototype.slice.call(document.querySelectorAll(".tab-btn"));
  var panels = {};
  document.querySelectorAll(".tab-panel").forEach(function (p) {
    panels[p.getAttribute("data-os")] = p;
  });

  function selectOs(os) {
    tabBtns.forEach(function (b) {
      var active = b.getAttribute("data-os-target") === os;
      b.setAttribute("aria-selected", active ? "true" : "false");
      b.tabIndex = active ? 0 : -1;
    });
    Object.keys(panels).forEach(function (key) {
      panels[key].hidden = key !== os;
    });
    try { localStorage.setItem("a55-guide-os", os); } catch (e) { /* private mode */ }
  }

  tabBtns.forEach(function (btn, idx) {
    btn.addEventListener("click", function () {
      selectOs(btn.getAttribute("data-os-target"));
    });
    btn.addEventListener("keydown", function (ev) {
      if (ev.key !== "ArrowRight" && ev.key !== "ArrowLeft") return;
      ev.preventDefault();
      var dir = ev.key === "ArrowRight" ? 1 : -1;
      var next = tabBtns[(idx + dir + tabBtns.length) % tabBtns.length];
      next.focus();
      selectOs(next.getAttribute("data-os-target"));
    });
  });

  var savedOs = null;
  try { savedOs = localStorage.getItem("a55-guide-os"); } catch (e) { /* ignore */ }
  selectOs(panels[savedOs] ? savedOs : "linux");

  /* ---------- Copy buttons ---------- */
  var live = document.querySelector(".copied-live");
  function announce(msg) { if (live) live.textContent = msg; }

  document.querySelectorAll("[data-copy-target]").forEach(function (btn) {
    btn.addEventListener("click", function () {
      var id = btn.getAttribute("data-copy-target");
      var el = document.getElementById(id);
      if (!el) return;
      var text = el.innerText;
      function done() {
        btn.textContent = "Tersalin ✓";
        announce("Kode tersalin ke clipboard.");
        setTimeout(function () { btn.textContent = "Salin"; }, 1800);
      }
      if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(text).then(done, function () { fallbackCopy(text); done(); });
      } else {
        fallbackCopy(text);
        done();
      }
    });
  });

  function fallbackCopy(text) {
    var ta = document.createElement("textarea");
    ta.value = text;
    ta.style.position = "fixed";
    ta.style.opacity = "0";
    document.body.appendChild(ta);
    ta.select();
    try { document.execCommand("copy"); } catch (e) { /* clipboard API unavailable */ }
    document.body.removeChild(ta);
  }

  /* ---------- Preparation checklist + progress ---------- */
  var checks = Array.prototype.slice.call(document.querySelectorAll(".prep-check"));
  var bar = document.querySelector(".progress-bar");
  var label = document.querySelector(".progress-label");
  var STORAGE_KEY = "a55-guide-checklist-v1";

  function readSaved() {
    try { return JSON.parse(localStorage.getItem(STORAGE_KEY) || "{}"); }
    catch (e) { return {}; }
  }
  function save() {
    var state = {};
    checks.forEach(function (c, i) { state[i] = c.checked; });
    try { localStorage.setItem(STORAGE_KEY, JSON.stringify(state)); } catch (e) { /* ignore */ }
  }
  function refreshProgress() {
    var done = checks.filter(function (c) { return c.checked; }).length;
    var pct = checks.length ? Math.round((done / checks.length) * 100) : 0;
    if (bar) {
      bar.style.width = pct + "%";
      bar.parentElement.setAttribute("aria-valuenow", String(pct));
    }
    if (label) {
      label.textContent = done + " dari " + checks.length + " selesai (" + pct + "%)" +
        (pct === 100 ? " — siap lanjut ke backup." : "");
    }
  }

  var saved = readSaved();
  checks.forEach(function (c, i) {
    if (saved[i]) c.checked = true;
    c.addEventListener("change", function () { save(); refreshProgress(); });
  });
  refreshProgress();

  var resetBtn = document.getElementById("reset-checklist");
  if (resetBtn) {
    resetBtn.addEventListener("click", function () {
      checks.forEach(function (c) { c.checked = false; });
      save();
      refreshProgress();
      announce("Checklist direset.");
    });
  }

  /* ---------- Firmware checker (snapshot guidance, not a guarantee) ---------- */
  // CSC codes still on One UI 8 in the 2026-12-11 snapshot scrape.
  var CSC_LAGGING = { CHE: 1, CHL: 1, CHO: 1, CHT: 1, CHX: 1 };
  // CSC codes confirmed on One UI 9 in that snapshot (examples, not exhaustive).
  var CSC_ONEUI9 = { XID: 1, INS: 1, XXV: 1, THL: 1, SER: 1, CAU: 1 };

  /* ---------- Galaxy S9+ variant check (experimental track gate) ---------- */
  var S9_SUPPORTED = ["SM-G965F", "SM-G965F/DS", "SM-G965FD", "SM-G965N"];
  var S9_SNAPDRAGON_PREFIXES = ["SM-G965U", "SM-G965W", "SM-G9650"];
  var s9Form = document.getElementById("s9-checker");
  var s9Result = document.getElementById("s9-result");
  if (s9Form && s9Result) {
    s9Form.addEventListener("submit", function (ev) {
      ev.preventDefault();
      var model = (document.getElementById("s9-model").value || "").toUpperCase().replace(/\s+/g, "");
      var html = "";
      var isSnapdragon = S9_SNAPDRAGON_PREFIXES.some(function (p) { return model.indexOf(p) === 0; });
      if (S9_SUPPORTED.indexOf(model) !== -1) {
        html = '<div class="callout success"><span class="tag success">Kandidat Exynos star2lte</span>' +
          "<p>Model <strong>" + escapeHtml(model) + "</strong> masuk matriks kandidat eksperimental. " +
          "Statusnya tetap <strong>LANJUT-Riset</strong>, bukan “silakan flash”: jalankan " +
          "<code class=\"inline\">preflight-s9plus.sh</code>, selesaikan backup + EFS/modem dan " +
          "<code class=\"inline\">TEST-CHECKLIST.md</code>, lalu ikuti dokumen upstream terkini.</p></div>";
      } else if (isSnapdragon) {
        html = '<div class="callout danger"><span class="tag danger">STOP — varian Snapdragon</span>' +
          "<p>Model <strong>" + escapeHtml(model) + "</strong> adalah S9+ Snapdragon dan <strong>tidak didukung</strong> " +
          "track Exynos <code class=\"inline\">star2lte</code> ini. Jangan memasang build Exynos/TWRP untuk G965F ke model ini.</p></div>";
      } else {
        html = '<div class="callout warning"><span class="tag warning">Tidak terdaftar</span>' +
          "<p>Model <strong>" + escapeHtml(model || "(kosong)") + "</strong> tidak ada di matriks S9+ halaman ini " +
          "(kandidat: SM-G965F, SM-G965FD, SM-G965N). Periksa kembali nomor model di <em>Settings → About phone</em> " +
          "sebelum memutuskan apa pun.</p></div>";
      }
      s9Result.innerHTML = html;
      s9Result.scrollIntoView({ behavior: "smooth", block: "nearest" });
    });
  }

  var form = document.getElementById("fw-checker");
  var result = document.getElementById("fw-result");
  if (!form || !result) return;

  form.addEventListener("submit", function (ev) {
    ev.preventDefault();
    var model = (document.getElementById("fw-model").value || "").toUpperCase().replace(/\s+/g, "");
    var csc = (document.getElementById("fw-csc").value || "").toUpperCase();
    var current = document.getElementById("fw-current").value;

    var html = "";
    if (model.indexOf("A556E") === -1) {
      html = '<div class="callout danger"><span class="tag danger">Model tidak cocok</span>' +
        "<p>Input terbaca sebagai <strong>" + escapeHtml(model || "(kosong)") + "</strong>. Panduan ini khusus " +
        "<strong>SM-A556E/DS</strong>. Jangan flash firmware A556E ke varian A556B/A556S/A5560 — partisi modem dan " +
        "region-nya berbeda. Cek model di <em>Settings → About phone</em>.</p></div>";
    } else if (current === "9") {
      html = '<div class="callout success"><span class="tag success">Sudah One UI 9</span>' +
        "<p>Anda sudah di cabang One UI 9 (Android 17). Tugas berikutnya hanya patch keamanan rutin lewat " +
        "<em>Settings → Software update</em>. Tidak perlu tool apa pun.</p></div>";
    } else if (CSC_LAGGING[csc]) {
      html = '<div class="callout warning"><span class="tag warning">CSC masih tertinggal (snapshot Des 2026)</span>' +
        "<p>CSC <strong>" + csc + "</strong> pada snapshot 11 Des 2026 masih di build Android 16 " +
        "<code class=\"inline\">A556EXXSIDZI3</code>, sedangkan CSC lain sudah One UI 9. Dua pilihan aman: " +
        "<strong>(1)</strong> tunggu rilis resmi CSC Anda, atau <strong>(2)</strong> pertimbangkan firmware " +
        "resmi SM-A556E CSC lain secara manual — risikonya mengikuti Anda (fitur operator/VoLTE, wipe pada " +
        "opsi CSC biasa, bit bootloader tidak bisa turun). Jalur custom ROM tidak menyelesaikan masalah " +
        "se-awal ini.</p></div>";
    } else if (CSC_ONEUI9[csc]) {
      html = '<div class="callout success"><span class="tag success">One UI 9 resmi tersedia untuk CSC ini</span>' +
        "<p>Snapshot menunjukkan CSC <strong>" + csc + "</strong> sudah menerima One UI 9 " +
        "(build awal <code class=\"inline\">A556EXXUIEZJ1</code>). Jalur yang benar: backup terminal → " +
        "<em>Settings → Software update → Download and install</em>. Build keamanan terbaru di snapshot: " +
        "<code class=\"inline\">A556EXXSJEZK2</code>.</p></div>";
    } else {
      html = '<div class="callout info"><span class="tag info">Verifikasi manual dulu</span>' +
        "<p>CSC <strong>" + escapeHtml(csc || "(belum dipilih)") + "</strong> tidak ada di contoh snapshot halaman ini. " +
        "Buka <em>Settings → Software update → Download and install</em> di HP, lalu bandingkan build Anda dengan " +
        "tabel firmware SM-A556E terbaru. Jangan menebak firmware — model + CSC + bit bootloader harus cocok.</p></div>";
    }
    result.innerHTML = html;
    result.scrollIntoView({ behavior: "smooth", block: "nearest" });
  });

  function escapeHtml(s) {
    return String(s).replace(/[&<>"']/g, function (ch) {
      return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[ch];
    });
  }

  /* ---------- Active TOC link on scroll ---------- */
  var tocLinks = Array.prototype.slice.call(document.querySelectorAll(".toc a, .main-nav a"));
  var sections = tocLinks
    .map(function (a) { return document.querySelector(a.getAttribute("href")); })
    .filter(Boolean);

  if ("IntersectionObserver" in window && sections.length) {
    var obs = new IntersectionObserver(function (entries) {
      entries.forEach(function (entry) {
        if (!entry.isIntersecting) return;
        tocLinks.forEach(function (a) {
          a.classList.toggle("active", a.getAttribute("href") === "#" + entry.target.id);
        });
      });
    }, { rootMargin: "-30% 0px -60% 0px" });
    sections.forEach(function (s) { obs.observe(s); });
  }
})();
