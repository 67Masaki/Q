<!DOCTYPE html>
<html lang="ja">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
<meta name="apple-mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-status-bar-style" content="black-translucent">
<meta name="apple-mobile-web-app-title" content="WorldBox風">
<title>Mini WorldBox - iPhone版</title>
<style>
  * {
    box-sizing: border-box;
    -webkit-user-select: none;
    user-select: none;
    -webkit-touch-callout: none;
  }
  html, body {
    margin: 0; padding: 0; width: 100%; height: 100%;
    background: #14161c; color: #eee;
    font-family: -apple-system, BlinkMacSystemFont, "Hiragino Sans", sans-serif;
    display: flex; flex-direction: column; overflow: hidden;
    touch-action: none;
  }
  #top-bar {
    background: #222530;
    padding: env(safe-area-inset-top, 10px) 10px 8px 10px;
    display: flex; flex-direction: column; gap: 6px;
    border-bottom: 1px solid #383d4f; z-index: 10;
  }
  .top-row {
    display: flex; justify-content: space-between; align-items: center;
  }
  .stats {
    display: flex; gap: 8px; font-size: 12px;
  }
  .stat-box {
    background: #14161c; padding: 3px 7px; border-radius: 4px;
  }
  .controls {
    display: flex; gap: 5px;
  }
  .controls button {
    padding: 5px 8px; font-size: 12px;
  }
  #canvas-wrapper {
    flex: 1; display: flex; justify-content: center; align-items: center;
    background: #0d0f14; position: relative; overflow: hidden;
  }
  canvas {
    image-rendering: pixelated;
    box-shadow: 0 0 15px rgba(0,0,0,0.8);
  }
  #overlay-panel {
    position: absolute; top: 8px; left: 8px; right: 8px;
    background: rgba(30, 33, 43, 0.94); border: 1px solid #4a5168;
    border-radius: 8px; padding: 10px; font-size: 12px;
    max-height: 60%; overflow-y: auto; display: none; z-index: 20;
    touch-action: pan-y;
  }
  #overlay-panel.show { display: block; }
  .kingdom-item {
    display: flex; justify-content: space-between; padding: 5px 0;
    border-bottom: 1px solid #323746;
  }
  .color-dot {
    width: 10px; height: 10px; border-radius: 50%; display: inline-block; margin-right: 6px;
  }
  #log-toast {
    position: absolute; bottom: 8px; left: 8px; right: 8px;
    background: rgba(20, 22, 28, 0.8); color: #ffd166;
    font-size: 11px; padding: 5px 8px; border-radius: 4px;
    pointer-events: none; text-align: center;
    white-space: nowrap; overflow: hidden; text-overflow: ellipsis;
  }
  #bottom-bar {
    background: #222530; border-top: 1px solid #383d4f;
    padding: 8px 8px calc(env(safe-area-inset-bottom, 8px) + 6px) 8px;
    display: flex; flex-direction: column; gap: 8px; z-index: 10;
  }
  .brush-row {
    display: flex; align-items: center; justify-content: space-between;
    font-size: 12px; padding: 0 4px;
  }
  #toolbar {
    display: flex; gap: 6px; overflow-x: auto; padding-bottom: 4px;
    -webkit-overflow-scrolling: touch; touch-action: pan-x;
  }
  #toolbar::-webkit-scrollbar { display: none; }
  button {
    background: #323746; color: #fff; border: 1px solid #4a5168;
    padding: 8px 11px; border-radius: 6px; font-size: 13px;
    white-space: nowrap; flex-shrink: 0;
  }
  button.active {
    background: #e67e22; border-color: #f39c12; font-weight: bold;
  }
</style>
</head>
<body>

<div id="top-bar">
  <div class="top-row">
    <div style="font-weight:bold; color:#f39c12; font-size:14px;">🌍 WorldBox風</div>
    <div class="controls">
      <button id="btn-info">📊 勢力図</button>
      <button id="btn-pause">⏸</button>
      <button id="btn-speed">⏩ 1x</button>
      <button id="btn-regen">🔄 新世界</button>
    </div>
  </div>
  <div class="stats">
    <div class="stat-box">📅 <span id="year-display">1</span>年</div>
    <div class="stat-box">👥 <span id="pop-display">0</span>人</div>
    <div class="stat-box">🏰 <span id="kingdom-count">0</span>王朝</div>
    <div class="stat-box">🌲 <span id="forest-display">0</span>%</div>
  </div>
