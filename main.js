// Doce Fábrica — janela nativa do Windows (Electron)
const { app, BrowserWindow, Menu } = require("electron");
const path = require("path");

Menu.setApplicationMenu(null);
app.commandLine.appendSwitch("ignore-gpu-blocklist"); // WebGL2 mesmo em placas antigas

function abrir() {
  const win = new BrowserWindow({
    width: 1600, height: 900, fullscreen: true, backgroundColor: "#ffe0e8",
    title: "Doce Fábrica", icon: path.join(__dirname, "build", "icon.png"),
    webPreferences: { contextIsolation: true, sandbox: true, backgroundThrottling: false },
  });
  win.loadFile(path.join(__dirname, "jogo", "index.html"));
  // F11 alterna tela cheia / janela
  win.webContents.on("before-input-event", (e, i) => {
    if (i.type === "keyDown" && i.key === "F11") { win.setFullScreen(!win.isFullScreen()); e.preventDefault(); }
  });
  // links externos nunca abrem dentro do jogo
  win.webContents.setWindowOpenHandler(() => ({ action: "deny" }));
}
app.whenReady().then(abrir);
app.on("window-all-closed", () => app.quit());
