(function () {
  'use strict';

  const atlas = window.LawAtlas;
  const map = document.querySelector('.map');
  if (!map) return;
  const svg = map.querySelector('svg.map-lines');
  const cards = Array.from(map.querySelectorAll('details.card[data-law], div.card.card--stub[data-law]'))
    .sort(function (a, b) { return Number(a.dataset.law) - Number(b.dataset.law); });
  const ticks = Array.from(map.querySelectorAll('a.tick[data-i]'))
    .sort(function (a, b) { return Number(a.dataset.i) - Number(b.dataset.i); });
  const byLaw = new Map();
  const byKey = new Map();
  const byTick = new Map();
  const owner = new Map();
  const status = new Map();
  const statusTick = new Map();
  const cardTicks = new Map();
  const minimaps = new Map();
  const articleKeys = new Map();
  const kinds = [
    { bit: 2, cls: 'deleg', name: '위임' },
    { bit: 1, cls: 'ref', name: '참조' },
    { bit: 4, cls: 'notice', name: '고시 위임' },
    { bit: 8, cls: 'ext', name: '바깥 법령 참조' }
  ];
  const NS = 'http://www.w3.org/2000/svg';
  const OUTSIDE_LINE_LIMIT = 8;
  const MAX_AUTO_OPEN_GROUPS = 8;
  const autoOpenedGroups = new Set();
  let graph;
  let graphPromise;
  let graphFailed = false;
  let lawSelection = null;
  let articleSelection = null;
  let panel = null;
  let panelObserverTarget = null;
  let list = null;
  let strokes = [];
  let clipped = false;
  let frame = 0;
  let selectionEpoch = 0;

  function el(tag, cls, text) {
    const node = document.createElement(tag);
    if (cls) node.className = cls;
    if (text !== undefined) node.textContent = text;
    return node;
  }

  function keyFor(tick) {
    return new URL(tick.href).pathname.split('/').pop().replace(/\.html$/, '');
  }

  cards.forEach(function (card) {
    const id = Number(card.dataset.law);
    byLaw.set(id, card);
    if (card.id.indexOf('law-') === 0) byKey.set(card.id.slice(4), card);
    cardTicks.set(card, []);
    const mm = card.querySelector('.minimap');
    if (!mm) return;
    minimaps.set(card, mm);
    let line = card.querySelector('p.mm-status');
    if (!line) {
      line = el('p', 'mm-status');
      mm.parentNode.insertBefore(line, mm.nextSibling);
    }
    line.setAttribute('aria-live', 'polite');
    status.set(card, line);
  });
  ticks.forEach(function (tick) {
    const card = tick.closest('details.card[data-law]');
    if (!card) return;
    const items = cardTicks.get(card);
    tick.tabIndex = items.length ? -1 : 0;
    items.push(tick);
    const id = Number(tick.dataset.i);
    byTick.set(id, tick);
    owner.set(id, Number(card.dataset.law));
    articleKeys.set(tick, keyFor(tick));
  });

  function addTo(index, key, value) {
    if (!index.has(key)) index.set(key, []);
    index.get(key).push(value);
  }

  function indexGraph(data) {
    const incoming = new Map();
    const outgoing = new Map();
    const pairs = new Map();
    const articlePairs = new Map();
    function pair(from, to, target, bits, count, direction) {
      if (!pairs.has(from)) pairs.set(from, new Map());
      const neighbors = pairs.get(from);
      if (!neighbors.has(to)) neighbors.set(to, { law: to, total: 0, counts: [0, 0, 0, 0], directions: { in: [0, 0, 0, 0], out: [0, 0, 0, 0] }, ticks: new Set() });
      const info = neighbors.get(to);
      info.total += count;
      kinds.forEach(function (kind, i) {
        if (bits & kind.bit) {
          info.counts[i] += count;
          info.directions[direction][i] += count;
        }
      });
      if (target !== null) info.ticks.add(target);
    }
    data.links.forEach(function (row) {
      const from = row[0], toLaw = row[1], to = row[2], bits = row[3], count = row[4];
      const fromLaw = owner.get(from);
      if (fromLaw === undefined || !byLaw.has(toLaw)) return;
      const key = JSON.stringify([from, toLaw, to]);
      if (!articlePairs.has(key)) {
        articlePairs.set(key, { from: from, fromLaw: fromLaw, to: to, toLaw: toLaw, bits: 0, count: 0 });
      }
      const edge = articlePairs.get(key);
      edge.bits |= bits;
      edge.count += count;
      if (fromLaw !== toLaw) {
        pair(fromLaw, toLaw, to, bits, count, 'out');
        pair(toLaw, fromLaw, from, bits, count, 'in');
      }
    });
    articlePairs.forEach(function (edge) {
      addTo(outgoing, edge.from, edge);
      if (edge.to !== null) addTo(incoming, edge.to, edge);
    });
    data.laws.forEach(function (law, i) {
      if (byLaw.has(i)) byKey.set(law.key, byLaw.get(i));
    });
    return { laws: data.laws, incoming: incoming, outgoing: outgoing, pairs: pairs };
  }

  function loadGraph() {
    if (!graphPromise) {
      graphPromise = fetch(new URL('data/map.json', atlas.root).href).then(function (response) {
        if (!response.ok) throw new Error('map.json: ' + response.status);
        return response.json();
      }).then(function (data) {
        graph = indexGraph(data);
        graphFailed = false;
        return graph;
      }).catch(function (error) {
        graphPromise = null;
        graphFailed = true;
        throw error;
      });
    }
    return graphPromise;
  }

  function refresh() {
    render();
    if (graph) return Promise.resolve();
    return loadGraph().then(function () { render(); }, function () { render(); });
  }

  function cardFor(tick) {
    return byLaw.get(owner.get(Number(tick.dataset.i)));
  }

  function cardKey(card) {
    const id = Number(card.dataset.law);
    if (graph && graph.laws[id]) return graph.laws[id].key;
    return card.id.indexOf('law-') === 0 ? card.id.slice(4) : '';
  }

  function filterMunicipalities(col, val) {
    col.querySelectorAll('details.muni-group').forEach(function (group) {
      group.hidden = Boolean(val) && group.dataset.region !== val;
    });
  }

  function closeAutoOpenedGroups() {
    autoOpenedGroups.forEach(function (group) { group.open = false; });
    autoOpenedGroups.clear();
  }

  function openMuniGroup(group) {
    if (!group.open) {
      group.open = true;
      autoOpenedGroups.add(group);
    }
  }

  function revealCard(card) {
    const group = card.closest('details.muni-group');
    if (!group) return;
    const col = group.closest('section.col[data-col]');
    const select = col && col.querySelector('select.region-select[data-col-filter]');
    if (select && select.value && select.value !== group.dataset.region) {
      select.value = '';
      filterMunicipalities(col, select.value);
    }
    group.hidden = false;
    openMuniGroup(group);
  }

  function revealRelatedGroups(relatedCards) {
    const byCol = new Map();
    relatedCards.forEach(function (card) {
      const group = card.closest('details.muni-group');
      if (!group) return;
      const col = group.closest('section.col[data-col]');
      if (!col) return;
      if (!byCol.has(col)) byCol.set(col, new Set());
      byCol.get(col).add(group);
    });
    byCol.forEach(function (groups, col) {
      const select = col.querySelector('select.region-select[data-col-filter]');
      const activeRegion = select ? select.value : '';
      const groupList = Array.from(groups);
      let visible = activeRegion
        ? groupList.filter(function (g) { return g.dataset.region === activeRegion; })
        : groupList;
      if (activeRegion && visible.length === 0) {
        select.value = '';
        filterMunicipalities(col, '');
        visible = groupList;
      }
      visible.slice(0, MAX_AUTO_OPEN_GROUPS).forEach(function (group) {
        group.hidden = false;
        openMuniGroup(group);
      });
    });
  }

  function writeHash() {
    const address = new URL(location.href);
    if (articleSelection) {
      address.hash = 'a=' + encodeURIComponent(cardKey(cardFor(articleSelection))) + '/' +
        encodeURIComponent(articleKeys.get(articleSelection));
    } else if (lawSelection) {
      address.hash = 'law=' + encodeURIComponent(cardKey(lawSelection));
    } else {
      address.hash = '';
    }
    history.replaceState(history.state, '', address.href);
  }

  function kindIndex(bits) {
    return kinds.findIndex(function (kind) { return (bits & kind.bit) !== 0; });
  }

  function mostCommon(info) {
    let index = 0;
    info.counts.forEach(function (count, i) {
      if (count > info.counts[index]) index = i;
    });
    return kinds[index];
  }

  function head(card) {
    return card.querySelector('summary.card-sum') || card;
  }

  function addLinks(card, neighbors) {
    if (!neighbors.length || !status.has(card)) return;
    list = el('ul', 'links-list');
    list.setAttribute('aria-label', '이어진 법령');
    neighbors.forEach(function (info) {
      const law = graph.laws[info.law];
      const item = el('li');
      if (law.stub) {
        item.appendChild(el('span', '', law.name));
        item.appendChild(el('span', 'badge badge--stub', '자료 없음'));
      } else {
        const link = el('a', '', law.name);
        link.href = new URL('law/' + encodeURIComponent(law.key) + '.html', atlas.root).href;
        item.appendChild(link);
      }
      ['in', 'out'].forEach(function (direction) {
        const counts = info.directions[direction];
        if (!counts.some(function (n) { return n > 0; })) return;
        const group = el('span', 'link-direction');
        group.appendChild(el('span', '', direction === 'in' ? '들어옴' : '나감'));
        counts.map(function (count, i) { return { count: count, kind: kinds[i] }; })
          .filter(function (entry) { return entry.count > 0; })
          .sort(function (a, b) { return b.count - a.count; })
          .forEach(function (entry) {
            // 법령 쪽 「이어진 법령」 표와 같은 이름·숫자만 쓴다(JS가 새 사실을 만들지 않음, 설계 §0-1).
            const text = entry.kind.name + ' ' + entry.count.toLocaleString('ko-KR');
            group.appendChild(el('span', law.stub ? '' : 'badge', text));
          });
        item.appendChild(group);
      });
      list.appendChild(item);
    });
    const outside = neighbors.filter(function (info) {
      const target = byLaw.get(info.law);
      const col = target && target.closest('section.col[data-col]');
      return col && col.dataset.col === 'outside';
    }).length;
    if (outside > OUTSIDE_LINE_LIMIT) {
      list.appendChild(el('li', 'muted', '아직 싣지 않은 법령은 받은 선이 많은 ' + OUTSIDE_LINE_LIMIT + '곳만 선을 그림 · 모두는 이 목록과 법령 쪽 표에'));
    }
    const line = status.get(card);
    line.parentNode.insertBefore(list, line.nextSibling);
  }

  function renderStatus(card) {
    const line = status.get(card);
    if (!line) return;
    const tick = statusTick.get(card);
    const messages = [];
    if (tick) messages.push(tick.getAttribute('aria-label') || tick.title);
    if (articleSelection && card === cardFor(articleSelection) && clipped) {
      messages.push('선 80개만 그림 · 나머지는 이어진 곳 탭');
    }
    if (graphFailed && card === lawSelection) messages.push('연결 자료를 불러오지 못했어요');
    const text = messages.join(' · ');
    if (line.textContent !== text) atlas.announce(line, text);
  }

  function showStatus(tick) {
    const card = cardFor(tick);
    statusTick.set(card, tick);
    renderStatus(card);
  }

  function render() {
    if (list) { list.remove(); list = null; }
    closeAutoOpenedGroups();
    strokes = [];
    clipped = false;
    const selectedCard = articleSelection ? cardFor(articleSelection) : lawSelection;
    if (selectedCard) revealCard(selectedCard);
    const related = new Set();
    const hits = new Set();
    let neighbors = [];
    if (selectedCard && graph) {
      const lawId = Number(selectedCard.dataset.law);
      if (articleSelection) {
        const id = Number(articleSelection.dataset.i);
        const edges = (graph.outgoing.get(id) || []).map(function (edge) {
          return { law: edge.toLaw, tick: edge.to, bits: edge.bits, count: edge.count };
        }).concat((graph.incoming.get(id) || []).map(function (edge) {
          return { law: edge.fromLaw, tick: edge.from, bits: edge.bits, count: edge.count };
        }));
        edges.forEach(function (edge) {
          const card = byLaw.get(edge.law);
          if (!card) return;
          related.add(card);
          if (edge.tick !== null && byTick.has(edge.tick)) {
            hits.add(byTick.get(edge.tick));
            if (card.tagName === 'DETAILS') card.open = true;
          }
        });
        revealRelatedGroups(related);
        edges.sort(function (a, b) {
          return kindIndex(a.bits) - kindIndex(b.bits) || b.count - a.count;
        });
        clipped = edges.length > 80;
        edges.slice(0, 80).forEach(function (edge) {
          const kind = kinds[kindIndex(edge.bits)];
          const card = byLaw.get(edge.law);
          const target = edge.tick === null ? card : byTick.get(edge.tick);
          if (kind && target) strokes.push({
            from: articleSelection, to: target, kind: kind, stub: edge.tick === null,
            same: card === selectedCard
          });
        });
      } else {
        const adjacent = graph.pairs.get(lawId);
        neighbors = adjacent ? Array.from(adjacent.values()) : [];
        neighbors.sort(function (a, b) { return b.total - a.total || a.law - b.law; });
        // 바깥 법령 열의 카드는 많아서(수십 곳) 선은 받은 선이 많은 8곳까지만 긋고, 나머지는 강조와 목록 글로만 보인다.
        let outsideDrawn = 0;
        neighbors.forEach(function (info) {
          const card = byLaw.get(info.law);
          if (!card) return;
          related.add(card);
          info.ticks.forEach(function (id) { if (byTick.has(id)) hits.add(byTick.get(id)); });
          const col = card.closest('section.col[data-col]');
          if (col && col.dataset.col === 'outside') {
            if (outsideDrawn >= OUTSIDE_LINE_LIMIT) return;
            outsideDrawn++;
          }
          strokes.push({
            from: head(selectedCard), to: head(card), kind: mostCommon(info),
            weight: Math.min(4, 1 + Math.log10(info.total))
          });
        });
        revealRelatedGroups(related);
      }
    }
    const relatedGroups = new Set();
    related.forEach(function (card) {
      const g = card.closest('details.muni-group');
      if (g) relatedGroups.add(g);
    });
    map.querySelectorAll('details.muni-group').forEach(function (group) {
      group.classList.toggle('is-hit', relatedGroups.has(group));
    });
    cards.forEach(function (card) {
      card.classList.toggle('is-sel', card === selectedCard);
      card.classList.toggle('is-hit', card !== selectedCard && related.has(card));
      card.classList.toggle('is-dim', !!selectedCard && card !== selectedCard && !related.has(card));
      const mm = minimaps.get(card);
      if (mm) mm.classList.toggle('is-dim', !!selectedCard && (!!articleSelection || card !== selectedCard));
    });
    ticks.forEach(function (tick) {
      tick.classList.toggle('is-sel', tick === articleSelection);
      tick.classList.toggle('is-hit', tick !== articleSelection && hits.has(tick));
    });
    if (selectedCard && !articleSelection) {
      addLinks(selectedCard, neighbors);
    }
    status.forEach(function (line, card) { renderStatus(card); });
    scheduleDraw();
  }

  function isRightOf(node, other) {
    if (!node.getClientRects().length || !other.getClientRects().length) return true;
    const a = node.getBoundingClientRect();
    const b = other.getBoundingClientRect();
    return a.left + a.width / 2 >= b.left + b.width / 2;
  }

  function scheduleDraw() {
    if (!frame) frame = requestAnimationFrame(function () { frame = 0; draw(); });
  }

  function draw() {
    if (!svg) return;
    svg.textContent = '';
    // CSS의 100% 대신 스크롤 가능한 전체 좌표계를 사용한다.
    svg.style.width = '0px';
    svg.style.height = '0px';
    const width = map.scrollWidth;
    const height = map.scrollHeight;
    svg.style.width = width + 'px';
    svg.style.height = height + 'px';
    const bounds = map.getBoundingClientRect();
    function point(node, side) {
      const group = node.closest('details.muni-group');
      if (group && (group.hidden || !group.open)) return null;
      if (!node.getClientRects().length) return null;
      const r = node.getBoundingClientRect();
      const x = side === 'left' ? r.left : side === 'right' ? r.right : r.left + r.width / 2;
      const y = side === 'top' ? r.top : r.top + r.height / 2;
      return { x: x - bounds.left - map.clientLeft + map.scrollLeft, y: y - bounds.top - map.clientTop + map.scrollTop };
    }
    // 이웃하지 않은 열로 가는 선은 가운데 열의 카드를 덮지 않도록 열 머리 바로 밑 「버스 길」로 넘어간다(노선도 §3-8과 같은 규칙).
    const columns = Array.from(map.querySelectorAll('section.col[data-col]'));
    const firstHead = columns.length ? columns[0].querySelector('.col-head') : null;
    const busTop = firstHead ? point(firstHead, 'center') : null;
    const busBase = busTop ? busTop.y + firstHead.getBoundingClientRect().height / 2 + 4 : 0;
    function columnIndex(node) { return columns.indexOf(node.closest('section.col[data-col]')); }
    function gapX(col, right) {
      const r = col.getBoundingClientRect();
      const x = right ? r.right : r.left;
      return x - bounds.left - map.clientLeft + map.scrollLeft + (right ? 1 : -1) * Math.max(4, (parseFloat(getComputedStyle(map).columnGap) || 16) / 2);
    }
    let lane = 0;
    strokes.forEach(function (stroke) {
      const bundle = stroke.weight !== undefined;
      // 카드 머리끼리(묶음 선)와 자료 없는 카드로 가는 선은 서로 마주 보는 가장자리에서 잇는다.
      const toRight = isRightOf(stroke.to, stroke.from);
      const a = point(stroke.from, bundle ? (toRight ? 'right' : 'left') : 'top');
      const b = point(stroke.to, bundle || stroke.stub ? (toRight ? 'left' : 'right') : 'top');
      if (!a || !b) return;
      const path = document.createElementNS(NS, 'path');
      let d;
      const middle = (a.x + b.x) / 2;
      const ia = columnIndex(stroke.from);
      const ib = columnIndex(stroke.to);
      if (stroke.same && !bundle) {
        const rise = Math.max(Math.abs(a.x - b.x), Math.abs(a.y - b.y)) / 2;
        d = 'M ' + a.x + ' ' + a.y + ' Q ' + middle + ' ' + Math.max(0, Math.min(a.y, b.y) - rise) + ' ' + b.x + ' ' + b.y;
      } else if (busTop && ia >= 0 && ib >= 0 && Math.abs(ia - ib) > 1) {
        const y = busBase + (lane++ % 4) * 3;
        const x1 = gapX(columns[ia], toRight);
        const x2 = gapX(columns[ib], !toRight);
        d = 'M ' + a.x + ' ' + a.y + ' H ' + x1 + ' V ' + y + ' H ' + x2 + ' V ' + b.y + ' H ' + b.x;
      } else {
        d = 'M ' + a.x + ' ' + a.y + ' C ' + middle + ' ' + a.y + ' ' +
          middle + ' ' + b.y + ' ' + b.x + ' ' + b.y;
      }
      path.setAttribute('d', d);
      path.setAttribute('class', 'ln ' + (bundle ? 'ln--bundle ' : '') + 'ln--' + stroke.kind.cls);
      if (bundle) path.style.setProperty('--w', String(stroke.weight));
      svg.appendChild(path);
    });
  }

  const observer = typeof ResizeObserver === 'function' ? new ResizeObserver(scheduleDraw) : null;
  if (observer) {
    map.querySelectorAll('section.col[data-col]').forEach(function (col) { observer.observe(col); });
  }
  window.addEventListener('resize', scheduleDraw);
  map.addEventListener('transitionend', scheduleDraw);
  cards.forEach(function (card) { card.addEventListener('toggle', scheduleDraw); });
  map.querySelectorAll('details.muni-group').forEach(function (group) {
    group.addEventListener('toggle', scheduleDraw);
    const sum = group.querySelector('summary.muni-sum');
    if (sum) sum.addEventListener('click', function () { autoOpenedGroups.delete(group); });
  });
  map.querySelectorAll('select.region-select[data-col-filter]').forEach(function (select) {
    const col = select.closest('section.col[data-col]');
    if (!col || col.dataset.col !== select.dataset.colFilter) return;
    select.addEventListener('change', function () {
      filterMunicipalities(col, select.value);
      const selected = articleSelection ? cardFor(articleSelection) : lawSelection;
      const group = selected && selected.closest('details.muni-group');
      if (group && group.hidden) {
        selectionEpoch++;
        closePanel(false);
        articleSelection = null;
        lawSelection = null;
        writeHash();
        render();
      }
      scheduleDraw();
    });
  });

  function closePanel(focus) {
    if (!panel) return;
    const current = panel;
    panel = null;
    if (observer) {
      observer.unobserve(current.body);
      if (panelObserverTarget) observer.unobserve(panelObserverTarget);
      panelObserverTarget = null;
    }
    current.node.remove();
    if (current.col) current.col.classList.remove('is-wide');
    if (focus && current.tick.isConnected) current.tick.focus();
    scheduleDraw();
  }

  async function openPanel(tick) {
    closePanel(false);
    const card = cardFor(tick);
    const line = status.get(card);
    if (!line) return;
    const col = card.closest('section.col[data-col]');
    const node = el('div', 'panel is-open');
    const header = el('div', 'panel-head');
    const label = (tick.getAttribute('aria-label') || tick.title).split(' · ')[0];
    header.appendChild(el('strong', '', label));
    const link = el('a', '', '조 쪽으로');
    link.href = tick.href;
    header.appendChild(link);
    const close = el('button', 'btn btn--ghost btn--sm', '닫기');
    close.type = 'button';
    close.addEventListener('click', function () { closePanel(true); });
    header.appendChild(close);
    const body = el('div', 'panel-body', '불러오는 중');
    body.setAttribute('aria-busy', 'true');
    node.appendChild(header);
    node.appendChild(body);
    const row = tick.closest('.mm-row');
    row.parentNode.insertBefore(node, row.nextSibling);
    if (col) col.classList.add('is-wide');
    const current = { node: node, body: body, tick: tick, col: col };
    panel = current;
    if (observer) observer.observe(body);
    scheduleDraw();
    header.scrollIntoView({ block: 'nearest', inline: 'nearest' });
    const article = await atlas.fetchFragment(tick.href, 'article.art');
    if (panel !== current) return null;
    body.textContent = '';
    body.removeAttribute('aria-busy');
    if (article) {
      body.appendChild(article);
      atlas.makeTabs(article);
      if (observer) {
        panelObserverTarget = article;
        observer.observe(article);
      }
    } else {
      body.appendChild(document.createTextNode('불러오지 못했어요 · '));
      const fallback = el('a', '', '조 쪽으로');
      fallback.href = tick.href;
      body.appendChild(fallback);
    }
    scheduleDraw();
    return article;
  }

  function selectLaw(card, reveal) {
    selectionEpoch++;
    closePanel(false);
    articleSelection = null;
    lawSelection = card;
    revealCard(card);
    if (card.tagName === 'DETAILS') card.open = true;
    writeHash();
    const work = refresh();
    if (reveal) head(card).scrollIntoView({ behavior: 'auto', block: 'nearest', inline: 'nearest' });
    return work;
  }

  function selectArticle(tick, reveal) {
    selectionEpoch++;
    const card = cardFor(tick);
    revealCard(card);
    card.open = true;
    lawSelection = card;
    articleSelection = tick;
    statusTick.set(card, tick);
    writeHash();
    const links = refresh();
    if (reveal) tick.scrollIntoView({ behavior: 'auto', block: 'nearest', inline: 'nearest' });
    const content = openPanel(tick);
    return Promise.all([links, content]);
  }

  function escapeSelection() {
    if (panel) { selectionEpoch++; closePanel(true); return true; }
    if (!articleSelection && !lawSelection) {
      return false;
    }
    articleSelection = null;
    lawSelection = null;
    selectionEpoch++;
    writeHash();
    render();
    return true;
  }

  cards.forEach(function (card) {
    const summary = card.querySelector('summary.card-sum');
    if (!summary) return;
    summary.addEventListener('click', function (event) {
      if (event.defaultPrevented) return;
      event.preventDefault();
      if (card.open) {
        card.open = false;
        if (lawSelection === card) {
          selectionEpoch++;
          closePanel(false);
          articleSelection = null;
          lawSelection = null;
          writeHash();
          render();
        }
      } else {
        selectLaw(card, false);
      }
    });
  });

  function moveFocus(tick, target) {
    tick.tabIndex = -1;
    target.tabIndex = 0;
    target.focus();
  }

  ticks.forEach(function (tick) {
    tick.addEventListener('click', function (event) {
      if (event.defaultPrevented || event.button !== 0 || event.ctrlKey || event.metaKey || event.shiftKey || event.altKey) return;
      event.preventDefault();
      selectArticle(tick, false);
    });
    tick.addEventListener('focus', function () {
      cardTicks.get(cardFor(tick)).forEach(function (item) { item.tabIndex = item === tick ? 0 : -1; });
      showStatus(tick);
    });
    tick.addEventListener('mouseenter', function () { showStatus(tick); });
    tick.addEventListener('keydown', function (event) {
      const card = cardFor(tick);
      const items = cardTicks.get(card);
      const i = items.indexOf(tick);
      const perRow = Number(getComputedStyle(minimaps.get(card)).getPropertyValue('--mm-per-row')) || 50;
      let next;
      switch (event.key) {
        case 'ArrowLeft': next = i - 1; break;
        case 'ArrowRight': next = i + 1; break;
        case 'ArrowUp': next = i - perRow; break;
        case 'ArrowDown': next = i + perRow; break;
        case 'Home': next = 0; break;
        case 'End': next = items.length - 1; break;
        case 'Enter':
        case ' ':
          if (event.ctrlKey || event.metaKey || event.altKey || event.shiftKey) return;
          event.preventDefault();
          selectArticle(tick, false);
          return;
        default: return;
      }
      event.preventDefault();
      moveFocus(tick, items[Math.max(0, Math.min(items.length - 1, next))]);
    });
  });
  document.addEventListener('keydown', function (event) {
    if (event.key === 'Escape' && !event.defaultPrevented && escapeSelection()) event.preventDefault();
  });

  function findTick(card, key) {
    return (cardTicks.get(card) || []).find(function (tick) { return articleKeys.get(tick) === key; });
  }

  const form = document.querySelector('form.map-find');
  const input = document.querySelector('#map-q');
  if (form && input) {
    const message = el('p', 'map-find-msg');
    message.setAttribute('aria-live', 'polite');
    form.parentNode.insertBefore(message, form.nextSibling);
    let searchVersion = 0;
    form.addEventListener('submit', async function (event) {
      event.preventDefault();
      const version = ++searchVersion;
      const epoch = selectionEpoch;
      const query = input.value.trim();
      atlas.announce(message, '');
      try {
        const data = await atlas.loadSearch();
        if (version !== searchVersion || epoch !== selectionEpoch) return;
        const parsed = atlas.parseQuery(query, data);
        if (parsed && parsed.law) {
          const card = byKey.get(parsed.law.key);
          if (card && !parsed.article) { await selectLaw(card, true); return; }
          const tick = card && findTick(card, parsed.article);
          if (tick) {
            const work = selectArticle(tick, true);
            const selected = selectionEpoch;
            const results = await work;
            if (version === searchVersion && selected === selectionEpoch && results[1] && !atlas.hasPlace(results[1], parsed.anchor)) {
              atlas.announce(message, atlas.missingPlaceText());
            }
            return;
          }
        }
        if (!parsed) {
          const laws = atlas.matchMunicipality(query, data);
          if (laws.length) {
            const card = byKey.get(laws[0].key);
            if (card) { await selectLaw(card, true); return; }
          }
          const ordinances = atlas.matchOrdinances(query, data);
          if (ordinances.length) {
            const group = map.querySelector('details.muni-group[data-lg="' + CSS.escape(ordinances[0].lg_code) + '"]');
            if (group) {
              const col = group.closest('section.col[data-col]');
              const sel = col && col.querySelector('select.region-select[data-col-filter]');
              if (sel && sel.value && sel.value !== group.dataset.region) {
                sel.value = '';
                filterMunicipalities(col, '');
              }
              group.hidden = false;
              group.open = true;
              group.scrollIntoView({ behavior: 'auto', block: 'nearest', inline: 'nearest' });
              atlas.announce(message, ordinances[0].municipality + ' · 자치법규 ' + ordinances.length + '건');
              return;
            }
          }
        }
        atlas.announce(message, '지도에 없음: ' + query);
      } catch (error) {
        if (version === searchVersion && epoch === selectionEpoch) atlas.announce(message, '지도 찾기 자료를 불러오지 못했어요 · ' + query);
      }
    });
  }

  async function restore() {
    if (selectionEpoch !== 0) return;
    const hash = location.hash.slice(1);
    if (!hash) return;
    try {
      if (hash.indexOf('a=') === 0) {
        const parts = hash.slice(2).split('/').map(decodeURIComponent);
        const card = byKey.get(parts[0]);
        const tick = parts.length === 2 && card && findTick(card, parts[1]);
        if (tick) await selectArticle(tick, true);
      } else if (hash.indexOf('law=') === 0) {
        const key = decodeURIComponent(hash.slice(4));
        if (!byKey.has(key)) await loadGraph();
        if (selectionEpoch !== 0) return;
        const card = byKey.get(key);
        if (card) await selectLaw(card, true);
      }
    } catch (error) {
      // A malformed hash or unavailable index must not disable the static map.
    }
  }

  const painted = new Promise(function (resolve) {
    requestAnimationFrame(function () { requestAnimationFrame(resolve); });
  });
  painted.then(function () {
    const idle = function () { loadGraph().catch(function () {}); };
    if (typeof requestIdleCallback === 'function') requestIdleCallback(idle);
    else setTimeout(idle, 0);
  });
  atlas.initial = location.hash ? painted.then(restore) : Promise.resolve();
}());
