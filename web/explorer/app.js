/* 법령 지도 — 검토 대기 건 화면. 빌드 없음, 외부 자원 없음.
   자료: window.LAW_SUMMARY (data/summary.js), window.LAW_FAULTS (data/faults.js).
   자료에서 온 글은 모두 textContent·createTextNode로 넣는다(HTML 주입 없음).
   처음 그리기는 요약과 접힌 법령 줄만, 법령을 펼칠 때 그 법령 건만 그린다. */
(function () {
  'use strict';

  var FAMILIES = ['reference', 'numbering', 'wording', 'logic', 'outdated'];
  var FAMILY_LABEL = { reference: '참조', numbering: '번호', wording: '문구', logic: '논리', outdated: '낡음' };
  var KINDS = ['danglingRef', 'refToInactive', 'wrongLevel', 'delegationGap', 'basisGap',
    'duplicateDesignation', 'designationGap', 'figureSlip', 'missingList', 'expired', 'staleName'];
  var KIND_LABEL = {
    danglingRef: '없는 자리 가리킴 후보', refToInactive: '삭제된 자리 가리킴 후보', wrongLevel: '단계 말 다름 후보',
    delegationGap: '위임 받는 자리 없음 후보', basisGap: '위임 근거 위계 불일치 후보',
    duplicateDesignation: '같은 번호 둘 후보', designationGap: '건너뛴 번호 후보',
    figureSlip: '숫자와 풀어 쓴 말 다름 후보', missingList: '각 호 예고 뒤 호 없음 후보',
    expired: '지난 날짜 기한 후보', staleName: '옛 기관·법령 이름 후보'
  };
  var KIND_FAMILY = {
    danglingRef: 'reference', refToInactive: 'reference', wrongLevel: 'reference', delegationGap: 'reference',
    basisGap: 'reference', duplicateDesignation: 'numbering', designationGap: 'numbering',
    figureSlip: 'wording', missingList: 'wording', expired: 'outdated', staleName: 'outdated'
  };
  var METHODS = ['proof', 'machine'];
  var METHOD_LABEL = { proof: '증명', machine: '기계' };
  var LEVELS = ['헌법', '법률', '대통령령', '총리령', '부령'];
  var LAW_PAGE = 50;
  var ITEM_PAGE = 50;
  var SVGNS = 'http://www.w3.org/2000/svg';
  var NOT_BUILT = '이번 실행에서 만들지 않음';

  // ---------- 작은 도구 ----------
  function has(o, k) { return o != null && Object.prototype.hasOwnProperty.call(o, k); }
  function str(v) { return v == null ? '' : String(v); }
  function num(v) { return typeof v === 'number' && isFinite(v) && v > 0 ? v : 0; }
  function fmt(v) { return typeof v === 'number' && isFinite(v) ? v.toLocaleString('ko-KR') : '—'; }
  function label(map, key) {
    if (key == null || key === '') return '—';
    return has(map, key) ? map[key] : String(key);
  }
  function $(id) { return document.getElementById(id); }
  function el(tag, cls, text) {
    var e = document.createElement(tag);
    if (cls) e.className = cls;
    if (text != null) e.textContent = text;
    return e;
  }
  function sv(tag, attrs, text) {
    var e = document.createElementNS(SVGNS, tag);
    if (attrs) for (var k in attrs) if (has(attrs, k)) e.setAttribute(k, String(attrs[k]));
    if (text != null) e.textContent = text;
    return e;
  }
  function setText(id, text) { var e = $(id); if (e) e.textContent = text; }
  function setStatus(text) { setText('status', text || ''); }
  function safeUrl(u) {
    if (typeof u !== 'string' || !u) return null;
    try {
      var x = new URL(u, window.location.href);
      return (x.protocol === 'http:' || x.protocol === 'https:') ? x.href : null;
    } catch (e) { return null; }
  }
  function lawKey(f) { return str(f.law_id) || ('?' + str(f.law_name)); }

  // ---------- 자료 ----------
  var S = (window.LAW_SUMMARY && typeof window.LAW_SUMMARY === 'object') ? window.LAW_SUMMARY : {};
  var raw = Array.isArray(window.LAW_FAULTS) ? window.LAW_FAULTS : [];
  var faults = [];
  for (var i = 0; i < raw.length; i++) {
    var r = raw[i];
    if (r && typeof r === 'object' && r.id != null && str(r.id) !== '') faults.push(r);
  }

  var faultById = new Map();
  var lawByKey = new Map();
  var laws = [];
  faults.forEach(function (f) {
    var id = str(f.id);
    if (!faultById.has(id)) faultById.set(id, f);
    var k = lawKey(f);
    var g = lawByKey.get(k);
    if (!g) {
      g = { key: k, law_name: str(f.law_name) || k, law_kind: str(f.law_kind), items: [] };
      g.nameKey = g.law_name.toLowerCase();
      lawByKey.set(k, g);
      laws.push(g);
    }
    g.items.push(f);
  });
  laws.sort(function (a, b) { return b.items.length - a.items.length || a.law_name.localeCompare(b.law_name, 'ko'); });

  // 막대 숫자: summary.json이 있으면 그것, 없으면 건 목록에서 센다.
  function blank() { return { total: 0, proof: 0, machine: 0 }; }
  function fromFaults() {
    var fam = {}, kind = {};
    faults.forEach(function (f) {
      var fa = str(f.family) || str(KIND_FAMILY[f.kind]) || '?';
      var ki = str(f.kind) || '?';
      if (!fam[fa]) fam[fa] = blank();
      if (!kind[ki]) { kind[ki] = blank(); kind[ki].family = fa; }
      fam[fa].total++; kind[ki].total++;
      if (f.method === 'proof' || f.method === 'machine') { fam[fa][f.method]++; kind[ki][f.method]++; }
    });
    return { fam: fam, kind: kind };
  }
  function normalize(src, withFamily) {
    if (!src || typeof src !== 'object' || !Object.keys(src).length) return null;
    var out = {};
    Object.keys(src).forEach(function (k) {
      var v = src[k] || {};
      out[k] = { total: num(v.total), proof: num(v.proof), machine: num(v.machine) };
      if (withFamily) out[k].family = str(v.family) || str(KIND_FAMILY[k]);
    });
    return out;
  }
  var counted = fromFaults();
  var famCounts = normalize(S.by_family, false) || counted.fam;
  var kindCounts = normalize(S.by_kind, true) || counted.kind;
  var famKeys = FAMILIES.concat(Object.keys(famCounts).filter(function (k) { return FAMILIES.indexOf(k) < 0; }));
  var kindKeys = KINDS.concat(Object.keys(kindCounts).filter(function (k) { return KINDS.indexOf(k) < 0; }));
  function kindFamily(k) { return KIND_FAMILY[k] || (kindCounts[k] && kindCounts[k].family) || ''; }
  function famOf(k) { return famCounts[k] || blank(); }
  function kindOf(k) { return kindCounts[k] || blank(); }

  // ---------- 상태 ----------
  var state = { family: '', kind: '', method: '', level: '', q: '', lawPage: 0 };
  var openLaws = new Map();   // 법령 key -> 건 쪽 번호
  var openQuotes = new Set(); // 원문 인용을 펼친 건 id
  var view = { groups: [], total: 0 };

  function matchItem(f) {
    if (state.family && str(f.family) !== state.family) return false;
    if (state.kind && str(f.kind) !== state.kind) return false;
    if (state.method && str(f.method) !== state.method) return false;
    return true;
  }
  function matchLaw(g) {
    if (state.level && g.law_kind !== state.level) return false;
    var q = state.q.trim().toLowerCase();
    if (q && g.nameKey.indexOf(q) < 0) return false;
    return true;
  }
  function computeView() {
    var out = [], total = 0, any = state.family || state.kind || state.method;
    for (var j = 0; j < laws.length; j++) {
      var g = laws[j];
      if (!matchLaw(g)) continue;
      var items = any ? g.items.filter(matchItem) : g.items;
      if (items.length) { out.push({ g: g, items: items }); total += items.length; }
    }
    out.sort(function (a, b) { return b.items.length - a.items.length || a.g.law_name.localeCompare(b.g.law_name, 'ko'); });
    view = { groups: out, total: total };
  }

  // ---------- 머리 ----------
  function renderHeader() {
    var isSample = S.sample === true || (faults.length > 0 && faults[0].sample === true);
    var note = $('sample-note');
    if (note) note.hidden = !isSample;
    setText('f-as-of', str(S.as_of) || '—');
    setText('f-fetched-on', str(S.fetched_on) || '—');
    setText('f-laws', fmt(S.laws));
    setText('f-articles', fmt(S.articles));
    setText('f-places', fmt(S.places));
    setText('f-refs-total', fmt(S.refs_total));
    setText('f-refs-ok', fmt(S.refs_ok));
    var tot = 0;
    famKeys.forEach(function (k) { tot += famOf(k).total; });
    setText('f-total', fmt(tot || faults.length));
    var ur = S.unresolved_by_reason;
    if (ur && typeof ur === 'object' && Object.keys(ur).length) {
      setText('f-unresolved', '풀지 못한 참조(사유별): ' + Object.keys(ur).map(function (k) {
        return k + ' ' + fmt(ur[k]);
      }).join(' · '));
    }
    setText('f-generated', S.generated_at ? '자료 만든 때 ' + str(S.generated_at) : '');
  }

  // ---------- 막대 ----------
  function hatchDefs(svg, pid) {
    var defs = sv('defs');
    var p = sv('pattern', { id: pid, patternUnits: 'userSpaceOnUse', width: 6, height: 6, patternTransform: 'rotate(45)' });
    p.appendChild(sv('rect', { width: 6, height: 6, fill: '#fbf5ec' }));
    p.appendChild(sv('rect', { width: 3, height: 6, fill: '#9a6b2f' }));
    defs.appendChild(p);
    svg.appendChild(defs);
  }

  function renderLegend() {
    var box = $('legend');
    if (!box) return;
    box.textContent = '';
    var svg = sv('svg', { viewBox: '0 0 320 22', width: 320, height: 22, role: 'img', 'aria-label': '범례: 증명은 채운 막대, 기계는 빗금 막대' });
    hatchDefs(svg, 'hatch-legend');
    svg.appendChild(sv('rect', { x: 2, y: 5, width: 14, height: 12, fill: '#3b5b8c' }));
    svg.appendChild(sv('text', { x: 22, y: 15 }, '증명(채움)'));
    svg.appendChild(sv('rect', { x: 112, y: 5, width: 14, height: 12, fill: 'url(#hatch-legend)', stroke: '#9a6b2f' }));
    svg.appendChild(sv('text', { x: 132, y: 15 }, '기계(빗금)'));
    box.appendChild(svg);
  }

  // rows: [{key, label, c:{total,proof,machine}, note, pressed}]
  function drawBars(container, pid, rows, onPick) {
    container.textContent = '';
    var W = 820, LW = 180, NW = 260, BW = W - LW - NW - 16, RH = 30, BH = 16;
    var max = 1;
    rows.forEach(function (r) { if (r.c.total > max) max = r.c.total; });
    var svg = sv('svg', { viewBox: '0 0 ' + W + ' ' + (rows.length * RH + 4), role: 'group' });
    hatchDefs(svg, pid);
    rows.forEach(function (r, n) {
      var y = n * RH + 2, mid = y + RH / 2;
      var c = r.c, other = Math.max(0, c.total - c.proof - c.machine);
      var clickable = c.total > 0 && !r.note;
      var g = sv('g', { 'class': 'row' + (clickable ? '' : ' static') + (r.pressed ? ' on' : ''), 'data-key': r.key });
      var desc = r.label + ': ' + (r.note ? r.note : fmt(c.total) + '건, 증명 ' + fmt(c.proof) + '건, 기계 ' + fmt(c.machine) + '건' +
        (other ? ', 그 밖 ' + fmt(other) + '건' : ''));
      g.appendChild(sv('title', null, desc));
      if (clickable) {
        g.setAttribute('role', 'button');
        g.setAttribute('tabindex', '0');
        g.setAttribute('aria-pressed', r.pressed ? 'true' : 'false');
        g.setAttribute('aria-label', desc);
      }
      g.appendChild(sv('rect', { 'class': 'hit', x: 0, y: y, width: W, height: RH, rx: 2 }));
      g.appendChild(sv('text', { x: 8, y: mid + 4 }, r.label));
      if (r.note || c.total === 0) {
        g.appendChild(sv('text', { 'class': 'dim', x: LW, y: mid + 4 }, r.note || '0건'));
      } else {
        var x = LW, bw;
        bw = c.proof / max * BW;
        if (bw > 0) { g.appendChild(sv('rect', { x: x, y: mid - BH / 2, width: bw, height: BH, fill: '#3b5b8c' })); x += bw; }
        bw = c.machine / max * BW;
        if (bw > 0) { g.appendChild(sv('rect', { x: x, y: mid - BH / 2, width: bw, height: BH, fill: 'url(#' + pid + ')', stroke: '#9a6b2f', 'stroke-width': 1 })); x += bw; }
        bw = other / max * BW;
        if (bw > 0) { g.appendChild(sv('rect', { x: x, y: mid - BH / 2, width: bw, height: BH, fill: '#c8ccd0' })); }
        g.appendChild(sv('text', { 'class': 'num', x: LW + BW + 12, y: mid + 4 },
          fmt(c.total) + '건 · 증명 ' + fmt(c.proof) + ' · 기계 ' + fmt(c.machine) + (other ? ' · 그 밖 ' + fmt(other) : '')));
      }
      if (clickable) {
        g.addEventListener('click', function () { onPick(r.key); });
        g.addEventListener('keydown', function (ev) {
          if (ev.key === 'Enter' || ev.key === ' ' || ev.key === 'Spacebar') { ev.preventDefault(); onPick(r.key); }
        });
      }
      svg.appendChild(g);
    });
    container.appendChild(svg);
  }

  function focusRow(container, key) {
    var rows = container.querySelectorAll('g.row');
    for (var j = 0; j < rows.length; j++) {
      if (rows[j].getAttribute('data-key') === key && rows[j].getAttribute('tabindex') === '0') { rows[j].focus(); return; }
    }
  }

  function renderFamilyChart(focusKey) {
    var box = $('chart-family');
    if (!box) return;
    var rows = famKeys.map(function (k) {
      var c = famOf(k);
      return { key: k, label: label(FAMILY_LABEL, k), c: c, note: (k === 'logic' && c.total === 0) ? NOT_BUILT : '', pressed: state.family === k };
    });
    drawBars(box, 'hatch-family', rows, function (k) {
      state.family = state.family === k ? '' : k;
      if (state.kind && state.family && kindFamily(state.kind) !== state.family) state.kind = '';
      update(true);
      focusRow($('chart-family'), k);
    });
    if (focusKey) focusRow(box, focusKey);
  }

  function renderKindChart() {
    var box = $('chart-kind');
    if (!box) return;
    setText('kind-scope', state.family ? '(갈래: ' + label(FAMILY_LABEL, state.family) + ')' : '(모든 갈래)');
    if (state.family === 'logic' && famOf('logic').total === 0) {
      box.textContent = '';
      box.appendChild(el('p', 'empty', '논리 갈래: ' + NOT_BUILT));
      return;
    }
    var rows = kindKeys.filter(function (k) {
      return (!state.family || kindFamily(k) === state.family) && (has(kindCounts, k) || KINDS.indexOf(k) >= 0);
    }).map(function (k) {
      return { key: k, label: label(KIND_LABEL, k), c: kindOf(k), note: '', pressed: state.kind === k };
    });
    if (!rows.length) { box.textContent = ''; box.appendChild(el('p', 'empty', '이 갈래의 종류 자료 없음')); return; }
    drawBars(box, 'hatch-kind', rows, function (k) {
      state.kind = state.kind === k ? '' : k;
      update(false);
      focusRow($('chart-kind'), k);
    });
  }

  // ---------- 거르개 ----------
  function fillSelect(sel, opts, value) {
    sel.textContent = '';
    opts.forEach(function (o) {
      var op = el('option', null, o[1]);
      op.value = o[0];
      sel.appendChild(op);
    });
    sel.value = value;
    if (sel.value !== value) sel.value = '';
  }
  function syncControls() {
    fillSelect($('sel-family'), [['', '모든 갈래']].concat(famKeys.map(function (k) {
      return [k, label(FAMILY_LABEL, k) + ' (' + fmt(famOf(k).total) + ')'];
    })), state.family);
    fillSelect($('sel-kind'), [['', '모든 종류']].concat(kindKeys.filter(function (k) {
      return !state.family || kindFamily(k) === state.family;
    }).map(function (k) { return [k, label(KIND_LABEL, k)]; })), state.kind);
    fillSelect($('sel-method'), [['', '모든 방법']].concat(METHODS.map(function (k) { return [k, METHOD_LABEL[k]]; })), state.method);
    var lv = LEVELS.slice();
    laws.forEach(function (g) { if (g.law_kind && lv.indexOf(g.law_kind) < 0) lv.push(g.law_kind); });
    fillSelect($('sel-level'), [['', '모든 위계']].concat(lv.map(function (k) { return [k, k]; })), state.level);
    var inp = $('inp-name');
    if (inp && inp.value !== state.q) inp.value = state.q;
  }
  function resetFilters() {
    state.family = ''; state.kind = ''; state.method = ''; state.level = ''; state.q = '';
  }

  // ---------- 목록 ----------
  function pager(box, page, pages, unit, go) {
    box.textContent = '';
    if (pages <= 1) return;
    var prev = el('button', null, '이전');
    prev.type = 'button';
    prev.disabled = page <= 0;
    prev.addEventListener('click', function () { go(page - 1); });
    var next = el('button', null, '다음');
    next.type = 'button';
    next.disabled = page >= pages - 1;
    next.addEventListener('click', function () { go(page + 1); });
    box.appendChild(prev);
    box.appendChild(el('span', null, unit + ' ' + (page + 1) + ' / ' + pages + '쪽'));
    box.appendChild(next);
  }

  function fillWords(box, words, m) {
    words = str(words);
    var s = -1, e = -1;
    if (m && typeof m === 'object' && typeof m.text === 'string' && m.text) {
      if (Number.isInteger(m.start) && Number.isInteger(m.end) && m.start >= 0 && m.end <= words.length &&
          m.start < m.end && words.slice(m.start, m.end) === m.text) {
        s = m.start; e = m.end;
      } else {
        var k = words.indexOf(m.text);
        if (k >= 0) { s = k; e = k + m.text.length; }
      }
    }
    if (!words) { box.textContent = '(인용 글 없음)'; return; }
    if (s < 0) { box.textContent = words; return; }
    box.appendChild(document.createTextNode(words.slice(0, s)));
    box.appendChild(el('mark', null, words.slice(s, e)));
    box.appendChild(document.createTextNode(words.slice(e)));
  }

  function fillQuote(cell, f) {
    cell.textContent = '';
    var q = el('div', 'quote');
    fillWords(q, f.words, f.matched);
    cell.appendChild(q);
    var meta = el('div', 'quote-meta');
    var url = safeUrl(f.source_url);
    if (url) {
      var a = el('a', null, '원문 보기(새 탭)');
      a.href = url;
      a.target = '_blank';
      a.rel = 'noopener noreferrer';
      meta.appendChild(a);
    } else {
      meta.appendChild(document.createTextNode('원문 주소 없음'));
    }
    if (f.fetched_at) meta.appendChild(document.createTextNode(' · 받은 때 ' + str(f.fetched_at)));
    cell.appendChild(meta);
  }

  function renderLawBody(body, g, items) {
    body.textContent = '';
    var pages = Math.max(1, Math.ceil(items.length / ITEM_PAGE));
    var page = Math.min(Math.max(0, openLaws.get(g.key) || 0), pages - 1);
    openLaws.set(g.key, page);
    var top = el('div', 'pager');
    body.appendChild(top);
    var table = el('table', 'items');
    var thead = el('thead');
    var hr = el('tr');
    ['자리', '종류', '방법', '가리키는 곳', '원문'].forEach(function (h) {
      var th = el('th', null, h);
      th.scope = 'col';
      hr.appendChild(th);
    });
    thead.appendChild(hr);
    table.appendChild(thead);
    var tb = el('tbody');
    items.slice(page * ITEM_PAGE, (page + 1) * ITEM_PAGE).forEach(function (f) {
      var id = str(f.id);
      var tr = el('tr');
      tr.id = 'fault-' + id;
      tr.tabIndex = -1;
      var td = el('td', null, str(f.site_label) || str(f.site) || '—');
      var link = el('a', 'idlink', '#');
      link.href = '#' + encodeURIComponent(id);
      link.title = '이 건 주소: #' + id;
      link.setAttribute('aria-label', '이 건 주소 ' + id);
      td.appendChild(link);
      tr.appendChild(td);
      tr.appendChild(el('td', null, label(KIND_LABEL, f.kind)));
      var mtd = el('td');
      var badge = el('span', 'badge ' + (f.method === 'proof' || f.method === 'machine' ? f.method : ''), label(METHOD_LABEL, f.method));
      mtd.appendChild(badge);
      tr.appendChild(mtd);
      tr.appendChild(el('td', null, str(f.target_label) || '—'));
      var btd = el('td');
      var btn = el('button');
      btn.type = 'button';
      var qtr = el('tr');
      qtr.id = 'quote-' + id;
      var qtd = el('td');
      qtd.colSpan = 5;
      qtr.appendChild(qtd);
      btn.setAttribute('aria-controls', qtr.id);
      function setOpen(open) {
        btn.textContent = open ? '원문 인용 접기' : '원문 인용 펼치기';
        btn.setAttribute('aria-expanded', open ? 'true' : 'false');
        qtr.hidden = !open;
        if (open && !qtd.firstChild) fillQuote(qtd, f);
      }
      setOpen(openQuotes.has(id));
      btn.addEventListener('click', function () {
        var open = !openQuotes.has(id);
        if (open) openQuotes.add(id); else openQuotes.delete(id);
        setOpen(open);
      });
      btd.appendChild(btn);
      tr.appendChild(btd);
      tb.appendChild(tr);
      tb.appendChild(qtr);
    });
    table.appendChild(tb);
    body.appendChild(table);
    var bottom = el('div', 'pager');
    body.appendChild(bottom);
    var go = function (p) { openLaws.set(g.key, p); renderLawBody(body, g, items); };
    pager(top, page, pages, '건', go);
    pager(bottom, page, pages, '건', go);
  }

  function renderLawItem(li, grp, idx) {
    li.textContent = '';
    var g = grp.g, open = openLaws.has(g.key);
    var btn = el('button', 'law-row');
    btn.type = 'button';
    var bid = 'lb-' + idx;
    btn.setAttribute('aria-expanded', open ? 'true' : 'false');
    btn.setAttribute('aria-controls', bid);
    btn.appendChild(el('span', 'tw'));
    btn.appendChild(el('span', 'nm', g.law_name));
    btn.appendChild(el('span', 'lv', g.law_kind || '—'));
    btn.appendChild(el('span', 'ct', fmt(grp.items.length) + '건'));
    btn.addEventListener('click', function () {
      if (openLaws.has(g.key)) openLaws.delete(g.key); else openLaws.set(g.key, 0);
      renderLawItem(li, grp, idx);
      var b = li.querySelector('button.law-row');
      if (b) b.focus();
    });
    li.appendChild(btn);
    if (open) {
      var body = el('div', 'law-body');
      body.id = bid;
      li.appendChild(body);
      renderLawBody(body, g, grp.items);
    }
  }

  function renderList() {
    var list = $('law-list');
    if (!list) return;
    list.textContent = '';
    var n = view.groups.length;
    setText('list-count', '법령 ' + fmt(n) + '개 · 검토 대기 건 ' + fmt(view.total) + '건 (모든 거르개 적용)');
    var pages = Math.max(1, Math.ceil(n / LAW_PAGE));
    state.lawPage = Math.min(Math.max(0, state.lawPage), pages - 1);
    if (!n) {
      list.appendChild(el('li', 'empty', faults.length ? '거르개에 맞는 검토 대기 건이 없다.' : '표시할 검토 대기 건이 없다(건 자료가 비어 있다).'));
    }
    var start = state.lawPage * LAW_PAGE;
    view.groups.slice(start, start + LAW_PAGE).forEach(function (grp, j) {
      var li = el('li');
      renderLawItem(li, grp, start + j);
      list.appendChild(li);
    });
    var go = function (p) { state.lawPage = p; renderList(); };
    pager($('law-pager-top'), state.lawPage, pages, '법령', go);
    pager($('law-pager-bottom'), state.lawPage, pages, '법령', go);
  }

  // ---------- 묶어 다시 그리기 ----------
  function update(withFamilyChart) {
    state.lawPage = 0;
    computeView();
    syncControls();
    if (withFamilyChart) renderFamilyChart();
    renderKindChart();
    renderList();
  }

  // ---------- 주소 끝 #id ----------
  function passes(f) {
    if (!matchItem(f)) return false;
    var g = lawByKey.get(lawKey(f));
    return !!g && matchLaw(g);
  }
  function jumpTo(id) {
    var f = faultById.get(id);
    if (!f) { setStatus('주소의 건 id를 자료에서 찾지 못했다: ' + id); return; }
    if (!passes(f)) resetFilters();
    computeView();
    var key = lawKey(f), gi = -1;
    for (var j = 0; j < view.groups.length; j++) if (view.groups[j].g.key === key) { gi = j; break; }
    if (gi < 0) { setStatus('주소의 건을 목록에서 찾지 못했다: ' + id); return; }
    state.lawPage = Math.floor(gi / LAW_PAGE);
    var ii = view.groups[gi].items.indexOf(f);
    openLaws.set(key, Math.max(0, Math.floor(ii / ITEM_PAGE)));
    openQuotes.add(id);
    syncControls();
    renderFamilyChart();
    renderKindChart();
    renderList();
    var row = document.getElementById('fault-' + id);
    if (row) {
      row.classList.add('hit-row');
      if (row.scrollIntoView) row.scrollIntoView({ block: 'center' });
      try { row.focus({ preventScroll: true }); } catch (e) { row.focus(); }
    }
    setStatus('건 ' + id + ' 자리로 옮겼다.');
  }
  function readHash() {
    var h = window.location.hash ? window.location.hash.slice(1) : '';
    if (!h) return;
    var id;
    try { id = decodeURIComponent(h); } catch (e) { id = h; }
    jumpTo(id);
  }

  // ---------- 시작 ----------
  function bind() {
    $('sel-family').addEventListener('change', function (e) {
      state.family = e.target.value;
      if (state.kind && state.family && kindFamily(state.kind) !== state.family) state.kind = '';
      update(true);
    });
    $('sel-kind').addEventListener('change', function (e) { state.kind = e.target.value; update(false); });
    $('sel-method').addEventListener('change', function (e) { state.method = e.target.value; update(false); });
    $('sel-level').addEventListener('change', function (e) { state.level = e.target.value; update(false); });
    var timer = null;
    $('inp-name').addEventListener('input', function (e) {
      var v = e.target.value;
      if (timer) clearTimeout(timer);
      timer = setTimeout(function () { state.q = v; update(false); }, 200);
    });
    $('filters').addEventListener('submit', function (e) { e.preventDefault(); });
    $('btn-reset').addEventListener('click', function () { resetFilters(); setStatus(''); update(true); });
    $('jump').addEventListener('submit', function (e) {
      e.preventDefault();
      var id = $('inp-id').value.trim();
      if (!id) return;
      var h = '#' + encodeURIComponent(id);
      if (window.location.hash === h) jumpTo(id); else window.location.hash = h;
    });
    window.addEventListener('hashchange', readHash);
  }

  function start() {
    renderHeader();
    renderLegend();
    computeView();
    syncControls();
    renderFamilyChart();
    renderKindChart();
    renderList();
    bind();
    if (!window.LAW_SUMMARY) setStatus('요약 자료(data/summary.js)를 읽지 못해 막대는 건 목록에서 셌다.');
    if (!Array.isArray(window.LAW_FAULTS)) setStatus('건 자료(data/faults.js)를 읽지 못했다.');
    readHash();
  }

  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', start);
  else start();
})();
