"""Original industrial Prensa Clara site: anti-rebuild and PT/EN/ES checks.

Run: python -m unittest -v tests.test_prensa_clara_existing_site_i18n
No network, deployment, writes to approved files, installations or paid services.
"""
import hashlib
import html
import json
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1] / "prensa-clara"
PAGES = {
    "index.html": ("i18n-home.js", "05c30e32e9f3384c402c23d751f0e624e3901871"),
    "privacidade.html": ("i18n-privacy.js", "ada699fe9860945599eda31d3236deab3d9e162d"),
    "suporte.html": ("i18n-support.js", "79e45f9aa17f6adbbf2a442a8866c2120a0c391e"),
    "404.html": ("i18n-404.js", "9b49142de7ad3144919f0a5adeff320014f95050"),
}
CSS_ORIGINAL_BLOB = "f365790ae3a6c17e436d0ac65eb1b295d34ac46b"
HEADERS_ORIGINAL_BLOB = "a166a1585428bd1a76f0ea62ac436f0170f557fc"
SCRIPT_TAG = re.compile(
    r'<script defer src="(?:/?assets/i18n-(?:home|privacy|support|404))\.js">'
    r'</script><script defer src="/?assets/i18n-core\.js"></script>\n'
)
EXEMPT = {
    "PC", "PRENSA CLARA", "BLACKGOLD TOOLWORKS",
    "Prensa Clara", "BlackGold Toolworks",
    "Anthony Roberts / Unsplash", "300 PPI", "≥ 300 PPI",
    "10 / 11 · x64", "WINDOWS 10 / 11 · x64",
    "PNG / RGBA", "127.0.0.1", "Microsoft Edge WebView2 Runtime",
    "%LOCALAPPDATA%\\BlackGold\\ProvaDeEstampa\\pedidos.sqlite3",
    "projetoscosanostra@gmail.com", "© 2026 BlackGold Toolworks",
    "PRENSA CLARA / BLACKGOLD TOOLWORKS",
    "404", "MOD / 01", "MOD / 02", "MOD / 03", "MOD / 04", "MOD / 05", "MOD / 06",
    "01", "02", "03", "04", "▦", "◧", "↺", "▣", "≋", "◎", "☰", "↗", ".",
    "noindex", "index,follow", "website", "#10151c", "width=device-width, initial-scale=1", "width=device-width,initial-scale=1",
}
EXEMPT_PREFIX = ("https://", "http://", "main{", "MOD / ", "images.", "data:")
RELEVANT_ATTRS = re.compile(r'(?:alt|aria-label|title|content)="([^"]+)"')


def git_blob(text):
    data = text.encode("utf-8")
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def original_content(path):
    text = (ROOT / path).read_text(encoding="utf-8")
    clean, count = SCRIPT_TAG.subn("", text)
    if count != 1:
        raise AssertionError("Expected one additive script pair in " + path)
    return clean


def pairs(path):
    text = (ROOT / "assets" / path).read_text(encoding="utf-8")
    found = re.search(r"window\.PRCL_TRANSLATIONS\s*=\s*(\[[\s\S]*\]);\s*$", text)
    if not found:
        raise AssertionError("Dictionary is missing or malformed: " + path)
    return json.loads(found.group(1))


