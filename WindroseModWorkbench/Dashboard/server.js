const http = require("node:http");
const fs = require("node:fs");
const path = require("node:path");
const childProcess = require("node:child_process");
const crypto = require("node:crypto");
const os = require("node:os");

const portArgIndex = process.argv.indexOf("--port");
const PORT = portArgIndex >= 0 ? Number(process.argv[portArgIndex + 1]) : 8788;
const hostArgIndex = process.argv.indexOf("--host");
const LAN_MODE = process.argv.includes("--lan") || process.env.WINDROSE_DASHBOARD_LAN === "1";
const BIND = hostArgIndex >= 0 ? String(process.argv[hostArgIndex + 1] || "127.0.0.1") : (LAN_MODE ? "0.0.0.0" : "127.0.0.1");
const mobilePinArgIndex = process.argv.indexOf("--mobile-pin");
const MOBILE_PIN = String(
  mobilePinArgIndex >= 0
    ? process.argv[mobilePinArgIndex + 1]
    : (process.env.WINDROSE_MOBILE_PIN || crypto.randomInt(100000, 1000000))
).trim();
const mobileAuthFailures = new Map();

const dashboardDir = __dirname;
const rootDir = path.dirname(dashboardDir);
const projectDir = path.dirname(rootDir);
const webDir = path.join(dashboardDir, "web");
const settingsPath = path.join(rootDir, "settings.json");
const statusLogPath = path.join(rootDir, "status.log");
const packageCacheRoot = path.join(rootDir, "PackageCache");
const backupRoot = path.join(rootDir, "Backups");
const defaultLogCopyPath = path.join(projectDir, "UE4SS.log");
const fatalLogPath = path.join(rootDir, "dashboard-node-fatal.log");

process.on("uncaughtException", (error) => {
  try { fs.appendFileSync(fatalLogPath, `${new Date().toISOString()} uncaughtException ${error.stack || error.message}\n`, "utf8"); } catch {}
  process.exit(1);
});

process.on("unhandledRejection", (error) => {
  try { fs.appendFileSync(fatalLogPath, `${new Date().toISOString()} unhandledRejection ${error?.stack || error}\n`, "utf8"); } catch {}
  process.exit(1);
});

function defaultUnrealEnginePath() {
  const epicRoot = "C:\\\\Program Files\\\\Epic Games";
  try {
    if (!fs.existsSync(epicRoot)) return "";
    const candidates = fs.readdirSync(epicRoot, { withFileTypes: true })
      .filter((entry) => entry.isDirectory() && /^UE_\d+\.\d+/.test(entry.name))
      .map((entry) => path.join(epicRoot, entry.name))
      .filter((candidate) => fs.existsSync(path.join(candidate, "Engine", "Binaries", "Win64", "UnrealPak.exe")))
      .sort((a, b) => b.localeCompare(a, undefined, { numeric: true }));
    return candidates[0] || "";
  } catch {
    return "";
  }
}

function defaultSettings() {
  const windrose = "C:\\\\Program Files (x86)\\\\Steam\\\\steamapps\\\\common\\\\Windrose";
  const ue4ss = path.join(windrose, "R5\\\\Binaries\\\\Win64\\\\ue4ss");
  const unrealEngine = defaultUnrealEnginePath();
  const unrealWin64 = unrealEngine ? path.join(unrealEngine, "Engine", "Binaries", "Win64") : "";
  return {
    WindroseInstallPath: windrose,
    UE4SSPath: ue4ss,
    UE4SSModsPath: path.join(ue4ss, "Mods"),
    PaksModsPath: path.join(windrose, "R5\\\\Content\\\\Paks\\\\~mods"),
    UnrealPakPath: unrealWin64 ? path.join(unrealWin64, "UnrealPak.exe") : "",
    IoStoreUtilitiesModulePath: unrealWin64 ? path.join(unrealWin64, "UnrealPak-IoStoreUtilities.dll") : "",
    SelectedPakPath: "",
    SelectedRuntimeModPath: "",
    LastLogCopyPath: defaultLogCopyPath,
    CompanionEndpoint: "ws://127.0.0.1:47437/",
    SessionsRoot: path.join(projectDir, "_analysis\\\\WindroseModWorkbench\\\\sessions"),
    CurrentSessionPath: "",
    FModelExportsPath: path.join(projectDir, "FModel\\\\Output\\\\Exports\\\\R5"),
    AssetResearchRoot: path.join(projectDir, "_analysis\\\\WindroseAssetLibrary")
  };
}

function writeStatus(message) {
  fs.appendFileSync(statusLogPath, `[${new Date().toISOString().replace("T", " ").slice(0, 19)}] ${message}\n`, "utf8");
}

function readSettings() {
  const defaults = defaultSettings();
  if (!fs.existsSync(settingsPath)) {
    fs.writeFileSync(settingsPath, JSON.stringify(defaults, null, 2), "utf8");
    return defaults;
  }
  try {
    return { ...defaults, ...JSON.parse(fs.readFileSync(settingsPath, "utf8")) };
  } catch {
    return defaults;
  }
}

function canWriteToFolder(folderPath) {
  try {
    fs.mkdirSync(folderPath, { recursive: true });
    const probe = path.join(folderPath, `.windrose-workbench-write-test-${process.pid}.tmp`);
    fs.writeFileSync(probe, "ok", "utf8");
    fs.rmSync(probe, { force: true });
    return { ok: true, path: folderPath };
  } catch (error) {
    return { ok: false, path: folderPath, error: error.message };
  }
}

function permissionStatus(settings) {
  return {
    ue4ssMods: canWriteToFolder(settings.UE4SSModsPath),
    paksMods: canWriteToFolder(settings.PaksModsPath),
    project: canWriteToFolder(projectDir)
  };
}

function saveSettings(settings) {
  fs.writeFileSync(settingsPath, JSON.stringify(settings, null, 2), "utf8");
}

function relFromProject(itemPath) {
  const relative = path.relative(projectDir, itemPath).replace(/\\/g, "/");
  return relative.startsWith("..") ? itemPath : relative;
}

function json(res, statusCode, value) {
  const body = Buffer.from(JSON.stringify(value, null, 2), "utf8");
  res.writeHead(statusCode, {
    "Content-Type": "application/json; charset=utf-8",
    "Content-Length": body.length,
    "Cache-Control": "no-store"
  });
  res.end(body);
}

function text(res, statusCode, value, contentType = "text/plain; charset=utf-8") {
  const body = Buffer.from(value, "utf8");
  res.writeHead(statusCode, {
    "Content-Type": contentType,
    "Content-Length": body.length,
    "Cache-Control": "no-store"
  });
  res.end(body);
}

function readBody(req) {
  return new Promise((resolve, reject) => {
    const chunks = [];
    req.on("data", (chunk) => chunks.push(chunk));
    req.on("end", () => {
      const raw = Buffer.concat(chunks).toString("utf8");
      if (!raw.trim()) return resolve({});
      try {
        resolve(JSON.parse(raw));
      } catch (error) {
        reject(error);
      }
    });
    req.on("error", reject);
  });
}

function isLocalBind(value) {
  const bind = String(value || "").toLowerCase();
  return bind === "127.0.0.1" || bind === "localhost" || bind === "::1";
}

function lanAccessEnabled() {
  return !isLocalBind(BIND);
}

function normalizeRemoteAddress(value) {
  let address = String(value || "");
  if (address.startsWith("::ffff:")) address = address.slice(7);
  return address;
}

function isLocalRemoteAddress(value) {
  const address = normalizeRemoteAddress(value);
  return address === "::1" || address === "127.0.0.1" || address.startsWith("127.");
}

function isLocalRequest(req) {
  return isLocalRemoteAddress(req.socket?.remoteAddress);
}

function lanAddresses() {
  const addresses = [];
  for (const entries of Object.values(os.networkInterfaces())) {
    for (const entry of entries || []) {
      if (entry.family === "IPv4" && !entry.internal) addresses.push(entry.address);
    }
  }
  return [...new Set(addresses)].sort();
}

function mobileUrls() {
  if (!lanAccessEnabled()) return [];
  const hosts = BIND === "0.0.0.0" || BIND === "::" ? lanAddresses() : [BIND];
  return hosts.map((host) => `http://${host}:${PORT}/mobile.html`);
}

function mobileInfo(includeSecret = false) {
  return {
    ok: true,
    mode: lanAccessEnabled() ? "lan-mobile" : "desktop-only",
    bind: BIND,
    port: PORT,
    desktopUrl: `http://127.0.0.1:${PORT}/`,
    mobileUrls: mobileUrls(),
    pinRequired: lanAccessEnabled(),
    pin: includeSecret && lanAccessEnabled() ? MOBILE_PIN : "",
    allowedSurface: "Mobile page plus paired mobile bridge/status endpoints only. Full dashboard APIs stay local to this PC."
  };
}

function isMobileStaticPath(pathname) {
  return pathname === "/mobile"
    || pathname === "/mobile.html"
    || pathname === "/mobile.css"
    || pathname === "/mobile.js";
}

function mobileAuthKey(req) {
  return normalizeRemoteAddress(req.socket?.remoteAddress) || "unknown";
}

function mobileAuthState(req) {
  const key = mobileAuthKey(req);
  const state = mobileAuthFailures.get(key);
  if (!state) return { key, blocked: false };
  if (state.blockedUntil && Date.now() < state.blockedUntil) return { key, blocked: true, retryAfterMs: state.blockedUntil - Date.now() };
  if (state.blockedUntil && Date.now() >= state.blockedUntil) mobileAuthFailures.delete(key);
  return { key, blocked: false };
}

function suppliedMobilePin(req, url, body = {}) {
  return String(
    req.headers["x-workbench-mobile-pin"]
      || url.searchParams.get("pin")
      || body.pin
      || ""
  ).trim();
}

function requireMobileAuth(req, res, url, body = {}) {
  if (isLocalRequest(req)) return true;
  if (!lanAccessEnabled()) return true;
  const auth = mobileAuthState(req);
  if (auth.blocked) {
    json(res, 429, { ok: false, error: "Too many pairing attempts. Wait a minute, then try again." });
    return false;
  }
  if (suppliedMobilePin(req, url, body) === MOBILE_PIN) {
    mobileAuthFailures.delete(auth.key);
    return true;
  }
  const current = mobileAuthFailures.get(auth.key) || { failures: 0, blockedUntil: 0 };
  current.failures += 1;
  if (current.failures >= 10) current.blockedUntil = Date.now() + 60000;
  mobileAuthFailures.set(auth.key, current);
  json(res, 401, { ok: false, error: "Pairing PIN required." });
  return false;
}

function getRuntimeModVersion(modPath) {
  const mainPath = path.join(modPath, "Scripts", "main.lua");
  if (!fs.existsSync(mainPath)) return "not installed";
  const text = fs.readFileSync(mainPath, "utf8");
  const match = text.match(/MOD_VERSION\s*=\s*"([^"]+)"/);
  return match ? match[1] : "unknown";
}

function readUe4ssModLines(filePath) {
  if (!fs.existsSync(filePath)) return [];
  const raw = fs.readFileSync(filePath, "utf8")
    .replace(/\\r\\n|\\n|\\r/g, "\n")
    .replace(/([01])[ \t]*(?=[A-Za-z0-9_]+\s*:)/g, "$1\n");
  return raw.split(/\r?\n/).map((line) => line.trim()).filter(Boolean);
}

function writeAsciiLines(filePath, lines) {
  fs.mkdirSync(path.dirname(filePath), { recursive: true });
  fs.writeFileSync(filePath, `${lines.join("\r\n")}\r\n`, "ascii");
}

function setRuntimeModEnabled(modsPath, modName, enabled) {
  for (const fileName of ["mods.txt", "enabled.txt"]) {
    const target = path.join(modsPath, fileName);
    const lines = readUe4ssModLines(target);
    let found = false;
    const next = lines.map((line) => {
      if (new RegExp(`^\\s*${escapeRegExp(modName)}\\s*:`).test(line)) {
        found = true;
        return `${modName} : ${enabled ? "1" : "0"}`;
      }
      return line;
    });
    if (!found) next.push(`${modName} : ${enabled ? "1" : "0"}`);
    writeAsciiLines(target, next);
  }
}

function removeRuntimeModEntries(modsPath, modName) {
  for (const fileName of ["mods.txt", "enabled.txt"]) {
    const target = path.join(modsPath, fileName);
    if (!fs.existsSync(target)) continue;
    const next = readUe4ssModLines(target).filter((line) => !new RegExp(`^\\s*${escapeRegExp(modName)}\\s*:`).test(line));
    writeAsciiLines(target, next);
  }
}

function isIgnoredRuntimeFolderName(name) {
  return /^shared$/i.test(name)
    || /(^|[._ -])backup($|[._ -])/i.test(name)
    || /\.backup-/i.test(name)
    || /^backup/i.test(name)
    || /^retired$/i.test(name);
}

function looksLikeRuntimeModFolder(folderPath) {
  return fs.existsSync(path.join(folderPath, "Scripts", "main.lua"))
    || fs.existsSync(path.join(folderPath, "enabled.txt"))
    || fs.readdirSync(folderPath).some((name) => name.toLowerCase().endsWith(".dll"));
}

function runtimeMods(modsPath) {
  const state = new Map();
  for (const fileName of ["mods.txt", "enabled.txt"]) {
    const target = path.join(modsPath, fileName);
    for (const line of readUe4ssModLines(target)) {
      if (line.startsWith("#")) continue;
      const match = line.match(/^\s*([^:]+?)\s*:\s*(\S+)\s*$/);
      if (!match) continue;
      const name = match[1].trim();
      if (!state.has(name)) state.set(name, { name, modsTxt: "", enabledTxt: "", folderExists: false, version: "not installed" });
      state.get(name)[fileName === "mods.txt" ? "modsTxt" : "enabledTxt"] = match[2].trim();
    }
  }
  if (fs.existsSync(modsPath)) {
    for (const entry of fs.readdirSync(modsPath, { withFileTypes: true })) {
      if (!entry.isDirectory()) continue;
      const fullPath = path.join(modsPath, entry.name);
      if (!state.has(entry.name)) {
        if (isIgnoredRuntimeFolderName(entry.name) || !looksLikeRuntimeModFolder(fullPath)) continue;
        state.set(entry.name, { name: entry.name, modsTxt: "", enabledTxt: "", folderExists: true, version: "not installed" });
      }
      const item = state.get(entry.name);
      item.folderExists = true;
      item.version = getRuntimeModVersion(fullPath);
    }
  }
  return [...state.values()].sort((a, b) => a.name.localeCompare(b.name));
}

function expandArchiveToCache(archivePath) {
  if (!fs.existsSync(archivePath)) throw new Error(`Archive not found: ${archivePath}`);
  fs.mkdirSync(packageCacheRoot, { recursive: true });
  const safeName = path.basename(archivePath, path.extname(archivePath)).replace(/[^A-Za-z0-9_.-]+/g, "_");
  const target = path.join(packageCacheRoot, safeName);
  assertInside(packageCacheRoot, target);
  fs.rmSync(target, { recursive: true, force: true });
  fs.mkdirSync(target, { recursive: true });
  if (path.extname(archivePath).toLowerCase() === ".zip") {
    childProcess.execFileSync("powershell.exe", ["-NoProfile", "-Command", `Expand-Archive -LiteralPath ${psQuote(archivePath)} -DestinationPath ${psQuote(target)} -Force`], { stdio: "ignore" });
  } else {
    const sevenZip = path.join(projectDir, "7-Zip", "7z.exe");
    if (!fs.existsSync(sevenZip)) throw new Error(`7-Zip was not found at ${sevenZip}`);
    childProcess.execFileSync(sevenZip, ["x", `-o${target}`, "-y", archivePath], { stdio: "ignore" });
  }
  return target;
}

function resolvePackageRoot(inputPath) {
  if (!inputPath || !inputPath.trim()) throw new Error("Enter a mod folder or archive path first.");
  if (!fs.existsSync(inputPath)) throw new Error(`Mod source not found: ${inputPath}`);
  let root = inputPath;
  if (!fs.statSync(root).isDirectory()) root = expandArchiveToCache(root);
  if (looksLikePackage(root)) return root;
  const dirs = walkDirs(root);
  const candidate = dirs.find(looksLikePackage);
  return candidate || root;
}

function looksLikePackage(folder) {
  if (fs.existsSync(path.join(folder, "mod.json")) || fs.existsSync(path.join(folder, "manifest", "mod.json"))) return true;
  if (fs.existsSync(path.join(folder, "Scripts"))) return true;
  return walkFiles(folder).some((file) => [".pak", ".ucas", ".utoc"].includes(path.extname(file).toLowerCase()));
}

function inspectPackage(inputPath) {
  const root = resolvePackageRoot(inputPath);
  const files = walkFiles(root);
  const manifestInfo = readPackageManifest(root);
  const pakFiles = files
    .filter((file) => [".pak", ".ucas", ".utoc"].includes(path.extname(file).toLowerCase()))
    .map((file) => ({ name: path.basename(file), fullName: file, length: fs.statSync(file).size }));
  const readmes = files
    .filter((file) => /(readme|install|instructions|changelog).*\.(txt|md)$/i.test(path.basename(file)))
    .sort((a, b) => {
      const weight = (file) => {
        const name = path.basename(file).toLowerCase();
        if (name.startsWith("readme")) return 0;
        if (name.includes("install") || name.includes("instructions")) return 1;
        if (name.includes("changelog")) return 2;
        return 3;
      };
      return weight(a) - weight(b) || a.localeCompare(b);
    })
    .map((file) => ({ name: path.basename(file), fullName: file, length: fs.statSync(file).size, text: fs.readFileSync(file, "utf8") }));
  const hasScripts = fs.existsSync(path.join(root, "Scripts"));
  const kind = manifestInfo.manifest?.modType ? manifestInfo.manifest.modType : hasScripts ? "UE4SS runtime mod" : pakFiles.length ? "Pak mod package" : "Unknown package";
  const readmeText = readmes.length ? readmes[0].text : "";
  const manifest = manifestInfo.manifest || buildPackageManifest({ root, name: path.basename(root), kind, files, pakFiles, readmes, hasScripts });
  const health = checkPackageHealth({ root, name: path.basename(root), kind, files, pakFiles, readmes, hasScripts, version: getRuntimeModVersion(root), manifestInfo });
  return {
    root,
    name: manifestInfo.manifest?.displayName || manifestInfo.manifest?.id || path.basename(root),
    kind,
    version: manifestInfo.manifest?.version || getRuntimeModVersion(root),
    fileCount: files.length,
    pakFiles,
    readmes,
    readmeText,
    hasScripts,
    manifestPath: manifestInfo.path,
    manifestSource: manifestInfo.manifest ? "package" : "generated-preview",
    manifest,
    health
  };
}

