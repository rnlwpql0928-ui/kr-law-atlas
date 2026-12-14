(function () {
  'use strict';

  const atlas = window.LawAtlas;
  const form = document.querySelector('form.finder');
  const input = document.querySelector('#find-q');
  const result = document.querySelector('#find-result');
  if (!form || !input || !result) return;
  result.setAttribute('aria-live', 'polite');
  let generation = 0;

  function el(tag, cls, text) {
    const node = document.createElement(tag);
    if (cls) node.className = cls;
    if (text !== undefined) node.textContent = text;
    return node;
  }

  function link(url, text) {
    const node = el('a', '', text);
    node.href = new URL(url, atlas.root).href;
    return node;
  }

  function missing(query, data) {
    result.textContent = '';
    result.appendChild(el('p', 'find-msg', '자료에 없음: ' + query));
    const list = el('ul');
    data.laws.forEach(function (law) {
      const item = el('li');
      item.appendChild(link('law/' + encodeURIComponent(law.key) + '.html', law.name));
      list.appendChild(item);
    });
    result.appendChild(list);
  }

  function failed(query, url, label) {
    result.textContent = '';
    const message = el('p', 'find-msg', '불러오지 못했어요 · ' + query + ' · ');
    message.appendChild(link(url, label));
    result.appendChild(message);
  }

  function showLaws(laws) {
    result.textContent = '';
    const list = el('ul');
    laws.forEach(function (law) {
      const item = el('li');
      const key = encodeURIComponent(law.key);
      item.appendChild(link('law/' + key + '.html', law.name));
      if (law.municipality) {
        item.appendChild(document.createTextNode(' '));
        item.appendChild(el('span', 'badge', law.municipality));
      }
      item.appendChild(document.createTextNode(' · '));
      item.appendChild(link('index.html#law=' + key, '지도에서 보기'));
      list.appendChild(item);
    });
    result.appendChild(list);
  }

  function officialHref(url) {
    return typeof url === 'string' && /^https:\/\/(?:www\.)?law\.go\.kr(?:\/|$)/.test(url) ? url : '';
  }

  function showOrdinances(items, query) {
    result.textContent = '';
    const limit = 50;
    const shown = items.slice(0, limit);
    result.appendChild(el('p', 'find-msg', '자치법규 ' + items.length + '건 · ' + query));
    const list = el('ul');
    shown.forEach(function (ordin) {
      const item = el('li');
      const safe = officialHref(ordin.href);
      if (safe) {
        const a = el('a', '', ordin.name);
        a.href = safe;
        a.rel = 'noopener noreferrer';
        item.appendChild(a);
      } else {
        item.appendChild(document.createTextNode(ordin.name));
      }
      if (ordin.municipality) {
        item.appendChild(document.createTextNode(' '));
        item.appendChild(el('span', 'badge', ordin.municipality));
      }
      const meta = ' · 조 ' + ordin.articles + ' · 검토 대기 후보 ' + ordin.faults + (ordin.ef_yd ? ' · 시행 ' + ordin.ef_yd : '');
      item.appendChild(el('span', 'muted', meta));
      item.appendChild(document.createTextNode(' · '));
      item.appendChild(link('index.html', '지도에서 보기'));
      list.appendChild(item);
    });
    if (items.length > limit) {
      list.appendChild(el('li', 'muted', '외 ' + (items.length - limit) + '건'));
    }
    result.appendChild(list);
  }

  function candidates(parsed, data) {
    const laws = data.laws.filter(function (law) { return law.articles.indexOf(parsed.article) !== -1; });
    if (!laws.length) return false;
    result.textContent = '';
    result.appendChild(el('p', '', '법령을 골라 주세요'));
    const list = el('ul', 'find-cands');
    laws.forEach(function (law) {
      const item = el('li');
      const button = el('button', 'btn btn--ghost', law.name + (law.municipality ? ' · ' + law.municipality : ''));
      button.type = 'button';
      button.addEventListener('click', function () {
        const parts = parsed.article.split('_');
        input.value = atlas.qualifiedName(law) + ' 제' + parts[0] + '조' + (parts[1] ? '의' + parts[1] : '') + parsed.suffix;
        search(input.value, Object.assign({}, parsed, { law: law }));
      });
      item.appendChild(button);
      list.appendChild(item);
    });
    result.appendChild(list);
    return true;
  }

  async function search(value, chosen) {
    const id = ++generation;
    const query = value.trim();
    const address = new URL(location.href);
    address.searchParams.set('q', query);
    history.replaceState(history.state, '', address.href);
    atlas.announce(result, '찾는 중');
    let data;
    try {
      data = await atlas.loadSearch();
    } catch (error) {
      if (id === generation) failed(query, 'index.html', '지도에서 보기');
      return;
    }
    if (id !== generation) return;

    const compact = query.replace(/\s+/g, '');
    if (/^\d{2,4}[가-힣]{1,3}\d+$/.test(compact)) {
      const found = data.cases.find(function (item) { return item.no === compact; });
      if (!found) { missing(query, data); return; }
      const main = await atlas.fetchFragment(found.href, 'main#main');
      if (id !== generation) return;
      if (!main) { failed(query, found.href, '판례 쪽으로'); return; }
      main.querySelectorAll('nav.crumbs, h1').forEach(function (node) { node.remove(); });
      result.textContent = '';
      result.appendChild(link(found.href, '판례 쪽으로'));
      result.appendChild(el('h2', '', found.no));
      while (main.firstChild) result.appendChild(main.firstChild);
      return;
    }

    const parsed = chosen || atlas.parseQuery(query, data);
    if (parsed && parsed.law && !parsed.article) {
      showLaws([parsed.law]);
      return;
    }
    if (parsed && parsed.law && parsed.article && parsed.law.articles.indexOf(parsed.article) !== -1) {
      const url = 'a/' + encodeURIComponent(parsed.law.key) + '/' + encodeURIComponent(parsed.article) + '.html';
      const article = await atlas.fetchFragment(url, 'article.art');
      if (id !== generation) return;
      const header = article && article.querySelector('header.art-head');
      const route = article && article.querySelector('section.sec[data-sec="route"]');
      if (!header || !route) { failed(query, url, '조 쪽으로'); return; }
      const present = atlas.hasPlace(article, parsed.anchor);
      result.textContent = '';
      if (!present) result.appendChild(el('p', 'find-msg', atlas.missingPlaceText()));
      result.appendChild(link(url + (present ? parsed.anchor : ''), '조 쪽으로'));
      result.appendChild(header);
      result.appendChild(route);
      return;
    }
    if (parsed && !parsed.law && parsed.article && candidates(parsed, data)) return;
    if (!parsed) {
      const laws = atlas.matchMunicipality(query, data);
      if (laws.length) { showLaws(laws); return; }
      const ordinances = atlas.matchOrdinances(query, data);
      if (ordinances.length) { showOrdinances(ordinances, query); return; }
    }
    if (parsed && !parsed.law) {
      const ordinances = atlas.matchOrdinances(query, data);
      if (ordinances.length) { showOrdinances(ordinances, query); return; }
    }
    missing(query, data);
  }

  form.addEventListener('submit', function (event) {
    event.preventDefault();
    search(input.value);
  });
  const query = new URL(location.href).searchParams.get('q');
  if (query !== null) {
    input.value = query;
    atlas.initial = search(query);
  }
}());
