/* Королевские шахматы 3D — Electron (Windows).
   Полностью автономное приложение: вся игра (three.js, Rust-движок в wasm,
   трассировка лучей) вшита в index.html и работает офлайн. */
const { app, BrowserWindow, Menu, shell } = require('electron');
const path = require('path');

app.setName('Королевские шахматы 3D');

function createWindow() {
  const win = new BrowserWindow({
    width: 1280,
    height: 800,
    minWidth: 900,
    minHeight: 600,
    backgroundColor: '#05060a',
    title: 'Королевские шахматы 3D',
    autoHideMenuBar: true,
    show: false,
    webPreferences: {
      contextIsolation: true,
      nodeIntegration: false,
      sandbox: true,
      backgroundThrottling: false, // рендер не замирает при потере фокуса
    },
  });
  Menu.setApplicationMenu(null);
  win.loadFile(path.join(__dirname, 'index.html'));
  win.once('ready-to-show', () => win.show());
  // внешние ссылки (в игре их нет, но на всякий случай — в системный браузер)
  win.webContents.setWindowOpenHandler(({ url }) => {
    if (/^https?:/i.test(url)) shell.openExternal(url);
    return { action: 'deny' };
  });
  win.webContents.on('render-process-gone', (_e, details) => {
    console.error('renderer gone:', details.reason);
  });
}

app.whenReady().then(createWindow);
app.on('window-all-closed', () => app.quit());
app.on('second-instance', () => {
  const [w] = BrowserWindow.getAllWindows();
  if (w) { if (w.isMinimized()) w.restore(); w.focus(); }
});
app.requestSingleInstanceLock();