function readPackageManifest(root) {
  const workspaceManifest = path.join(root, "manifest", "mod.json");
  const packageManifest = path.join(root, "mod.json");
  const primary = fs.existsSync(workspaceManifest) ? workspaceManifest : packageManifest;
  const alternate = primary === workspaceManifest && fs.existsSync(packageManifest) ? packageManifest : "";
  if (fs.existsSync(primary)) {
    try {
      const result = { path: primary, manifest: JSON.parse(fs.readFileSync(primary, "utf8")), error: "" };
      if (alternate) {
        result.alternatePath = alternate;
        try {
          result.alternateManifest = JSON.parse(fs.readFileSync(alternate, "utf8"));
        } catch (error) {
          result.alternateError = error.message;
        }
      }
      return result;
    } catch (error) {
      return { path: primary, manifest: null, error: error.message };
    }
  }
  return { path: "", manifest: null, error: "" };
}

function validateManifest(manifestInfo, root) {
  const checks = [];
  const add = (level, message) => checks.push({ level, message });
  if (manifestInfo.error) {
    add("error", `mod.json could not be read: ${manifestInfo.error}`);
    return checks;
  }
  const manifest = manifestInfo.manifest;
  if (!manifest) {
    add("warning", "No mod.json found. Preview uses legacy package detection; release/install should use a manifest-backed package.");
    return checks;
  }
  if (manifestInfo.alternateError) {
    add("warning", `Root mod.json could not be read: ${manifestInfo.alternateError}`);
  } else if (manifestInfo.alternateManifest) {
    const canonical = JSON.stringify(manifest);
    const alternate = JSON.stringify(manifestInfo.alternateManifest);
    if (canonical !== alternate) {
      add("warning", "Root mod.json differs from manifest/mod.json. The workspace manifest is canonical; sync or remove the duplicate root copy before packaging.");
    }
  }

  const required = ["schemaVersion", "id", "displayName", "author", "version", "modType", "installTargets", "files", "uninstall"];
  for (const field of required) {
    if (manifest[field] === undefined || manifest[field] === null || manifest[field] === "") add("error", `mod.json is missing required field '${field}'.`);
  }
  if (/\s/.test(String(manifest.id || ""))) add("error", "mod.json id must not contain spaces.");
  const validTypes = new Set(["pak-override", "pak-iostore", "ue4ss-lua", "ue4ss-cpp", "windroseplus-server-script", "tool-only", "hybrid"]);
  if (manifest.modType && !validTypes.has(manifest.modType)) add("warning", `mod.json modType '${manifest.modType}' is not in the current standard vocabulary.`);
  const validReleaseChannels = new Set(["stable", "scout", "lab"]);
  if (!manifest.releaseChannel) add("warning", "mod.json releaseChannel should be set to stable, scout, or lab before sharing.");
  if (manifest.releaseChannel && !validReleaseChannels.has(manifest.releaseChannel)) add("warning", `Unknown releaseChannel '${manifest.releaseChannel}'.`);
  if (!manifest.confidence) add("warning", "mod.json confidence should be set to candidate, linked, runtime-confirmed, or mod-proven.");
  if (!Array.isArray(manifest.installTargets) || !manifest.installTargets.length) add("error", "mod.json installTargets must list at least one target.");
  if (!Array.isArray(manifest.files) || !manifest.files.length) add("error", "mod.json files must list every installed file.");
  if (!manifest.uninstall || manifest.uninstall.strategy !== "remove-listed-files") add("warning", "mod.json uninstall.strategy should be 'remove-listed-files'.");
  if (manifest.releaseChannel === "lab") add("warning", "Release channel is lab; keep this private/local unless deliberately testing.");
  if (manifest.confidence && !["candidate", "linked", "runtime-confirmed", "mod-proven"].includes(manifest.confidence)) add("warning", `Unknown confidence value '${manifest.confidence}'.`);
  if (manifest.releaseChannel === "stable" && manifest.confidence !== "mod-proven") add("warning", "Stable releases should have confidence=mod-proven.");

  const familyMap = new Map();
  for (const entry of manifest.files || []) {
    if (!entry || !entry.relativePath) {
      add("error", "A mod.json file entry is missing relativePath.");
      continue;
    }
    const target = String(entry.targetFolder || "").replace(/\\/g, "/");
    if (/^R5\/Binaries\/Win64\/ue4ss\/Mods/i.test(target)) {
      add("warning", `targetFolder uses non-canonical path '${entry.targetFolder}'. Use 'ue4ss/Mods/...' instead.`);
    }
    const source = path.resolve(root, entry.relativePath);
    try {
      assertInside(root, source);
    } catch {
      add("error", `Manifest file is outside the package root: ${entry.relativePath}`);
      continue;
    }
    if (!fs.existsSync(source)) {
      add("error", `Manifest file is missing from package: ${entry.relativePath}`);
      continue;
    }
    const stat = fs.statSync(source);
    if (entry.sizeBytes !== undefined && entry.sizeBytes !== null && Number(entry.sizeBytes) !== stat.size) {
      add("warning", `Size mismatch for ${entry.relativePath}: manifest=${entry.sizeBytes}, actual=${stat.size}.`);
    }
    if (entry.sha256) {
      const actual = sha256File(source);
      if (String(entry.sha256).toLowerCase() !== actual) add("warning", `SHA-256 mismatch for ${entry.relativePath}.`);
    } else {
      add("info", `SHA-256 not recorded for ${entry.relativePath}.`);
    }
    const ext = path.extname(entry.relativePath).toLowerCase();
    if ([".pak", ".ucas", ".utoc"].includes(ext)) {
      const parsed = path.parse(path.basename(entry.relativePath));
      if (!familyMap.has(parsed.name)) familyMap.set(parsed.name, new Set());
      familyMap.get(parsed.name).add(ext);
    }
  }
  for (const [family, extensions] of familyMap.entries()) {
    const hasIoStore = extensions.has(".ucas") || extensions.has(".utoc");
    if (hasIoStore && (!extensions.has(".ucas") || !extensions.has(".utoc"))) {
      add("warning", `IoStore family '${family}' is missing .ucas or .utoc in mod.json.`);
    }
  }
  if (!checks.some((item) => item.level === "error")) add("ok", `mod.json validated: ${manifest.id || manifest.displayName}.`);
  return checks;
}

function buildPackageManifest(details) {
  const relativeFiles = details.files
    .map((file) => path.relative(details.root, file).replace(/\\/g, "/"))
    .sort((a, b) => a.localeCompare(b));
  const pakFamily = new Map();
  for (const pak of details.pakFiles) {
    const parsed = path.parse(pak.name);
    if (!pakFamily.has(parsed.name)) pakFamily.set(parsed.name, []);
    pakFamily.get(parsed.name).push(parsed.ext.toLowerCase());
  }
  return {
    name: details.name,
    type: details.kind,
    files: relativeFiles.slice(0, 200),
    omittedFiles: Math.max(0, relativeFiles.length - 200),
    pakFamilies: [...pakFamily.entries()].map(([name, extensions]) => ({ name, extensions: extensions.sort() }))
  };
}

function checkPackageHealth(details) {
  const checks = [];
  const add = (level, message) => checks.push({ level, message });
  for (const item of validateManifest(details.manifestInfo || {}, details.root)) add(item.level, item.message);
  const hasManifest = !!details.manifestInfo?.manifest;
  if (details.kind === "Unknown package") add("error", "This does not look like a UE4SS runtime mod or pak package.");
  if (!details.readmes.length) add("warning", "No README or install instructions were found.");
  if (!hasManifest && (details.kind === "UE4SS runtime mod" || details.kind === "ue4ss-lua" || details.kind === "ue4ss-cpp")) {
    if (!details.hasScripts) add("error", "Runtime mod is missing a Scripts folder.");
    if (!fs.existsSync(path.join(details.root, "Scripts", "main.lua"))) add("error", "Runtime mod is missing Scripts/main.lua.");
    if (details.version === "unknown") add("warning", "Runtime mod version was not found in Scripts/main.lua.");
  }
  if (!hasManifest && (details.kind === "Pak mod package" || details.kind === "pak-override" || details.kind === "pak-iostore")) {
    const familyMap = new Map();
    for (const pak of details.pakFiles) {
      const parsed = path.parse(pak.name);
      if (!familyMap.has(parsed.name)) familyMap.set(parsed.name, []);
      familyMap.get(parsed.name).push(parsed.ext.toLowerCase());
    }
    const families = [...familyMap.entries()].map(([name, extensions]) => ({ name, extensions }));
    if (!details.pakFiles.length) add("error", "Pak package has no .pak/.ucas/.utoc files.");
    for (const family of families) {
      const hasIoStore = family.extensions.includes(".ucas") || family.extensions.includes(".utoc");
      if (hasIoStore && (!family.extensions.includes(".ucas") || !family.extensions.includes(".utoc"))) {
        add("warning", `Pak family '${family.name}' has an incomplete .ucas/.utoc pair.`);
      }
    }
  }
  if (!checks.length) add("ok", "No obvious package issues found.");
  return checks;
}

function previewInstall(inputPath, settings) {
  const details = inspectPackage(inputPath);
  const plan = [];
  const backups = [];
  const manifestErrors = details.health.filter((item) => item.level === "error");
  if (details.manifestSource === "package" && Array.isArray(details.manifest.files) && details.manifest.files.length) {
    for (const entry of details.manifest.files) {
      if (!entry.relativePath) continue;
      const from = path.resolve(details.root, entry.relativePath);
      const targetFolder = resolveManifestTargetFolder(settings, entry.targetFolder);
      const to = path.join(targetFolder, path.basename(entry.relativePath));
      plan.push({
        action: "copy-manifest-file",
        from,
        to,
        role: entry.installRole || "",
        bytes: fs.existsSync(from) ? fs.statSync(from).size : 0,
        sha256: fs.existsSync(from) ? sha256File(from) : ""
      });
      if (fs.existsSync(to)) backups.push({ type: "file", path: to });
    }
    for (const modName of manifestRuntimeModNames(details.manifest)) {
      plan.push({ action: "enable-runtime-mod", file: path.join(settings.UE4SSModsPath, "mods.txt"), entry: `${modName} : 1` });
      plan.push({ action: "enable-runtime-mod", file: path.join(settings.UE4SSModsPath, "enabled.txt"), entry: `${modName} : 1` });
      for (const fileName of ["mods.txt", "enabled.txt"]) {
        const file = path.join(settings.UE4SSModsPath, fileName);
        if (fs.existsSync(file)) backups.push({ type: "file", path: file });
      }
    }
  } else if (details.kind === "UE4SS runtime mod" || details.kind === "ue4ss-lua" || details.kind === "ue4ss-cpp") {
    const target = path.join(settings.UE4SSModsPath, details.name);
    plan.push({ action: "copy-folder", from: details.root, to: target });
    plan.push({ action: "enable-runtime-mod", file: path.join(settings.UE4SSModsPath, "mods.txt"), entry: `${details.name} : 1` });
    plan.push({ action: "enable-runtime-mod", file: path.join(settings.UE4SSModsPath, "enabled.txt"), entry: `${details.name} : 1` });
    if (fs.existsSync(target)) backups.push({ type: "folder", path: target });
    for (const fileName of ["mods.txt", "enabled.txt"]) {
      const file = path.join(settings.UE4SSModsPath, fileName);
      if (fs.existsSync(file)) backups.push({ type: "file", path: file });
    }
  } else if (details.kind === "Pak mod package" || details.kind === "pak-override" || details.kind === "pak-iostore") {
    for (const pak of details.pakFiles) {
      const target = path.join(settings.PaksModsPath, pak.name);
      plan.push({ action: "copy-file", from: pak.fullName, to: target, bytes: pak.length });
      if (fs.existsSync(target)) backups.push({ type: "file", path: target });
    }
  } else {
    plan.push({ action: "blocked", reason: "Package type is unknown." });
  }
  return { details, plan, backups, canInstall: details.kind !== "Unknown package" && !manifestErrors.length };
}

function createBackup(items, label) {
  const existing = items.filter((item) => item.path && fs.existsSync(item.path));
  if (!existing.length) return null;
  const stamp = new Date().toISOString().replace(/[-:]/g, "").replace(/\..+/, "").replace("T", "-");
  const safeLabel = String(label || "install").replace(/[^A-Za-z0-9_.-]+/g, "_");
  const folder = path.join(backupRoot, `${stamp}-${safeLabel}`);
  fs.mkdirSync(folder, { recursive: true });
  const copied = [];
  for (const item of existing) {
    const name = path.basename(item.path);
    const dest = path.join(folder, name);
    if (fs.statSync(item.path).isDirectory()) {
      fs.cpSync(item.path, dest, { recursive: true, force: true });
    } else {
      fs.copyFileSync(item.path, dest);
    }
    copied.push({ from: item.path, to: dest });
  }
  return { path: folder, copied };
}

function discoverModSources() {
  const sources = new Map();
  const modsRoot = path.join(projectDir, "mods");

  const ignoredPathPart = /(^_|^old$|^old[_ -]|[_ -]old$|draft|do[_ -]?not[_ -]?install|^backup$|^retired$|^node_modules$|^\.git$|^fmodel$|^_analysis$)/i;
  const internalPackageNames = new Set(["dist", "files", "manifest", "pak", "paks", "package", "source", "stage", "sessions", "ue4ss"]);
  const isIgnored = (itemPath) => itemPath.split(/[\\/]+/).some((part) => ignoredPathPart.test(part));
  const displayKindForPackage = (itemPath) => {
    const manifestInfo = readPackageManifest(itemPath);
    const manifest = manifestInfo.manifest || {};
    if (manifest.modType === "ue4ss-lua") {
      const markerText = JSON.stringify([manifest.releaseChannel, manifest.summary, manifest.variants || {}]).toLowerCase();
      return /scout|checker|check|read-only|diagnostic/.test(markerText) ? "Lua checker" : "Lua runtime mod";
    }
    if (manifest.modType === "ue4ss-cpp") return "Native runtime tool";
    if (manifest.modType === "pak-override" || manifest.modType === "pak-iostore") return "Pak package";
    if (fs.existsSync(path.join(itemPath, "Scripts", "main.lua"))) return "Lua runtime mod";
    if (fs.existsSync(path.join(itemPath, "Scripts"))) return "Runtime tool";
    if (walkFiles(itemPath).some((file) => [".pak", ".ucas", ".utoc"].includes(path.extname(file).toLowerCase()))) return "Pak package";
    return "Mod package";
  };
  const addSource = (itemPath, kind, name = path.basename(itemPath)) => {
    if (!itemPath || isIgnored(itemPath)) return;
    sources.set(itemPath, { name, path: itemPath, kind });
  };
  const addDirectArchives = (folder) => {
    if (!fs.existsSync(folder)) return;
    for (const entry of fs.readdirSync(folder, { withFileTypes: true })) {
      if (!entry.isFile()) continue;
      const ext = path.extname(entry.name).toLowerCase();
      if (ext === ".zip" || ext === ".7z") addSource(path.join(folder, entry.name), "Archive", entry.name);
    }
  };

  if (fs.existsSync(modsRoot)) {
    for (const entry of fs.readdirSync(modsRoot, { withFileTypes: true })) {
      if (!entry.isDirectory()) continue;
      const modFolder = path.join(modsRoot, entry.name);
      if (isIgnored(modFolder)) continue;
      if (looksLikePackage(modFolder)) {
        addSource(modFolder, displayKindForPackage(modFolder), entry.name);
      }

      const sourceUe4ss = path.join(modFolder, "source", "ue4ss");
      if (fs.existsSync(sourceUe4ss)) {
        for (const child of fs.readdirSync(sourceUe4ss, { withFileTypes: true })) {
          const runtimePath = path.join(sourceUe4ss, child.name);
          if (child.isDirectory() && fs.existsSync(path.join(runtimePath, "Scripts"))) {
            const parentKind = displayKindForPackage(modFolder);
            const childKind = /scout|checker|check|diagnostic/i.test(child.name) ? "Lua checker" : parentKind === "Pak package" ? "Lua runtime mod" : parentKind;
            addSource(runtimePath, childKind, child.name);
          }
        }
      }

      const distFolder = path.join(modFolder, "dist");
      if (fs.existsSync(distFolder)) {
        addDirectArchives(distFolder);
        for (const child of fs.readdirSync(distFolder, { withFileTypes: true })) {
          const releasePath = path.join(distFolder, child.name);
          if (child.isDirectory() && !internalPackageNames.has(child.name.toLowerCase()) && looksLikePackage(releasePath)) {
            addSource(releasePath, displayKindForPackage(releasePath), child.name);
          }
        }
      }
    }
  }

  addDirectArchives(projectDir);
  addDirectArchives(path.join(projectDir, "windrosemod"));

  return [...sources.values()].sort((a, b) => a.name.localeCompare(b.name) || a.path.localeCompare(b.path));
}

