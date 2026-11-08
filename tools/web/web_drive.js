const { spawn } = require('child_process');
const fs = require('fs');
const path = require('path');
const http = require('http');

const CHROME = 'C:/Program Files/Google/Chrome/Application/chrome.exe';
const [scriptFile, widthArg, heightArg, outDir, urlArg] = process.argv.slice(2);
const width = Number(widthArg);
const height = Number(heightArg);
const url = urlArg || 'http://127.0.0.1:8000/index.html';
const port = Number(process.env.WEB_DRIVE_PORT) || 9300 + (width % 90);
const steps = JSON.parse(fs.readFileSync(scriptFile, 'utf8'));
fs.mkdirSync(outDir, { recursive: true });
const profile = path.resolve(outDir, 'profile_' + width);

const KEYS = {
  Enter: ['Enter', 'Enter', 13], Escape: ['Escape', 'Escape', 27], ArrowUp: ['ArrowUp', 'ArrowUp', 38], ArrowDown: ['ArrowDown', 'ArrowDown', 40],
  ArrowLeft: ['ArrowLeft', 'ArrowLeft', 37], ArrowRight: ['ArrowRight', 'ArrowRight', 39], Space: [' ', 'Space', 32], Shift: ['Shift', 'ShiftLeft', 16],
};
for (const ch of 'ABCDEFGHIJKLMNOPQRSTUVWXYZ') KEYS[ch] = [ch.toLowerCase(), 'Key' + ch, ch.charCodeAt(0)];
for (const d of '0123456789') KEYS[d] = [d, 'Digit' + d, d.charCodeAt(0)];
for (let f = 1; f <= 12; f++) KEYS['F' + f] = ['F' + f, 'F' + f, 111 + f];

const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));
function getJson(address) {
  return new Promise((resolve, reject) => {
    http.get(address, (res) => {
      let data = '';
      res.on('data', (c) => (data += c));
      res.on('end', () => resolve(JSON.parse(data)));
    }).on('error', reject);
  });
}

