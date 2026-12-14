(function () {
  'use strict';

  const workspace = document.getElementById('workspace');
  if (!workspace) return;
  const hasBreadth = workspace.dataset.hasBreadth === '1';
  const breadthUrl = hasBreadth ? 'breadth.html' : 'index.html';

  const railFilter = document.getElementById('rail-filter');
  const railList = document.getElementById('rail-list');
  const catButtons = Array.from(workspace.querySelectorAll('.cat-pill[data-cat]'));
  const railItems = Array.from(workspace.querySelectorAll('.rail-item[data-entity-id]'));
  const modeTabs = Array.from(workspace.querySelectorAll('.mode-tab[data-mode]'));
  const modePanels = Array.from(workspace.querySelectorAll('.mode-panel[data-panel]'));
  const modeStatus = document.getElementById('mode-status');

  const mapSvg = workspace.querySelector('.s1-constellation');
  const mapNodes = mapSvg ? Array.from(mapSvg.querySelectorAll('.map-node[data-entity-id]')) : [];
  const mapArcs = mapSvg ? Array.from(mapSvg.querySelectorAll('.map-arc[data-from][data-to]')) : [];

  const inspBadge = document.getElementById('insp-badge');
  const inspTitle = document.getElementById('insp-title');
  const inspSub = document.getElementById('insp-sub');
  const inspSummary = document.getElementById('insp-summary');
  const inspLean = document.getElementById('insp-lean');
  const inspFault = document.getElementById('insp-fault');
  const inspOpenPage = document.getElementById('insp-open-page');
  const inspGoLearn = document.getElementById('insp-go-learn');
  const inspGoLean = document.getElementById('insp-go-lean');
  const inspHops = document.getElementById('insp-hops');
  const inspCopy = document.getElementById('insp-copy-link');
  const inspAgentCode = workspace.querySelector('.insp-agent-head code');

  const cmdInput = document.getElementById('global-cmd');
  const cmdForm = cmdInput ? cmdInput.closest('form') : null;

  const NODE_META = {
    'case-cluster': {
      id: 'case-cluster',
      badge: '판례',
      title: '대법원 확정 판례 경로',
      sub: '자본시장법 인용 사건 추적',
      summary: '확정 판례 원문 참조조문을 현행 법률·시행령·시행규칙 조문에 연결합니다.',
      url: 'find.html',
      mapNode: 'case-cluster',
      related: ['case-cluster', 'law-010513', 'law-010817'],
      lean: '5건',
      fault: '0'
    },
    'law-010513': {
      id: 'law-010513',
      badge: '법률',
      title: '자본시장과 금융투자업에 관한 법률',
      sub: '깊이층 L3 62조 · Lean 1,020자리',
      summary: '법률 → 대통령령(시행령) → 시행규칙 → 금융위 고시로 이어지는 3단 관계 핵심 모법입니다.',
      url: 'law/010513.html',
      mapNode: 'law-010513',
      related: ['case-cluster', 'law-010513', 'law-010817', 'law-010820', 'notice-fsc'],
      lean: '435',
      fault: '17'
    },
    'law-010817': {
      id: 'law-010817',
      badge: '대통령령',
      title: '자본시장법 시행령',
      sub: '대통령령 위임 구체화',
      summary: '법률의 위임을 받아 요건·수치·범위를 구체화하고 시행규칙 및 고시로 재위임합니다.',
      url: 'law/010817.html',
      mapNode: 'law-010817',
      related: ['law-010513', 'law-010817', 'law-010820', 'notice-fsc'],
      lean: '3단 연계',
      fault: '검토 연계'
    },
    'law-010820': {
      id: 'law-010820',
      badge: '시행규칙',
      title: '자본시장법 시행규칙',
      sub: '총리령 세부 절차·서식',
      summary: '법률과 시행령이 위임한 신고·제출 절차와 세부 기준을 규정합니다.',
      url: 'law/010820.html',
      mapNode: 'law-010820',
      related: ['law-010513', 'law-010817', 'law-010820', 'notice-fsc'],
      lean: '3단 연계',
      fault: '검토 연계'
    },
    'notice-fsc': {
      id: 'notice-fsc',
      badge: '고시',
      title: '금융위·증선위 고시 위임 정류장',
      sub: '행정규칙 위임 선 연결',
      summary: '법령이 금융위원회·증권선물위원회 고시로 위임한 지점을 선으로 표시합니다.',
      url: 'find.html',
      mapNode: 'notice-fsc',
      related: ['law-010817', 'law-010820', 'notice-fsc'],
      lean: '고시 위임',
      fault: '0'
    },
    'breadth-central': {
      id: 'breadth-central',
      badge: '넓이층',
      title: '전 중앙법령 넓이층 (5,254법령)',
      sub: 'Lean 4.35 커널·기계 검사',
      summary: '현행 중앙 법령 5,254건의 참조 보존식과 검토 대기 후보를 전수 점검합니다.',
      url: breadthUrl,
      mapNode: 'breadth-central',
      related: ['breadth-central', 'ordinance-live', 'fault-ledger'],
      lean: '5,254법령',
      fault: '후보 집계'
    },
    'ordinance-live': {
      id: 'ordinance-live',
      badge: '자치법규',
      title: '전국 245개 지자체 자치법규',
      sub: '1,466건 · 오탐률 0.00%',
      summary: '전국 245개 지자체 조례·규칙과 상위 중앙법령 간 인용·수치 경계를 추적합니다.',
      url: breadthUrl,
      mapNode: 'ordinance-live',
      related: ['breadth-central', 'hwp-tables', 'ordinance-live', 'deleg-values'],
      lean: '25/25 .olean',
      fault: '1,400'
    },
    'deleg-domains': {
      id: 'deleg-domains',
      badge: '위임분야',
      title: '전문 분야 8-도메인 위임 묶음',
      sub: '세무·관세·건축·소방·주택·산안·환경·자치',
      summary: '165개 법령과 17개 시험·학습 범위(국가자격 16 + 중대재해처벌법 참고 1)를 위임 구조로 통합합니다.',
      url: 'https://rnlwpql0928-ui.github.io/kr-delegation-atlas/',
      mapNode: 'deleg-domains',
      related: ['deleg-domains', 'deleg-chains', 'hwp-tables'],
      lean: '2,052 정리',
      fault: '1,369'
    },
    'deleg-chains': {
      id: 'deleg-chains',
      badge: 'L5 범위',
      title: '상위법 숫자 범위 L5 사슬',
      sub: '84개 경계 · 6,009개 지자체 수치',
      summary: '상위법령이 부여한 [하한, 상한] 숫자 범위 안에 지자체 조례 수치가 놓이는지 Lean 4로 판정합니다.',
      url: 'https://rnlwpql0928-ui.github.io/kr-delegation-atlas/chains.html',
      mapNode: 'deleg-chains',
      related: ['deleg-domains', 'deleg-chains', 'hwp-tables', 'ordinance-live'],
      lean: '84 경계',
      fault: '범위 밖 0'
    },
    'hwp-tables': {
      id: 'hwp-tables',
      badge: '별표·HWP',
      title: 'HWP5/HWPX 별표 결정표 실행화',
      sub: '21파일 · 888셀 구조화',
      summary: '건축물 용도, 소방시설, 중개보수 상한요율 등 별표 원문을 실행 가능한 Lean 표로 변환했습니다.',
      url: 'https://rnlwpql0928-ui.github.io/kr-delegation-atlas/',
      mapNode: 'hwp-tables',
      related: ['deleg-chains', 'hwp-tables', 'ordinance-live'],
      lean: '888셀',
      fault: '0'
    },
    'fault-ledger': {
      id: 'fault-ledger',
      badge: 'Lean 감사',
      title: '오류·검토 대기 원장',
      sub: '중앙 5,023 · 자치법규 1,400 후보',
      summary: '법률 판단이 아닌 원문 대조용 검토 후보 목록입니다. 모든 항목에 근거 원문과 SHA-256이 붙습니다.',
      url: 'review.html',
      mapNode: 'fault-ledger',
      related: ['breadth-central', 'fault-ledger', 'ordinance-live'],
      lean: 'Lean 4.35',
      fault: '6,423'
    },
    'deleg-values': {
      id: 'deleg-values',
      badge: '지자체 수치',
      title: '지자체 조례 추출 수치 (6,009건)',
      sub: '상위법 위임 범위 안 검증',
      summary: '건폐율·용적률·중개보수·소방기준 등 지자체 조례 수치를 상위 경계와 자동 대조합니다.',
      url: 'https://rnlwpql0928-ui.github.io/kr-delegation-atlas/chains.html',
      mapNode: 'deleg-values',
      related: ['ordinance-live', 'deleg-values', 'deleg-chains'],
      lean: '6,009건',
      fault: '0'
    }
  };

  let state = {
    mode: 'map',
    cat: 'all',
    entityId: railItems[0] ? railItems[0].dataset.entityId : 'law-010513'
  };
  let agentIndex = null;

  function safeHref(url) {
    if (!url) return 'index.html';
    if (url.startsWith('https://') || url.startsWith('http://')) return url;
    if (/^[a-zA-Z0-9_./#-]+(\?[a-zA-Z0-9_=&%.-]+)?$/.test(url)) return url;
    return 'index.html';
  }

  function updateUrl() {
    if (!window.history || !window.history.replaceState) return;
    const params = new URLSearchParams(window.location.search);
    params.set('mode', state.mode);
    if (state.entityId) params.set('id', state.entityId);
    const next = window.location.pathname + '?' + params.toString() + window.location.hash;
    window.history.replaceState(null, '', next);
  }

  function setMode(mode) {
    if (!['map', 'learn', 'lean'].includes(mode)) mode = 'map';
    state.mode = mode;
    modeTabs.forEach(function (tab) {
      const on = tab.dataset.mode === mode;
      tab.classList.toggle('is-active', on);
      tab.setAttribute('aria-selected', on ? 'true' : 'false');
    });
    modePanels.forEach(function (panel) {
      const on = panel.dataset.panel === mode;
      panel.classList.toggle('is-active', on);
      panel.hidden = !on;
    });
    if (modeStatus) {
      modeStatus.textContent =
        mode === 'map'
          ? '6단계 통합 지도 활성'
          : mode === 'learn'
            ? '학습·교육 커리큘럼 활성'
            : 'Lean 4.35 검증·오류 원장 활성';
    }
    updateUrl();
  }

  function highlightMap(mapNodeId, relatedIds, dimOthers) {
    if (!mapSvg) return;
    const relSet = new Set(relatedIds || []);
    if (mapNodeId) relSet.add(mapNodeId);
    mapNodes.forEach(function (node) {
      const nid = node.dataset.entityId;
      const isActive = nid === mapNodeId;
      const isRelated = relSet.has(nid);
      node.classList.toggle('is-active', isActive);
      node.classList.toggle('is-dim', Boolean(dimOthers) && !isRelated && relSet.size > 0);
    });
    mapArcs.forEach(function (arc) {
      const from = arc.dataset.from;
      const to = arc.dataset.to;
      const lit =
        from === mapNodeId ||
        to === mapNodeId ||
        (relSet.has(from) && relSet.has(to));
      arc.classList.toggle('is-lit', lit);
      arc.classList.toggle('is-dim', Boolean(dimOthers) && !lit && relSet.size > 0);
    });
  }

  function renderHops(relatedIds, activeMapNode) {
    if (!inspHops) return;
    while (inspHops.firstChild) inspHops.removeChild(inspHops.firstChild);
    const list = relatedIds && relatedIds.length ? relatedIds : ['case-cluster', 'law-010513', 'law-010817', 'law-010820'];
    list.forEach(function (hid) {
      const meta = NODE_META[hid];
      const li = document.createElement('li');
      const btn = document.createElement('button');
      btn.type = 'button';
      btn.className = 'hop-btn' + (hid === activeMapNode ? ' is-active' : '');
      btn.dataset.hopId = hid;
      btn.textContent = meta ? meta.badge + ' · ' + meta.title : hid;
      btn.addEventListener('click', function () {
        selectEntity(hid);
      });
      li.appendChild(btn);
      inspHops.appendChild(li);
    });
  }

  function entityFromRailButton(btn) {
    const related = (btn.dataset.related || '')
      .split(',')
      .map(function (s) { return s.trim(); })
      .filter(Boolean);
    return {
      id: btn.dataset.entityId,
      badge: btn.querySelector('.rail-badge') ? btn.querySelector('.rail-badge').textContent : btn.dataset.cat,
      title: btn.dataset.title || btn.dataset.entityId,
      sub: btn.dataset.subtitle || '',
      summary: btn.dataset.summary || '',
      url: btn.dataset.url || 'index.html',
      mapNode: btn.dataset.mapNode || btn.dataset.entityId,
      related: related,
      lean: btn.dataset.leanCount || '0',
      fault: btn.dataset.faultCount || '0'
    };
  }

  function selectEntity(entityId, targetMode, userInitiated) {
    let info = null;
    let matchedBtn = null;
    railItems.forEach(function (btn) {
      const hit = btn.dataset.entityId === entityId;
      btn.classList.toggle('is-selected', hit);
      if (hit) matchedBtn = btn;
    });
    if (matchedBtn) {
      info = entityFromRailButton(matchedBtn);
    } else if (NODE_META[entityId]) {
      info = NODE_META[entityId];
    } else if (agentIndex && agentIndex.items) {
      const found = agentIndex.items.find(function (it) { return it.id === entityId; });
      if (found) {
        info = {
          id: found.id,
          badge: found.tier || found.kind || '항목',
          title: found.title,
          sub: found.subtitle || '',
          summary: found.summary || '',
          url: found.url || 'index.html',
          mapNode: NODE_META[found.id] ? found.id : (found.related && found.related[0]) || 'law-010513',
          related: found.related || ['law-010513'],
          lean: String(found.lean_count || 0),
          fault: String(found.fault_count || 0)
        };
      }
    }
    if (!info) return;

    state.entityId = info.id;
    if (inspBadge) inspBadge.textContent = info.badge;
    if (inspTitle) inspTitle.textContent = info.title;
    if (inspSub) inspSub.textContent = info.sub;
    if (inspSummary) inspSummary.textContent = info.summary;
    if (inspLean) inspLean.textContent = info.lean;
    if (inspFault) inspFault.textContent = info.fault;
    if (inspAgentCode) inspAgentCode.textContent = info.id;
    if (inspCopy) inspCopy.dataset.entityId = info.id;
    if (inspOpenPage) {
      const href = safeHref(info.url);
      inspOpenPage.setAttribute('href', href);
      if (href.startsWith('https://')) {
        inspOpenPage.setAttribute('target', '_blank');
        inspOpenPage.setAttribute('rel', 'noopener');
      } else {
        inspOpenPage.removeAttribute('target');
        inspOpenPage.removeAttribute('rel');
      }
    }
    highlightMap(info.mapNode, info.related, userInitiated !== false);
    renderHops(info.related, info.mapNode);
    if (targetMode) setMode(targetMode);
    else updateUrl();
  }

  function applyRailFilters() {
    const q = (railFilter ? railFilter.value : '').trim().toLowerCase();
    const listItems = Array.from(railList.querySelectorAll('.rail-li'));
    listItems.forEach(function (li) {
      const catOk = state.cat === 'all' || li.dataset.cat === state.cat;
      const text = li.textContent.toLowerCase();
      const qOk = !q || text.includes(q);
      li.hidden = !(catOk && qOk);
    });
  }

  // Category filter pills
  catButtons.forEach(function (btn) {
    btn.addEventListener('click', function () {
      state.cat = btn.dataset.cat || 'all';
      catButtons.forEach(function (b) {
        const on = b === btn;
        b.classList.toggle('is-active', on);
        b.setAttribute('aria-selected', on ? 'true' : 'false');
      });
      applyRailFilters();
    });
  });

  if (railFilter) {
    railFilter.addEventListener('input', applyRailFilters);
  }

  // Left rail item click
  railItems.forEach(function (btn) {
    btn.addEventListener('click', function () {
      selectEntity(btn.dataset.entityId);
    });
  });

  // Mode switcher tabs
  modeTabs.forEach(function (tab) {
    tab.addEventListener('click', function () {
      setMode(tab.dataset.mode);
    });
  });

  // SVG Constellation node click & keyboard support
  mapNodes.forEach(function (node) {
    function activate() {
      selectEntity(node.dataset.entityId);
    }
    node.addEventListener('click', activate);
    node.addEventListener('keydown', function (e) {
      if (e.key === 'Enter' || e.key === ' ') {
        e.preventDefault();
        activate();
      }
    });
  });

  // Quick preset chips & Education/Chain cards
  Array.from(document.querySelectorAll('.preset-chip[data-preset-id]')).forEach(function (chip) {
    chip.addEventListener('click', function () {
      selectEntity(chip.dataset.presetId, chip.dataset.presetMode || 'map');
    });
  });
  Array.from(workspace.querySelectorAll('[data-select-id]')).forEach(function (card) {
    card.addEventListener('click', function (e) {
      if (e.target.closest('a')) return;
      selectEntity(card.dataset.selectId);
    });
  });

  // Inspector mode handoff buttons
  if (inspGoLearn) {
    inspGoLearn.addEventListener('click', function () {
      setMode('learn');
    });
  }
  if (inspGoLean) {
    inspGoLean.addEventListener('click', function () {
      setMode('lean');
    });
  }
  if (inspCopy) {
    inspCopy.addEventListener('click', function () {
      const url = new URL(window.location.href);
      url.searchParams.set('mode', state.mode);
      url.searchParams.set('id', state.entityId);
      const text = url.toString();
      if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(text).then(function () {
          const orig = inspCopy.textContent;
          inspCopy.textContent = '딥링크 복사 완료 ✓';
          setTimeout(function () { inspCopy.textContent = orig; }, 1600);
        }).catch(function () {});
      }
    });
  }

  // Global Command Bar (⌘K / Ctrl+K) + Static Agent Search Index Dropdown
  let dropdown = null;
  function ensureAgentIndex() {
    if (agentIndex) return Promise.resolve(agentIndex);
    return fetch('api/v1/search-index.json')
      .then(function (r) { return r.ok ? r.json() : null; })
      .then(function (data) {
        agentIndex = data;
        return data;
      })
      .catch(function () { return null; });
  }

  function closeDropdown() {
    if (dropdown) dropdown.hidden = true;
  }

  function renderCmdResults(query) {
    if (!cmdForm) return;
    if (!dropdown) {
      dropdown = document.createElement('ul');
      dropdown.className = 'cmd-dropdown';
      dropdown.setAttribute('role', 'listbox');
      dropdown.hidden = true;
      cmdForm.appendChild(dropdown);
    }
    const q = query.trim().toLowerCase();
    if (!q) {
      dropdown.hidden = true;
      return;
    }
    const pool = (agentIndex && agentIndex.items) ? agentIndex.items : railItems.map(function (btn) {
      const e = entityFromRailButton(btn);
      return { id: e.id, tier: e.badge, title: e.title, subtitle: e.sub, url: e.url };
    });
    const hits = pool.filter(function (it) {
      return (
        (it.title && it.title.toLowerCase().includes(q)) ||
        (it.subtitle && it.subtitle.toLowerCase().includes(q)) ||
        (it.summary && it.summary.toLowerCase().includes(q)) ||
        (it.tier && it.tier.toLowerCase().includes(q))
      );
    }).slice(0, 12);

    while (dropdown.firstChild) dropdown.removeChild(dropdown.firstChild);
    if (!hits.length) {
      const li = document.createElement('li');
      const p = document.createElement('div');
      p.className = 'cmd-opt';
      p.textContent = '일치하는 항목 없음 · Enter를 누르면 전체 조문 검색으로 이동합니다';
      li.appendChild(p);
      dropdown.appendChild(li);
      dropdown.hidden = false;
      return;
    }
    hits.forEach(function (hit) {
      const li = document.createElement('li');
      const btn = document.createElement('button');
      btn.type = 'button';
      btn.className = 'cmd-opt';
      const badge = document.createElement('span');
      badge.className = 'rail-badge';
      badge.textContent = hit.tier || '항목';
      const title = document.createElement('strong');
      title.textContent = hit.title;
      const sub = document.createElement('span');
      sub.className = 'cmd-opt-sub';
      sub.textContent = hit.subtitle || '';
      btn.appendChild(badge);
      btn.appendChild(title);
      btn.appendChild(sub);
      btn.addEventListener('click', function () {
        selectEntity(hit.id);
        closeDropdown();
        cmdInput.blur();
      });
      li.appendChild(btn);
      dropdown.appendChild(li);
    });
    dropdown.hidden = false;
  }

  if (cmdInput && cmdForm) {
    cmdInput.addEventListener('focus', function () {
      ensureAgentIndex().then(function () {
        if (cmdInput.value.trim()) renderCmdResults(cmdInput.value);
      });
    });
    cmdInput.addEventListener('input', function () {
      ensureAgentIndex().then(function () {
        renderCmdResults(cmdInput.value);
      });
    });
    cmdForm.addEventListener('submit', function (e) {
      const q = cmdInput.value.trim();
      if (!q) return;
      e.preventDefault();
      if (railFilter) {
        railFilter.value = q;
        applyRailFilters();
      }
      ensureAgentIndex().then(function (data) {
        if (data && data.items) {
          const hit = data.items.find(function (it) {
            return (it.title && it.title.toLowerCase().includes(q.toLowerCase())) ||
              (it.summary && it.summary.toLowerCase().includes(q.toLowerCase()));
          });
          if (hit) {
            selectEntity(hit.id);
            closeDropdown();
            return;
          }
        }
        window.location.href = 'find.html?q=' + encodeURIComponent(q);
      });
    });
    document.addEventListener('click', function (e) {
      if (!cmdForm.contains(e.target)) closeDropdown();
    });
  }

  document.addEventListener('keydown', function (e) {
    if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === 'k') {
      if (cmdInput) {
        e.preventDefault();
        cmdInput.focus();
        cmdInput.select();
      }
    } else if (e.key === 'Escape') {
      closeDropdown();
    }
  });

  // Hydrate initial state from URL query (?mode=map|learn|lean&id=...&q=...)
  const initParams = new URLSearchParams(window.location.search);
  const initMode = initParams.get('mode');
  const initId = initParams.get('id');
  const initQ = initParams.get('q');
  if (initQ && railFilter) {
    railFilter.value = initQ;
    applyRailFilters();
  }
  if (initId) {
    ensureAgentIndex().then(function () {
      selectEntity(initId, initMode || 'map', true);
    });
  } else {
    selectEntity(state.entityId, initMode || 'map', false);
  }
})();