function workspaceHealth() {
  const items = [];
  const add = (level, message, extra = {}) => items.push({ level, message, ...extra });
  const rel = (itemPath) => path.relative(projectDir, itemPath).replace(/\\/g, "/");
  const settings = readSettings();
  const modsRoot = path.join(projectDir, "mods");
  const requiredFolders = ["manifest", "source", "stage", "dist", "sessions", "notes"];
  const requiredFiles = ["README.md", "CHANGELOG.md"];

  if (!fs.existsSync(path.join(projectDir, "README.md"))) add("error", "Root README.md is missing.");
  if (!fs.existsSync(path.join(projectDir, "WINDROSE_MOD_WORKBENCH_REWRITE_PLAN.md"))) add("error", "Workbench rewrite plan is missing from the workspace root.");
  const rootReadme = path.join(projectDir, "README.md");
  if (fs.existsSync(rootReadme) && !fs.readFileSync(rootReadme, "utf8").includes("WINDROSE_MOD_WORKBENCH_REWRITE_PLAN.md")) {
    add("warning", "Root README Start Here list does not mention the Workbench rewrite plan.");
  }

  if (!fs.existsSync(modsRoot)) {
    add("error", "mods/ folder is missing.");
  } else {
    const modDirs = fs.readdirSync(modsRoot, { withFileTypes: true }).filter((entry) => entry.isDirectory() && !entry.name.startsWith("_"));
    if (!modDirs.length) add("warning", "mods/ has no active mod folders.");
    for (const entry of modDirs) {
      const modFolder = path.join(modsRoot, entry.name);
      for (const folder of requiredFolders) {
        const expected = path.join(modFolder, folder);
        if (!fs.existsSync(expected)) add(folder === "dist" ? "info" : "warning", `${entry.name} is missing ${folder}/.`, { mod: entry.name, path: rel(expected) });
      }
      for (const file of requiredFiles) {
        const expected = path.join(modFolder, file);
        if (!fs.existsSync(expected)) add("warning", `${entry.name} is missing ${file}.`, { mod: entry.name, path: rel(expected) });
      }

      const manifestInfo = readPackageManifest(modFolder);
      const manifestPath = path.join(modFolder, "manifest", "mod.json");
      if (!fs.existsSync(manifestPath)) {
        add("error", `${entry.name} is missing canonical manifest/mod.json.`, { mod: entry.name, path: rel(manifestPath) });
      } else {
        const manifest = manifestInfo.manifest || {};
        const planningOnly = manifest.isInstallable === false || manifest.packageReady === false || (Array.isArray(manifest.installTargets) && manifest.installTargets.includes("workbench-only"));
        for (const check of validateManifest(manifestInfo, modFolder)) {
          if (check.level === "ok") continue;
          if (planningOnly && check.message === "mod.json files must list every installed file.") {
            add("info", `${entry.name}: planning-only manifest has no installed files yet.`, { mod: entry.name, path: manifestInfo.path ? rel(manifestInfo.path) : rel(modFolder) });
            continue;
          }
          if (check.message === "Release channel is lab; keep this private/local unless deliberately testing.") {
            add("info", `${entry.name}: release channel is lab.`, { mod: entry.name, path: manifestInfo.path ? rel(manifestInfo.path) : rel(modFolder) });
            continue;
          }
          add(check.level, `${entry.name}: ${check.message}`, { mod: entry.name, path: manifestInfo.path ? rel(manifestInfo.path) : rel(modFolder) });
        }
      }
    }
  }

  const examplePath = path.join(rootDir, "settings.example.json");
  if (!fs.existsSync(examplePath)) {
    add("warning", "WindroseModWorkbench/settings.example.json is missing.");
  } else {
    try {
      const example = JSON.parse(fs.readFileSync(examplePath, "utf8"));
      for (const key of Object.keys(defaultSettings())) {
        if (!(key in example)) add("warning", `settings.example.json is missing ${key}.`, { path: rel(examplePath) });
      }
    } catch (error) {
      add("error", `settings.example.json could not be read: ${error.message}`, { path: rel(examplePath) });
    }
  }

  const toolingChecks = [
    ["UnrealPakPath", "UnrealPak.exe"],
    ["IoStoreUtilitiesModulePath", "UnrealPak IoStore utilities module"]
  ];
  for (const [key, label] of toolingChecks) {
    if (!settings[key]) {
      add("info", `${label} path is not configured. Pak/IoStore build tests will need this before packaging.`, { path: rel(settingsPath) });
    } else if (!fs.existsSync(settings[key])) {
      add("warning", `${label} path is configured but was not found: ${settings[key]}`, { path: rel(settingsPath) });
    }
  }

  const localOnlyExts = new Set([".pak", ".ucas", ".utoc", ".zip", ".7z", ".dmp", ".exe", ".dll", ".uasset", ".uexp", ".ubulk"]);
  for (const file of walkFilesLimited(projectDir, 6)) {
    const name = path.basename(file).toLowerCase();
    const ext = path.extname(file).toLowerCase();
    const relative = rel(file);
    if (localOnlyExts.has(ext)) {
      const level = /^mods\/[^/]+\/dist\//i.test(relative) ? "info" : "warning";
      add(level, `Local-only/generated file is present in the workspace scan: ${relative}`, { path: relative });
    }
    if (name === "settings.json" && !relative.startsWith("WindroseModWorkbench/")) add("warning", `Machine-specific settings.json is present outside the Workbench settings folder: ${relative}`, { path: relative });
    if (ext === ".log" && !relative.startsWith("WindroseModWorkbench/")) {
      add(relative.toLowerCase() === "ue4ss.log" ? "info" : "warning", `Log file is present outside the Workbench status log area: ${relative}`, { path: relative });
    }
  }

  const editGuard = workbenchEditGuard();
  for (const item of editGuard.items || []) {
    if (item.level === "ok") continue;
    const location = [item.path || "", item.line ? `line ${item.line}` : ""].filter(Boolean).join(":");
    add(item.level, `Edit guard: ${item.message}${location ? ` (${location})` : ""}`, { path: item.path || "" });
  }

  const errors = items.filter((item) => item.level === "error").length;
  const warnings = items.filter((item) => item.level === "warning").length;
  if (!items.length) add("ok", "Workspace health check passed.");
  return {
    ok: true,
    healthy: errors === 0,
    checkedUtc: new Date().toISOString(),
    projectDir,
    counts: { errors, warnings, info: items.filter((item) => item.level === "info").length },
    items
  };
}

function workbenchEditGuard() {
  const scriptPath = path.join(rootDir, "Tools", "workbench-edit-guard.js");
  if (!fs.existsSync(scriptPath)) {
    return {
      ok: false,
      checkedUtc: new Date().toISOString(),
      projectDir,
      counts: { errors: 1, warnings: 0, info: 0 },
      items: [{ level: "error", path: relFromProject(scriptPath), message: "Workbench edit guard script is missing." }]
    };
  }
  const result = childProcess.spawnSync(process.execPath, [scriptPath, "--json"], {
    cwd: projectDir,
    encoding: "utf8",
    windowsHide: true,
    timeout: 30000,
    maxBuffer: 10 * 1024 * 1024
  });
  if (result.error) {
    return {
      ok: false,
      checkedUtc: new Date().toISOString(),
      projectDir,
      counts: { errors: 1, warnings: 0, info: 0 },
      items: [{ level: "error", path: relFromProject(scriptPath), message: `Workbench edit guard failed to run: ${result.error.message}` }]
    };
  }
  try {
    const parsed = JSON.parse(result.stdout || "{}");
    if (!parsed.items) parsed.items = [];
    return parsed;
  } catch (error) {
    return {
      ok: false,
      checkedUtc: new Date().toISOString(),
      projectDir,
      counts: { errors: 1, warnings: 0, info: 0 },
      items: [{ level: "error", path: relFromProject(scriptPath), message: `Workbench edit guard returned unreadable output: ${error.message}` }]
    };
  }
}

function assertWorkbenchEditGuardClean() {
  const guard = workbenchEditGuard();
  if (!guard.ok) {
    const first = (guard.items || []).find((item) => item.level === "error") || (guard.items || [])[0];
    const where = [first?.path || "", first?.line ? `line ${first.line}` : ""].filter(Boolean).join(":");
    throw new Error(`Workbench edit guard blocked this Git action: ${first?.message || "unknown issue"}${where ? ` (${where})` : ""}`);
  }
  return guard;
}

function installRuntimeMod(sourcePath, modsPath) {
  if (!fs.existsSync(path.join(sourcePath, "Scripts"))) throw new Error(`Expected a Scripts folder inside ${sourcePath}`);
  fs.mkdirSync(modsPath, { recursive: true });
  const modName = path.basename(sourcePath);
  const target = path.join(modsPath, modName);
  fs.mkdirSync(target, { recursive: true });
  copyDirectoryContents(sourcePath, target);
  setRuntimeModEnabled(modsPath, modName, true);
  return {
    name: modName,
    sourcePath,
    targetPath: target,
    sourceVersion: getRuntimeModVersion(sourcePath),
    installedVersion: getRuntimeModVersion(target)
  };
}

function installPakPackage(packageRoot, paksModsPath) {
  fs.mkdirSync(paksModsPath, { recursive: true });
  const files = walkFiles(packageRoot).filter((file) => [".pak", ".ucas", ".utoc"].includes(path.extname(file).toLowerCase()));
  if (!files.length) throw new Error(`No .pak/.ucas/.utoc files found in ${packageRoot}`);
  return files.map((file) => {
    const dest = path.join(paksModsPath, path.basename(file));
    fs.copyFileSync(file, dest);
    return { name: path.basename(file), path: dest, length: fs.statSync(dest).size };
  });
}

function installManifestPackage(details, settings) {
  const copied = [];
  for (const entry of details.manifest.files || []) {
    const source = path.resolve(details.root, entry.relativePath);
    assertInside(details.root, source);
    if (!fs.existsSync(source)) throw new Error(`Manifest file missing: ${entry.relativePath}`);
    const targetFolder = resolveManifestTargetFolder(settings, entry.targetFolder);
    const dest = path.join(targetFolder, path.basename(entry.relativePath));
    fs.mkdirSync(targetFolder, { recursive: true });
    fs.copyFileSync(source, dest);
    const stat = fs.statSync(dest);
    copied.push({
      role: entry.installRole || "",
      relativePath: entry.relativePath,
      from: source,
      to: dest,
      sizeBytes: stat.size,
      sha256: sha256File(dest)
    });
  }
  const enabledRuntimeMods = [];
  for (const modName of manifestRuntimeModNames(details.manifest)) {
    setRuntimeModEnabled(settings.UE4SSModsPath, modName, true);
    enabledRuntimeMods.push(modName);
  }
  return { copied, enabledRuntimeMods };
}

function resolveManifestTargetFolder(settings, targetFolder) {
  const value = String(targetFolder || "").replace(/\\/g, "/").replace(/^\/+/, "");
  if (!value) throw new Error("Manifest file entry is missing targetFolder.");

  // UE4SS mods: accept both canonical ue4ss/Mods/... and legacy R5/Binaries/Win64/ue4ss/Mods/...
  if (/^ue4ss\/Mods(\/|$)/i.test(value)) {
    const rest = value.replace(/^ue4ss\/Mods\/?/i, "");
    return path.join(settings.UE4SSModsPath, ...rest.split("/").filter(Boolean));
  }
  if (/^R5\/Binaries\/Win64\/ue4ss\/Mods(\/|$)/i.test(value)) {
    const rest = value.replace(/^R5\/Binaries\/Win64\/ue4ss\/Mods\/?/i, "");
    return path.join(settings.UE4SSModsPath, ...rest.split("/").filter(Boolean));
  }

  // Pak mods: accept R5/Content/Paks/~mods (canonical and with trailing variations)
  if (/^R5\/Content\/Paks\/~mods$/i.test(value) || value.toLowerCase().endsWith("/r5/content/paks/~mods")) {
    return settings.PaksModsPath;
  }

  throw new Error(`Unsupported manifest targetFolder: ${targetFolder}`);
}

function manifestRuntimeModNames(manifest) {
  const names = new Set();
  for (const entry of manifest.files || []) {
    const target = String(entry.targetFolder || "").replace(/\\/g, "/");
    const canonicalMatch = target.match(/^ue4ss\/Mods\/([^/]+)/i);
    const legacyMatch = target.match(/^R5\/Binaries\/Win64\/ue4ss\/Mods\/([^/]+)/i);
    if (canonicalMatch) names.add(canonicalMatch[1]);
    if (legacyMatch) names.add(legacyMatch[1]);
  }
  return [...names].sort((a, b) => a.localeCompare(b));
}

function createInstallSession(settings, details, result) {
  const root = settings.SessionsRoot || path.join(projectDir, "_analysis", "WindroseModWorkbench", "sessions");
  assertInside(projectDir, root);
  const stamp = new Date().toISOString().slice(0, 19).replace(/[-:]/g, "").replace("T", "-");
  const safeId = String(details.manifest?.id || details.name || "mod").replace(/[^A-Za-z0-9_.-]+/g, "_");
  const folder = path.join(root, `${stamp}_${safeId}_install`);
  assertInside(root, folder);
  fs.mkdirSync(folder, { recursive: true });
  const session = {
    sessionId: path.basename(folder),
    createdUtc: new Date().toISOString(),
    action: "install",
    mod: {
      id: details.manifest?.id || "",
      displayName: details.manifest?.displayName || details.name,
      version: details.manifest?.version || details.version,
      modType: details.manifest?.modType || details.kind,
      releaseChannel: details.manifest?.releaseChannel || "",
      confidence: details.manifest?.confidence || ""
    },
    manifestPath: details.manifestPath || "",
    result
  };
  fs.writeFileSync(path.join(folder, "session.json"), JSON.stringify(session, null, 2), "utf8");
  fs.writeFileSync(path.join(folder, "installed-files.json"), JSON.stringify(result.copied || result.installed || result, null, 2), "utf8");
  const summary = [
    `# ${session.sessionId}`,
    "",
    `Mod: ${session.mod.displayName}`,
    `Version: ${session.mod.version}`,
    `Type: ${session.mod.modType}`,
    `Manifest: ${session.manifestPath || "none"}`,
    "",
    "## Result",
    "",
    "Installed through Windrose Mod Workbench.",
    "",
    "## Installed Files",
    "",
    "```text",
    ...(result.copied || []).map((item) => `${item.role || "file"} | ${item.to} | ${item.sizeBytes} bytes | ${item.sha256}`),
    "```"
  ].join("\\n");
  fs.writeFileSync(path.join(folder, "summary.md"), summary, "utf8");
  writeStatus(`Created install session snapshot: ${folder}`);
  return folder;
}

function uninstallRuntimeMod(modsPath, modName) {
  const target = path.resolve(modsPath, modName);
  assertInside(modsPath, target);
  removeRuntimeModEntries(modsPath, modName);
  fs.rmSync(target, { recursive: true, force: true });
  return target;
}

function installedPaks(paksModsPath) {
  if (!fs.existsSync(paksModsPath)) return [];
  return fs.readdirSync(paksModsPath, { withFileTypes: true })
    .filter((entry) => entry.isFile() && [".pak", ".ucas", ".utoc"].includes(path.extname(entry.name).toLowerCase()))
    .map((entry) => {
      const fullName = path.join(paksModsPath, entry.name);
      const stat = fs.statSync(fullName);
      const parsed = path.parse(entry.name);
      return { name: entry.name, family: parsed.name, extension: parsed.ext.toLowerCase(), fullName, length: stat.size, lastWriteTime: stat.mtime };
    })
    .sort((a, b) => a.name.localeCompare(b.name));
}

function uninstallPakFamily(paksModsPath, family) {
  const name = String(family || "").trim();
  if (!name || /[\\/]/.test(name)) throw new Error("Pak family name is invalid.");
  const matches = installedPaks(paksModsPath).filter((pak) => pak.family === name);
  if (!matches.length) throw new Error(`No installed pak files found for ${name}.`);
  const removed = [];
  for (const pak of matches) {
    const target = path.resolve(paksModsPath, pak.name);
    assertInside(paksModsPath, target);
    fs.rmSync(target, { force: true });
    removed.push({ name: pak.name, path: target, length: pak.length });
  }
  return removed;
}

function copyLatestGameLog(settings) {
  const source = path.join(settings.UE4SSPath, "UE4SS.log");
  if (!fs.existsSync(source)) throw new Error(`UE4SS.log was not found at ${source}`);
  fs.mkdirSync(path.dirname(settings.LastLogCopyPath), { recursive: true });
  fs.copyFileSync(source, settings.LastLogCopyPath);
  const stat = fs.statSync(settings.LastLogCopyPath);
  writeStatus(`Copied latest game output log to project: ${settings.LastLogCopyPath} (${stat.size} bytes).`);
  return { copied: true, sourcePath: source, path: settings.LastLogCopyPath, bytes: stat.size, sourceLastWriteTime: fs.statSync(source).mtime };
}