class PrensaClaraOriginalI18nTests(unittest.TestCase):
    def test_site_pages_preserve_approved_commercial_baseline_except_scripts(self):
        for page, (_, expected) in PAGES.items():
            with self.subTest(page=page):
                self.assertEqual(git_blob(original_content(page)), expected)

    def test_direct_store_purchase_ctas(self):
        url = "https://apps.microsoft.com/detail/9nd503fq7736"
        home = original_content("index.html")
        support = original_content("suporte.html")
        self.assertEqual(home.count('href="' + url + '"'), 3)
        hero = home.split('<section class="hero"', 1)[1].split("</section>", 1)[0]
        self.assertIn('class="button store-cta" href="' + url + '"', hero)
        self.assertLess(hero.index(url), hero.index('<p class="lead">'))
        self.assertIn('href="' + url + '"', support)
        for file in ("index.html", "suporte.html"):
            self.assertNotRegex(original_content(file), r"Microsoft Store em preparação|preparação para distribuição|preparação para publicação")
        translations = {row[0]: row for row in pairs("i18n-home.js")}
        self.assertEqual(translations["COMPRAR NA MICROSOFT STORE"][1:], ["BUY ON MICROSOFT STORE", "COMPRAR EN MICROSOFT STORE"])
        self.assertIn(".button.store-cta{min-height:66px", (ROOT / "assets/style.css").read_text(encoding="utf-8"))

    def test_original_css_theme_is_identical(self):
        source = (ROOT / "assets/style.css").read_text(encoding="utf-8")
        marker = "\n\n/* PRCL-I18N:"
        self.assertEqual(source.count(marker), 1)
        self.assertEqual(git_blob(source.split(marker)[0]), CSS_ORIGINAL_BLOB)
        self.assertIn(".prcl-locale-control", source)

    def test_csp_minimal_change_only(self):
        text = (ROOT / "_headers").read_text(encoding="utf-8")
        self.assertIn("script-src 'self'", text)
        self.assertNotIn("script-src 'unsafe-inline'", text)
        self.assertEqual(git_blob(text.replace("script-src 'self'","script-src 'none'")), HEADERS_ORIGINAL_BLOB)

    def test_all_original_site_pages_have_same_origin_i18n_scripts(self):
        for page, (dictionary, _) in PAGES.items():
            content = (ROOT / page).read_text(encoding="utf-8")
            with self.subTest(page=page):
                self.assertEqual(content.count("i18n-core.js"), 1)
                self.assertEqual(content.count(dictionary), 1)
                self.assertIn("assets/style.css", content)
                self.assertIn("Prensa Clara", content)

    def test_full_coverage_for_all_translatable_original_text(self):
        for page, (dictionary, _) in PAGES.items():
            source = original_content(page)
            table = {row[0]: row for row in pairs(dictionary)}
            texts = [html.unescape(s.strip()) for s in re.findall(r">([^<>]+)<", source)]
            attrs = [html.unescape(s.strip()) for s in RELEVANT_ATTRS.findall(source)]
            for token in sorted(set(texts + attrs)):
                with self.subTest(page=page, text=token[:65]):
                    if not token or token in EXEMPT or token.startswith(EXEMPT_PREFIX):
                        continue
                    self.assertIn(token, table, "Missing EN/ES translation")

    def test_unique_valid_pt_en_es_entries(self):
        for dictionary, _ in PAGES.values():
            with self.subTest(dictionary=dictionary):
                records = pairs(dictionary)
                keys = set()
                for row in records:
                    self.assertEqual(len(row), 3)
                    self.assertTrue(all(isinstance(s,str) and s.strip() for s in row))
                    self.assertNotIn(row[0], keys)
                    keys.add(row[0])

    def test_language_preference_navigation_and_fallback(self):
        core = (ROOT / "assets/i18n-core.js").read_text(encoding="utf-8")
        for required in (
            "navigator.languages", "localStorage.getItem", "localStorage.setItem",
            '"en-US"', '"pt-BR"', '"es-ES"', "URLSearchParams",
            'new URL(previewSource, document.baseURI)', 'document.documentElement.lang',
            'select.addEventListener("change"', "textOrigins",
            'window.location.protocol === "file:"'
        ):
            with self.subTest(required=required):
                self.assertIn(required, core)
        self.assertNotIn("eval(", core)
        self.assertNotRegex(core, r"\.\s*(?:innerHTML|outerHTML)\s*=")
        self.assertNotIn("fetch(", core)

    def test_existing_cloudflare_routes_support_contact_and_photos_preserved(self):
        home = original_content("index.html")
        privacy = original_content("privacidade.html")
        support = original_content("suporte.html")
        self.assertIn('href="suporte"',home)
        self.assertIn('href="privacidade"',home)
        self.assertIn("images.unsplash.com",home)
        self.assertIn("projetoscosanostra@gmail.com",privacy)
        self.assertIn("projetoscosanostra@gmail.com",support)
        self.assertIn("%LOCALAPPDATA%",privacy)
        self.assertIn("Microsoft Edge WebView2 Runtime",support)

    def test_all_three_locales_hero_prevent_word_splits(self):
        css = (ROOT / "assets/style.css").read_text(encoding="utf-8")
        core = (ROOT / "assets/i18n-core.js").read_text(encoding="utf-8")
        self.assertIn("/* PRCL-I18N-HERO-20261214:", css)
        for locale in ('pt-BR', 'en-US', 'es-ES'):
            self.assertIn(f'html[data-locale="{locale}"] .hero h1 > .line', css)
            self.assertIn(f'html[data-locale="{locale}"] .hero h1', css)
        self.assertIn("white-space:nowrap;", css)
        self.assertIn("overflow-wrap:normal;", css)
        self.assertIn("@media(max-width:930px)", css)
        self.assertIn("@media(max-width:600px)", css)
        self.assertIn("function fitLocalizedHero(lang)", core)
        self.assertIn("range.getBoundingClientRect().width", core)
        self.assertIn("fitLocalizedHero(lang);", core)
        self.assertIn('window.addEventListener("resize"', core)
        fit = core.split("function fitLocalizedHero(lang)", 1)[1].split("function setLanguage(", 1)[0]
        self.assertNotIn('lang === "pt-BR"', fit)
        self.assertIn('LOCALES.indexOf(lang) < 0', fit)
        self.assertIn(".hero-copy {min-width:0;}", css)
        self.assertIn("grid-template-columns:minmax(0,1.17fr) minmax(0,.83fr)", css)

    def test_hero_copy_is_idiomatic_and_shorter_in_en_and_es(self):
        home = {row[0]: row for row in pairs("i18n-home.js")}
        self.assertEqual(home["DA PROVA"][1:], ["FROM PROOF", "DE LA PRUEBA"])
        self.assertEqual(home["À"][1:], ["TO", "A LA"])
        self.assertEqual(home["PRODUÇÃO."][1:], ["PRODUCTION.", "PRODUCCIÓN."])
        self.assertEqual(home["SEM IMPROVISO."][1:], ["NO GUESSWORK.", "SIN IMPROVISAR."])
        # The original approved Portuguese remains authoritative and unchanged.
        self.assertIn('<span class="line">SEM IMPROVISO.</span>', original_content("index.html"))

    def test_404_page_and_stylesheet_still_work(self):
        content = (ROOT / "404.html").read_text(encoding="utf-8")
        self.assertIn('href="/assets/style.css"',content)
        self.assertIn('href="/"',content)
        self.assertTrue((ROOT / "assets/i18n-404.js").is_file())


if __name__ == "__main__":
    unittest.main()
