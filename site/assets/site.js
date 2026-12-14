(function () {
  'use strict';

  const root = new URL('../', document.currentScript.src).href;
  const html = document.documentElement;
  let errors = 0;
  let tabSerial = 0;
  let searchPromise;
  html.dataset.jsErrors = '0';

  function countError() {
    html.dataset.jsErrors = String(++errors);
  }
  window.addEventListener('error', countError);
  window.addEventListener('unhandledrejection', countError);
  requestAnimationFrame(function () {
    requestAnimationFrame(function () {
      html.dataset.firstPaintMs = String(Math.round(performance.now()));
    });
  });

  function announce(el, text) {
    if (!el) return;
    if (!el.hasAttribute('aria-live')) el.setAttribute('aria-live', 'polite');
    el.textContent = text;
  }

  async function fetchFragment(url, selector) {
    try {
      const address = new URL(url, root);
      const response = await fetch(address.href);
      if (!response.ok) return null;
      const source = new DOMParser().parseFromString(await response.text(), 'text/html');
      const fragment = source.querySelector(selector);
      if (!fragment) return null;
      const base = response.url || address.href;
      const xlink = 'http://www.w3.org/1999/xlink';
      [fragment].concat(Array.from(fragment.querySelectorAll('*'))).forEach(function (el) {
        if (el.hasAttribute('href')) {
          el.setAttribute('href', new URL(el.getAttribute('href'), base).href);
        }
        if (el.hasAttributeNS(xlink, 'href')) {
          el.setAttributeNS(xlink, 'xlink:href', new URL(el.getAttributeNS(xlink, 'href'), base).href);
        } else if (el.hasAttribute('xlink:href')) {
          el.setAttribute('xlink:href', new URL(el.getAttribute('xlink:href'), base).href);
        }
      });
      return document.importNode(fragment, true);
    } catch (error) {
      return null;
    }
  }

  function makeTabs(container) {
    const article = container.matches('article.art') ? container : container.querySelector('article.art');
    if (!article || article.classList.contains('has-tabs')) return;
    const sections = Array.from(article.querySelectorAll('section.sec[data-sec]'))
      .filter(function (section) { return section.parentElement === article; });
    if (!sections.length) return;
    const serial = ++tabSerial;
    const tabs = document.createElement('div');
    tabs.className = 'tabs';
    tabs.setAttribute('role', 'tablist');
    tabs.setAttribute('aria-label', '조문 보기');
    article.insertBefore(tabs, sections[0]);
    article.classList.add('has-tabs');
    const wrappers = [];
    const buttons = sections.map(function (section, i) {
      const heading = section.querySelector('h2');
      const key = section.dataset.sec;
      const button = document.createElement('button');
      button.type = 'button';
      button.className = 'tab';
      button.id = 'atlas-tab-' + serial + '-' + i;
      button.setAttribute('role', 'tab');
      // 탭 이름은 그 섹션 제목 글 그대로 쓴다. JS가 새 숫자(항목 수)를 만들어 붙이면 JS를 켠 사람만 보는 사실이 생겨서 넣지 않는다(설계 §0-1).
      button.textContent = heading ? heading.textContent : key;
      if (!section.id) section.id = 'atlas-panel-' + serial + '-' + i;
      section.setAttribute('role', 'tabpanel');
      section.setAttribute('aria-labelledby', button.id);
      section.tabIndex = 0;
      button.setAttribute('aria-controls', section.id);
      // The section's author display rule can override the native hidden rule.
      // A plain wrapper keeps the inactive panel out of layout and focus order.
      const wrapper = document.createElement('div');
      article.insertBefore(wrapper, section);
      wrapper.appendChild(section);
      wrappers.push(wrapper);
      tabs.appendChild(button);
      button.addEventListener('click', function () { select(i, false); });
      button.addEventListener('keydown', function (event) {
        let next;
        switch (event.key) {
          case 'ArrowLeft': next = (i + buttons.length - 1) % buttons.length; break;
          case 'ArrowRight': next = (i + 1) % buttons.length; break;
          case 'Home': next = 0; break;
          case 'End': next = buttons.length - 1; break;
          default: return;
        }
        event.preventDefault();
        select(next, true);
      });
      return button;
    });

    function select(index, focus) {
      sections.forEach(function (section, i) {
        const active = i === index;
        section.hidden = !active;
        wrappers[i].hidden = !active;
        buttons[i].setAttribute('aria-selected', String(active));
        buttons[i].tabIndex = active ? 0 : -1;
      });
      if (focus) buttons[index].focus();
    }
    function fromHash() {
      const key = location.hash.slice(1);
      const index = sections.findIndex(function (section) { return section.dataset.sec === key; });
      select(index < 0 ? 0 : index, false);
    }
    fromHash();
    if (document.body.dataset.page === 'article' && article.isConnected) {
      window.addEventListener('hashchange', fromHash);
    }
  }

  function compact(text) {
    return String(text).replace(/\s+/g, '');
  }

  function loadSearch() {
    if (!searchPromise) {
      searchPromise = fetch(new URL('data/search.json', root).href).then(function (response) {
        if (!response.ok) throw new Error('search.json: ' + response.status);
        return response.json();
      }).catch(function (error) {
        searchPromise = null;
        throw error;
      });
    }
    return searchPromise;
  }

  function qualifiedName(law) {
    return law.municipality && !law.name.startsWith(law.municipality)
      ? law.municipality + ' ' + law.name : law.name;
  }

  function matchMunicipality(text, data) {
    const query = compact(text);
    if (!query) return [];
    return data.laws.filter(function (law) {
      if (!law.municipality) return false;
      const parts = law.municipality.trim().split(/\s+/);
      return parts.some(function (_, i) {
        return compact(parts.slice(i).join('')) === query;
      });
    });
  }

  function matchOrdinances(text, data) {
    const items = Array.isArray(data && data.ordinances) ? data.ordinances : [];
    const raw = compact(text);
    if (!raw || !items.length) return [];
    const stripped = raw.replace(/제?\d+조(?:의\d+)?(?:제?\d+항)?(?:제?\d+호)?$/, '');
    const query = stripped || raw;
    const scored = [];
    items.forEach(function (item) {
      const name = compact(item.name);
      const qualified = compact(qualifiedName(item));
      const muni = compact(item.municipality || '');
      const parts = (item.municipality || '').trim().split(/\s+/).filter(Boolean);
      const muniMatch = parts.some(function (_, i) {
        return compact(parts.slice(i).join('')) === query;
      });
      let rank = -1;
      if (name === query || qualified === query) rank = 0;
      else if (muniMatch || (muni && muni === query)) rank = 1;
      else if (name.indexOf(query) !== -1 || qualified.indexOf(query) !== -1) rank = 2;
      if (rank >= 0) scored.push({ rank: rank, item: item });
    });
    scored.sort(function (a, b) {
      return a.rank - b.rank || a.item.name.localeCompare(b.item.name, 'ko');
    });
    return scored.map(function (entry) { return entry.item; });
  }

  function parseQuery(text, data) {
    const query = compact(text);
    const names = [];
    data.laws.forEach(function (law) {
      const lawNames = [law.name].concat(law.aliases || []);
      const qualified = qualifiedName(law);
      if (qualified !== law.name) lawNames.push(qualified);
      lawNames.forEach(function (name) {
        const alias = compact(name);
        if (alias) names.push({ alias: alias, law: law });
      });
    });
    names.sort(function (a, b) { return b.alias.length - a.alias.length; });
    const match = names.find(function (entry) { return query.indexOf(entry.alias) === 0; });
    const rest = match ? query.slice(match.alias.length) : query;
    const law = match ? match.law : null;
    if (law && !rest) return { law: law, article: null, suffix: '', anchor: '' };
    const art = /^제?(\d+)조?(?:의(\d+))?/.exec(rest);
    if (!art) return null;
    const suffix = rest.slice(art[0].length);
    if (!/^(?:제?\d+항)?(?:제?\d+호)?$/.test(suffix)) return null;
    const article = art[1] + (art[2] ? '_' + art[2] : '');
    const para = /제?(\d+)항/.exec(suffix);
    const item = /제?(\d+)호/.exec(suffix);
    const anchor = para || item ? '#n-' + (para ? para[1] : '0') + (item ? '-' + item[1] : '') : '';
    return { law: law, article: article, suffix: suffix, anchor: anchor };
  }
  function hasPlace(article, anchor) {
    return !anchor || Array.from(article.querySelectorAll('[id]')).some(function (node) {
      return node.id === anchor.slice(1);
    });
  }
  function missingPlaceText() {
    return document.querySelector('.missing-place-note').textContent;
  }

  const atlas = window.LawAtlas = {
    root: root, fetchFragment: fetchFragment, makeTabs: makeTabs, announce: announce,
    loadSearch: loadSearch, parseQuery: parseQuery, qualifiedName: qualifiedName,
    matchMunicipality: matchMunicipality, matchOrdinances: matchOrdinances,
    hasPlace: hasPlace, missingPlaceText: missingPlaceText
  };
  if (document.body.dataset.page === 'article') {
    const article = document.querySelector('article.art');
    if (article) makeTabs(article);
  }
  document.addEventListener('DOMContentLoaded', function () {
    Promise.resolve(atlas.initial).then(function () { html.dataset.ready = '1'; });
  });
}());