function createLogHandoff(settings) {
  const logPath = settings.LastLogCopyPath;
  if (!fs.existsSync(logPath)) throw new Error(`Project log was not found at ${logPath}`);
  const text = fs.readFileSync(logPath, "utf8");
  const lines = text
    .replace(/(?=\[\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}\.\d+\])/g, "\\n")
    .split(/\r?\n/)
    .map((line) => line.trim())
    .filter(Boolean);

  // Modding rule: when a UE4SS mod adds or changes log markers, scout block names,
  // hotkey diagnostics, or version/load lines, update this handoff profile before
  // testing. Copy + Prepare Analysis is only useful if these patterns can see
  // the lines Codex needs to review.
  const interestingPatterns = [
    /error|warn|crash|fatal/i,
    /Starting Lua mod 'PirateTreasureDelusion'/i,
    /\[PirateTreasureDelusion\] loaded /i,
    /v0\.50-currency-target-dossier|v0\.49-piastre-hunt-focus|v0\.48-treasure-hunt-watch|v0\.47-dashboard-command-surface|v0\.46-research-targets|v0\.45-dashboard-bridge|v0\.44-cockpit-safety-truth|v0\.43-test-cockpit|v0\.42-effects-shallow-safe|v0\.41-console-enabler-compatible|v0\.40-no-console-hotkey|v0\.39-loaded-goals|v0\.38-console-goals|v0\.37-console-workflow|v0\.36-console-interface|v0\.35-source-stage-log-sync|v0\.30-status-row-field-scout|v0\.29-status-effect-row-scout|v0\.28-status-buff-widget-scout|v0\.27-status-effects-ui-scout|v0\.26-f6-equipment-index-window|v0\.25-f6-head-tail-widget-sample|v0\.24-f6-per-class-widget-sample|v0\.23-f6-global-slot-sample|v0\.22-f6-safe-panel-counts|v0\.21-f5-marker-only-f6-widget-scout|v0\.20-freeze-safe-head-trigger-candidate|v0\.20-head-trigger-candidate-scout|v0\.19-equipment-panel-widget-tree-scout|v0\.18-split-equipment-ui-scout|v0\.17-head-equipment-ui-scout|v0\.16-focused-equipment-slot-scout/i,
    /focused-marker|head-trigger-candidate|head-trigger-candidate-scout|focused-equipment-scout|focused equipment scout|focused-equipment|focused-value|equipment ui\/viewmodel|equipment panel widget-tree|equipment-panel-widget|equipment-widget-global|class_index|class_total|index_window|equipment-panel-text|equipment_ui_key|equipment_panel_widget_tree|split_ui_scout/i,
    /equipment-status-class-hunt|equipment\/status class\/function hunt/i,
    /R5PlayerEquipment|R5EquipmentComponent|R5PlayerCharacter\.Equipment/i,
    /EquipmentItems|EquipmentSlotsView|ReplicatedEquippedItemsArray|R5BLInventorySlotView|equipment-array|equipment-value|DefaultEquipment/i,
    /BP_InventoryEquipmentManager_SC|WBP_PlayerEquipment_Panel|WBP_InventorySlot_Default|WBP_InventorySlot_Base|WBP_VirtualSlot|PlayerEquipmentWidget|R5DefaultInventoryVM|DA_InventoryAndEquipment_IP/i,
    /status\/effects ui scout|status-effect-ui-text|status-effect-ui-class|status effect row scout|status-effect-row|status row field scout|status-row-object|status-row-field|status-row-field-prop|status-row-field-scout skipped|status buff widget scout|status-buff-widget|status-buff-widget-value|status-buff-widget-prop|status-buff-widget-class|status-buff-widget-scout skipped|struct-probe|disabled-after-crash|WBP_CharacterStats_ScreenBig|WBP_CharacterBuff|WBP_CharacterBuffDescription|BP_HFSM_InventoryAndEquipment|BP_LongEffectPanelMounter_SC|BP_AdditionalStatsScreenEffects_SC|WBP_LongEffectsPanel/i,
    /console-interface|console-status|console-event|console-goals|console-goals-hotkey|console-cockpit|console-research|console-currency|console-mark|console-route|console-handoff|dashboard-bridge|dashboard-command|dashboard_command|dashboard_bridge|console_command|console_status_key|console_goals_key|RegisterConsoleCommandHandler|ptd ping|ptd cockpit|ptd now|ptd awesome|ptd next|ptd goals|ptd research|ptd currency|ptd currencies|ptd coins|ptd wallet|ptd targets|ptd evidence|ptd hunt|ptd piastre|ptd guinea|ptd arm|ptd watch|ptd treasure|ptd stop|ptd disarm|ptd route|ptd session|ptd mark|ptd handoff|ptd status|ptd safe|ptd paint|ptd equipment|ptd panel|ptd effects|ptd classes|treasure-hunt|piastre_hunt|slot_badge_piastre|itemParams|DA_DID_Misc_CoinPiastre|DA_DID_Misc_CoinGuinea|file-log enabled|file-log failed/i,
    /Starting Lua mod 'WR_BoardingCompletionScout'|\[WR_BoardingCompletionScout\]|boarding-completion-scout|boarding-snapshot|boarding-object|boarding-field|boarding-text|boarding-class|BP_AIShip_Ketch_BlackbeardLeader|R5ScenarioComponent_ForShip|R5ScenarioEventComponent|R5BLInventoryView|BP_Mob_Crew_.*Blackbeard|GA_PlayerControlledBoarding|R5BoardingParams|R5BoardingChestParams/i,
    /Starting Lua mod 'WR_EveryShipIsAWhale'|\[WR_EveryShipIsAWhale\]|v010-guarded-ui-currency-correlation|v009-character-editor-currency-map|v008-ui-currency-scout|v007-no-static-lookup|v006-safe-discover|v005-dashboard-console-bridge|v004-runtime-inventory-scan-hardening|v003-runtime-game-thread-polling|ARMED|DISARMED|REWARD-DETECTED|grant-success|grant-failed|grant-verify-failed|window-expired|piastre-slot|piastre-tracking|piastre-ref-found|piastre-slots-found|tracked-piastre|total-piastre|currency-target|currency-secondary|poll-failed|LoopAsync unavailable|whale ping|whale cockpit|whale status|whale discover|whale discovery|whale ui|whale currency|whale arm|whale disarm|whale route|whale handoff|console-interface|console-status|console-event|console-goals|console-route|console-cockpit|console-mark|console-handoff|dashboard-bridge|dashboard-command|dashboard_command|discovery-mode|discovery-skip|discovery-class|piastre-scan-class|static-piastre-lookup|ui-currency|ui-currency-target|ui-currency-tooltip-amount|ui-currency-guarded-summary|ui-currency-guarded-candidate|ui-currency-guarded-skip/i,
    /Starting Lua mod 'AlphaGoatProject'|\[AlphaGoatProject\]|v003-dashboard-console-bridge-apex-goats|v002-runtime-goat-population-strength-aggression-pass|agp ping|agp cockpit|agp status|agp report|agp apply|agp apex|agp hunt|agp handoff|goat-candidate|field-change|goat-health|goat-damage|goat-aggressive|goat-aggro-range|goat-attack-range|goat-spawn-count|goat-respawn-target|apply-pass|apex-profile|console-interface|console-status|console-event|console-goals|console-route|console-cockpit|console-mark|console-handoff|dashboard-bridge|dashboard-command|dashboard_command/i,
    /Starting Lua mod 'WR_FollowTheBall'|\[WR_FollowTheBall\]|v001-marker-target-lab|v001-goathorn-visual-target-lab|ball ping|ball cockpit|ball status|ball target|ball targets|ball report|ball arm|ball disarm|ball hunt|ball handoff|target-set|target-not-chosen|visual-target|visual-target-report|visual-target-selected|candidate-report|candidate class=|ARMED|DISARMED|pull-tick|class-hunt|move-method-failed|console-interface|console-status|console-event|console-goals|console-route|console-cockpit|console-mark|console-handoff|dashboard-bridge|dashboard-command|dashboard_command/i,
    /Starting Lua mod 'TradeNetworkScout'|\[TradeNetworkScout\]|v002-market-contract-discovery|v001-lab-discovery-pass-1|asset-scout|trade-object-scout|authority-function-scout|target-asset|asset-summary|trade-object|authority-func|authority-hunt|class-scan|session-start|disabled scans|market|contract|permit|delivery|restock|unlock|package|container|crate|localization|R5BLLootParams|R5BaseCraftUIParams|R5RecipeListVM|R5InventoryComponent|DA_RD_CID_TradeOutpost_ClayT01_01|DA_CID_TradeOutpost_ClayT01|DA_LT_TradeOutpost_ClayT01|DA_DID_Misc_TradeContact_Resources/i,
    /Starting Lua mod 'TradeNetworkDrownedMerchantVisual'|\[TradeNetworkDrownedMerchantVisual\]|v004-mesh-direct-and-ui-scout|v003-project-rules-compliance|v002-dashboard-console-bridge|v001-drowned-booth-visual-proof|tn ping|tn cockpit|tn status|tn report|tn apply|tn rebuild|tn portrait|tn ui|tn restore|tn handoff|console-interface|console-status|console-event|console-goals|console-route|console-cockpit|console-mark|console-handoff|dashboard-bridge|dashboard-command|drowned merchant visual|buyer-scan|booth-scan|apply-scan|apply buyer|rebuild-scan|rebuild buyer|refresh-method|trade ui portrait scout|ui-candidate|direct_mesh|directMesh|v004_mesh_policy|BP_AnimatedActor_Buyer_01|BP_AnimatedActor_Buyer_02|BP_AnimatedActor_Buyer_03|SK_Drowned_Male_01|MI_Drowned_Male_Medium/i,
    /GE_Wpn_Shared_Bleed_StatusEffect|GE_Wpn_Shared_Weakness_StatusEffect|GameplayCue\.StatusEffect/i,
    /equipment-entry .*?(Head|Hat|Helmet|Mask|Slot|Item)/i,
    /HeadSlot|HeadItem|Hat|Helmet|Mask|head item/i,
    /target-tooltip-root|display-paint|display-repaint|guarded-display-and-slot-paint|icon-count-paint|icon-count-repaint|tooltip_counts|icon_paints|no_inventory_writes|slot badge|ambiguous/i
  ];
  const trackedMarkerNotes = [
    "errors, warnings, crashes, fatal lines",
    "PirateTreasureDelusion load/version lines",
    "PirateTreasureDelusion v0.51/v0.50/v0.49/v0.48/v0.47/v0.46/v0.45/v0.44/v0.43/v0.42/v0.41/v0.40/v0.39/v0.38/v0.37/v0.36/v0.35/v0.30 version lines, guarded slot badge markers, console workflow markers, currency target dossier markers, Piastre-focused hunt markers, treasure-hunt watch markers, research-target markers, dashboard command-surface markers, dashboard bridge markers, ConsoleEnablerMod compatibility, no-console goal hotkeys, loaded-mod console goals, cockpit summaries, console-interface registration, and ptd status/action summaries",
    "focused-equipment-scout, equipment panel widget-tree scout, equipment-ui scout, and equipment-status-class-hunt blocks",
    "R5PlayerEquipment / EquipmentItems / EquipmentSlotsView references",
    "ReplicatedEquippedItemsArray and R5BLInventorySlotView references",
    "equipment UI/view-model and custom slot names such as WBP_PlayerEquipment_Panel and WBP_InventorySlot_Default",
    "status-effect UI text lines, Character Info buff widgets, and GE names when testing status/effect paths",
    "Boarding Completion Scout lines including F9 arm windows, boarding snapshots, ship/scenario/inventory objects, and class/function hunt output",
    "Every ship is a Whale runtime lines including v010/v009/v008/v007/v006/v005/v004/v003 load, Whale console/dashboard bridge markers, safe-discover, Character Editor currency targets, static-lookup skip, guarded UI currency correlation markers, F9 or whale arm ARMED/DISARMED, Piastre slot discovery/tracking, REWARD-DETECTED, grant-success, and grant failure markers",
    "AlphaGoatProject lines including v003/v002 load, AGP console/dashboard bridge markers, agp report/apply/apex/hunt/handoff output, goat-candidate lines, field-change lines, aggression/range/spawn/respawn markers, apex-profile, and errors or crashes",
    "Follow the Ball lines including v001 load, ball console/dashboard bridge markers, visual-target/visual-target-selected, report-only target previews, target-set, target-not-chosen blocks, candidate-report/candidate class lines, ARMED/DISARMED, pull-tick moved counts, class-hunt output, movement failures, and errors or crashes",
    "TradeNetworkScout lines including v003/v002/v001 load, F5 asset-scout, F6 trade-object-scout, F7 authority-function-scout, F8 disabled scans, target assets, trade objects, market/contract/permit/delivery/package terms, and authority function output",
    "TradeNetworkDrownedMerchantVisual lines including v004/v003/v002/v001 load, tn console/dashboard bridge markers, report/apply/rebuild/portrait/restore commands, booth-scan, buyer-scan, apply-scan, rebuild-scan, direct mesh evidence, refresh-method lines, trade UI portrait scout output, drowned mesh/material evidence, and errors or crashes",
    "HeadSlot / HeadItem / Hat / Helmet / Mask references",
    "tooltip display-paint, display-repaint, guarded icon-count-paint, icon-count-repaint, tooltip_counts, icon_paints, and ambiguous-skip lines"
  ];
  const interesting = lines.filter((line) => interestingPatterns.some((pattern) => pattern.test(line)));
  const folder = path.join(projectDir, "_analysis", "WindroseModWorkbench");
  fs.mkdirSync(folder, { recursive: true });
  const handoffPath = path.join(folder, "latest-log-handoff.md");
  const body = [
    "# Latest UE4SS Log Handoff",
    "",
    `Copied log: ${logPath}`,
    `Bytes: ${fs.statSync(logPath).size}`,
    `Generated: ${new Date().toISOString()}`,
    "",
    "## What To Ask Codex",
    "",
    "Analyze the copied UE4SS.log after my in-game mod test. If this is a Pirate Treasure Delusion test, focus on the latest v0.51 guarded slot badge paint, v0.50 currency target dossier, v0.49 Piastre-focused treasure hunt workflow, v0.48 treasure-hunt watch workflow, v0.47 dashboard command-surface workflow, v0.46 research-target workflow, v0.45 dashboard bridge, and v0.44/v0.43 test cockpit workflow: ConsoleEnablerMod load, F10/Tilde console access, dashboard dropdown commands, dashboard-bridge watching/command-received/command-ack markers for ptd currency, ptd piastre, ptd guinea, ptd hunt, ptd stop, ptd paint, ptd session slot_badge_piastre, ptd session piastre_hunt, and ptd session research_targets, console-currency lines, ptd currency/currencies/coins/wallet output, Agent Edit export label, maxStackSize=9999, Piastre and Guinea itemParams, item.itemParams/count save-facing field notes, no_inventory_writes safety lines, treasure-hunt armed/tick/disarmed markers including target=piastre or target=guinea, target-tooltip-root lines, display-paint/display-repaint lines, guarded icon-count-paint/icon-count-repaint lines, tooltip_counts, icon_paints, ambiguous/no-guarded-candidate skips, console-research lines, ptd research/targets/evidence output, WBP_Tooltip_Item_C, txt_ItemName, txt_Amount, WBP_Currency_Item_C, dashboard command ids, F11 console-goals-hotkey output, console-event command IDs, session labels, console-cockpit summaries, the cockpit effects safety line such as effects_mode=shallow-safe, console-goals output, enabled UE4SS mods listed by ptd goals/cockpit, console-mark labels, console-route output, console-handoff markers, F9 console-status lines, ptd status/action summaries, F5 focused-marker block, safe F6 equipment panel widget-tree lines, equipment-widget-global samples with class_index/class_total/index_window, F7 status/effects UI text lines, F7 status-effect-row lines, status-row-field-scout skipped and status-buff-widget-scout skipped markers, WBP_CharacterStats_ScreenBig / WBP_CharacterBuff / WBP_CharacterBuffDescription evidence, custom inventory slot widget class counts, R5PlayerEquipment, tooltip paint results, next-best-command lines, and any errors or crashes. If this is an Every ship is a Whale! boarding test, focus on WR_EveryShipIsAWhale v010/v009/v008/v007/v006/v005/v004/v003 load, console-interface registration, dashboard-bridge watching/command-received/command-ack markers, whale cockpit/status/goals/route/handoff output, Character Editor currency target markers, safe-discover markers such as discovery-mode safe-shallow, discovery-skip, discovery-class begin/end, piastre-scan-class begin/end, static-piastre-lookup skipped, guarded UI currency scout markers such as ui-currency-target, ui-currency-tooltip-amount, ui-currency-guarded-summary, ui-currency-guarded-candidate, and ui-currency-guarded-skip, console-event command IDs, session labels, console-mark labels, F10 console-status lines, F9 or whale arm ARMED/DISARMED, Piastre slot discovery, piastre-tracking source/owner/module/score, REWARD-DETECTED, grant-success or grant-failed markers, final Piastre counts, and any errors or crashes. If this is an Alpha Goat Project test, focus on AlphaGoatProject v003/v002 load, console-interface registration, dashboard-bridge watching/command-received/command-ack markers, agp cockpit/status/goals/route/handoff output, console-event command IDs, session labels, console-mark labels, agp report/apply/apex/hunt command results, goat-candidate lines, field-change lines for goat-health/goat-damage/goat-aggressive/goat-aggro-range/goat-attack-range/goat-spawn-count/goat-respawn-target, apex-profile output, apply-pass summaries, counts for goat_matches/spawner_matches/components_touched/fields_changed, and any errors or crashes. If this is a Boarding Completion Scout test, focus on WR_BoardingCompletionScout F9 arm windows, boarding-snapshot timing, active ship/scenario/inventory objects, boarding-text lines, and any class/function hunt output. If this is a TradeNetworkScout test, focus on F5 asset-scout target resolution, F6 trade-object-scout loaded objects, F7 authority-function-scout output, F8 disabled-scan markers, price/stock/output/quantity fields, market/contract/permit/delivery/package/unlock evidence, authority/server/buy/craft functions, warnings, missing end markers, and crashes. If this is a TradeNetwork drowned merchant visual test, focus on TradeNetworkDrownedMerchantVisual v004/v003/v002/v001 load, console-interface registration, dashboard-bridge watching/command-received/command-ack markers, tn cockpit/status/goals/route/handoff output, console-event command IDs, session labels, target-specific report/apply/rebuild/portrait/restore evidence, booth-scan, buyer-scan, apply-scan, apply buyer lines, direct Mesh/SkinnedAsset/material evidence, refresh-method lines, trade UI portrait scout lines, mesh/composite/material/weapon visibility logs, interaction component state, no AI/combat/faction/loot side effects, trade UI unchanged notes, and any errors or crashes.",
    "If this is a Follow the Ball test, focus on WR_FollowTheBall v001 load, console-interface registration, dashboard-bridge watching/command-received/command-ack markers, ball cockpit/status/goals/route/handoff output, ball targets output as a report-only preview, visual-target and visual-target-selected lines for Galen/JohnDoe/boars, target-set coordinates after F8 or ball target, target-not-chosen blocks if arming was tried early, candidate-report begin/end, goat horn or dropped-item candidate class lines, ARMED/DISARMED, pull-tick scanned/matched/moved counts, class-hunt output, move-method-failed markers, and any errors or crashes.",
    "",
    "## Current Focus",
    "",
    "- Pirate Treasure Delusion v0.51 guarded slot badge paint, v0.50 currency target dossier, v0.49 Piastre-focused hunt, v0.48 treasure-hunt watch, v0.47 dashboard command surface, v0.46 research targets, v0.45 dashboard bridge, v0.44/v0.43 cockpit workflow, shallow-safe effects workflow, and F11 no-console goals hotkey",
    "- Head-slot equipment trigger research",
    "- Every ship is a Whale! boarding-completion reward research",
    "- WR_EveryShipIsAWhale v010 guarded UI currency correlation, Character Editor currency map, safe discovery, dashboard bridge, and runtime Piastre grant test",
    "- AlphaGoatProject v003 dashboard console bridge and apex goat population/aggression test",
    "- WR_FollowTheBall v001 goat-horn visual-target dropped-item pull test",
    "- WR_BoardingCompletionScout F9/F10/F8 log capture",
    "- TradeNetworkScout F5/F6/F7/F8 vendor and trade discovery",
    "- TradeNetworkDrownedMerchantVisual v004 direct Mesh swap, rebuild refresh, read-only portrait scout, dashboard console bridge, screenshot-key reservation, and drowned booth visual proof",
    "- F5 head-equipment scout blocks",
    "- F6 equipment panel widget-tree and global custom slot scout blocks",
    "- F7 Character Info effects/status text scout plus grouped effect-row, grouped row field, and buff-widget data/source scout",
    "- F4 Piastre/Guinea tooltip paint behavior",
    "",
    "## Handoff Pattern Maintenance",
    "",
    "When a mod adds or changes UE4SS log markers, update `createLogHandoff()` in `WindroseModWorkbench/Dashboard/server.js` before testing so this button captures the new lines.",
    "",
    "Current tracked marker groups:",
    "",
    ...trackedMarkerNotes.map((item) => `- ${item}`),
    "",
    "## Interesting Lines",
    "",
    "```text",
    ...interesting.slice(-250),
    "```"
  ].join("\\n");
  fs.writeFileSync(handoffPath, body, "utf8");
  writeStatus(`Created log analysis handoff: ${handoffPath}`);
  return { path: handoffPath, interestingLineCount: interesting.length, recentInterestingLines: interesting.slice(-80) };
}

