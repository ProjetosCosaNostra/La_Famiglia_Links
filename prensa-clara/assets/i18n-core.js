/* PRCL-I18N — keeps original Cloudflare Pages site, CSS, routes and Portuguese text.
   Security: local dictionaries only, no APIs, no network, no eval or innerHTML.
   Explicit user choice > browser locale > English fallback. */
(function () {
  "use strict";
  var LOCALES = ["pt-BR", "en-US", "es-ES"];
  var KEY = "prensaClara.locale";
  var rawPairs = Array.isArray(window.PRCL_TRANSLATIONS) ? window.PRCL_TRANSLATIONS : [];
  var dict = new Map();
  rawPairs.forEach(function (pair) {
    if (Array.isArray(pair) && pair.length === 3 && pair.every(function (x) { return typeof x === "string"; })) {
      if (!dict.has(pair[0])) {
        dict.set(pair[0], { "en-US": pair[1], "es-ES": pair[2] });
      }
    }
  });
  var textOrigins = new WeakMap();
  var attributeOrigins = new WeakMap();

  function normalize(locale) {
    if (!locale || typeof locale !== "string") { return null; }
    var lower = locale.toLowerCase();
    if (lower === "pt" || lower.indexOf("pt-") === 0) { return "pt-BR"; }
    if (lower === "en" || lower.indexOf("en-") === 0) { return "en-US"; }
    if (lower === "es" || lower.indexOf("es-") === 0) { return "es-ES"; }
    return null;
  }
  function readPreference() {
    try { return normalize(window.localStorage.getItem(KEY)); }
    catch (error) { return null; }
  }
  function savePreference(lang) {
    try { window.localStorage.setItem(KEY, lang); }
    catch (error) { /* file:// previews or privacy mode can deny storage */ }
  }
  function initialLocale() {
    var fromUrl = new URLSearchParams(window.location.search).get("lang");
    var routeLang = normalize(fromUrl);
    if (routeLang) { savePreference(routeLang); return routeLang; }
    var saved = readPreference();
    if (saved) { return saved; }
    var system = navigator.languages && navigator.languages.length ? navigator.languages : [navigator.language || ""];
    for (var i = 0; i < system.length; i += 1) {
      var value = normalize(system[i]);
      if (value) { return value; }
    }
    return "en-US";
  }
  function translation(original, lang) {
    if (lang === "pt-BR") { return original; }
    var entry = dict.get(original);
    return entry ? entry[lang] : original;
  }
  function translateTextNodes(lang) {
    var walker = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
    var nodes = [];
    var node;
    while ((node = walker.nextNode())) {
      if (node.parentElement && /^(SCRIPT|STYLE|NOSCRIPT|TEXTAREA)$/i.test(node.parentElement.tagName)) { continue; }
      if (node.textContent && node.textContent.trim()) { nodes.push(node); }
    }
    nodes.forEach(function (item) {
      if (!textOrigins.has(item)) { textOrigins.set(item, item.textContent); }
      var source = textOrigins.get(item);
      var match = /^(\s*)([\s\S]*?)(\s*)$/.exec(source);
      if (!match) { return; }
      var content = match[2];
      item.textContent = match[1] + translation(content, lang) + match[3];
    });
  }
  function translateAttributes(lang) {
    var elements = document.querySelectorAll("[aria-label], [alt], [title], meta[name='description'], meta[property^='og:']");
    elements.forEach(function (el) {
      if (!attributeOrigins.has(el)) {
        var original = {};
        ["aria-label","alt","title","content"].forEach(function (name) {
          if (el.hasAttribute(name)) { original[name] = el.getAttribute(name); }
        });
        attributeOrigins.set(el, original);
      }
      var fields = attributeOrigins.get(el);
      Object.keys(fields).forEach(function (name) {
        if (name === "content" && !el.matches("meta[name='description'], meta[property='og:title'], meta[property='og:description']")) { return; }
        el.setAttribute(name, translation(fields[name], lang));
      });
    });
  }
  function localizeInternalLinks(lang) {
    document.querySelectorAll("a[href]").forEach(function (link) {
      if (!link.dataset.originalHref) { link.dataset.originalHref = link.getAttribute("href"); }
      var source = link.dataset.originalHref;
      if (!source || source.charAt(0) === "#" || /^(mailto:|tel:|https?:|javascript:)/i.test(source)) { return; }
      try {
        var filePreview = window.location.protocol === "file:";
        var previewSource = source;
        if (filePreview) {
          if (source === "./" || source === "/") { previewSource = "index.html"; }
          else if (source === "suporte") { previewSource = "suporte.html"; }
          else if (source === "privacidade") { previewSource = "privacidade.html"; }
        }
        var dest = new URL(previewSource, document.baseURI);
        if (dest.origin !== window.location.origin) { return; }
        dest.searchParams.set("lang",lang);
        // Preserve original Cloudflare clean URLs; local preview opens HTML files.
        link.setAttribute("href",filePreview ? dest.href : dest.pathname + dest.search + dest.hash);
      } catch (error) { /* No unsupported URL rewriting */ }
    });
  }
  function hideRedundantEnglishSummary(lang) {
    var heading = document.getElementById("english");
    if (!heading) { return; }
    var hidden = lang !== "pt-BR";
    heading.hidden = hidden;
    var p = heading.nextElementSibling;
    for (var i = 0; i < 2 && p && p.tagName === "P"; i += 1) {
      p.hidden = hidden;
      p = p.nextElementSibling;
    }
  }
  /* A font fallback or a narrower browser viewport may change text metrics.
     Measure actual glyph width in all supported locales, preserving the original copy. */
  function fitLocalizedHero(lang) {
    var title = document.getElementById("hero-title");
    if (!title) { return; }
    title.style.removeProperty("font-size");
    if (LOCALES.indexOf(lang) < 0) { return; }
    var lines = title.querySelectorAll(":scope > .line");
    var room = title.clientWidth - 3;
    if (!lines.length || room <= 0) { return; }
    var fontSize = parseFloat(window.getComputedStyle(title).fontSize);
    for (var tries = 0; tries < 6; tries += 1) {
      var longest = 0;
      lines.forEach(function (line) {
        var range = document.createRange();
        range.selectNodeContents(line);
        longest = Math.max(longest, range.getBoundingClientRect().width);
      });
      if (longest <= room) { break; }
      fontSize = Math.max(22, fontSize * room / longest);
      title.style.fontSize = fontSize.toFixed(2) + "px";
    }
  }
  function setLanguage(lang, persist) {
    if (LOCALES.indexOf(lang) < 0) { lang = "en-US"; }
    if (persist) { savePreference(lang); }
    document.documentElement.lang = lang;
    document.documentElement.dataset.locale = lang;
    translateTextNodes(lang);
    var pageTitle = document.querySelector("head > title");
    if (pageTitle) {
      if (!textOrigins.has(pageTitle)) { textOrigins.set(pageTitle,pageTitle.textContent); }
      pageTitle.textContent = translation(textOrigins.get(pageTitle),lang);
    }
    translateAttributes(lang);
    hideRedundantEnglishSummary(lang);
    localizeInternalLinks(lang);
    fitLocalizedHero(lang);
    var selector = document.getElementById("prcl-locale");
    if (selector) { selector.value = lang; }
  }
  function createSelector() {
    var target = document.querySelector(".navigation .navinner");
    var is404 = !target;
    if (!target) { target = document.body; }
    var control = document.createElement("div");
    control.className = is404 ? "prcl-locale-control prcl-locale-floating" : "prcl-locale-control";
    var label = document.createElement("label");
    label.setAttribute("for", "prcl-locale");
    label.className = "prcl-locale-label";
    label.textContent = "Idioma / Language / Idioma";
    var select = document.createElement("select");
    select.id = "prcl-locale";
    select.setAttribute("aria-label", "Idioma / Language / Idioma");
    var options = [
      ["pt-BR","PT-BR"],["en-US","EN"],["es-ES","ES"]
    ];
    options.forEach(function (item) {
      var opt = document.createElement("option");
      opt.value = item[0];
      opt.textContent = item[1];
      select.appendChild(opt);
    });
    control.appendChild(label);
    control.appendChild(select);
    if (is404) { target.insertBefore(control,target.firstChild); }
    else {
      var nav = target.querySelector(".mobile-menu");
      if (nav) { target.insertBefore(control,nav); }
      else { target.appendChild(control); }
    }
    select.addEventListener("change",function () { setLanguage(select.value,true); });
  }
  // Make manual choices available even with scripts loaded from a local file.
  createSelector();
  setLanguage(initialLocale(),false);
  window.addEventListener("resize", function () {
    fitLocalizedHero(document.documentElement.dataset.locale || "pt-BR");
  });
}());
