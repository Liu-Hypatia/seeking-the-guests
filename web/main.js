const [clueData, puzzleData, dialogueData] = await Promise.all([
  fetch("../data/clues.json").then((response) => response.json()),
  fetch("../data/puzzles.json").then((response) => response.json()),
  fetch("../data/dialogue.json").then((response) => response.json()),
]);

const app = document.querySelector("#app");
const modal = document.querySelector("#modal");
const art = (path) => `../assets/art/${path}`;
const clueArt = {
  invitation: "evidence/invitation.png",
  caravan_mark: "evidence/caravan_mark.png",
  waterskin: "evidence/waterskin.png",
  rubbing_spiral: "evidence/rubbing_spiral.png",
  rubbing_wave: "evidence/rubbing_wave.png",
  rubbing_arch: "evidence/rubbing_arch.png",
  goods_ledger: "evidence/goods_ledger.png",
  wrapped_bundle: "evidence/wrapped_bundle.png",
};
const clues = new Map((clueData.clues || []).map((clue) => [clue.id, clue]));
for (const clue of puzzleData.clues || []) clues.set(clue.id, clue);

const puzzleOrder = ["visual", "cipher", "logic", "relationship"];
const puzzleNames = { visual: "宴席残图修复", cipher: "拓印符号破译", logic: "地图位置推理", relationship: "人物关系还原" };
const puzzleDigits = ["壹", "贰", "叁", "肆"];
const state = freshState();

function freshState() {
  return {
    page: "menu", clues: new Set(), hostSpoken: false, briefing: false, trailUnlocked: false,
    puzzles: new Set(), attempts: {}, symbols: new Set(), trust: 0, visitedTrail: false,
    dialogue: null, dialogueIndex: 0, selectedClues: new Set(), activePuzzle: null,
    visualPlaced: Array(4).fill(null), visualRotations: Array(4).fill(0), selectedFragment: null,
    cipherAnswers: {}, logicEvidence: new Set(), relationshipEvidence: new Set(),
    endingIndex: 0, endingSeen: false, discoverySeen: false,
  };
}