const bridgeProfiles = {
  ptd: {
    id: "ptd",
    displayName: "Pirate Treasure Delusion",
    runtimeModName: "PirateTreasureDelusion",
    prefix: "ptd",
    magic: "PTD-DASHBOARD-COMMAND v1",
    ackMagic: "PTD-DASHBOARD-ACK v1",
    safeCommands: new Set([
      "help",
      "ping",
      "cockpit",
      "now",
      "awesome",
      "next",
      "goals",
      "goal",
      "todo",
      "research",
      "currency",
      "currencies",
      "coins",
      "wallet",
      "targets",
      "evidence",
      "hunt",
      "piastre",
      "piastres",
      "guinea",
      "guineas",
      "arm",
      "watch",
      "treasure",
      "stop",
      "disarm",
      "cease",
      "paint",
      "f4",
      "equipment",
      "f5",
      "panel",
      "f6",
      "effects",
      "f7",
      "classes",
      "f8",
      "route",
      "plan",
      "session",
      "mark",
      "handoff",
      "status",
      "config",
      "safe",
      "safety"
    ]),
    commandsWithArgs: new Set(["session", "mark", "hunt"])
  },
  whale: {
    id: "whale",
    displayName: "Every ship is a Whale!",
    runtimeModName: "WR_EveryShipIsAWhale",
    prefix: "whale",
    magic: "WHALE-DASHBOARD-COMMAND v1",
    ackMagic: "WHALE-DASHBOARD-ACK v1",
    safeCommands: new Set([
      "help",
      "ping",
      "cockpit",
      "now",
      "next",
      "goals",
      "goal",
      "todo",
      "route",
      "plan",
      "session",
      "mark",
      "handoff",
      "status",
      "config",
      "safe",
      "safety",
      "discover",
      "discovery",
      "scan",
      "f11",
      "ui",
      "currency",
      "arm",
      "f9",
      "disarm",
      "poll"
    ]),
    commandsWithArgs: new Set(["session", "mark"])
  },
  alphagoat: {
    id: "alphagoat",
    displayName: "Alpha Goat Project",
    runtimeModName: "AlphaGoatProject",
    prefix: "agp",
    magic: "AGP-DASHBOARD-COMMAND v1",
    ackMagic: "AGP-DASHBOARD-ACK v1",
    safeCommands: new Set([
      "help",
      "ping",
      "cockpit",
      "now",
      "next",
      "goals",
      "goal",
      "todo",
      "route",
      "plan",
      "session",
      "mark",
      "handoff",
      "status",
      "config",
      "safe",
      "safety",
      "report",
      "scan",
      "f9",
      "apply",
      "f8",
      "apex",
      "strengthen",
      "boost",
      "hunt",
      "classes",
      "f10",
      "loop-on",
      "loopon",
      "loop-off",
      "loopoff"
    ]),
    commandsWithArgs: new Set(["session", "mark"])
  },
  followtheball: {
    id: "followtheball",
    displayName: "Follow the Ball",
    runtimeModName: "WR_FollowTheBall",
    prefix: "ball",
    magic: "BALL-DASHBOARD-COMMAND v1",
    ackMagic: "BALL-DASHBOARD-ACK v1",
    safeCommands: new Set([
      "help",
      "ping",
      "cockpit",
      "now",
      "next",
      "goals",
      "goal",
      "todo",
      "route",
      "plan",
      "session",
      "mark",
      "handoff",
      "status",
      "config",
      "safe",
      "safety",
      "target",
      "set-target",
      "targets",
      "target-report",
      "visual-targets",
      "f8",
      "arm",
      "f9",
      "disarm",
      "stop",
      "kill",
      "f7",
      "report",
      "scan",
      "f10",
      "pull",
      "tick",
      "hunt",
      "classes",
      "f11",
      "mode"
    ]),
    commandsWithArgs: new Set(["session", "mark", "mode"])
  },
  tradenetwork: {
    id: "tradenetwork",
    displayName: "TradeNetwork Drowned Merchant Visual",
    runtimeModName: "TradeNetworkDrownedMerchantVisual",
    prefix: "tn",
    magic: "TRADENET-DASHBOARD-COMMAND v1",
    ackMagic: "TRADENET-DASHBOARD-ACK v1",
    safeCommands: new Set([
      "help",
      "ping",
      "cockpit",
      "now",
      "next",
      "goals",
      "goal",
      "todo",
      "route",
      "plan",
      "session",
      "mark",
      "handoff",
      "status",
      "config",
      "safe",
      "safety",
      "assets",
      "report",
      "scan",
      "report-resources",
      "report-food",
      "report-animals",
      "apply",
      "f9",
      "apply-resources",
      "apply-food",
      "apply-animals",
      "rebuild",
      "rebuild-resources",
      "rebuild-food",
      "rebuild-animals",
      "portrait",
      "ui",
      "restore",
      "f11",
      "disable",
      "f7",
      "enable"
    ]),
    commandsWithArgs: new Set(["session", "mark"])
  }
};

function bridgeProfileByKey(key) {
  return bridgeProfiles[key] || bridgeProfiles.ptd;
}

function preferredBridgeProfile(settings) {
  const selected = String(settings.SelectedRuntimeModPath || "").toLowerCase();
  if (selected.includes("wr_followtheball") || selected.includes("followtheball") || selected.includes("follow_the_ball")) return bridgeProfiles.followtheball;
  if (selected.includes("alphagoatproject") || selected.includes("alpha_goat") || selected.includes("goat")) return bridgeProfiles.alphagoat;
  if (selected.includes("tradenetworkdrownedmerchantvisual") || selected.includes("tradenetwork") || selected.includes("drownedmerchant")) return bridgeProfiles.tradenetwork;
  if (selected.includes("everyshipisawhale") || selected.includes("everyshipisawhale") || selected.includes("whale")) return bridgeProfiles.whale;
  if (selected.includes("piratetreasuredelusion")) return bridgeProfiles.ptd;
  const installed = runtimeMods(settings.UE4SSModsPath);
  if (installed.some((mod) => mod.name === bridgeProfiles.followtheball.runtimeModName)) return bridgeProfiles.followtheball;
  if (installed.some((mod) => mod.name === bridgeProfiles.alphagoat.runtimeModName)) return bridgeProfiles.alphagoat;
  if (installed.some((mod) => mod.name === bridgeProfiles.tradenetwork.runtimeModName)) return bridgeProfiles.tradenetwork;
  if (installed.some((mod) => mod.name === bridgeProfiles.whale.runtimeModName)) return bridgeProfiles.whale;
  if (installed.some((mod) => mod.name === bridgeProfiles.ptd.runtimeModName)) return bridgeProfiles.ptd;
  return bridgeProfiles.ptd;
}

function bridgeProfileForCommand(settings, input) {
  const raw = String(input || "").trim();
  for (const profile of Object.values(bridgeProfiles)) {
    if (new RegExp(`^${profile.prefix}(\\s|$)`, "i").test(raw)) return profile;
  }
  return preferredBridgeProfile(settings);
}

function bridgePaths(settings, profile) {
  const scriptsPath = path.join(settings.UE4SSModsPath, profile.runtimeModName, "Scripts");
  assertInside(settings.UE4SSModsPath, scriptsPath);
  return {
    scriptsPath,
    commandPath: path.join(scriptsPath, "dashboard-command.txt"),
    ackPath: path.join(scriptsPath, "dashboard-command-ack.txt")
  };
}

function parseKeyValueText(text) {
  const data = {};
  const outputs = [];
  const lines = String(text || "").split(/\r?\n/);
  data.header = lines.find((line) => line.trim()) || "";
  for (const line of lines) {
    const match = /^([A-Za-z0-9_]+)=(.*)$/.exec(line.trim());
    if (!match) continue;
    const key = match[1];
    const value = match[2];
    data[key] = value;
    const outputMatch = /^output_(\d+)$/.exec(key);
    if (outputMatch) outputs[Number(outputMatch[1]) - 1] = value;
  }
  data.outputs = outputs.filter((item) => item !== undefined);
  return data;
}

function readBridgeFile(filePath) {
  if (!fs.existsSync(filePath)) return null;
  const stat = fs.statSync(filePath);
  if (stat.size > 65536) return { path: filePath, sizeBytes: stat.size, error: "file too large" };
  const text = fs.readFileSync(filePath, "utf8").replace(/\\r\\n|\\n|\\r/g, "\n");
  return { path: filePath, sizeBytes: stat.size, updated: stat.mtime, ...parseKeyValueText(text) };
}

function normalizeBridgeCommand(settings, input) {
  const profile = bridgeProfileForCommand(settings, input);
  const raw = String(input || "").trim().replace(/\s+/g, " ");
  if (!raw) throw new Error("Choose a bridge command first.");
  let text = raw;
  const prefixPattern = new RegExp(`^${profile.prefix}\\s*`, "i");
  if (new RegExp(`^${profile.prefix}(\\s|$)`, "i").test(text)) text = text.replace(prefixPattern, "");
  const parts = text.split(" ");
  const command = (parts.shift() || "").toLowerCase();
  const args = parts.join(" ").trim();
  if (!profile.safeCommands.has(command)) {
    throw new Error(`Bridge command is not allowlisted: ${command || raw}`);
  }
  if (args && !profile.commandsWithArgs.has(command)) {
    throw new Error(`Arguments are not accepted for ${profile.prefix} ${command}.`);
  }
  if (args.length > 120) throw new Error("Bridge command arguments are too long.");
  if (/[^\w .-]/.test(args)) throw new Error("Bridge command arguments can only use letters, numbers, spaces, dots, dashes, and underscores.");
  return {
    profile,
    command,
    args,
    consoleLine: `${profile.prefix} ${command}${args ? ` ${args}` : ""}`
  };
}

function bridgeCommandEnvelope(id, normalized) {
  return [
    normalized.profile.magic,
    `id=${id}`,
    `created_utc=${new Date().toISOString()}`,
    `source=WindroseModWorkbench`,
    `command=${normalized.command}`,
    `args=${normalized.args}`,
    `console_line=${normalized.consoleLine}`,
    ""
  ].join("\n");
}

function consoleBridgeStatus(settings, profile = preferredBridgeProfile(settings)) {
  const paths = bridgePaths(settings, profile);
  const runtime = runtimeMods(settings.UE4SSModsPath).find((mod) => mod.name === profile.runtimeModName) || null;
  return {
    ok: true,
    profile: profile.id,
    prefix: profile.prefix,
    displayName: profile.displayName,
    scriptsPath: paths.scriptsPath,
    commandPath: paths.commandPath,
    ackPath: paths.ackPath,
    scriptsFolderExists: fs.existsSync(paths.scriptsPath),
    installed: runtime,
    pending: readBridgeFile(paths.commandPath),
    ack: readBridgeFile(paths.ackPath),
    allowedCommands: [...profile.safeCommands].sort().map((command) => `${profile.prefix} ${command}`),
    profiles: Object.values(bridgeProfiles).map((item) => ({
      id: item.id,
      prefix: item.prefix,
      displayName: item.displayName,
      runtimeModName: item.runtimeModName
    }))
  };
}

function queueConsoleBridgeCommand(settings, input) {
  const normalized = normalizeBridgeCommand(settings, input);
  const paths = bridgePaths(settings, normalized.profile);
  if (!fs.existsSync(paths.scriptsPath)) {
    throw new Error(`${normalized.profile.displayName} Scripts folder was not found: ${paths.scriptsPath}`);
  }
  const existing = readBridgeFile(paths.commandPath);
  if (existing) {
    const pending = existing.console_line || `${normalized.profile.prefix} ${existing.command || ""} ${existing.args || ""}`.trim() || existing.id || "a command";
    throw new Error(`A bridge command is still pending (${pending}). Refresh for the latest acknowledgement or clear the pending command first.`);
  }
  const id = `dashboard-${new Date().toISOString().replace(/[-:.TZ]/g, "").slice(0, 14)}-${crypto.randomBytes(3).toString("hex")}`;
  const body = bridgeCommandEnvelope(id, normalized);
  const tmp = path.join(paths.scriptsPath, `.dashboard-command-${process.pid}-${Date.now()}.tmp`);
  assertInside(paths.scriptsPath, tmp);
  assertInside(paths.scriptsPath, paths.commandPath);
  fs.writeFileSync(tmp, body, { encoding: "utf8", flag: "wx" });
  fs.renameSync(tmp, paths.commandPath);
  writeStatus(`Queued ${normalized.profile.displayName} dashboard bridge command '${normalized.consoleLine}' (${id}).`);
  return {
    ...consoleBridgeStatus(settings, normalized.profile),
    queued: {
      id,
      ...normalized,
      profile: normalized.profile.id
    }
  };
}

function clearConsoleBridgeCommand(settings, input = "") {
  const profile = input ? bridgeProfileForCommand(settings, input) : preferredBridgeProfile(settings);
  const paths = bridgePaths(settings, profile);
  assertInside(paths.scriptsPath, paths.commandPath);
  fs.rmSync(paths.commandPath, { force: true });
  writeStatus(`Cleared pending ${profile.displayName} dashboard bridge command.`);
  return consoleBridgeStatus(settings, profile);
}

const mobileCommonBridgeCommands = new Set([
  "help",
  "ping",
  "cockpit",
  "now",
  "next",
  "goals",
  "goal",
  "todo",
  "route",
  "plan",
  "session",
  "mark",
  "handoff",
  "status",
  "config",
  "safe",
  "safety"
]);

const mobileBridgeCommandExtras = {
  ptd: new Set(["research", "currency", "currencies", "coins", "wallet", "targets", "evidence"]),
  whale: new Set(["discover"]),
  alphagoat: new Set(["report"]),
  followtheball: new Set(["target", "targets", "report"]),
  tradenetwork: new Set(["assets", "report", "report-resources", "report-food", "report-animals"])
};

function mobileBridgeCommandsForProfile(profile) {
  const extras = mobileBridgeCommandExtras[profile.id] || new Set();
  return [...profile.safeCommands].filter((command) => mobileCommonBridgeCommands.has(command) || extras.has(command)).sort();
}

function mobileConsoleBridgeStatus(settings, profile = preferredBridgeProfile(settings)) {
  return {
    ...consoleBridgeStatus(settings, profile),
    mobileLimited: true,
    allowedCommands: mobileBridgeCommandsForProfile(profile).map((command) => `${profile.prefix} ${command}`),
    profiles: Object.values(bridgeProfiles).map((item) => ({
      id: item.id,
      prefix: item.prefix,
      displayName: item.displayName,
      runtimeModName: item.runtimeModName,
      allowedCommands: mobileBridgeCommandsForProfile(item).map((command) => `${item.prefix} ${command}`)
    }))
  };
}

function mobileBridgeProfileFromUrl(settings, url) {
  const requested = String(url.searchParams.get("profile") || "").trim();
  return requested ? bridgeProfileByKey(requested) : preferredBridgeProfile(settings);
}

function queueMobileConsoleBridgeCommand(settings, input) {
  const normalized = normalizeBridgeCommand(settings, input);
  const mobileAllowed = new Set(mobileBridgeCommandsForProfile(normalized.profile));
  if (!mobileAllowed.has(normalized.command)) {
    throw new Error(`${normalized.consoleLine} is desktop-only. Use the PC dashboard for live scan, apply, arm/disarm, install, or destructive actions.`);
  }
  return {
    ...queueConsoleBridgeCommand(settings, normalized.consoleLine),
    mobileLimited: true
  };
}

async function handleMobileApi(req, res, url) {
  const settings = readSettings();
  const body = req.method === "POST" ? await readBody(req) : {};
  if (req.method === "GET" && url.pathname === "/api/mobile/info") {
    return json(res, 200, mobileInfo(isLocalRequest(req)));
  }
  if (!requireMobileAuth(req, res, url, body)) return;
  if (req.method === "GET" && url.pathname === "/api/mobile/status") {
    const profile = mobileBridgeProfileFromUrl(settings, url);
    return json(res, 200, {
      ...mobileInfo(false),
      bridge: mobileConsoleBridgeStatus(settings, profile),
      installedMods: runtimeMods(settings.UE4SSModsPath).map((mod) => ({
        name: mod.name,
        enabled: mod.modsTxt === "1" || mod.enabledTxt === "1",
        version: mod.version || ""
      }))
    });
  }
  if (req.method === "GET" && url.pathname === "/api/mobile/console/bridge") {
    return json(res, 200, mobileConsoleBridgeStatus(settings, mobileBridgeProfileFromUrl(settings, url)));
  }
  if (req.method === "POST" && url.pathname === "/api/mobile/console/bridge/queue") {
    return json(res, 200, queueMobileConsoleBridgeCommand(settings, body.command || body.consoleLine || ""));
  }
  if (req.method === "POST" && url.pathname === "/api/mobile/console/bridge/clear") {
    return json(res, 200, {
      ...clearConsoleBridgeCommand(settings, body.command || body.consoleLine || ""),
      mobileLimited: true
    });
  }
  if (req.method === "POST" && url.pathname === "/api/mobile/log/handoff") {
    return json(res, 200, createLogHandoff(settings));
  }
  return json(res, 404, { ok: false, error: `Unknown mobile route: ${url.pathname}` });
}