(async () => {
  const chrome = spawn(CHROME, ['--headless=new', '--remote-debugging-port=' + port, '--user-data-dir=' + profile, '--window-size=' + width + ',' + height, '--hide-scrollbars', ...(process.env.WEB_DRIVE_GPU ? ['--use-angle=d3d11', '--enable-gpu', '--disable-gpu-vsync', '--disable-frame-rate-limit'] : ['--use-angle=swiftshader', '--enable-unsafe-swiftshader']), '--ignore-gpu-blocklist', '--autoplay-policy=no-user-gesture-required', 'about:blank'], { stdio: 'ignore' });
  let targets = null;
  for (let i = 0; i < 60 && !targets; i++) {
    await sleep(500);
    try { targets = await getJson('http://127.0.0.1:' + port + '/json'); } catch (e) { targets = null; }
  }
  const page = targets.find((t) => t.type === 'page');
  const ws = new WebSocket(page.webSocketDebuggerUrl);
  await new Promise((resolve) => (ws.onopen = resolve));
  let id = 0;
  const pending = new Map();
  const logs = [];
  ws.onmessage = (m) => {
    const msg = JSON.parse(m.data);
    if (msg.id && pending.has(msg.id)) { pending.get(msg.id)(msg.result || msg.error); pending.delete(msg.id); }
    if (msg.method === 'Runtime.consoleAPICalled') logs.push(msg.params.type + ': ' + msg.params.args.map((a) => a.value ?? a.description ?? '').join(' '));
    if (msg.method === 'Runtime.exceptionThrown') logs.push('exception: ' + msg.params.exceptionDetails.text);
  };
  const send = (method, params = {}) => new Promise((resolve) => { const n = ++id; pending.set(n, resolve); ws.send(JSON.stringify({ id: n, method, params })); });
  await send('Page.enable');
  await send('Runtime.enable');
  await send('Performance.enable');
  const mobile = Boolean(process.env.WEB_DRIVE_MOBILE);
  await send('Emulation.setDeviceMetricsOverride', { width, height, deviceScaleFactor: Number(process.env.WEB_DRIVE_DPR) || 1, mobile });
  if (mobile) {
    await send('Emulation.setTouchEmulationEnabled', { enabled: true, maxTouchPoints: 5 });
    await send('Emulation.setUserAgentOverride', { userAgent: 'Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0.0.0 Mobile Safari/537.36', platform: 'Android' });
  }
  if (steps.some((step) => step.padDown !== undefined || step.padConnect)) {
    await send('Page.addScriptToEvaluateOnNewDocument', { source: `(() => {
      const buttons = Array.from({ length: 17 }, () => ({ pressed: false, touched: false, value: 0 }));
      const pad = { id: 'Test pad (STANDARD GAMEPAD)', index: 0, connected: false, mapping: 'standard', axes: [0, 0, 0, 0], buttons, timestamp: 0 };
      navigator.getGamepads = () => (pad.connected ? [pad, null, null, null] : [null, null, null, null]);
      window.__testPad = {
        connect() { pad.connected = true; const event = new Event('gamepadconnected'); event.gamepad = pad; window.dispatchEvent(event); },
        set(index, down) { buttons[index].pressed = down; buttons[index].touched = down; buttons[index].value = down ? 1 : 0; pad.timestamp = performance.now(); },
      };
    })();` });
  }
  await send('Page.navigate', { url });

  async function keyDown(name) { const [key, code, vk] = KEYS[name]; await send('Input.dispatchKeyEvent', { type: 'rawKeyDown', key, code, windowsVirtualKeyCode: vk, nativeVirtualKeyCode: vk }); }
  async function keyUp(name) { const [key, code, vk] = KEYS[name]; await send('Input.dispatchKeyEvent', { type: 'keyUp', key, code, windowsVirtualKeyCode: vk, nativeVirtualKeyCode: vk }); }

  const touches = new Map();
  async function touch(type, id, x, y) {
    if (type === 'touchEnd') touches.delete(id);
    else touches.set(id, { x, y, id });
    await send('Input.dispatchTouchEvent', { type, touchPoints: [...touches.values()] });
  }

  for (const step of steps) {
    if (step.wait) await sleep(step.wait);
    if (step.metrics) { const out = await send('Performance.getMetrics'); const v = Object.fromEntries(out.metrics.map((m) => [m.name, m.value])); console.log('metrics', step.metrics, JSON.stringify({ t: v.Timestamp, task: v.TaskDuration, script: v.ScriptDuration, jsHeap: v.JSHeapUsedSize })); }
    if (step.eval) { const out = await send('Runtime.evaluate', { expression: step.eval, returnByValue: true }); console.log('eval', JSON.stringify(out.result && out.result.value)); }
    if (step.key) { for (let i = 0; i < (step.times || 1); i++) { await keyDown(step.key); await sleep(step.hold || 120); await keyUp(step.key); await sleep(step.gap || 220); } }
    if (step.padConnect) await send('Runtime.evaluate', { expression: 'window.__testPad.connect()' });
    if (step.padDown !== undefined) await send('Runtime.evaluate', { expression: `window.__testPad.set(${step.padDown}, true)` });
    if (step.padUp !== undefined) await send('Runtime.evaluate', { expression: `window.__testPad.set(${step.padUp}, false)` });
    if (step.down) await keyDown(step.down);
    if (step.up) await keyUp(step.up);
    if (step.mouseDown) await send('Input.dispatchMouseEvent', { type: 'mousePressed', x: step.mouseDown[0], y: step.mouseDown[1], button: 'left', buttons: 1, clickCount: 1 });
    if (step.mouseUp) await send('Input.dispatchMouseEvent', { type: 'mouseReleased', x: step.mouseUp[0], y: step.mouseUp[1], button: 'left', buttons: 0, clickCount: 1 });
    if (step.touchStart) await touch('touchStart', step.touchStart[2] || 0, step.touchStart[0], step.touchStart[1]);
    if (step.touchMove) await touch('touchMove', step.touchMove[2] || 0, step.touchMove[0], step.touchMove[1]);
    if (step.touchEnd !== undefined) await touch('touchEnd', step.touchEnd, 0, 0);
    if (step.tap) { await touch('touchStart', 9, step.tap[0], step.tap[1]); await sleep(step.hold || 90); await touch('touchEnd', 9, 0, 0); }
    if (step.move) await send('Input.dispatchMouseEvent', { type: 'mouseMoved', x: step.move[0], y: step.move[1], buttons: 0 });
    if (step.shot) {
      const shot = await send('Page.captureScreenshot', { format: 'png' });
      fs.writeFileSync(path.join(outDir, step.shot + '_' + width + '.png'), Buffer.from(shot.data, 'base64'));
      console.log('shot', step.shot);
    }
  }
  fs.writeFileSync(path.join(outDir, 'console_' + width + '.log'), logs.join('\n'));
  ws.close();
  chrome.kill();
  process.exit(0);
})().catch((e) => { console.error(e); process.exit(1); });