</div>

<div id="canvas-wrapper">
  <canvas id="worldCanvas"></canvas>
  <div id="log-toast">画面を指でなぞって人間や自然を配置しよう！</div>
  <div id="overlay-panel">
    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:6px;">
      <strong style="color:#a3b8cc;">👑 世界の勢力図 & 王朝史</strong>
      <button id="btn-close-info" style="padding:2px 8px; font-size:11px;">閉じる</button>
    </div>
    <div id="kingdom-list" style="margin-bottom:10px;">王朝はまだありません</div>
    <div style="color:#a3b8cc; font-weight:bold; margin-bottom:4px;">📜 最近の出来事</div>
    <div id="log-box" style="color:#b0b8c8; line-height:1.4;"></div>
  </div>
</div>

<div id="bottom-bar">
  <div class="brush-row">
    <span>🖌 ブラシサイズ: <strong id="brush-val">2</strong></span>
    <input type="range" id="brush-size" min="1" max="6" value="2" style="width: 55%;">
  </div>
  <div id="toolbar">
    <button class="tool-btn active" data-tool="human">🧑 人間</button>
    <button class="tool-btn" data-tool="forest">🌲 森</button>
    <button class="tool-btn" data-tool="rain">🌧 雨</button>
    <button class="tool-btn" data-tool="water">🌊 海</button>
    <button class="tool-btn" data-tool="sand">🏖 砂浜</button>
    <button class="tool-btn" data-tool="grass">🌱 草原</button>
    <button class="tool-btn" data-tool="mountain">⛰ 山</button>
    <button class="tool-btn" data-tool="fire">🔥 炎</button>
    <button class="tool-btn" data-tool="lava">🌋 溶岩</button>
    <button class="tool-btn" data-tool="meteor">☄️ 隕石</button>
    <button class="tool-btn" data-tool="plague">☣️ 疫病</button>
    <button class="tool-btn" data-tool="war">⚔️ 戦争</button>
  </div>
</div>

<script>
const GRID_W = 90;
const GRID_H = 110;
let TILE_SIZE = 4;

const TERRAIN = {
  DEEP_WATER: 0, WATER: 1, SAND: 2, GRASS: 3,
  FOREST: 4, MOUNTAIN: 5, SNOW: 6, LAVA: 7, ASH: 8
};

const COLORS = {
  [TERRAIN.DEEP_WATER]: '#1e4b7a',
  [TERRAIN.WATER]: '#2b6cb0',
  [TERRAIN.SAND]: '#e2c778',
  [TERRAIN.GRASS]: '#5ca342',
  [TERRAIN.FOREST]: '#346b26',
  [TERRAIN.MOUNTAIN]: '#6e737b',
  [TERRAIN.SNOW]: '#e2e8f0',
  [TERRAIN.LAVA]: '#e53e3e',
  [TERRAIN.ASH]: '#2d3748'
};

const KINGDOM_COLORS = [
  '#ff4d4d', '#4da6ff', '#ffcc00', '#b366ff',
  '#ff8533', '#00e6ac', '#ff66b3', '#a3ff1a',
  '#ff9999', '#66d9ff', '#ffe066', '#d9b3ff'
];

// === 25種類 × 25種類 = 625通りの架空王朝名ジェネレーター ===
const DYNASTY_PREFIXES = [
  'アストリア', 'ヴァルハラ', 'アルカディア', 'エルドラド', 'ノヴァリス',
  'シルヴァニア', 'イグニス', 'セレスティア', 'オベロン', 'レムリア',
  'アヴァロン', 'ヒュペリオン', 'クロノス', 'ソラリス', 'ルナリア',
  'ドラゴニア', 'フェニクス', 'エリュシオン', 'タルタロス', 'オリンポス',
  'バビロニア', 'カルタゴ', 'ビザンツ', 'メリディアン', 'ゼファー'
];

const DYNASTY_SUFFIXES = [
  '王朝', '帝国', '神聖帝国', '王国', '大公国',
  '皇朝', '覇王朝', '連邦', '共和国', '公国',
  '首長国', '聖王国', '騎士団領', '辺境伯領', '都市同盟',
  '黄金朝', '白銀朝', '紅蓮朝', '蒼穹朝', '黎明朝',
  '黄昏朝', '永久朝', '神権国', '統治領', '合衆国'
];