function assetLibraryStatus(settings) {
  const root = settings.FModelExportsPath;
  const exists = fs.existsSync(root);
  const counts = { json: 0, uasset: 0, other: 0 };
  if (exists) {
    for (const file of walkFiles(root)) {
      const ext = path.extname(file).toLowerCase();
      if (ext === ".json") counts.json += 1;
      else if (ext === ".uasset") counts.uasset += 1;
      else counts.other += 1;
    }
  }
  return {
    exists,
    root,
    researchRoot: settings.AssetResearchRoot,
    counts,
    policy: "Local reference only. Do not redistribute extracted proprietary game assets; save notes and paths unless a project-specific reason requires a private local copy."
  };
}

function assetIndexPath(settings) {
  return path.join(settings.AssetResearchRoot, "asset-index.json");
}

function savedSearchRoot(settings) {
  const folder = path.join(settings.AssetResearchRoot, "saved-searches");
  assertInside(projectDir, folder);
  fs.mkdirSync(folder, { recursive: true });
  return folder;
}

function assetRequestRoot(settings) {
  const folder = path.join(settings.AssetResearchRoot, "requests");
  assertInside(projectDir, folder);
  fs.mkdirSync(folder, { recursive: true });
  return folder;
}

function savedSearchFileName(query, includeContent) {
  const mode = includeContent ? "content" : "path";
  const safe = String(query || "search")
    .trim()
    .replace(/[^A-Za-z0-9_.-]+/g, "_")
    .replace(/^_+|_+$/g, "")
    .slice(0, 80) || "search";
  return `${safe}-${mode}.json`;
}

function safeFileStem(value, fallback = "request") {
  return String(value || fallback)
    .trim()
    .replace(/[^A-Za-z0-9_.-]+/g, "_")
    .replace(/^_+|_+$/g, "")
    .slice(0, 80) || fallback;
}

function tokenizeResearchText(value) {
  const stopWords = new Set([
    "about", "after", "again", "against", "also", "because", "before", "between", "could", "from", "game",
    "gets", "have", "into", "make", "mod", "mods", "need", "needs", "request", "should", "that", "the",
    "their", "there", "these", "this", "tool", "want", "what", "when", "where", "which", "with", "would",
    "everything", "find", "for", "info", "information", "useful"
  ]);
  return [...new Set(String(value || "")
    .split(/[^A-Za-z0-9_./-]+/)
    .map(cleanResearchTerm)
    .filter((term) => term.length >= 3 && !stopWords.has(term.toLowerCase()))
  )];
}

function cleanResearchTerm(value) {
  return String(value || "")
    .trim()
    .replace(/^[^A-Za-z0-9_]+|[^A-Za-z0-9_]+$/g, "");
}

function buildAssetRequestTerms(body) {
  const manual = String(body.terms || "")
    .split(/[\r\n,]+/)
    .map(cleanResearchTerm)
    .filter(Boolean);
  const generated = tokenizeResearchText(`${body.topic || ""} ${body.request || ""}`);
  const terms = [];
  const seen = new Set();
  for (const term of [...manual, ...generated]) {
    const key = term.toLowerCase();
    if (seen.has(key)) continue;
    seen.add(key);
    terms.push(term);
  }
  return terms.slice(0, 24);
}

function resultKey(result) {
  return String(result.fullName || result.relativePath || result.name || "").toLowerCase();
}

function buildAssetMetadataIndex(settings) {
  const root = settings.FModelExportsPath;
  if (!fs.existsSync(root)) throw new Error(`FModel export root was not found: ${root}`);
  const researchRoot = settings.AssetResearchRoot;
  assertInside(projectDir, researchRoot);
  fs.mkdirSync(researchRoot, { recursive: true });

  const files = [];
  const folders = new Map();
  for (const file of walkFiles(root)) {
    let stat;
    try {
      stat = fs.statSync(file);
    } catch {
      continue;
    }
    const relativePath = path.relative(root, file).replace(/\\/g, "/");
    const parts = relativePath.split("/");
    const topFolder = parts[0] || "";
    const secondFolder = parts.length > 1 ? `${parts[0]}/${parts[1]}` : topFolder;
    const ext = path.extname(file).toLowerCase() || "(none)";
    files.push({
      relativePath,
      name: path.basename(file),
      extension: ext,
      length: stat.size,
      lastWriteTime: stat.mtime.toISOString(),
      topFolder,
      secondFolder
    });
    const folderKey = secondFolder || topFolder || "(root)";
    const folder = folders.get(folderKey) || { folder: folderKey, files: 0, bytes: 0, json: 0, uasset: 0, other: 0 };
    folder.files += 1;
    folder.bytes += stat.size;
    if (ext === ".json") folder.json += 1;
    else if (ext === ".uasset") folder.uasset += 1;
    else folder.other += 1;
    folders.set(folderKey, folder);
  }

  files.sort((a, b) => a.relativePath.localeCompare(b.relativePath));
  const summary = {
    generated: new Date().toISOString(),
    root,
    totalFiles: files.length,
    totalBytes: files.reduce((sum, file) => sum + file.length, 0),
    byExtension: summarizeFiles(files, (file) => file.extension),
    byTopFolder: summarizeFiles(files, (file) => "ile.topFolder || f(root)"),
    folders: [...folders.values()].sort((a, b) => b.bytes - a.bytes).slice(0, 200)
  };
  const index = {
    summary,
    files,
    note: "Metadata-only local asset index. It records paths, sizes, timestamps, and extensions without reading JSON bodies."
  };
  const target = assetIndexPath(settings);
  fs.writeFileSync(target, JSON.stringify(index, null, 2), "utf8");
  writeStatus(`Built metadata-only FModel asset index: ${target} (${files.length} files).`);
  return { path: target, summary };
}

function readAssetMetadataIndex(settings) {
  const target = assetIndexPath(settings);
  if (!fs.existsSync(target)) return { path: target, exists: false, summary: null, recentFiles: [] };
  const index = JSON.parse(fs.readFileSync(target, "utf8"));
  const files = Array.isArray(index.files) ? index.files : [];
  const recentFiles = [...files]
    .sort((a, b) => String(b.lastWriteTime).localeCompare(String(a.lastWriteTime)))
    .slice(0, 100);
  return { path: target, exists: true, summary: index.summary, recentFiles };
}

function summarizeFiles(files, keyFn) {
  const map = new Map();
  for (const file of files) {
    const key = keyFn(file);
    const item = map.get(key) || { name: key, files: 0, bytes: 0 };
    item.files += 1;
    item.bytes += file.length;
    map.set(key, item);
  }
  return [...map.values()].sort((a, b) => b.files - a.files);
}

function searchAssetLibrary(settings, options = {}) {
  const root = settings.FModelExportsPath;
  if (!fs.existsSync(root)) throw new Error(`FModel export root was not found: ${root}`);
  const query = String(options.query || "").trim();
  if (!query) throw new Error("Enter an asset name, path, or property search first.");
  const lower = query.toLowerCase();
  const limit = Math.min(Math.max(Number(options.limit) || 150, 1), 500);
  const includeContent = options.includeContent !== false;
  const results = [];

  for (const file of walkFiles(root)) {
    const ext = path.extname(file).toLowerCase();
    if (ext !== ".json" && ext !== ".uasset" && ext !== ".txt" && ext !== ".md") continue;
    const relativePath = path.relative(root, file).replace(/\\/g, "/");
    let matchedIn = relativePath.toLowerCase().includes(lower) ? "path" : "";
    let snippet = "";
    if (!matchedIn && includeContent && (ext === ".json" || ext === ".txt" || ext === ".md")) {
      try {
        const textValue = fs.readFileSync(file, "utf8");
        const index = textValue.toLowerCase().indexOf(lower);
        if (index >= 0) {
          matchedIn = "content";
          snippet = textValue.slice(Math.max(0, index - 120), Math.min(textValue.length, index + 240)).replace(/\s+/g, " ").trim();
        }
      } catch {}
    }
    if (!matchedIn) continue;
    const stat = fs.statSync(file);
    results.push({
      name: path.basename(file),
      relativePath,
      fullName: file,
      extension: ext,
      length: stat.size,
      matchedIn,
      snippet
    });
    if (results.length >= limit) break;
  }
  return { query, root, count: results.length, results };
}

function searchAssetLibraryMultiTerm(settings, terms, options = {}) {
  const root = settings.FModelExportsPath;
  if (!fs.existsSync(root)) throw new Error(`FModel export root was not found: ${root}`);
  const includeContent = options.includeContent !== false;
  const perTermLimit = Math.min(Math.max(Number(options.perTermLimit) || 40, 5), 100);
  const maxResults = Math.min(Math.max(Number(options.maxResults) || 220, 20), 500);
  const termEntries = terms
    .map((term) => ({ term, lower: String(term || "").toLowerCase(), count: 0 }))
    .filter((entry) => entry.lower);
  const assetMap = new Map();
  const allowedExtensions = new Set([".json", ".uasset", ".txt", ".md"]);

  for (const file of walkFiles(root)) {
    if (termEntries.every((entry) => entry.count >= perTermLimit)) break;
    const ext = path.extname(file).toLowerCase();
    if (!allowedExtensions.has(ext)) continue;

    const relativePath = path.relative(root, file).replace(/\\/g, "/");
    const lowerPath = relativePath.toLowerCase();
    const pathMatches = [];
    const contentCandidates = [];

    for (const entry of termEntries) {
      if (entry.count >= perTermLimit) continue;
      if (lowerPath.includes(entry.lower)) {
        pathMatches.push(entry);
      } else if (includeContent && (ext === ".json" || ext === ".txt" || ext === ".md")) {
        contentCandidates.push(entry);
      }
    }

    const contentMatches = [];
    let snippet = "";
    if (contentCandidates.length) {
      try {
        const textValue = fs.readFileSync(file, "utf8");
        const lowerText = textValue.toLowerCase();
        for (const entry of contentCandidates) {
          const index = lowerText.indexOf(entry.lower);
          if (index < 0) continue;
          contentMatches.push(entry);
          if (!snippet) {
            snippet = textValue
              .slice(Math.max(0, index - 120), Math.min(textValue.length, index + 240))
              .replace(/\s+/g, " ")
              .trim();
          }
        }
      } catch {}
    }

    const matches = [...pathMatches, ...contentMatches];
    if (!matches.length) continue;

    const key = file.toLowerCase();
    let item = assetMap.get(key);
    if (!item) {
      const stat = fs.statSync(file);
      item = {
        name: path.basename(file),
        relativePath,
        fullName: file,
        extension: ext,
        length: stat.size,
        matchedIn: pathMatches.length && contentMatches.length ? "path+content" : pathMatches.length ? "path" : "content",
        snippet,
        matchedTerms: []
      };
      assetMap.set(key, item);
    } else if (!item.snippet && snippet) {
      item.snippet = snippet;
      if (item.matchedIn !== "path" && contentMatches.length) item.matchedIn = "content";
      if (item.matchedIn === "path" && contentMatches.length) item.matchedIn = "path+content";
    }

    for (const entry of matches) {
      if (entry.count >= perTermLimit) continue;
      if (!item.matchedTerms.includes(entry.term)) {
        item.matchedTerms.push(entry.term);
        entry.count += 1;
      }
    }
  }

  const score = (item) => {
    const matchScore = item.matchedIn === "path+content" ? 300 : item.matchedIn === "path" ? 240 : 80;
    return matchScore + (item.matchedTerms?.length || 0) * 12;
  };

  return {
    root,
    results: [...assetMap.values()]
      .sort((a, b) => score(b) - score(a) || a.relativePath.localeCompare(b.relativePath))
      .slice(0, maxResults),
    termSummaries: termEntries.map((entry) => ({ term: entry.term, count: entry.count }))
  };
}

function listSavedAssetSearches(settings) {
  const folder = savedSearchRoot(settings);
  const searches = fs.readdirSync(folder, { withFileTypes: true })
    .filter((entry) => entry.isFile() && entry.name.toLowerCase().endsWith(".json"))
    .map((entry) => {
      const fullName = path.join(folder, entry.name);
      let meta = {};
      try {
        const value = JSON.parse(fs.readFileSync(fullName, "utf8"));
        meta = {
          query: value.query || entry.name,
          includeContent: !!value.includeContent,
          count: Number(value.count) || (Array.isArray(value.results) ? value.results.length : 0),
          generated: value.generated || ""
        };
      } catch {
        meta = { query: entry.name, includeContent: false, count: 0, generated: "" };
      }
      const stat = fs.statSync(fullName);
      return { id: entry.name, path: fullName, lastWriteTime: stat.mtime, ...meta };
    })
    .sort((a, b) => new Date(b.lastWriteTime) - new Date(a.lastWriteTime));
  return { path: folder, searches };
}

function saveAssetSearch(settings, body) {
  const query = String(body.query || "").trim();
  if (!query) throw new Error("Run a search before saving results.");
  const results = Array.isArray(body.results) ? body.results : [];
  const includeContent = !!body.includeContent;
  const folder = savedSearchRoot(settings);
  const fileName = savedSearchFileName(query, includeContent);
  const target = path.join(folder, fileName);
  assertInside(folder, target);
  const value = {
    query,
    includeContent,
    count: results.length,
    generated: new Date().toISOString(),
    root: settings.FModelExportsPath,
    results: results.slice(0, 500)
  };
  fs.writeFileSync(target, JSON.stringify(value, null, 2), "utf8");
  writeStatus(`Saved asset search '${query}' to ${target} (${value.count} results).`);
  return { ok: true, id: fileName, path: target, search: value };
}

function loadSavedAssetSearch(settings, id) {
  const folder = savedSearchRoot(settings);
  const target = path.join(folder, path.basename(String(id || "")));
  assertInside(folder, target);
  if (!fs.existsSync(target)) throw new Error(`Saved search was not found: ${id}`);
  const value = JSON.parse(fs.readFileSync(target, "utf8"));
  return { id: path.basename(target), path: target, ...value };
}

function readSavedSearchMatches(settings, terms) {
  const lowerTerms = terms.map((term) => term.toLowerCase());
  const folder = savedSearchRoot(settings);
  const matches = [];
  for (const entry of fs.readdirSync(folder, { withFileTypes: true })) {
    if (!entry.isFile() || !entry.name.toLowerCase().endsWith(".json")) continue;
    const fullName = path.join(folder, entry.name);
    try {
      const value = JSON.parse(fs.readFileSync(fullName, "utf8"));
      const haystack = `${value.query || ""} ${entry.name}`.toLowerCase();
      if (!lowerTerms.some((term) => haystack.includes(term))) continue;
      matches.push({
        id: entry.name,
        path: fullName,
        query: value.query || entry.name,
        includeContent: !!value.includeContent,
        count: Number(value.count) || (Array.isArray(value.results) ? value.results.length : 0),
        generated: value.generated || ""
      });
    } catch {}
    if (matches.length >= 25) break;
  }
  return matches;
}

function searchTextFiles(root, terms, options = {}) {
  if (!fs.existsSync(root)) return [];
  const lowerTerms = terms.map((term) => term.toLowerCase());
  const maxDepth = Number(options.maxDepth) || 5;
  const limit = Number(options.limit) || 60;
  const allowedExtensions = options.allowedExtensions || new Set([".md", ".txt", ".json", ".lua"]);
  const excludedRoots = (options.excludeRoots || []).map((item) => path.resolve(item).toLowerCase());
  const results = [];
  for (const file of walkFilesLimited(root, maxDepth)) {
    const resolvedFile = path.resolve(file).toLowerCase();
    if (excludedRoots.some((excluded) => resolvedFile === excluded || resolvedFile.startsWith(excluded + path.sep))) continue;
    const ext = path.extname(file).toLowerCase();
    if (!allowedExtensions.has(ext)) continue;
    const lowerPath = file.toLowerCase();
    if (lowerPath.includes("\\\\fmodel\\\\") || lowerPath.includes("/fmodel/")) continue;
    let textValue = "";
    try {
      const stat = fs.statSync(file);
      if (stat.size > 600000) continue;
      textValue = fs.readFileSync(file, "utf8");
    } catch {
      continue;
    }
    const haystack = `${file}\n${textValue}`.toLowerCase();
    const matchedTerms = lowerTerms.filter((term) => haystack.includes(term));
    if (!matchedTerms.length) continue;
    const firstTerm = matchedTerms[0];
    const index = haystack.indexOf(firstTerm);
    const snippetSource = index >= 0 && index < textValue.length ? textValue : `${file}\n${textValue}`;
    const snippetIndex = snippetSource.toLowerCase().indexOf(firstTerm);
    const snippet = snippetSource
      .slice(Math.max(0, snippetIndex - 120), Math.min(snippetSource.length, snippetIndex + 280))
      .replace(/\s+/g, " ")
      .trim();
    results.push({
      path: file,
      relativePath: path.relative(projectDir, file).replace(/\\/g, "/"),
      matchedTerms,
      snippet
    });
    if (results.length >= limit) break;
  }
  return results;
}

function readRecentLogEvidence(settings, terms) {
  const logPath = settings.LastLogCopyPath;
  if (!fs.existsSync(logPath)) return { path: logPath, lines: [] };
  const lowerTerms = terms.map((term) => term.toLowerCase());
  const raw = fs.readFileSync(logPath, "utf8");
  const lines = raw
    .replace(/(?=\[\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}\.\d+\])/g, "\\n")
    .split(/\r?\n/)
    .map((line) => line.trim())
    .filter(Boolean);
  const matches = lines.filter((line) => {
    const lower = line.toLowerCase();
    return /error|warn|crash|fatal/.test(lower) || lowerTerms.some((term) => lower.includes(term));
  });
  return { path: logPath, lines: matches.slice(-120) };
}

