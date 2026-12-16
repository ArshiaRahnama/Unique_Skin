/*!
 * Unique Skin — tiny i18n runtime (no dependencies)
 * Dictionaries come from /locales/<code>.json and are pushed by Lua in the
 * NUI "show" message: { locales = { en = {...}, fa = {...} }, order = {...},
 * lang = 'en', allowSwitch = true }.
 * A player's own choice is remembered in localStorage (if switching is allowed).
 * Author: Arshia Rahnama · arshiahub.ir
 */
(function () {
  var KEY = 'unique_skin_lang';
  var S = { langs: {}, order: [], lang: 'en', allow: true };

  function get(path, obj) {
    var p = path.split('.');
    for (var i = 0; i < p.length; i++) {
      if (obj == null) return undefined;
      obj = obj[p[i]];
    }
    return obj;
  }
  function cur() { return S.langs[S.lang] || S.langs.en || null; }
  function apply(code) {
    S.lang = code;
    var d = cur(), meta = (d && d.meta) || {};
    var root = document.documentElement;
    root.setAttribute('lang', meta.code || code);
    root.setAttribute('dir', meta.dir === 'rtl' ? 'rtl' : 'ltr');
  }

  window.UL = {
    t: function (path, vars) {
      var v = get(path, cur());
      if (v == null && S.langs.en) v = get(path, S.langs.en);
      if (v == null) return path;
      if (vars) v = String(v).replace(/\{(\w+)\}/g, function (m, k) { return vars[k] != null ? vars[k] : m; });
      return v;
    },
    label: function (name) {
      var v = get('labels.' + name, cur());
      return v == null ? undefined : v;
    },
    dir: function () { var d = cur(); return d && d.meta && d.meta.dir === 'rtl' ? 'rtl' : 'ltr'; },
    canSwitch: function () { return S.allow && S.order.length > 1; },
    current: function () { return S.lang; },
    nextCode: function () {
      var i = S.order.indexOf(S.lang);
      return S.order[(i + 1) % S.order.length];
    },
    nextShort: function () {
      var d = S.langs[this.nextCode()];
      return (d && d.meta && d.meta.short) || this.nextCode().toUpperCase();
    },
    set: function (code) {
      if (!S.langs[code]) return;
      apply(code);
      if (S.allow) { try { localStorage.setItem(KEY, code); } catch (e) {} }
    },
    next: function () { this.set(this.nextCode()); },
    boot: function (msg) {
      if (msg && msg.locales) {
        S.langs = msg.locales;
        S.order = (msg.order && msg.order.length ? msg.order : Object.keys(S.langs)).filter(function (c) { return S.langs[c]; });
      }
      S.allow = !(msg && msg.allowSwitch === false);
      var want = null;
      if (S.allow) { try { want = localStorage.getItem(KEY); } catch (e) {} }
      if (!want || !S.langs[want]) want = (msg && msg.lang) || 'en';
      if (!S.langs[want]) want = S.order[0] || 'en';
      apply(want);
    }
  };
  apply('en');
})();