// 625個のリストを生成してシャッフル
const ALL_DYNASTY_NAMES = [];
for (const p of DYNASTY_PREFIXES) {
  for (const s of DYNASTY_SUFFIXES) {
    ALL_DYNASTY_NAMES.push(p + s);
  }
}

function getUniqueDynastyName(usedNamesSet) {
  // 未使用の名前からランダムに抽出
  const available = ALL_DYNASTY_NAMES.filter(n => !usedNamesSet.has(n));
  if (available.length > 0) {
    return available[Math.floor(Math.random() * available.length)];
  }
  return `第${usedNamesSet.size + 1}王朝`;
}

let grid = [], fireGrid = [], territoryGrid = [];
let humans = [], buildings = [], kingdoms = [], particles = [], logs = [];
let tick = 0, year = 1, isPaused = false, speedMultiplier = 1;
let currentTool = 'human', brushSize = 2, isTouching = false;

const canvas = document.getElementById('worldCanvas');
const ctx = canvas.getContext('2d');
const wrapper = document.getElementById('canvas-wrapper');

function resizeCanvas() {
  const maxW = wrapper.clientWidth - 8;
  const maxH = wrapper.clientHeight - 8;
  TILE_SIZE = Math.max(2, Math.floor(Math.min(maxW / GRID_W, maxH / GRID_H)));
  canvas.width = GRID_W * TILE_SIZE;
  canvas.height = GRID_H * TILE_SIZE;
}
window.addEventListener('resize', resizeCanvas);

function generateNoise(w, h) {
  let map = Array.from({ length: h }, () => Array(w).fill(0));
  for (let o = 0; o < 4; o++) {
    let freq = Math.pow(2, o), amp = Math.pow(0.5, o);
    let gw = Math.ceil(w / (14 / freq)) + 2, gh = Math.ceil(h / (14 / freq)) + 2;
    let rg = Array.from({ length: gh }, () => Array.from({ length: gw }, () => Math.random()));
    for (let y = 0; y < h; y++) {
      for (let x = 0; x < w; x++) {
        let gx = (x / w) * (gw - 2), gy = (y / h) * (gh - 2);
        let ix = Math.floor(gx), iy = Math.floor(gy);
        let fx = gx - ix, fy = gy - iy;
        let v1 = rg[iy][ix] * (1 - fx) + rg[iy][ix + 1] * fx;
        let v2 = rg[iy + 1][ix] * (1 - fx) + rg[iy + 1][ix + 1] * fx;
        map[y][x] += (v1 * (1 - fy) + v2 * fy) * amp;
      }
    }
  }
  return map;
}

function initWorld() {
  resizeCanvas();
  grid = Array.from({ length: GRID_H }, () => Array(GRID_W).fill(TERRAIN.DEEP_WATER));
  fireGrid = Array.from({ length: GRID_H }, () => Array(GRID_W).fill(0));
  territoryGrid = Array.from({ length: GRID_H }, () => Array(GRID_W).fill(null));
  humans = []; buildings = []; kingdoms = []; particles = []; logs = [];
  tick = 0; year = 1;

  const noise = generateNoise(GRID_W, GRID_H);
  const cx = GRID_W / 2, cy = GRID_H / 2;

  for (let y = 0; y < GRID_H; y++) {
    for (let x = 0; x < GRID_W; x++) {
      let dx = (x - cx) / cx, dy = (y - cy) / cy;
      let dist = Math.sqrt(dx * dx + dy * dy);
      let el = (noise[y][x] / 1.8) - (dist * 0.45) + 0.26;
      if (el < 0.15) grid[y][x] = TERRAIN.DEEP_WATER;
      else if (el < 0.25) grid[y][x] = TERRAIN.WATER;
      else if (el < 0.31) grid[y][x] = TERRAIN.SAND;
      else if (el < 0.55) grid[y][x] = Math.random() < 0.35 ? TERRAIN.FOREST : TERRAIN.GRASS;
      else if (el < 0.72) grid[y][x] = TERRAIN.MOUNTAIN;
      else grid[y][x] = TERRAIN.SNOW;
    }
  }
  addLog('🌍 新世界が誕生！指でなぞって人間を配置しよう');
}

function addLog(msg) {
  const text = `[${year}年] ${msg}`;