function inferRelationshipSeeds(results, terms) {
  const seeds = [];
  const seen = new Set();
  for (const result of results) {
    const name = path.basename(result.relativePath || result.name || "", path.extname(result.relativePath || result.name || ""));
    if (!name || seen.has(name.toLowerCase())) continue;
    seen.add(name.toLowerCase());
    const parts = name.split("_").filter(Boolean);
    seeds.push({
      visibleName: terms[0] || "",
      assetPath: result.relativePath,
      assetPrefix: parts.length > 1 ? parts[0] : "",
      baseAssetName: parts.length > 1 ? parts.slice(1).join("_") : name,
      assetClass: result.extension || "",
      evidenceSource: result.matchedIn || "path",
      confidence: "candidate"
    });
    if (seeds.length >= 40) break;
  }
  return seeds;
}

function createAssetResearchRequest(settings, body) {
  const topic = String(body.topic || body.request || "general").trim();
  const request = String(body.request || "").trim();
  if (!topic && !request) throw new Error("Enter a research topic or request first.");
  const terms = buildAssetRequestTerms(body);
  if (!terms.length) throw new Error("Add at least one specific search term, such as Piastre, LootTable, HeadSlot, or WBP_Inventory.");

  const includeContent = body.includeContent !== false;
  const perTermLimit = Math.min(Math.max(Number(body.perTermLimit) || 40, 5), 100);
  const maxResults = Math.min(Math.max(Number(body.maxResults) || 220, 20), 500);
  let assetResults = [];
  let termSummaries = [];
  const errors = [];

  if (!fs.existsSync(settings.FModelExportsPath)) {
    errors.push(`FModel export root was not found: ${settings.FModelExportsPath}`);
  } else {
    try {
      const search = searchAssetLibraryMultiTerm(settings, terms, { includeContent, perTermLimit, maxResults });
      assetResults = search.results.slice(0, maxResults);
      termSummaries = search.termSummaries;
    } catch (error) {
      errors.push(`asset request search: ${error.message}`);
    }
  }

  const savedSearches = readSavedSearchMatches(settings, terms);
  const researchNotes = [
    ...searchTextFiles(path.join(projectDir, "_analysis"), terms, { maxDepth: 3, limit: 40, allowedExtensions: new Set([".md", ".txt", ".json"]), excludeRoots: [settings.AssetResearchRoot] }),
    ...searchTextFiles(path.join(projectDir, "mods"), terms, { maxDepth: 5, limit: 40, allowedExtensions: new Set([".md", ".txt", ".json", ".lua"]) })
  ].slice(0, 80);
  const localReferences = searchTextFiles(settings.AssetResearchRoot, terms, { maxDepth: 4, limit: 50, allowedExtensions: new Set([".md", ".txt"]) });
  const logEvidence = readRecentLogEvidence(settings, terms);
  const relationshipSeeds = inferRelationshipSeeds(assetResults, terms);
  const folder = assetRequestRoot(settings);
  const stamp = new Date().toISOString().replace(/[-:]/g, "").replace(/\..+/, "").replace("T", "-");
  const target = path.join(folder, `${stamp}-${safeFileStem(topic)}.md`);
  assertInside(folder, target);
  const jsonTarget = target.replace(/\.md$/i, ".json");
  assertInside(folder, jsonTarget);

  const assetLines = assetResults.length
    ? assetResults.slice(0, 120).map((item) => {
        const meta = [item.matchedIn, item.extension, item.matchedTerms?.join(", ")].filter(Boolean).join(" | ");
        return `- ${item.relativePath} (${meta})${item.snippet ? `\n  - snippet: ${item.snippet}` : ""}`;
      })
    : ["- No local FModel asset matches found for these terms."];
  const seedLines = relationshipSeeds.length
    ? relationshipSeeds.map((seed) => `- visibleName=${seed.visibleName} | path=${seed.assetPath} | prefix=${seed.assetPrefix || "unknown"} | base=${seed.baseAssetName} | confidence=${seed.confidence}`)
    : ["- No relationship seeds could be inferred yet."];
  const savedSearchLines = savedSearches.length
    ? savedSearches.map((item) => `- ${item.query} | ${item.count} results | ${item.path}`)
    : ["- No saved searches matched these terms."];
  const noteLines = researchNotes.length
    ? researchNotes.slice(0, 60).map((item) => `- ${item.relativePath} | terms=${item.matchedTerms.join(", ")}${item.snippet ? `\n  - ${item.snippet}` : ""}`)
    : ["- No existing tracked notes matched these terms."];
  const referenceLines = localReferences.length
    ? localReferences.slice(0, 40).map((item) => `- ${item.relativePath} | terms=${item.matchedTerms.join(", ")}`)
    : ["- No local asset reference notes matched these terms."];
  const errorLines = errors.length
    ? errors.map((item) => `- ${item}`)
    : ["- No backend search errors were reported."];

  const bodyText = [
    `# Windrose Asset Research Request: ${topic || "general"}`,
    "",
    "Local-only request dossier. It stores paths, snippets, and conclusions for mod research; do not redistribute extracted game content.",
    "",
    "## Request",
    "",
    request || topic,
    "",
    "## Search Terms",
    "",
    ...terms.map((term) => `- ${term}`),
    "",
    "## Static Asset Matches",
    "",
    ...assetLines,
    "",
    "## Relationship Record Seeds",
    "",
    ...seedLines,
    "",
    "## Saved Searches",
    "",
    ...savedSearchLines,
    "",
    "## Existing Notes And Mod Evidence",
    "",
    ...noteLines,
    "",
    "## Local Asset Reference Notes",
    "",
    ...referenceLines,
    "",
    "## Recent Log Evidence",
    "",
    `Log path: ${logEvidence.path}`,
    "",
    "```text",
    ...logEvidence.lines.slice(-80),
    "```",
    "",
    "## Recommended Next Tests",
    "",
    "- If matches are path-only, preview the most relevant JSON exports and attach the confirmed paths.",
    "- If static references point at runtime classes or widgets, run the matching UE4SS scout and use Copy + Prepare Analysis.",
    "- Promote confidence only after a log, in-game test, Companion capture, or mod package proves the relationship.",
    "",
    "## Unknowns",
    "",
    ...errorLines
  ].join("\\n");

  const payload = {
    generated: new Date().toISOString(),
    topic,
    request,
    terms,
    includeContent,
    root: settings.FModelExportsPath,
    resultCount: assetResults.length,
    termSummaries,
    assetResults,
    relationshipSeeds,
    savedSearches,
    researchNotes,
    localReferences,
    logEvidence,
    errors,
    markdownPath: target
  };
  fs.writeFileSync(target, bodyText, "utf8");
  fs.writeFileSync(jsonTarget, JSON.stringify(payload, null, 2), "utf8");
  writeStatus(`Created asset research request '${topic}' at ${target} (${assetResults.length} asset match(es)).`);
  return { ok: true, path: target, jsonPath: jsonTarget, markdown: bodyText, ...payload };
}

function readAssetFile(settings, filePath) {
  const root = settings.FModelExportsPath;
  const target = path.resolve(filePath || "");
  assertInside(root, target);
  if (!fs.existsSync(target)) throw new Error(`Asset file was not found: ${target}`);
  const ext = path.extname(target).toLowerCase();
  if (![".json", ".txt", ".md"].includes(ext)) {
    throw new Error("Only readable JSON, TXT, and MD asset exports can be previewed in the dashboard.");
  }
  const maxBytes = 300000;
  const raw = fs.readFileSync(target);
  const truncated = raw.length > maxBytes;
  const textValue = raw.slice(0, maxBytes).toString("utf8");
  return {
    path: target,
    relativePath: path.relative(root, target).replace(/\\/g, "/"),
    bytes: raw.length,
    truncated,
    text: textValue
  };
}

function attachAssetReference(settings, filePath, topic) {
  const root = settings.FModelExportsPath;
  const target = path.resolve(filePath || "");
  assertInside(root, target);
  if (!fs.existsSync(target)) throw new Error(`Asset file was not found: ${target}`);
  const safeTopic = String(topic || "general").replace(/[^A-Za-z0-9_.-]+/g, "_").replace(/^_+|_+$/g, "") || "general";
  const folder = path.join(settings.AssetResearchRoot, safeTopic);
  assertInside(projectDir, folder);
  fs.mkdirSync(folder, { recursive: true });
  const notePath = path.join(folder, "asset-references.md");
  const relativePath = path.relative(root, target).replace(/\\/g, "/");
  const line = `- ${new Date().toISOString()} | ${relativePath} | ${target}`;
  const header = [
    `# Windrose Asset References: ${safeTopic}`,
    "",
    "Local-only research notes. These references point at local FModel exports and should not be treated as redistributable game content.",
    "",
    "## References",
    ""
  ].join("\\n");
  if (!fs.existsSync(notePath)) fs.writeFileSync(notePath, header, "utf8");
  fs.appendFileSync(notePath, `${line}\n`, "utf8");
  writeStatus(`Attached local asset reference for '${relativePath}' to ${notePath}`);
  return { path: notePath, relativePath, topic: safeTopic };
}

function runGit(args, options = {}) {
  const result = childProcess.spawnSync("git", ["-C", projectDir, ...args], {
    cwd: projectDir,
    encoding: "utf8",
    windowsHide: true,
    maxBuffer: 1024 * 1024 * 8
  });
  if (result.error) {
    throw new Error(`Git is not available: ${result.error.message}`);
  }
  const ok = result.status === 0;
  if (!ok && !options.allowFailure) {
    const detail = (result.stderr || result.stdout || "").trim();
    throw new Error(detail || `Git command failed: git ${args.join(" ")}`);
  }
  return {
    ok,
    status: result.status,
    stdout: result.stdout || "",
    stderr: result.stderr || ""
  };
}

function gitVersion() {
  const result = childProcess.spawnSync("git", ["--version"], {
    cwd: projectDir,
    encoding: "utf8",
    windowsHide: true
  });
  if (result.error) return { available: false, error: result.error.message };
  return {
    available: result.status === 0,
    version: (result.stdout || "").trim(),
    error: result.status === 0 ? "" : (result.stderr || result.stdout || "").trim()
  };
}

function gitRepoInfo() {
  const version = gitVersion();
  if (!version.available) return { ok: true, git: version, isRepo: false, projectDir };
  const root = runGit(["rev-parse", "--show-toplevel"], { allowFailure: true });
  if (!root.ok) return { ok: true, git: version, isRepo: false, projectDir };
  const repoRoot = root.stdout.trim();
  return {
    ok: true,
    git: version,
    isRepo: true,
    projectDir,
    repoRoot,
    repoMatchesProject: path.resolve(repoRoot).toLowerCase() === path.resolve(projectDir).toLowerCase()
  };
}

function parseGitStatusLine(line) {
  if (!line) return null;
  const x = line[0] || " ";
  const y = line[1] || " ";
  const file = line.slice(3).trim();
  return {
    code: `${x}${y}`,
    index: x,
    worktree: y,
    path: file,
    staged: x !== " " && x !== "?",
    unstaged: y !== " ",
    untracked: x === "?" && y === "?",
    renamed: x === "R" || y === "R"
  };
}

function parseGitRemotes(text) {
  const remotes = new Map();
  for (const line of String(text || "").split(/\r?\n/)) {
    const match = /^(\S+)\s+(\S+)\s+\((fetch|push)\)$/.exec(line.trim());
    if (!match) continue;
    const [, name, url, type] = match;
    const item = remotes.get(name) || { name, fetchUrl: "", pushUrl: "" };
    if (type === "fetch") item.fetchUrl = url;
    if (type === "push") item.pushUrl = url;
    remotes.set(name, item);
  }
  return [...remotes.values()];
}

function stagedGitPaths() {
  const out = runGit(["diff", "--cached", "--name-only"], { allowFailure: true });
  if (!out.ok) return [];
  return out.stdout.split(/\r?\n/).map((line) => line.trim()).filter(Boolean);
}

function gitPathSafetyReason(relativePath) {
  const relative = String(relativePath || "").replace(/\\/g, "/");
  const lower = relative.toLowerCase();
  const ext = path.extname(lower);
  const blockedExts = new Set([
    ".7z", ".zip", ".rar", ".pak", ".ucas", ".utoc", ".uasset", ".uexp",
    ".ubulk", ".dmp", ".exe", ".dll", ".pdb", ".log", ".tmp", ".bak",
    ".png", ".jpg", ".jpeg", ".bmp", ".webp"
  ]);
  if (blockedExts.has(ext)) return "local-only or generated file type";
  if (/(^|\/)settings\.json$/i.test(relative)) return "machine-specific settings file";
  if (/(^|\/)dist(\/|$)/i.test(relative)) return "generated package output";
  if (/^windrosemodworkbench\/(backups|packagecache)(\/|$)/i.test(relative)) return "Workbench generated backup/cache";
  if (/^windrosemodworkbench\/dashboard\/.*\.log$/i.test(relative)) return "dashboard runtime log";
  if (/^_analysis\/windroseassetlibrary(\/|$)/i.test(relative)) return "local asset-library research output";
  if (/^_analysis\/windrosecompanion(\/|$)/i.test(relative)) return "local companion capture output";
  if (/^_analysis\/uploaded-mods(\/|$)/i.test(relative)) return "uploaded/local package material";
  if (/^_analysis\/windrosemodworkbench\/sessions(\/|$)/i.test(relative)) return "generated install/test session output";
  if (lower === "ue4ss.log") return "copied game log";
  return "";
}

function gitSafetyReport(paths = stagedGitPaths()) {
  const blocked = [];
  const warnings = [];
  for (const file of paths) {
    const reason = gitPathSafetyReason(file);
    if (reason) blocked.push({ path: file, reason });
  }
  if (!paths.length) warnings.push("No staged files.");
  return { ok: blocked.length === 0, checked: paths.length, blocked, warnings };
}

function unstageGitPaths(paths) {
  const unique = [...new Set((paths || []).filter(Boolean))];
  if (!unique.length) return;
  const reset = runGit(["reset", "-q", "--", ...unique], { allowFailure: true });
  if (reset.ok) return;
  runGit(["rm", "--cached", "-r", "--", ...unique], { allowFailure: true });
}

function projectRelativePath(inputPath) {
  const raw = String(inputPath || "").trim();
  if (!raw) throw new Error("Choose a path first.");
  const resolved = path.resolve(path.isAbsolute(raw) ? raw : path.join(projectDir, raw));
  assertInside(projectDir, resolved);
  return path.relative(projectDir, resolved).replace(/\\/g, "/");
}

function selectedModRelativePath(settings, inputPath) {
  const modPath = String(inputPath || settings.SelectedRuntimeModPath || "").trim();
  if (!modPath) throw new Error("Choose a mod folder first.");
  const resolved = path.resolve(path.isAbsolute(modPath) ? modPath : path.join(projectDir, modPath));
  const modsRoot = path.join(projectDir, "mods");
  assertInside(modsRoot, resolved);
  if (!fs.existsSync(resolved) || !fs.statSync(resolved).isDirectory()) throw new Error(`Mod folder was not found: ${resolved}`);
  return path.relative(projectDir, resolved).replace(/\\/g, "/");
}

function gitStatus() {
  const info = gitRepoInfo();
  if (!info.isRepo) {
    return {
      ...info,
      branch: "",
      head: "",
      remotes: [],
      entries: [],
      staged: [],
      safety: gitSafetyReport([]),
      counts: { staged: 0, unstaged: 0, untracked: 0, total: 0 }
    };
  }
  const branch = runGit(["branch", "--show-current"], { allowFailure: true }).stdout.trim();
  const head = runGit(["rev-parse", "--short", "HEAD"], { allowFailure: true });
  const statusText = runGit(["status", "--porcelain=v1", "-uall"], { allowFailure: true }).stdout;
  const entries = statusText.split(/\r?\n/).map(parseGitStatusLine).filter(Boolean);
  const staged = stagedGitPaths();
  const remotes = parseGitRemotes(runGit(["remote", "-v"], { allowFailure: true }).stdout);
  const configName = runGit(["config", "--get", "user.name"], { allowFailure: true }).stdout.trim();
  const configEmail = runGit(["config", "--get", "user.email"], { allowFailure: true }).stdout.trim();
  const editGuard = workbenchEditGuard();
  return {
    ...info,
    branch: branch || "(detached)",
    head: head.ok ? head.stdout.trim() : "",
    remotes,
    origin: remotes.find((remote) => remote.name === "origin") || null,
    user: { name: configName, email: configEmail, configured: Boolean(configName && configEmail) },
    entries,
    staged,
    safety: gitSafetyReport(staged),
    editGuard,
    counts: {
      staged: staged.length,
      unstaged: entries.filter((entry) => entry.unstaged && !entry.untracked).length,
      untracked: entries.filter((entry) => entry.untracked).length,
      total: entries.length
    }
  };
}

function ensureGitRepo() {
  const info = gitRepoInfo();
  if (!info.isRepo) throw new Error("This workspace is not a Git repo yet. Use Initialize Git first.");
  if (!info.repoMatchesProject) throw new Error(`Git root is not the Mod workbench folder: ${info.repoRoot}`);
}

function initGitRepo(body = {}) {
  const before = gitRepoInfo();
  if (!before.git.available) throw new Error(before.git.error || "Git is not available.");
  if (!before.isRepo) {
    const init = runGit(["init", "-b", "main"], { allowFailure: true });
    if (!init.ok) {
      runGit(["init"]);
      runGit(["branch", "-M", "main"], { allowFailure: true });
    }
    writeStatus("Initialized Git repository for the Mod workbench.");
  }
  const remoteUrl = String(body.remoteUrl || "").trim();
  if (remoteUrl) setGitRemote({ remoteUrl });
  return gitStatus();
}

function setGitRemote(body = {}) {
  ensureGitRepo();
  const remoteUrl = String(body.remoteUrl || "").trim();
  if (!remoteUrl) throw new Error("Enter a GitHub remote URL first.");
  const valid = /^(https:\/\/github\.com\/[A-Za-z0-9_.-]+\/[A-Za-z0-9_.-]+(?:\.git)?|git@github\.com:[A-Za-z0-9_.-]+\/[A-Za-z0-9_.-]+(?:\.git)?)$/.test(remoteUrl);
  if (!valid) throw new Error("Use a GitHub HTTPS or SSH remote URL.");
  const remotes = parseGitRemotes(runGit(["remote", "-v"], { allowFailure: true }).stdout);
  if (remotes.some((remote) => remote.name === "origin")) {
    runGit(["remote", "set-url", "origin", remoteUrl]);
  } else {
    runGit(["remote", "add", "origin", remoteUrl]);
  }
  writeStatus(`Configured Git origin remote: ${remoteUrl}`);
  return gitStatus();
}