function escapeHtml(value = "") {
  return String(value).replace(/[&<>"']/g, (char) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[char]);
}
function clue(id) { return clues.get(id) || { id, name: id, description: "", investigation: "" }; }
function collect(id) {
  if (state.clues.has(id)) return false;
  state.clues.add(id);
  if (state.hostSpoken) state.trust = Math.min(5, state.trust + 1);
  return true;
}
function completePuzzle(id, clueId) {
  state.puzzles.add(id);
  if (clueId) collect(clueId);
}
function puzzleOpen(id) {
  if (id === "visual") return state.trailUnlocked;
  const previousIndex = puzzleOrder.indexOf(id) - 1;
  return previousIndex >= 0 && state.puzzles.has(puzzleOrder[previousIndex]);
}
function progressCount() { return state.puzzles.size; }

function render() {
  if (state.page === "menu") return renderMenu();
  if (state.page === "workshop") return renderWorkshop();
  if (state.page === "banquet") return renderBanquet();
  if (state.page === "trail") return renderTrail();
  renderEnding();
}

function shell(content, title, location, showProgress = true) {
  const completed = progressCount();
  return `<div class="shell">
    <header class="topbar"><div class="brand">画壁寻客</div><div class="chapter">${escapeHtml(title)}</div>
      <div class="top-actions"><span class="progress">${showProgress ? `第一卷调查 · ${completed}/4` : "第一卷 · 消失的宴席"}</span>
      <button class="btn secondary" data-action="restart" aria-label="重新开始">重开</button></div>
    </header>${content}<footer class="footer-note">${escapeHtml(location)} · 原型谜题材料为虚构设计，不代表已考证史实</footer></div>`;
}

function muralScene(hostOnly = false) {
  const image = hostOnly ? "banquet_mural_vanished.png" : "banquet_mural_full.png";
  return `<img class="mural-image" src="${art(image)}" alt="${hostOnly ? "宾客消失后只留下女主人的宴会壁画" : "宾客齐全的宴会壁画"}">`;
}

function renderMenu() {
  app.innerHTML = shell(`<main class="main"><div class="menu-layout">
    <section class="cover-art">${muralScene()}<div class="cover-caption">宴席人物渐次淡去，只剩一席未完的故事。</div></section>
    <section class="panel case-file"><span class="case-number">案件档案　001</span><h1 class="case-title">消失的宴席</h1>
      <p class="case-description">现代敦煌壁画修复师

一幅描绘古代宴会的壁画里，宾客正在逐渐消失。画面最终只留下女主人。

进入壁画，调查留下的物件与记录，寻找第一位失踪的宾客。</p>
      <p class="eyebrow">第一阶段　/　于阗商人的踪迹</p><button class="btn start-button" data-action="start">开始调查　→</button></section>
  </div></main>`, "调查档案 · 序章", "壁画修复现场", false);
}

function renderWorkshop() {
  const text = state.dialogue?.lines[state.dialogueIndex] || "修复室里只剩工作灯的微光。你正在检视一幅宴会壁画，画中宾客的轮廓比上次记录时淡了许多。";
  app.innerHTML = shell(`<main class="main"><div class="page-heading"><h1>修复现场</h1><span class="eyebrow">现代 · 敦煌壁画修复室</span></div>
    <div class="layout">
      <aside class="sidebar"><section class="panel"><div class="panel-inner"><div class="panel-title"><h2>修复记录</h2></div><p class="task-copy">工作对象<br>宴会场景壁画</p><p class="copy">当前异常<br>画中宾客轮廓正在淡去。</p></div></section></aside>
      <section class="panel scene"><div class="scene-head"><h2>宴会壁画　/　现场记录</h2><span class="eyebrow">画中人物状态异常</span></div>
        <div class="scene-stage workshop-stage">${muralScene(state.dialogueIndex >= 2)}<div class="cover-caption">现代修复室中的壁画记录</div></div>
        <div class="scene-foot"><div class="dialogue" data-action="advance-dialogue"><span class="speaker">修复师</span><span class="dialogue-text">${escapeHtml(text)}<small>　点击任意位置继续</small></span></div>
        <button class="btn" data-action="workshop-next">${state.dialogueIndex < 2 ? "继续观察" : "触碰壁画，进入宴会厅"}</button></div>
      </section>
      <aside class="sidebar"><section class="panel"><div class="panel-inner"><div class="panel-title"><h2>调查步骤</h2></div><p class="task-copy">01　检视异常<br><br>02　观察宴席变化<br><br>03　进入壁画世界</p></div></section></aside>
    </div></main>`, "第一幕 · 异变", "现代 · 壁画修复现场");
  if (!state.dialogue) state.dialogue = { speaker: "修复师", lines: [
    dialogueData.opening.intro, dialogueData.opening.anomaly, dialogueData.opening.only_host,
  ] };
}

function renderBanquet() {
  const mainText = state.dialogue ? state.dialogue.lines[state.dialogueIndex] : "墙面传来细微的乐声。你伸手靠近那处空席，指尖触到的却不是石壁。";
  const found = [...state.clues].map((id) => clue(id));
  const task = !state.hostSpoken ? "先与女主人交谈，了解宾客消失的异样。" :
    (state.clues.size < 3 ? `调查宴席物件并记录线索。\n\n已记录：${state.clues.size} / 3` :
      (!state.briefing ? "带着三件物品的线索，再询问女主人。" :
        (!state.trailUnlocked ? "选择两条线索，推断商人可能前往何处。" : "踪迹方向已推得。可前往石亭继续调查。")));
  const objects = ["invitation", "caravan_mark", "waterskin"];
  app.innerHTML = shell(`<main class="main"><div class="page-heading"><h1>宴席调查</h1><span class="eyebrow">壁画 · 宴会厅　/　点击物件查看痕迹</span></div>
    <div class="layout">
      <aside class="sidebar"><section class="panel"><div class="panel-inner"><div class="panel-title"><h2>当前调查</h2></div><p class="task-copy">${escapeHtml(task)}</p><hr><p class="copy">证人<br>宴会女主人<br><br>对话与材料逐步解锁。</p></div></section></aside>
      <section class="panel scene"><div class="scene-head"><h2>宴席现场</h2><span class="eyebrow">选择一个物件进行检视</span></div>
        <div class="scene-stage">${muralScene()}<div class="hotspots">${objects.map((id) => `<button class="hotspot" data-action="inspect" data-id="${id}">${state.clues.has(id) ? "✓ " : "＋ "}${escapeHtml(clue(id).name)}</button>`).join("")}</div></div>
        <div class="scene-foot"><div class="dialogue" data-action="advance-dialogue"><span class="speaker">${state.dialogue?.speaker === "女主人" ? `<img class="speaker-portrait" src="${art("characters/hostess.png")}" alt="女主人" loading="lazy">` : ""}${state.dialogue ? escapeHtml(state.dialogue.speaker) : "调查记录"}</span><span class="dialogue-text">${escapeHtml(mainText)}<small>　点击此处可继续</small></span></div>
          <div class="actions"><button class="btn" data-action="talk">与女主人交谈</button><button class="btn secondary" data-action="archive">线索档案</button></div></div>
      </section>
      <aside class="sidebar">
        <section class="panel"><div class="panel-inner"><div class="panel-title"><h2>证物目录</h2></div><div class="evidence-list">${found.length ? found.map((item) => `<button class="evidence-row" data-action="inspect" data-id="${item.id}"><strong>${escapeHtml(item.name)}</strong><small>${escapeHtml(item.category || "线索")}</small></button>`).join("") : `<div class="empty">尚无证物记录。<br>检视宴席物件后，线索会归入此处。</div>`}</div></div></section>
        <section class="panel"><div class="panel-inner"><div class="panel-title"><h2>观察记录</h2></div><div class="copy">${state.clues.has("invitation") ? "宴会请帖 · 字迹属于女主人" : "宴会请帖 · 待调查"}<br>${state.clues.has("caravan_mark") ? "商队印记 · 路线延向谷地" : "商队印记 · 待调查"}<br>${state.clues.has("waterskin") ? "水囊痕迹 · 囊口干涸，附着细沙" : "水囊痕迹 · 待调查"}</div>
          ${state.trailUnlocked ? `<button class="btn wide" data-action="go-trail" style="margin-top:14px">前往踪迹区域</button>` : ""}</div></section>
      </aside>
    </div></main>`, "第一卷 · 壁上宴会", "壁画 · 宴会厅");
  if (state.dialogue) bindDialogueAdvance();
}

function renderTrail() {
  state.visitedTrail = true;
  const finished = puzzleOrder.filter((id) => state.puzzles.has(id)).length;
  const currentIndex = puzzleOrder.findIndex((id) => !state.puzzles.has(id));
  const currentId = currentIndex < 0 ? "" : puzzleOrder[currentIndex];
  const currentPuzzle = currentId ? puzzleData[currentId] : null;
  const cards = puzzleOrder.map((id, index) => {
    const done = state.puzzles.has(id), open = puzzleOpen(id);
    return `<div class="puzzle-step"><span class="puzzle-number">${puzzleDigits[index]}</span><div><strong>${escapeHtml(puzzleNames[id])}</strong><div class="puzzle-status">${done ? "已完成 · 线索已归档" : open ? "当前调查 · 可进入" : "待前序证据完成后开放"}</div></div><button class="btn ${open ? "" : "secondary"}" data-action="open-puzzle" data-id="${id}" ${open ? "" : "disabled"}>${done ? "查看" : open ? "开始" : "未解锁"}</button></div>`;
  }).join("");
  const evidence = [...state.clues].map((id) => clue(id));
  const stageDesc = !state.trailUnlocked ? "尚未推得踪迹区域。" : finished < 4 ? `调查进度：${finished} / 4。按档案顺序逐关推进。` : "四关调查完成。材料支持两人曾保持往来，也有一件未了之事；其他经过仍不能确认。";
  app.innerHTML = shell(`<main class="main"><div class="page-heading"><h1>于阗商人 · 踪迹调查</h1><span class="eyebrow">调查流程　${finished} / 4</span></div>
    <div class="progress-steps">${puzzleOrder.map((id, index) => `<div class="step ${state.puzzles.has(id) ? "done" : id === currentId ? "active" : ""}">${puzzleDigits[index]}　${puzzleNames[id]}</div>`).join("")}</div>
    <div class="trail-scene-art"><img src="${art("trail_oasis.png")}" alt="西侧绿洲石亭与浅水" loading="lazy"></div>
    <div class="trail-layout">
      <section class="panel"><div class="panel-inner"><div class="panel-title"><h2>案情简报</h2></div><p class="task-copy">${escapeHtml(stageDesc)}</p><p class="copy">先看图像，再读符号；位置有据后，再分析人物材料。</p>
        ${state.puzzles.has("logic") && !state.discoverySeen ? `<button class="btn wide" data-action="discovery">检查石亭遗留物</button>` : (state.discoverySeen ? `<p class="copy">遗留物已收入档案。</p>` : "")}
        ${state.puzzles.has("relationship") ? `<button class="btn wide" data-action="ending" style="margin-top:10px">${state.endingSeen ? "重看阶段性结尾" : "查看阶段性结尾"}</button>` : ""}
      </div></section>
      <section class="panel"><div class="panel-inner"><div class="panel-title"><h2>调查流程</h2></div><p class="copy">${currentPuzzle ? escapeHtml(currentPuzzle.instruction) : "所有阶段谜题已完成。"}</p><div class="puzzle-list">${cards}</div></div></section>
      <section class="panel"><div class="panel-inner"><div class="panel-title"><h2>证物目录</h2></div><div class="evidence-list">${evidence.length ? evidence.map((item) => `<div class="evidence-row"><strong>${escapeHtml(item.name)}</strong><small>${escapeHtml(item.category || "线索")}</small></div>`).join("") : `<div class="empty">暂无证物。</div>`}</div><hr><p class="copy">女主人对你的信任：${state.trust} / 5</p><p class="eyebrow">关系材料仅代表本案推断，不视为已确认史实。</p></div></section>
    </div><div class="actions" style="margin-top:14px"><button class="btn secondary" data-action="back-banquet">返回宴会厅</button></div></main>`, "第一卷 · 踪迹调查", "旧道 · 绿洲石亭");
}

function renderEnding() {
  const lines = dialogueData.ending || [];
  app.innerHTML = shell(`<main class="main"><section class="panel case-file"><span class="case-number">阶段性结尾　/　第一席</span><h1>尚未写完的故事</h1><div class="result-lines">${lines.slice(0, state.endingIndex + 1).map((line) => `<p>${escapeHtml(line)}</p>`).join("")}</div>
    <div class="actions"><button class="btn" data-action="ending-next">${state.endingIndex < lines.length - 1 ? "继续" : "结束本阶段"}</button><button class="btn secondary" data-action="back-trail">返回调查</button></div></section></main>`, "阶段性结尾", "第一卷 · 消失的宴席");
}

function bindDialogueAdvance() {
  document.querySelectorAll('[data-action="advance-dialogue"]').forEach((node) => node.addEventListener("click", advanceDialogue));
}
function startDialogue(speaker, lines) {
  state.dialogue = { speaker, lines };
  state.dialogueIndex = 0;
  render();
}
function advanceDialogue() {
  if (!state.dialogue) return;
  state.dialogueIndex += 1;
  if (state.dialogueIndex >= state.dialogue.lines.length) {
    if (state.page === "banquet" && state.dialogue.speaker === "女主人" && !state.hostSpoken) {
      state.hostSpoken = true;
      state.trust = Math.max(1, state.trust);
    }
    state.dialogue = null;
    if (state.page === "banquet" && state._pendingBriefing) {
      state._pendingBriefing = false;
      state.briefing = true;
    }
  }
  render();
}

function showModal(title, body, actions = "") {
  modal.innerHTML = `<div class="modal-content"><div class="modal-heading"><div><h2>${escapeHtml(title)}</h2></div><button class="btn secondary" data-modal-close aria-label="关闭">关闭</button></div><div class="modal-body">${body}</div>${actions ? `<div class="modal-actions">${actions}</div>` : ""}</div>`;
  modal.showModal();
  modal.querySelector("[data-modal-close]").addEventListener("click", () => modal.close());
  modal.addEventListener("click", (event) => { if (event.target === modal) modal.close(); }, { once: true });
}
function feedback(message, type = "") {
  const target = modal.querySelector(".feedback");
  if (!target) return;
  target.className = `feedback ${type}`;
  target.textContent = message;
}
function modalLayout(title, instruction, body, action) {
  showModal(title, `<p class="copy">${escapeHtml(instruction)}</p>${body}<div class="feedback" aria-live="polite"></div>`, action);
}

function openInspect(id) {
  const item = clue(id);
  const already = state.clues.has(id);
  const illustration = clueArt[id] ? `<img class="evidence-illustration" src="${art(clueArt[id])}" alt="${escapeHtml(item.name)}" loading="lazy">` : "";
  modalLayout(`物件检视 · ${item.name}`, item.investigation || item.description, `${illustration}<div class="hint">观察痕迹只能提供部分信息。将它与其他材料对照后再下结论。</div>`, `<button class="btn" data-collect="${id}" ${already ? "disabled" : ""}>${already ? "已收入档案" : "记录为线索"}</button>`);
  modal.querySelector("[data-collect]").addEventListener("click", (event) => {
    collect(event.currentTarget.dataset.collect);
    feedback("已加入证物目录。", "success");
    event.currentTarget.textContent = "已收入档案";
    event.currentTarget.disabled = true;
    renderBehindModal();
  });
}
function renderBehindModal() {
  if (state.page === "banquet") renderBanquet();
  if (state.page === "trail") renderTrail();
}

function openArchive() {
  const available = [...state.clues].map((id) => clue(id));
  const entries = available.map((item) => `<button class="clue-select" data-clue-select="${item.id}"><strong>${escapeHtml(item.name)}</strong><p>${escapeHtml(item.description)}</p><small>${escapeHtml(item.category || "线索")}</small></button>`).join("");
  const body = `<div class="clue-grid">${entries || `<div class="empty">尚无已收集的线索。</div>`}</div><p class="hint" style="margin-top:12px">请帖说明人物与宴会背景；要推断去向，需要把路线痕迹和旅途需求放在一起。</p><div class="feedback" aria-live="polite"></div>`;
  showModal("线索档案 · 选择两条材料建立联系", `<p class="copy">浏览已收集线索，并挑选两条进行位置推理。</p>${body}`, `<button class="btn" data-action-submit-inference>关联所选线索</button>`);
  state.selectedClues.clear();
  modal.querySelectorAll("[data-clue-select]").forEach((button) => button.addEventListener("click", () => {
    const id = button.dataset.clueSelect;
    if (state.selectedClues.has(id)) state.selectedClues.delete(id);
    else if (state.selectedClues.size < 2) state.selectedClues.add(id);
    else feedback("一次关联只能选择两条线索。", "error");
    button.classList.toggle("selected", state.selectedClues.has(id));
    if (modal.querySelector(".feedback")?.textContent !== "一次关联只能选择两条线索。") feedback(`已选择 ${state.selectedClues.size} / 2 条线索。`);
  }));
  modal.querySelector("[data-action-submit-inference]").addEventListener("click", submitInference);
}
function submitInference() {
  if (!state.briefing) return feedback("先听完女主人的调查说明，再进行位置推理。", "error");
  if (state.selectedClues.size !== 2) return feedback("请选择两条已收集的线索，再尝试建立联系。", "error");
  const selected = [...state.selectedClues];
  const valid = selected.includes("caravan_mark") && selected.includes("waterskin");
  if (!valid) {
    return feedback(`「${selected.map((id) => clue(id).name).join("、")}」还不足以指向具体位置。请让路线和旅途需求相互印证。`, "error");
  }
  state.trailUnlocked = true;
  state._inferenceDone = true;
  feedback("货签路线指向低处谷地，干涸的水囊又显示旅途需要补水。两条线索共同指向谷地水源附近。", "success");
  renderBehindModal();
  const action = modal.querySelector("[data-action-submit-inference]");
  action.textContent = "前往踪迹区域";
  action.onclick = () => { modal.close(); state.page = "trail"; render(); };
}

function openPuzzle(id) {
  if (!puzzleOpen(id)) return;
  state.activePuzzle = id;
  if (id === "visual") return openVisualPuzzle();
  if (id === "cipher") return openCipherPuzzle();
  if (id === "logic") return openLogicPuzzle();
  openRelationshipPuzzle();
}

function openVisualPuzzle() {
  const data = puzzleData.visual;
  const names = data.fragment_names;
  const slotNames = data.slot_names;
  const edges = data.fragment_edges;
  const edgeNames = data.edge_names;
  const solutionSlots = data.solution_slots;
  const rotations = data.solution_rotations;
  if (!state.visualPlaced.some(Boolean)) state.visualPlaced = Array(4).fill(null);
  let selected = state.selectedFragment;
  const slotMarkup = () => state.visualPlaced.map((item, index) => `<button class="slot ${selected === index ? "selected" : ""}" data-slot="${index}" aria-label="${slotNames[index]}">${item ? `<strong>${escapeHtml(names[item.id])}</strong><small>${(item.rotation * 90)}°　${edgeNames[edges[item.id][0]]}</small>` : `<strong>${escapeHtml(slotNames[index])}</strong><small>${escapeHtml(data.slot_edge_clues[index])}</small><span>＋放置残片</span>`}</button>`).join("");
  const fragmentMarkup = () => names.map((name, index) => {
    const placedIndex = state.visualPlaced.findIndex((item) => item?.id === index);
    const displayedRotation = placedIndex >= 0 ? state.visualPlaced[placedIndex].rotation : state.visualRotations[index];
    const edgeText = edges[index].map((edge, side) => `${["上", "右", "下", "左"][(side + displayedRotation) % 4]}:${edgeNames[edge]}`).join("　");
    return `<button class="fragment ${selected === index ? "selected" : ""}" draggable="true" data-fragment="${index}" ${placedIndex >= 0 ? "disabled" : ""}><strong>${escapeHtml(name)}</strong><small>${edgeText}</small></button>`;
  }).join("");
  const body = `<img class="puzzle-mural-preview" src="${art("banquet_mural_full.png")}" alt="待修复的宴席壁画" loading="lazy"><div class="puzzle-workspace"><section><h3>散落的壁画碎片</h3><p class="eyebrow">可拖动，或先点碎片再点放置槽</p><div class="fragment-list" id="fragment-list">${fragmentMarkup()}</div></section><section><h3>宴席图 · 放置槽</h3><p class="eyebrow">观察四边纹样，匹配连续图案</p><div class="slots" id="slots">${slotMarkup()}</div></section></div>`;
  modalLayout(data.title, data.instruction, body, `<button class="btn secondary" data-rotate>旋转所选碎片 90°</button><button class="btn" data-check-visual>检查拼合</button>`);
  const bodyNode = modal.querySelector(".modal-body");
  bodyNode.addEventListener("click", (event) => {
    const fragmentButton = event.target.closest("[data-fragment]");
    const slotButton = event.target.closest("[data-slot]");
    if (fragmentButton && !fragmentButton.disabled) {
      selected = Number(fragmentButton.dataset.fragment);
      state.selectedFragment = selected;
      feedback(`已选中：${names[selected]}。选择一个空位放置。`);
      openVisualPuzzle();
    } else if (slotButton) {
      const slot = Number(slotButton.dataset.slot);
      if (selected === null || selected === undefined) {
        if (state.visualPlaced[slot]) {
          selected = `slot:${slot}`;
          state.selectedFragment = selected;
          feedback("已选中槽位碎片，可旋转后检查方向。");
          openVisualPuzzle();
        } else feedback("请先选择一块残片。", "error");
        return;
      }
      let pieceId = selected;
      let pieceRotation = 0;
      if (typeof selected === "string" && selected.startsWith("slot:")) {
        const from = Number(selected.split(":")[1]);
        pieceId = state.visualPlaced[from]?.id;
        pieceRotation = state.visualPlaced[from]?.rotation || 0;
        state.visualPlaced[from] = null;
      }
      if (typeof pieceId === "number" && pieceId >= 0 && pieceId < 4) {
        state.visualPlaced.forEach((item, index) => { if (item?.id === pieceId) state.visualPlaced[index] = null; });
        state.visualPlaced[slot] = { id: pieceId, rotation: pieceRotation || state.visualRotations[pieceId] };
      }
      selected = null;
      state.selectedFragment = null;
      openVisualPuzzle();
    }
  });
  bodyNode.addEventListener("dragstart", (event) => {
    const piece = event.target.closest("[data-fragment]");
    if (piece) event.dataTransfer.setData("text/plain", piece.dataset.fragment);
  });
  bodyNode.addEventListener("dragover", (event) => { if (event.target.closest("[data-slot]")) event.preventDefault(); });
  bodyNode.addEventListener("drop", (event) => {
    const slot = event.target.closest("[data-slot]");
    if (!slot) return;
    event.preventDefault();
    state.visualPlaced.forEach((item, index) => { if (item?.id === Number(event.dataTransfer.getData("text/plain"))) state.visualPlaced[index] = null; });
    const fragmentId = Number(event.dataTransfer.getData("text/plain"));
    state.visualPlaced[Number(slot.dataset.slot)] = { id: fragmentId, rotation: state.visualRotations[fragmentId] };
    selected = null;
    state.selectedFragment = null;
    openVisualPuzzle();
  });
  modal.querySelector("[data-rotate]").addEventListener("click", () => {
    if (selected === null || selected === undefined) return feedback("先选择一块残片，再旋转它。", "error");
    if (typeof selected === "string" && selected.startsWith("slot:")) {
      const slot = Number(selected.split(":")[1]);
      if (state.visualPlaced[slot]) state.visualPlaced[slot].rotation = (state.visualPlaced[slot].rotation + 1) % 4;
    } else state.visualRotations[selected] = (state.visualRotations[selected] + 1) % 4;
    openVisualPuzzle();
    feedback("碎片已旋转。检查每条边的纹样方向。", "success");
  });
  modal.querySelector("[data-check-visual]").addEventListener("click", () => {
    if (state.visualPlaced.some((item) => !item)) return feedback("还有残片没有放入空位。", "error");
    const correct = state.visualPlaced.every((item, slot) => item.id === solutionSlots[slot] && item.rotation === rotations[slot]);
    if (!correct) {
      const attempt = state.attempts.visual || 0;
      state.attempts.visual = attempt + 1;
      return feedback(data.feedback[Math.min(attempt, data.feedback.length - 1)], "error");
    }
    state.puzzles.add("visual");
    collect(data.revealed_clue.id);
    feedback("残图修复完成！西侧席位旁显出货袋轮廓，外侧纹样连向水源与亭状建筑。新线索已归档。", "success");
    renderBehindModal();
    completeButton("[data-check-visual]", "已完成 · 返回谜题桌", () => { modal.close(); state.activePuzzle = null; render(); });
  });
}

function completeButton(selector, text, handler) {
  const button = modal.querySelector(selector);
  button.textContent = text;
  button.onclick = handler;
}

function openCipherPuzzle() {
  const data = puzzleData.cipher;
  const records = data.records.map((record) => `<article class="record-card"><strong>${escapeHtml(record.title)}</strong><p>${escapeHtml(record.text)}</p><small>图形：${record.symbols.map((id) => data.symbols.find((symbol) => symbol.id === id)?.glyph || "").join(" · ")}</small></article>`).join("");
  const rows = data.symbols.map((symbol) => `<div class="symbol-row"><span class="glyph"><img class="rubbing-icon" src="${art(`evidence/${symbol.clue_id}.png`)}" alt="${escapeHtml(symbol.description)}"></span><div><strong>${escapeHtml(symbol.description)}</strong><p class="eyebrow">${state.symbols.has(symbol.id) ? "已拓印并收入档案" : "观察记录中的重复位置"}</p></div><select data-symbol="${symbol.id}" ${state.symbols.has(symbol.id) ? "" : "disabled"}><option value="">选择含义</option>${symbol.options.map((option) => `<option value="${escapeHtml(option)}" ${state.cipherAnswers[symbol.id] === option ? "selected" : ""}>${escapeHtml(option)}</option>`).join("")}</select><button class="btn secondary" data-rub="${symbol.id}" ${state.symbols.has(symbol.id) ? "disabled" : ""}>${state.symbols.has(symbol.id) ? "已拓印" : "拓印"}</button></div>`).join("");
  modalLayout(data.title, data.instruction, `<div class="record-grid">${records}</div><h3 style="margin-top:18px">拓印与含义</h3>${rows}<p class="hint">待解读序列：${data.cipher_sequence.map((id) => data.symbols.find((symbol) => symbol.id === id)?.glyph || "").join(" · ")}　→　？</p>`, `<button class="btn" data-decode>解读拓印序列</button>`);
  modal.querySelectorAll("[data-rub]").forEach((button) => button.addEventListener("click", () => {
    const symbol = data.symbols.find((entry) => entry.id === button.dataset.rub);
    state.symbols.add(symbol.id);
    collect(symbol.clue_id);
    openCipherPuzzle();
    feedback("拓印已收入线索档案。比对两页行记中重复出现的位置。", "success");
  }));
  modal.querySelectorAll("[data-symbol]").forEach((select) => select.addEventListener("change", () => { state.cipherAnswers[select.dataset.symbol] = select.value; }));
  modal.querySelector("[data-decode]").addEventListener("click", () => {
    if (state.symbols.size !== data.symbols.length) return feedback("先拓印全部三个符号，再逐一对照行记。", "error");
    if (data.symbols.some((symbol) => !state.cipherAnswers[symbol.id])) return feedback("请为每个拓印符号选择一个可能含义。", "error");
    const correct = data.symbols.every((symbol) => state.cipherAnswers[symbol.id] === symbol.answer);
    if (!correct) {
      const attempt = state.attempts.cipher || 0;
      state.attempts.cipher = attempt + 1;
      return feedback(data.feedback[Math.min(attempt, data.feedback.length - 1)], "error");
    }
    completePuzzle("cipher", data.decoded_clue.id);
    feedback("解读成功：西 · 水 · 亭。这组拓印已加入线索档案。", "success");
    renderBehindModal();
    completeButton("[data-decode]", "已完成 · 返回谜题桌", () => { modal.close(); state.activePuzzle = null; render(); });
  });
}

function openLogicPuzzle() {
  const data = puzzleData.logic;
  const eligible = data.evidence_ids.filter((id) => state.clues.has(id));
  const evidenceRows = eligible.map((id) => {
    const item = clue(id);
    return `<label class="clue-select"><input type="checkbox" data-logic-evidence="${id}" ${state.logicEvidence.has(id) ? "checked" : ""}> <strong>${escapeHtml(item.name)}</strong><p>${escapeHtml(item.description)}</p></label>`;
  }).join("");
  const locations = data.locations.map((name) => `<button class="btn map-place" data-location="${escapeHtml(name)}">${escapeHtml(name)}</button>`).join("");
  modalLayout(data.title, data.instruction, `<div class="puzzle-workspace"><section><h3>放入推理栏的证据</h3><div class="evidence-list">${evidenceRows}</div></section><section><h3>路线图 · 选择最符合的地点</h3><div class="map-board">${locations}</div></section></div>`, `<span class="eyebrow">证据数：${state.logicEvidence.size} / ${data.required_evidence.length}</span>`);
  modal.querySelectorAll("[data-logic-evidence]").forEach((input) => input.addEventListener("change", () => {
    if (input.checked) state.logicEvidence.add(input.dataset.logicEvidence); else state.logicEvidence.delete(input.dataset.logicEvidence);
    const count = modal.querySelector(".modal-actions .eyebrow");
    if (count) count.textContent = `证据数：${state.logicEvidence.size} / ${data.required_evidence.length}`;
  }));
  modal.querySelectorAll("[data-location]").forEach((button) => button.addEventListener("click", () => {
    const allEvidence = data.required_evidence.every((id) => state.logicEvidence.has(id));
    if (button.dataset.location !== data.correct_location || !allEvidence) {
      const attempt = state.attempts.logic || 0;
      state.attempts.logic = attempt + 1;
      return feedback(data.feedback[Math.min(attempt, data.feedback.length - 1)], "error");
    }
    completePuzzle("logic", data.revealed_clue.id);
    feedback("证据交叉吻合：西侧绿洲石亭最符合路线、图像和拓印。", "success");
    renderBehindModal();
    modal.querySelectorAll("[data-location]").forEach((choice) => { choice.disabled = true; });
    const actions = modal.querySelector(".modal-actions");
    actions.innerHTML = `<button class="btn" data-close-puzzle>完成 · 返回谜题桌</button>`;
    actions.querySelector("button").addEventListener("click", () => { modal.close(); state.activePuzzle = null; render(); });
  }));
}

function openRelationshipPuzzle() {
  const data = puzzleData.relationship;
  const cards = data.evidence.map((item) => `<button class="evidence-card ${state.relationshipEvidence.has(item.id) ? "selected" : ""}" data-relationship-evidence="${item.id}">${item.id === "goods_ledger" ? `<img class="relationship-art" src="${art("evidence/goods_ledger.png")}" alt="货物记录" loading="lazy">` : ""}<strong>${escapeHtml(item.title)}</strong><p>${escapeHtml(item.text)}</p></button>`).join("");
  const conclusions = data.conclusions.map((conclusion) => `<option value="${escapeHtml(conclusion)}">${escapeHtml(conclusion)}</option>`).join("");
  modalLayout(data.title, data.instruction, `<div class="evidence-cards">${cards}</div><label for="relationship-conclusion" style="display:block;margin-top:16px">你认为材料最多支持哪个结论？</label><select id="relationship-conclusion" style="width:100%;margin-top:8px"><option value="">选择一项结论</option>${conclusions}</select><p class="hint" style="margin-top:10px">这些便笺、记录与行记均为本谜题的虚构材料，不代表已定剧情或历史事实。</p>`, `<button class="btn" data-submit-relationship>整理证据并提交推断</button>`);
  modal.querySelectorAll("[data-relationship-evidence]").forEach((button) => button.addEventListener("click", () => {
    const id = button.dataset.relationshipEvidence;
    if (state.relationshipEvidence.has(id)) state.relationshipEvidence.delete(id); else state.relationshipEvidence.add(id);
    button.classList.toggle("selected", state.relationshipEvidence.has(id));
  }));
  modal.querySelector("[data-submit-relationship]").addEventListener("click", () => {
    const selectedConclusion = modal.querySelector("#relationship-conclusion").value;
    if (!selectedConclusion) return feedback("先阅读材料并选择一项人物关系结论。", "error");
    const validEvidence = data.required_evidence.every((id) => state.relationshipEvidence.has(id));
    if (!validEvidence || selectedConclusion !== data.correct_conclusion) {
      const attempt = state.attempts.relationship || 0;
      state.attempts.relationship = attempt + 1;
      return feedback(data.feedback[Math.min(attempt, data.feedback.length - 1)], "error");
    }
    completePuzzle("relationship");
    state.trust = Math.min(5, state.trust + 2);
    feedback("材料相互印证：他们曾持续往来，且有一件尚未了结的事。女主人愿意把记得的部分交给你。", "success");
    renderBehindModal();
    completeButton("[data-submit-relationship]", "完成 · 返回谜题桌", () => { modal.close(); state.activePuzzle = null; render(); });
  });
}

function openDiscovery() {
  const text = dialogueData.trail_discovery;
  modalLayout("石亭旁的发现", text.join("\n\n"), `<img class="evidence-illustration bundle-illustration" src="${art("evidence/wrapped_bundle.png")}" alt="折叠的包布" loading="lazy"><div class="hint">包布没有姓名或印记，不能据此确认物主。</div>`, `<button class="btn" data-collect-bundle>收入线索档案</button>`);
  modal.querySelector("[data-collect-bundle]").addEventListener("click", () => {
    collect("wrapped_bundle");
    state.discoverySeen = true;
    feedback("遗留包布已加入证物目录。", "success");
    renderBehindModal();
    completeButton("[data-collect-bundle]", "已收入档案 · 返回", () => { modal.close(); render(); });
  });
}

function resetGame() {
  modal.close();
  Object.assign(state, freshState());
  render();
}

app.addEventListener("click", (event) => {
  const button = event.target.closest("[data-action]");
  if (!button) return;
  switch (button.dataset.action) {
    case "restart": resetGame(); break;
    case "start":
      state.page = "workshop";
      state.dialogue = { speaker: "修复师", lines: [dialogueData.opening.intro, dialogueData.opening.anomaly, dialogueData.opening.only_host] };
      state.dialogueIndex = 0;
      render();
      break;
    case "advance-dialogue": advanceDialogue(); break;
    case "workshop-next":
      if (state.dialogueIndex < 2) {
        state.dialogueIndex += 1;
        render();
      } else {
        state.page = "banquet";
        state.dialogue = null;
        render();
        startDialogue("女主人", dialogueData.host_initial);
      }
      break;
    case "inspect":
      if (!state.hostSpoken) return startDialogue("女主人", dialogueData.not_yet_spoken);
      openInspect(button.dataset.id);
      break;
    case "talk":
      if (!state.hostSpoken) {
        state.hostSpoken = true;
        state.trust = Math.max(1, state.trust);
        return startDialogue("女主人", dialogueData.host_initial);
      }
      if (state.clues.size >= 3 && !state.briefing) {
        state._pendingBriefing = true;
        return startDialogue("女主人", dialogueData.host_puzzle_briefing);
      }
      if (state.puzzles.has("relationship")) return startDialogue("女主人", dialogueData.host_after_relationship);
      if (state.trust >= 3) return startDialogue("女主人", dialogueData.host_trust_growing);
      startDialogue("女主人", dialogueData.host_repeat);
      break;
    case "archive": openArchive(); break;
    case "go-trail": state.page = "trail"; render(); break;
    case "open-puzzle": openPuzzle(button.dataset.id); break;
    case "back-banquet": state.page = "banquet"; render(); break;
    case "discovery": openDiscovery(); break;
    case "ending": state.page = "ending"; state.endingIndex = 0; render(); break;
    case "ending-next": {
      const lines = dialogueData.ending || [];
      if (state.endingIndex < lines.length - 1) state.endingIndex += 1;
      else state.endingSeen = true;
      render();
      break;
    }
    case "back-trail": state.page = "trail"; render(); break;
  }
});

render();