function stageGitSnapshot(settings, body = {}) {
  ensureGitRepo();
  const editGuard = assertWorkbenchEditGuardClean();
  const paths = [];
  if (body.modPath || settings.SelectedRuntimeModPath) paths.push(selectedModRelativePath(settings, body.modPath));
  if (body.includeRoot !== false) {
    paths.push(".gitignore", "README.md", "WINDROSE_MOD_WORKBENCH_REWRITE_PLAN.md");
  }
  if (body.includeWorkbench) paths.push("WindroseModWorkbench");
  if (body.includeStandards) paths.push("_analysis");
  if (!paths.length) throw new Error("No Git paths were selected.");
  const unique = [...new Set(paths)].filter((item) => fs.existsSync(path.join(projectDir, item)));
  if (!unique.length) throw new Error("None of the selected Git paths exist.");
  runGit(["add", "-A", "--", ...unique]);
  const safety = gitSafetyReport(stagedGitPaths());
  if (!safety.ok) {
    unstageGitPaths(safety.blocked.map((item) => item.path));
    const blocked = safety.blocked.map((item) => `${item.path} (${item.reason})`).join("; ");
    throw new Error(`Git safety blocked local-only files and unstaged them: ${blocked}`);
  }
  writeStatus(`Staged Git snapshot paths: ${unique.join(", ")}`);
  return { ...gitStatus(), editGuard, stagedPaths: unique };
}

function unstageGitPath(body = {}) {
  ensureGitRepo();
  const relative = projectRelativePath(body.path || "");
  unstageGitPaths([relative]);
  writeStatus(`Unstaged Git path: ${relative}`);
  return gitStatus();
}

function commitGitSnapshot(body = {}) {
  ensureGitRepo();
  const editGuard = assertWorkbenchEditGuardClean();
  const message = String(body.message || "").trim().replace(/\s+/g, " ");
  if (message.length < 6) throw new Error("Write a clearer commit message first.");
  if (message.length > 180) throw new Error("Commit message is too long.");
  const staged = stagedGitPaths();
  if (!staged.length) throw new Error("No staged files to commit.");
  const safety = gitSafetyReport(staged);
  if (!safety.ok) {
    const blocked = safety.blocked.map((item) => `${item.path} (${item.reason})`).join("; ");
    throw new Error(`Commit blocked because local-only files are staged: ${blocked}`);
  }
  const userName = runGit(["config", "--get", "user.name"], { allowFailure: true }).stdout.trim();
  const userEmail = runGit(["config", "--get", "user.email"], { allowFailure: true }).stdout.trim();
  if (!userName || !userEmail) throw new Error("Git user.name and user.email are not configured.");
  const result = runGit(["commit", "-m", message]);
  writeStatus(`Created Git commit: ${message}`);
  return { ...gitStatus(), editGuard, commitOutput: (result.stdout || result.stderr || "").trim() };
}

function pushGitSnapshot() {
  ensureGitRepo();
  const status = gitStatus();
  if (!status.origin?.pushUrl && !status.origin?.fetchUrl) throw new Error("No origin remote is configured.");
  const branch = status.branch && status.branch !== "(detached)" ? status.branch : "main";
  const result = runGit(["push", "-u", "origin", branch]);
  writeStatus(`Pushed Git branch '${branch}' to origin.`);
  return { ...gitStatus(), pushOutput: (result.stdout || result.stderr || "").trim() };
}

async function handleApi(req, res, pathname) {
  const settings = readSettings();
  if (req.method === "GET" && pathname === "/api/status") return json(res, 200, { ok: true, app: "Windrose Mod Workbench", projectDir, settings, permissions: permissionStatus(settings) });
  if (req.method === "GET" && pathname === "/api/settings") return json(res, 200, settings);
  if (req.method === "GET" && pathname === "/api/workspace/health") return json(res, 200, workspaceHealth());
  if (req.method === "GET" && pathname === "/api/workbench/edit-guard") return json(res, 200, workbenchEditGuard());
  if (req.method === "GET" && pathname === "/api/git/status") return json(res, 200, gitStatus());
  if (req.method === "POST" && pathname === "/api/git/init") {
    const body = await readBody(req);
    return json(res, 200, initGitRepo(body));
  }
  if (req.method === "POST" && pathname === "/api/git/remote") {
    const body = await readBody(req);
    return json(res, 200, setGitRemote(body));
  }
  if (req.method === "POST" && pathname === "/api/git/stage") {
    const body = await readBody(req);
    return json(res, 200, stageGitSnapshot(settings, body));
  }
  if (req.method === "POST" && pathname === "/api/git/unstage") {
    const body = await readBody(req);
    return json(res, 200, unstageGitPath(body));
  }
  if (req.method === "POST" && pathname === "/api/git/commit") {
    const body = await readBody(req);
    return json(res, 200, commitGitSnapshot(body));
  }
  if (req.method === "POST" && pathname === "/api/git/push") return json(res, 200, pushGitSnapshot());
  if (req.method === "GET" && pathname === "/api/mod/sources") return json(res, 200, { sources: discoverModSources() });
  if (req.method === "POST" && pathname === "/api/settings") {
    const body = await readBody(req);
    saveSettings({ ...settings, ...body });
    writeStatus("Dashboard settings saved.");
    return json(res, 200, { ok: true, settings: readSettings() });
  }
  if (req.method === "POST" && pathname === "/api/log/copy") return json(res, 200, copyLatestGameLog(settings));
  if (req.method === "POST" && pathname === "/api/log/handoff") return json(res, 200, createLogHandoff(settings));
  if (req.method === "GET" && pathname === "/api/log/project") {
    return json(res, 200, { path: settings.LastLogCopyPath, text: fs.existsSync(settings.LastLogCopyPath) ? fs.readFileSync(settings.LastLogCopyPath, "utf8") : "" });
  }
  if (req.method === "GET" && pathname === "/api/console/bridge") return json(res, 200, consoleBridgeStatus(settings));
  if (req.method === "POST" && pathname === "/api/console/bridge/queue") {
    const body = await readBody(req);
    return json(res, 200, queueConsoleBridgeCommand(settings, body.command || body.consoleLine || ""));
  }
  if (req.method === "POST" && pathname === "/api/console/bridge/clear") {
    const body = await readBody(req);
    return json(res, 200, clearConsoleBridgeCommand(settings, body.command || body.consoleLine || ""));
  }
  if (req.method === "GET" && pathname === "/api/status-log") {
    return json(res, 200, { path: statusLogPath, text: fs.existsSync(statusLogPath) ? fs.readFileSync(statusLogPath, "utf8") : "" });
  }
  if (req.method === "GET" && pathname === "/api/assets/status") return json(res, 200, assetLibraryStatus(settings));
  if (req.method === "GET" && pathname === "/api/assets/index") return json(res, 200, readAssetMetadataIndex(settings));
  if (req.method === "POST" && pathname === "/api/assets/index") return json(res, 200, buildAssetMetadataIndex(settings));
  if (req.method === "GET" && pathname === "/api/assets/searches") return json(res, 200, listSavedAssetSearches(settings));
  if (req.method === "POST" && pathname === "/api/assets/searches/save") {
    const body = await readBody(req);
    return json(res, 200, saveAssetSearch(settings, body));
  }
  if (req.method === "POST" && pathname === "/api/assets/searches/load") {
    const body = await readBody(req);
    return json(res, 200, loadSavedAssetSearch(settings, body.id));
  }
  if (req.method === "POST" && pathname === "/api/assets/search") {
    const body = await readBody(req);
    return json(res, 200, searchAssetLibrary(settings, body));
  }
  if (req.method === "POST" && pathname === "/api/assets/request") {
    const body = await readBody(req);
    return json(res, 200, createAssetResearchRequest(settings, body));
  }
  if (req.method === "POST" && pathname === "/api/assets/read") {
    const body = await readBody(req);
    return json(res, 200, readAssetFile(settings, body.path));
  }
  if (req.method === "POST" && pathname === "/api/assets/attach") {
    const body = await readBody(req);
    return json(res, 200, attachAssetReference(settings, body.path, body.topic));
  }
  if (req.method === "GET" && pathname === "/api/runtime/installed") return json(res, 200, { mods: runtimeMods(settings.UE4SSModsPath) });
  if (req.method === "POST" && pathname === "/api/runtime/disable") {
    const body = await readBody(req);
    setRuntimeModEnabled(settings.UE4SSModsPath, body.name, false);
    writeStatus(`Dashboard disabled runtime mod '${body.name}'.`);
    return json(res, 200, { ok: true, mods: runtimeMods(settings.UE4SSModsPath) });
  }
  if (req.method === "POST" && pathname === "/api/runtime/uninstall") {
    const body = await readBody(req);
    const removed = uninstallRuntimeMod(settings.UE4SSModsPath, body.name);
    writeStatus(`Dashboard uninstalled runtime mod '${body.name}'.`);
    return json(res, 200, { ok: true, removed, mods: runtimeMods(settings.UE4SSModsPath) });
  }
  if (req.method === "GET" && pathname === "/api/paks") return json(res, 200, { paks: installedPaks(settings.PaksModsPath) });
  if (req.method === "POST" && pathname === "/api/paks/uninstall") {
    const body = await readBody(req);
    const removed = uninstallPakFamily(settings.PaksModsPath, body.family);
    writeStatus(`Dashboard uninstalled pak family '${body.family}'. Removed ${removed.length} file(s).`);
    return json(res, 200, { ok: true, removed, paks: installedPaks(settings.PaksModsPath) });
  }
  if (req.method === "POST" && pathname === "/api/mod/inspect") {
    const body = await readBody(req);
    const details = inspectPackage(body.path);
    saveSettings({ ...settings, SelectedRuntimeModPath: body.path });
    return json(res, 200, details);
  }
  if (req.method === "POST" && pathname === "/api/mod/preview") {
    const body = await readBody(req);
    return json(res, 200, previewInstall(body.path, settings));
  }
  if (req.method === "POST" && pathname === "/api/mod/install") {
    const body = await readBody(req);
    const preview = previewInstall(body.path, settings);
    const details = preview.details;
    if (!preview.canInstall) throw new Error("Install blocked by package health errors. Inspect the health check before installing.");
    const backup = body.backup === false ? null : createBackup(preview.backups, details.name);
    if (details.manifestSource === "package") {
      const installed = installManifestPackage(details, settings);
      const sessionPath = createInstallSession(settings, details, installed);
      writeStatus(`Dashboard installed manifest package '${details.manifest.id || details.name}'. Copied ${installed.copied.length} file(s). Enabled ${installed.enabledRuntimeMods.length} runtime mod(s).${backup ? ` Backup=${backup.path}` : ""}`);
      return json(res, 200, { ok: true, kind: details.kind, installed, copied: installed.copied, enabledRuntimeMods: installed.enabledRuntimeMods, backup, sessionPath, mods: runtimeMods(settings.UE4SSModsPath), paks: installedPaks(settings.PaksModsPath) });
    }
    if (details.kind === "UE4SS runtime mod" || details.kind === "ue4ss-lua" || details.kind === "ue4ss-cpp") {
      const installed = installRuntimeMod(details.root, settings.UE4SSModsPath);
      const sessionPath = createInstallSession(settings, details, { installed: [installed], copied: [{ role: "runtime-folder", to: installed.targetPath, sizeBytes: 0, sha256: "" }] });
      writeStatus(`Dashboard installed runtime mod '${installed.name}'. Source=${installed.sourceVersion}; installed=${installed.installedVersion}; path=${installed.targetPath}${backup ? `; backup=${backup.path}` : ""}`);
      return json(res, 200, { ok: true, kind: details.kind, installed, backup, sessionPath, mods: runtimeMods(settings.UE4SSModsPath) });
    }
    if (details.kind === "Pak mod package" || details.kind === "pak-override" || details.kind === "pak-iostore") {
      const copied = installPakPackage(details.root, settings.PaksModsPath);
      const sessionPath = createInstallSession(settings, details, { copied: copied.map((item) => ({ role: "pak", to: item.path, sizeBytes: item.length, sha256: sha256File(item.path) })) });
      writeStatus(`Dashboard installed pak package '${details.name}'. Copied ${copied.length} file(s).${backup ? ` Backup=${backup.path}` : ""}`);
      return json(res, 200, { ok: true, kind: details.kind, copied, backup, sessionPath, paks: installedPaks(settings.PaksModsPath) });
    }
    throw new Error(`Package does not look installable: ${details.kind}`);
  }
  return json(res, 404, { ok: false, error: `Unknown API route: ${pathname}` });
}

function serveStatic(res, pathname) {
  const relative = decodeURIComponent(pathname === "/" ? "index.html" : pathname.replace(/^\/+/, ""));
  const candidate = path.resolve(webDir, relative);
  assertInside(webDir, candidate);
  if (!fs.existsSync(candidate) || !fs.statSync(candidate).isFile()) return text(res, 404, "Not found");
  const body = fs.readFileSync(candidate);
  res.writeHead(200, {
    "Content-Type": contentType(candidate),
    "Content-Length": body.length,
    "Cache-Control": "no-store"
  });
  res.end(body);
}

function contentType(file) {
  const ext = path.extname(file).toLowerCase();
  return {
    ".html": "text/html; charset=utf-8",
    ".css": "text/css; charset=utf-8",
    ".js": "application/javascript; charset=utf-8",
    ".json": "application/json; charset=utf-8",
    ".png": "image/png",
    ".jpg": "image/jpeg",
    ".webp": "image/webp"
  }[ext] || "text/plain; charset=utf-8";
}

function walkFiles(root) {
  if (!fs.existsSync(root)) return [];
  const out = [];
  for (const entry of fs.readdirSync(root, { withFileTypes: true })) {
    const full = path.join(root, entry.name);
    if (entry.isDirectory()) out.push(...walkFiles(full));
    if (entry.isFile()) out.push(full);
  }
  return out;
}

function walkFilesLimited(root, maxDepth, depth = 0) {
  if (!fs.existsSync(root) || depth > maxDepth) return [];
  const out = [];
  for (const entry of fs.readdirSync(root, { withFileTypes: true })) {
    if (entry.name === ".git" || entry.name === "node_modules" || entry.name === "FModel" || entry.name === "Backup") continue;
    const full = path.join(root, entry.name);
    if (entry.isDirectory()) out.push(...walkFilesLimited(full, maxDepth, depth + 1));
    if (entry.isFile()) out.push(full);
  }
  return out;
}

function walkDirs(root) {
  if (!fs.existsSync(root)) return [];
  const out = [];
  for (const entry of fs.readdirSync(root, { withFileTypes: true })) {
    const full = path.join(root, entry.name);
    if (entry.isDirectory()) {
      out.push(full);
      out.push(...walkDirs(full));
    }
  }
  return out;
}

function copyDirectoryContents(source, target) {
  fs.mkdirSync(target, { recursive: true });
  for (const entry of fs.readdirSync(source, { withFileTypes: true })) {
    const src = path.join(source, entry.name);
    const dest = path.join(target, entry.name);
    try {
      if (entry.isDirectory()) {
        fs.cpSync(src, dest, { recursive: true, force: true });
      } else {
        fs.copyFileSync(src, dest);
      }
    } catch (error) {
      if (error && (error.code === "EPERM" || error.code === "EACCES")) {
        throw new Error(`Windows blocked copying into the game folder. Run Windrose Mod Workbench as administrator, or use the mod's Run-Install-...-Admin.cmd installer. Original error: ${error.message}`);
      }
      throw error;
    }
  }
}

function sha256File(filePath) {
  return crypto.createHash("sha256").update(fs.readFileSync(filePath)).digest("hex");
}

function assertInside(root, candidate) {
  const rootWithSep = path.resolve(root) + path.sep;
  const resolved = path.resolve(candidate);
  if (resolved !== path.resolve(root) && !resolved.startsWith(rootWithSep)) throw new Error(`Refusing path outside allowed root: ${candidate}`);
}

function escapeRegExp(value) {
  return String(value).replace(/[.*+?^${}()|[\]\\]/g, "\\\\$&");
}

function psQuote(value) {
  return `'${String(value).replace(/'/g, "''")}'`;
}

const server = http.createServer(async (req, res) => {
  try {
    const url = new URL(req.url, `http://${req.headers.host || `${BIND}:${PORT}`}`);
    const remoteIsLocal = isLocalRequest(req);
    if (lanAccessEnabled() && !remoteIsLocal) {
      if (url.pathname === "/") return serveStatic(res, "/mobile.html");
      if (isMobileStaticPath(url.pathname)) return serveStatic(res, url.pathname === "/mobile" ? "/mobile.html" : url.pathname);
      if (url.pathname.startsWith("/api/mobile/")) {
        await handleMobileApi(req, res, url);
        return;
      }
      return json(res, 403, {
        ok: false,
        error: "This LAN connection can only use the paired mobile Workbench surface. Open /mobile.html on your phone."
      });
    }
    if (url.pathname.startsWith("/api/mobile/")) {
      await handleMobileApi(req, res, url);
    } else if (url.pathname.startsWith("/api/")) {
      await handleApi(req, res, url.pathname);
    } else {
      serveStatic(res, url.pathname === "/mobile" ? "/mobile.html" : url.pathname);
    }
  } catch (error) {
    writeStatus(`Dashboard error: ${error.message}`);
    json(res, 500, { ok: false, error: error.message });
  }
});

server.listen(PORT, BIND, () => {
  const info = mobileInfo(true);
  writeStatus(`Dashboard started at http://${BIND}:${PORT}/ mode=${info.mode}`);
  console.log(`Windrose Mod Workbench dashboard running at http://${BIND}:${PORT}/`);
  if (lanAccessEnabled()) {
    console.log(`Mobile Workbench URLs: ${info.mobileUrls.join(", ") || "no LAN address found"}`);
    console.log(`Mobile pairing PIN: ${MOBILE_PIN}`);
  }
});

server.on("error", (error) => {
  fs.appendFileSync(fatalLogPath, `${new Date().toISOString()} server error ${error.stack || error.message}\n`, "utf8");
  process.exit(1);
});
