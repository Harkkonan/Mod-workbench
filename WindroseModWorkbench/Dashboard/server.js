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
const JSON_BODY_LIMIT_BYTES = 2 * 1024 * 1024;
const MOBILE_JSON_BODY_LIMIT_BYTES = 16 * 1024;
const ALLOW_SERVER_RISK_BRIDGE_COMMANDS = process.env.WINDROSE_ALLOW_SERVER_RISK_BRIDGE === "1";

const dashboardDir = __dirname;
const rootDir = path.dirname(dashboardDir);
const projectDir = path.dirname(rootDir);
const archivedOneDriveWorkspaceDir = path.join(os.homedir(), "OneDrive", "Documents", "Mod workbench");
const webDir = path.join(dashboardDir, "web");
const settingsPath = path.join(rootDir, "settings.json");
const statusLogPath = path.join(rootDir, "status.log");
const packageCacheRoot = path.join(rootDir, "PackageCache");
const backupRoot = path.join(rootDir, "Backups");
const defaultLogCopyPath = path.join(projectDir, "UE4SS.log");
const fatalLogPath = path.join(rootDir, "dashboard-node-fatal.log");
const { runCurrentTruthDrift } = require(path.join(rootDir, "Tools", "current-truth-drift-check.js"));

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
    AssetResearchRoot: path.join(projectDir, "_analysis\\\\WindroseAssetLibrary"),
    CharacterEditorAgentRoot: path.join(os.homedir(), "OneDrive", "Documents", "Agent edit")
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

function bodyTooLargeError(maxBytes) {
  const error = new Error(`Request body is too large. Limit is ${maxBytes} bytes.`);
  error.statusCode = 413;
  return error;
}

function readBody(req, maxBytes = JSON_BODY_LIMIT_BYTES) {
  return new Promise((resolve, reject) => {
    const chunks = [];
    let total = 0;
    let failed = false;
    const declaredLength = Number(req.headers["content-length"] || 0);
    if (declaredLength > maxBytes) {
      reject(bodyTooLargeError(maxBytes));
      return;
    }
    req.on("data", (chunk) => {
      if (failed) return;
      total += chunk.length;
      if (total > maxBytes) {
        failed = true;
        reject(bodyTooLargeError(maxBytes));
        req.destroy();
        return;
      }
      chunks.push(chunk);
    });
    req.on("end", () => {
      if (failed) return;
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
    allowedSurface: "Mobile page plus paired bridge/status endpoints only. Mobile commands are limited to read-only and explicitly mobile-safe scout tiers; full dashboard APIs stay local to this PC."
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
  return [...state.values()]
    .map((mod) => {
      const modsTxt = mod.modsTxt || "";
      const enabledTxt = mod.enabledTxt || "";
      const enabled = runtimeModIsEnabled(mod);
      const explicitlyDisabled = modsTxt === "0" || enabledTxt === "0";
      const mixed = Boolean(modsTxt && enabledTxt && modsTxt !== enabledTxt);
      return {
        ...mod,
        enabled,
        explicitlyDisabled,
        mixed,
        status: mixed ? (enabled ? "enabled-mixed" : "disabled-mixed")
          : enabled ? "enabled"
            : explicitlyDisabled ? "disabled"
              : "unlisted",
        modsTxt: modsTxt || "",
        enabledTxt: enabledTxt || "",
        listFlags: {
          modsTxt: modsTxt || "missing",
          enabledTxt: enabledTxt || "missing"
        }
      };
    })
    .sort((a, b) => a.name.localeCompare(b.name));
}

function runtimeModsSummary(mods) {
  const summary = {
    total: mods.length,
    enabled: 0,
    disabled: 0,
    unlisted: 0,
    mixed: 0,
    missingFolder: 0,
    restartNote: "Restart Windrose after changing runtime mod flags; UE4SS reads the mod list during startup."
  };
  for (const mod of mods) {
    if (mod.enabled) summary.enabled += 1;
    else if (mod.explicitlyDisabled) summary.disabled += 1;
    else summary.unlisted += 1;
    if (mod.mixed) summary.mixed += 1;
    if (!mod.folderExists) summary.missingFolder += 1;
  }
  return summary;
}

function supportedArchiveExt(filePath) {
  const ext = path.extname(String(filePath || "")).toLowerCase();
  return ext === ".zip" || ext === ".7z";
}

function archiveCacheTarget(archivePath) {
  const safeName = path.basename(archivePath, path.extname(archivePath)).replace(/[^A-Za-z0-9_.-]+/g, "_");
  return path.join(packageCacheRoot, safeName);
}

function expandArchiveToCache(archivePath) {
  if (!fs.existsSync(archivePath)) throw new Error(`Archive not found: ${archivePath}`);
  fs.mkdirSync(packageCacheRoot, { recursive: true });
  const target = archiveCacheTarget(archivePath);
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
  const resolvedInput = path.resolve(inputPath.trim());
  assertNotArchivedWorkspaceSource(resolvedInput);
  if (!fs.existsSync(resolvedInput)) throw new Error(`Mod source not found: ${resolvedInput}`);
  let root = resolvedInput;
  let archiveRoot = "";
  if (!fs.statSync(root).isDirectory()) {
    root = expandArchiveToCache(root);
    archiveRoot = root;
  }
  assertNotArchivedWorkspaceSource(root);
  if (archiveRoot) {
    const entries = fs.readdirSync(archiveRoot, { withFileTypes: true });
    const dirs = entries.filter((entry) => entry.isDirectory()).map((entry) => path.join(archiveRoot, entry.name));
    if (dirs.length === 1 && looksLikePackage(dirs[0])) return dirs[0];
  }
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
  const sourceTrust = communitySourceTrustRecord(manifestInfo.manifest || {});
  const entryBehavior = communityEntryBehaviorRecord(manifestInfo.manifest || {});
  const lifecycle = manifestLifecycleInfo(manifestInfo.manifest || {});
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
    sourceTrust,
    entryBehavior,
    lifecycle,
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

function manifestLifecycleInfo(manifest = {}) {
  const rawStatus = String(manifest.lifecycleStatus || manifest.workbenchStatus || manifest.lifecycle?.status || "").trim().toLowerCase();
  const explicitRetired = ["retired", "historical", "historical-only", "superseded", "merged"].includes(rawStatus)
    || manifest.retired === true
    || manifest.isRetired === true
    || Boolean(manifest.supersededBy);
  const statusText = [
    manifest.retiredReason,
    manifest.summary,
    manifest.workbenchBuild,
    manifest.variants?.currentStatus,
    manifest.variants?.installGuidance
  ].filter(Boolean).join(" ");
  const textRetired = /\b(historical evidence only|historical standalone|superseded by|merged into|not current install guidance|do not install this standalone)\b/i.test(statusText);
  const retired = explicitRetired || textRetired;
  const supersededBy = String(manifest.supersededBy || manifest.lifecycle?.supersededBy || "").trim();
  const reason = String(manifest.retiredReason || manifest.lifecycle?.reason || manifest.variants?.currentStatus || "").trim();
  return {
    status: retired ? "retired" : rawStatus || "current",
    retired,
    supersededBy,
    reason
  };
}

function manifestIsRetiredRoute(manifest = {}) {
  return manifestLifecycleInfo(manifest).retired;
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
  const lifecycle = manifestLifecycleInfo(manifest);
  if (lifecycle.retired) add("error", `Manifest lifecycle is retired/historical${lifecycle.supersededBy ? `; use ${lifecycle.supersededBy} instead` : ""}.`);
  for (const warning of communityPolicyWarnings(manifest)) add(warning.level, warning.message);

  const runtimeSafetyRecords = runtimeSafetyPromiseRecords(manifest);
  const manifestLooksRuntime = /ue4ss|runtime|hybrid/i.test(String(manifest.modType || manifest.summary || "")) || collectBridgeSourceObjects(manifest).length;
  if (manifestLooksRuntime && !runtimeSafetyRecords.length) {
    add("warning", "Runtime-shaped manifests should declare an explicit runtimeSafety block with safe-mode, startup-mutation, cap, guard, marker, kill-switch, and retired-scan promises.");
  }
  for (const record of runtimeSafetyRecords) {
    const safeModeDefault = runtimeSafetyBoolean([record], ["safeModeDefault", "safeMode"]);
    const startupMutation = runtimeSafetyBoolean([record], ["startupMutation", "startupWrites", "applyOnStartup"]);
    const broadDiscoveryDefault = runtimeSafetyBoolean([record], ["broadDiscoveryDefault", "broadScansDefault", "deepDiscoveryDefault"]);
    const mobileMutationAllowed = runtimeSafetyBoolean([record], ["mobileMutationAllowed", "mobileLanMutationCommandsAllowed"]);
    const killSwitch = runtimeSafetyKillSwitch([record]);
    if (safeModeDefault === false) add("warning", `${record.scope} runtimeSafety.safeModeDefault is false. First boot should stay conservative.`);
    if (startupMutation === true) add("warning", `${record.scope} runtimeSafety.startupMutation is true. Release-shaped runtime tools should boot report-only/manual.`);
    if (broadDiscoveryDefault === true) add("warning", `${record.scope} runtimeSafety broad discovery is enabled by default.`);
    if (mobileMutationAllowed === true) add("error", `${record.scope} runtimeSafety allows mobile/LAN mutation. Mobile access must stay read-only or bounded scout only.`);
    if (killSwitch && String(killSwitch).toUpperCase() === `F${12}`) add("error", `${record.scope} runtimeSafety killSwitch uses F12; F12 is reserved for Steam screenshots.`);
  }

  const bridgeSources = collectBridgeSourceObjects(manifest);
  for (const source of bridgeSources) {
    const hasCommandList = [
      source?.bridgeCommands,
      source?.labBridgeCommands,
      source?.testCommands,
      source?.mobileSafeCommands,
      source?.mobileSafeBridgeCommands,
      source?.desktopOnlyCommands,
      source?.desktopOnlyBridgeCommands
    ].some(Boolean);
    if (!hasCommandList) continue;
    const hasAccessPolicy = [
      source?.commandAccess,
      source?.bridgeCommandAccess,
      source?.dashboardBridge?.commandAccess,
      source?.dashboardBridge?.bridgeCommandAccess,
      manifest?.variants?.commandAccess,
      manifest?.variants?.bridgeCommandAccess
    ].some(Boolean);
    const profile = bridgeProfileFromManifestSource({ manifest, manifestPath: manifestInfo.path, modRoot: root }, source);
    if (!profile) continue;
    const risky = [...profile.safeCommands].filter((command) => bridgeAccessAtLeast(inferredBridgeCommandAccess(command, profile), "mutating-lab"));
    const mobileRisky = [...profile.mobileSafeCommands].filter((command) => bridgeAccessAtLeast(inferredBridgeCommandAccess(command, profile), "mutating-lab"));
    if (!hasAccessPolicy && manifest.releaseChannel !== "lab") {
      add("warning", `${profile.prefix} bridge commands should declare commandAccess/bridgeCommandAccess tiers before sharing.`);
    }
    if (mobileRisky.length) {
      add("error", `${profile.prefix} mobile-safe bridge list includes mutating/server-risk commands: ${mobileRisky.slice(0, 8).join(", ")}.`);
    }
    if (manifest.releaseChannel === "stable" && risky.length) {
      add("error", `Stable release exposes mutating/server-risk bridge commands: ${risky.slice(0, 8).map((command) => `${profile.prefix} ${command}`).join(", ")}.`);
    } else if (manifest.releaseChannel === "scout" && risky.length) {
      add("warning", `Scout release exposes lab-only bridge commands; keep them desktop-only or move the package to lab: ${risky.slice(0, 8).map((command) => `${profile.prefix} ${command}`).join(", ")}.`);
    }
  }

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
      add("error", `Size mismatch for ${entry.relativePath}: manifest=${entry.sizeBytes}, actual=${stat.size}.`);
    }
    if (entry.sha256) {
      const actual = sha256File(source);
      if (String(entry.sha256).toLowerCase() !== actual) add("error", `SHA-256 mismatch for ${entry.relativePath}.`);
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

function workspaceModRootForPath(itemPath) {
  const modsRoot = path.join(projectDir, "mods");
  const resolved = path.resolve(itemPath || "");
  if (!isInsideOrSame(modsRoot, resolved)) return "";
  const relative = path.relative(modsRoot, resolved);
  const first = relative.split(path.sep).filter(Boolean)[0];
  return first ? path.join(modsRoot, first) : "";
}

function inspectReleaseSubject(inputPath) {
  const requested = path.resolve(String(inputPath || "").trim());
  const requestedIsArchive = requested
    && fs.existsSync(requested)
    && fs.statSync(requested).isFile()
    && supportedArchiveExt(requested);
  if (requestedIsArchive) {
    const details = inspectPackage(requested);
    return {
      details,
      selectedRoot: requested,
      releaseRoot: details.root,
      selectedNestedSource: false,
      archivePath: requested,
      archiveExtractedRoot: archiveCacheTarget(requested)
    };
  }
  const selectedRoot = resolvePackageRoot(inputPath);
  const owningModRoot = workspaceModRootForPath(selectedRoot);
  if (owningModRoot && fs.existsSync(path.join(owningModRoot, "manifest", "mod.json"))) {
    const details = inspectPackage(owningModRoot);
    return {
      details,
      selectedRoot,
      releaseRoot: details.root,
      selectedNestedSource: path.resolve(selectedRoot).toLowerCase() !== path.resolve(details.root).toLowerCase(),
      archivePath: "",
      archiveExtractedRoot: ""
    };
  }
  const details = inspectPackage(inputPath);
  return { details, selectedRoot: details.root, releaseRoot: details.root, selectedNestedSource: false, archivePath: "", archiveExtractedRoot: "" };
}

function addReleaseGateItem(items, level, category, message, extra = {}) {
  items.push({ level, category, message, ...extra });
}

function releaseGateCategory(id, label, items, emptyMessage) {
  const scoped = items.filter((item) => item.category === id);
  const errors = scoped.filter((item) => item.level === "error").length;
  const warnings = scoped.filter((item) => item.level === "warning").length;
  const status = errors ? "blocked" : warnings ? "caution" : "clear";
  return {
    id,
    label,
    status,
    message: errors || warnings
      ? `${errors} blocker(s), ${warnings} caution(s).`
      : (scoped.find((item) => item.level === "ok")?.message || emptyMessage),
    items: scoped
  };
}

function combineReleaseGate(categories, manifest) {
  const blocked = categories.filter((item) => item.status === "blocked").length;
  const cautions = categories.filter((item) => item.status === "caution").length;
  const channel = String(manifest?.releaseChannel || "").toLowerCase();
  const status = blocked ? "blocked" : cautions ? "caution" : "shareable";
  const channelLabel = channel === "stable" ? "stable" : channel === "scout" ? "scout" : "this channel";
  const label = status === "blocked"
    ? "Do not share yet"
    : status === "caution"
      ? `Review before sharing as ${channelLabel}`
      : `Shareable as ${channelLabel}`;
  const summary = status === "blocked"
    ? `${blocked} release gate area(s) block sharing.`
    : status === "caution"
      ? `${cautions} release gate area(s) need human review before sharing.`
      : "Release channel, documentation, evidence freshness, runtime safety, before-test runtime truth, command risk, community source, conflict, release archive, local-only sweep, package boundary, and manifest checks are clear.";
  return { status, label, summary };
}

function includesAnyText(text, needles) {
  const lower = String(text || "").toLowerCase();
  return needles.some((needle) => lower.includes(String(needle || "").toLowerCase()));
}

function releaseGateReadmeFiles(details) {
  const files = details.readmes || [];
  return {
    readmes: files.filter((file) => /^readme/i.test(file.name)),
    changelogs: files.filter((file) => /^changelog/i.test(file.name)),
    combinedText: files.map((file) => file.text || "").join("\n\n")
  };
}

function releaseGateManifestFileSet(manifest) {
  const set = new Set();
  for (const entry of manifest?.files || []) {
    if (entry?.relativePath) set.add(String(entry.relativePath).replace(/\\/g, "/").toLowerCase());
  }
  return set;
}

function releaseGateResolveEvidencePath(root, value) {
  const raw = String(value || "").trim();
  if (!raw) return "";
  const candidates = [];
  if (path.isAbsolute(raw)) candidates.push(raw);
  candidates.push(path.resolve(root, raw));
  candidates.push(path.resolve(projectDir, raw));
  return candidates.find((candidate) => fs.existsSync(candidate)) || candidates[0] || "";
}

function releaseGateSessionEvidence(root, manifest) {
  const evidence = [];
  for (const session of manifest?.testSessions || []) {
    const summaryPath = releaseGateResolveEvidencePath(root, session.summaryPath || session.path || "");
    const exists = summaryPath ? fs.existsSync(summaryPath) : false;
    const text = exists ? readTextIfExists(summaryPath) : "";
    const proof = exists ? evidenceProofDate(text, summaryPath) : null;
    evidence.push({
      source: "manifest",
      sessionId: session.sessionId || path.basename(summaryPath || ""),
      result: String(session.result || "").trim(),
      summaryPath,
      exists,
      text,
      relativeSummaryPath: summaryPath ? relFromProject(summaryPath) : "",
      evidenceUtc: proof?.proofUtc || "",
      evidenceMs: proof?.proofMs || 0,
      updatedUtc: proof?.updatedUtc || "",
      mtimeMs: proof?.mtimeMs || 0,
      sha256: proof?.sha256 || ""
    });
  }
  const sessionsRoot = path.join(root, "sessions");
  if (fs.existsSync(sessionsRoot)) {
    for (const file of walkFilesLimited(sessionsRoot, 4)) {
      if (!/summary\.md$/i.test(path.basename(file))) continue;
      const text = fs.readFileSync(file, "utf8");
      const resultMatch = text.match(/(?:result|latest result|status)\s*:\s*([^\r\n]+)/i);
      const proof = evidenceProofDate(text, file);
      evidence.push({
        source: "sessions-folder",
        sessionId: path.basename(path.dirname(file)),
        result: resultMatch ? resultMatch[1].trim() : "",
        summaryPath: file,
        exists: true,
        relativeSummaryPath: relFromProject(file),
        evidenceUtc: proof?.proofUtc || "",
        evidenceMs: proof?.proofMs || 0,
        updatedUtc: proof?.updatedUtc || "",
        mtimeMs: proof?.mtimeMs || 0,
        sha256: proof?.sha256 || "",
        text
      });
    }
  }
  return evidence;
}

const evidenceAgingGraceMs = 2000;

function evidenceAgingFileMeta(filePath, extra = {}) {
  const stat = fs.statSync(filePath);
  return {
    path: filePath,
    relativePath: relFromProject(filePath),
    sizeBytes: stat.size,
    updatedUtc: stat.mtime.toISOString(),
    mtimeMs: stat.mtimeMs,
    sha256: stat.size <= 16 * 1024 * 1024 ? sha256File(filePath) : "",
    ...extra
  };
}

function evidenceDeclaredDateMs(text) {
  const value = String(text || "");
  const patterns = [
    /^(?:date|created utc|created|test date|session date)\s*:\s*([^\r\n]+)/im,
    /^#\s*(\d{4}-\d{2}-\d{2}(?:[T ][0-9:.+-Z]+)?)/m
  ];
  for (const pattern of patterns) {
    const match = value.match(pattern);
    if (!match) continue;
    const parsed = Date.parse(match[1].trim());
    if (Number.isFinite(parsed)) return parsed;
  }
  return 0;
}

function evidenceProofDate(text, filePath) {
  if (!filePath || !fs.existsSync(filePath)) return null;
  const meta = evidenceAgingFileMeta(filePath);
  const declaredMs = evidenceDeclaredDateMs(text);
  const proofMs = declaredMs || meta.mtimeMs;
  return {
    ...meta,
    declaredUtc: declaredMs ? new Date(declaredMs).toISOString() : "",
    proofUtc: proofMs ? new Date(proofMs).toISOString() : ""
  };
}

function newestFileRecord(files) {
  let newest = null;
  for (const file of files) {
    try {
      if (!fs.existsSync(file) || !fs.statSync(file).isFile()) continue;
      const record = evidenceAgingFileMeta(file);
      if (!newest || record.mtimeMs > newest.mtimeMs) newest = record;
    } catch {}
  }
  return newest;
}

function evidenceAgingRelevantFile(root, filePath) {
  const relative = path.relative(root, filePath).replace(/\\/g, "/");
  const lower = relative.toLowerCase();
  if (!relative || relative.startsWith("..")) return false;
  if (/(^|\/)(dist|sessions|notes|backups|packagecache|raw|scratch)(\/|$)/i.test(lower)) return false;
  if (/\.(log|dmp|tmp|bak|sav|save|zip|7z|rar)$/i.test(lower)) return false;
  return true;
}

function newestModSurfaceFile(root) {
  if (!root || !fs.existsSync(root)) return null;
  const files = [];
  for (const relative of ["README.md", "README.txt", "CHANGELOG.md", "CHANGELOG.txt", "mod.json", "manifest/mod.json"]) {
    const candidate = path.join(root, ...relative.split("/"));
    if (fs.existsSync(candidate)) files.push(candidate);
  }
  for (const lane of ["source", "stage", "files"]) {
    const laneRoot = path.join(root, lane);
    if (!fs.existsSync(laneRoot)) continue;
    files.push(...walkFilesLimited(laneRoot, 10).filter((file) => evidenceAgingRelevantFile(root, file)));
  }
  return newestFileRecord([...new Set(files.map((file) => path.resolve(file)))]);
}

function latestEvidenceRecord(evidence) {
  let latest = null;
  for (const item of evidence || []) {
    if (!item?.exists || !item.summaryPath) continue;
    const proofMs = Number(item.evidenceMs || item.mtimeMs || 0);
    if (!proofMs) continue;
    if (!latest || proofMs > latest.proofMs) {
      latest = {
        sessionId: item.sessionId || "",
        result: item.result || "",
        summaryPath: item.summaryPath,
        relativePath: item.relativeSummaryPath || relFromProject(item.summaryPath),
        proofUtc: item.evidenceUtc || new Date(proofMs).toISOString(),
        proofMs,
        updatedUtc: item.updatedUtc || "",
        mtimeMs: item.mtimeMs || 0,
        sha256: item.sha256 || ""
      };
    }
  }
  return latest;
}

function nextTestVersionTokens(manifest) {
  const tokens = new Set();
  const add = (value) => {
    const textValue = String(value || "").trim().toLowerCase();
    if (!textValue) return;
    tokens.add(textValue);
    if (/^\d+\.\d+/.test(textValue)) tokens.add(`v${textValue}`);
    const short = textValue.match(/^v?(\d+\.\d+)/);
    if (short) {
      tokens.add(short[1]);
      tokens.add(`v${short[1]}`);
    }
    for (const match of textValue.matchAll(/v?\d+\.\d+(?:\.\d+)?/g)) {
      tokens.add(match[0]);
      tokens.add(match[0].replace(/^v/i, ""));
      tokens.add(match[0].replace(/^([^v])/i, "v$1"));
    }
  };
  add(manifest?.version);
  add(manifest?.workbenchBuild);
  return [...tokens].filter((token) => token.length >= 3);
}

function nextTestTextMatchesCurrent(text, manifest) {
  const haystack = String(text || "").toLowerCase();
  return nextTestVersionTokens(manifest).some((token) => haystack.includes(token));
}

function nextTestPrettyTitle(value, fallback = "Next Test") {
  return String(value || fallback)
    .replace(/[_-]+/g, " ")
    .replace(/\s+/g, " ")
    .trim();
}

function nextTestSectionLines(text, labelPattern) {
  const lines = String(text || "").split(/\r?\n/);
  const start = lines.findIndex((line) => labelPattern.test(line.trim()));
  if (start < 0) return [];
  const out = [];
  let inFence = false;
  let sawFence = false;
  for (let index = start + 1; index < lines.length; index += 1) {
    const rawLine = lines[index] || "";
    const trimmed = rawLine.trim();
    if (/^```/.test(trimmed)) {
      if (!sawFence) {
        sawFence = true;
        inFence = true;
        continue;
      }
      break;
    }
    if (sawFence) {
      if (inFence && trimmed) out.push(trimmed);
      continue;
    }
    if (/^#{1,6}\s+/.test(trimmed) && out.length) break;
    if (/^[A-Z][A-Za-z0-9 /()-]{1,48}:$/.test(trimmed) && out.length) break;
    if (!trimmed) {
      if (out.length) break;
      continue;
    }
    out.push(trimmed.replace(/^[-*]\s+/, ""));
  }
  return out;
}

function nextTestJoinWrappedLines(lines) {
  const out = [];
  for (const line of lines || []) {
    const value = String(line || "").trim();
    if (!value) continue;
    const previous = out[out.length - 1] || "";
    const startsFresh = !previous
      || nextTestLooksLikeCommand(value)
      || /^or$/i.test(value)
      || /[.!?:;)]$/.test(previous)
      || /^[A-Z][A-Za-z0-9 /()-]{1,48}:$/.test(value);
    if (startsFresh) out.push(value);
    else out[out.length - 1] = `${previous} ${value}`;
  }
  return out;
}

function nextTestTopChangelogSection(root) {
  const changelog = path.join(root, "CHANGELOG.md");
  const text = readTextIfExists(changelog);
  if (!text) return null;
  const match = text.match(/^##\s+([^\r\n]+)\r?\n([\s\S]*?)(?=^##\s+|\s*$)/m);
  if (!match) return null;
  return {
    path: changelog,
    title: match[1].trim(),
    text: match[2].trim()
  };
}

function nextTestBacktickedCommands(text) {
  const prefixes = new Set(Object.values(allBridgeProfiles()).map((profile) => String(profile.prefix || "").toLowerCase()));
  const commands = [];
  for (const match of String(text || "").matchAll(/`([^`]+)`/g)) {
    const value = match[1].trim().replace(/\s+/g, " ");
    const first = value.split(/\s+/)[0]?.toLowerCase() || "";
    if (prefixes.has(first) && value.includes(" ")) commands.push(value);
  }
  return [...new Set(commands)];
}

function nextTestLooksLikeCommand(line) {
  const first = String(line || "").trim().split(/\s+/)[0]?.toLowerCase() || "";
  const prefixes = new Set(Object.values(allBridgeProfiles()).map((profile) => String(profile.prefix || "").toLowerCase()));
  return prefixes.has(first) && /\s/.test(String(line || "").trim());
}

function nextTestSplitRoute(lines) {
  const setup = [];
  const commands = [];
  const notes = [];
  for (const line of lines || []) {
    const value = String(line || "").trim();
    if (!value) continue;
    if (/^or$/i.test(value)) {
      notes.push("Choose the matching mark command for the observed result.");
    } else if (nextTestLooksLikeCommand(value)) {
      commands.push(value);
    } else if (/workbench|copy|prepare analysis|handoff/i.test(value)) {
      notes.push(value);
    } else {
      setup.push(value);
    }
  }
  return { setup, commands: [...new Set(commands)], notes };
}

function nextTestSuggestedCommand(commands) {
  const baseline = new Set(["help", "ping", "cockpit", "status", "goals", "route", "config", "safe", "handoff", "session"]);
  const firstUseful = (commands || []).find((line) => {
    const parts = String(line || "").trim().split(/\s+/);
    return parts.length >= 2 && !baseline.has(parts[1].toLowerCase());
  });
  return firstUseful || (commands || [])[0] || "";
}

function nextTestResultLooksPending(result, text) {
  return /pending|prepared|next|todo|planned/i.test(`${result || ""}\n${text || ""}`);
}

function nextTestCandidateFromSummary(item, manifest) {
  const text = item.text || "";
  const titleMatch = text.match(/^#\s+([^\r\n]+)/m);
  const expectedRoute = nextTestSectionLines(text, /^Expected route:\s*$/i);
  const purpose = nextTestJoinWrappedLines(nextTestSectionLines(text, /^Purpose:\s*$/i));
  const expected = nextTestJoinWrappedLines(nextTestSectionLines(text, /^Pass criteria:\s*$/i));
  const stopConditions = nextTestJoinWrappedLines(nextTestSectionLines(text, /^Stop conditions:\s*$/i));
  const nextActionMatch = text.match(/^Next action:\s*([^\r\n]+)/im);
  const route = nextTestSplitRoute(expectedRoute);
  const currentVersionMatched = nextTestTextMatchesCurrent(`${item.sessionId}\n${text}`, manifest);
  const hasRoute = Boolean(route.commands.length || route.setup.length || nextActionMatch);
  if (!hasRoute) return null;
  const pending = nextTestResultLooksPending(item.result, text);
  const score = (currentVersionMatched ? 1000 : 450)
    + (expectedRoute.length ? 120 : 0)
    + (pending ? 40 : 0)
    + Math.min(30, Math.floor((item.evidenceMs || item.mtimeMs || 0) / 1000000000000));
  return {
    kind: "session-summary",
    sourcePriority: currentVersionMatched ? 1 : 4,
    score,
    title: titleMatch ? titleMatch[1].trim() : nextTestPrettyTitle(item.sessionId, "Session Next Test"),
    summary: purpose.join(" ") || nextActionMatch?.[1]?.trim() || item.result || "",
    setup: route.setup,
    commands: route.commands,
    expected,
    stopConditions,
    notes: [...route.notes, nextActionMatch?.[1] ? `Next action: ${nextActionMatch[1].trim()}` : ""].filter(Boolean),
    result: item.result || "",
    currentVersionMatched,
    source: {
      kind: "session-summary",
      label: currentVersionMatched ? "current-version session summary" : "older session summary",
      path: item.relativeSummaryPath || relFromProject(item.summaryPath || ""),
      absolutePath: item.summaryPath || "",
      evidenceUtc: item.evidenceUtc || "",
      updatedUtc: item.updatedUtc || "",
      mtimeMs: item.mtimeMs || 0,
      proofMs: item.evidenceMs || item.mtimeMs || 0
    }
  };
}

function nextTestManifestCandidate(root, manifest, details) {
  const variants = manifest?.variants || {};
  const summary = manifest?.nextTest || variants.nextTest || variants.firstProof || variants.testPlan || "";
  const commands = [];
  commands.push(...nextTestBacktickedCommands(summary));
  for (const scout of variants.runtimeScouts || []) {
    for (const command of scout.bridgeCommands || []) {
      if (/\b(status|report|disable)\b/i.test(command)) commands.push(command);
    }
  }
  const text = releaseGateCompactText({ summary, runtimeBridgePolicy: variants.runtimeBridgePolicy || "", runtimeScouts: variants.runtimeScouts || [] });
  if (!summary && !commands.length) return null;
  const manifestPath = details?.manifestPath || path.join(root, "manifest", "mod.json");
  const stat = fs.existsSync(manifestPath) ? fs.statSync(manifestPath) : null;
  return {
    kind: "manifest-guidance",
    sourcePriority: 2,
    score: 800,
    title: `${manifest?.displayName || details?.name || "Selected mod"} ${manifest?.workbenchBuild || manifest?.version || ""} next test`.trim(),
    summary: String(summary || manifest?.summary || "").trim(),
    setup: [],
    commands: [...new Set(commands)],
    expected: summary ? [String(summary).trim()] : [],
    stopConditions: [],
    notes: [
      variants.runtimeBridgePolicy ? String(variants.runtimeBridgePolicy).trim() : "",
      /dump all actors|dumpallactors/i.test(text) ? "Dump All Actors is documented as unsafe/retired; do not use it as a normal next-test route." : ""
    ].filter(Boolean),
    currentVersionMatched: true,
    source: {
      kind: "manifest-guidance",
      label: "manifest guidance",
      path: relFromProject(manifestPath),
      absolutePath: manifestPath,
      evidenceUtc: manifest?.updatedUtc || "",
      updatedUtc: stat ? stat.mtime.toISOString() : "",
      mtimeMs: stat?.mtimeMs || 0,
      proofMs: stat?.mtimeMs || 0
    }
  };
}

function nextTestChangelogCandidate(root, manifest) {
  const section = nextTestTopChangelogSection(root);
  if (!section) return null;
  const stat = fs.statSync(section.path);
  const currentVersionMatched = nextTestTextMatchesCurrent(`${section.title}\n${section.text}`, manifest);
  const commands = nextTestBacktickedCommands(section.text);
  return {
    kind: "changelog",
    sourcePriority: currentVersionMatched ? 3 : 5,
    score: currentVersionMatched ? 700 : 300,
    title: section.title,
    summary: section.text.split(/\r?\n/).map((line) => line.trim().replace(/^[-*]\s+/, "")).filter(Boolean).slice(0, 4).join(" "),
    setup: [],
    commands,
    expected: [],
    stopConditions: [],
    notes: [],
    currentVersionMatched,
    source: {
      kind: "changelog",
      label: currentVersionMatched ? "current changelog section" : "top changelog section",
      path: relFromProject(section.path),
      absolutePath: section.path,
      evidenceUtc: "",
      updatedUtc: stat.mtime.toISOString(),
      mtimeMs: stat.mtimeMs,
      proofMs: stat.mtimeMs
    }
  };
}

function nextTestFallbackCandidate(root, manifest, details) {
  return {
    kind: "fallback",
    sourcePriority: 9,
    score: 0,
    title: `${manifest?.displayName || details?.name || "Selected mod"} needs test instructions`.trim(),
    summary: "No current session, manifest, or changelog next-test route was found. Inspect the manifest and latest session evidence before launching a gameplay test.",
    setup: [],
    commands: [],
    expected: [],
    stopConditions: [],
    notes: [],
    currentVersionMatched: false,
    source: {
      kind: "fallback",
      label: "fallback",
      path: relFromProject(root),
      absolutePath: root,
      evidenceUtc: "",
      updatedUtc: "",
      mtimeMs: 0,
      proofMs: 0
    }
  };
}

function nextTestReport(inputPath, settings) {
  const requested = String(inputPath || settings.SelectedRuntimeModPath || "").trim();
  if (!requested) throw new Error("Choose a mod folder before checking next-test instructions.");
  const subject = inspectReleaseSubject(requested);
  const details = subject.details;
  const root = details.root;
  const manifest = details.manifestSource === "package" ? details.manifest : null;
  const evidence = manifest ? releaseGateSessionEvidence(root, manifest) : [];
  const candidates = [];
  const seenEvidence = new Set();
  for (const item of evidence) {
    const evidenceKey = String(item.summaryPath || item.relativeSummaryPath || item.sessionId || "").toLowerCase();
    if (evidenceKey && seenEvidence.has(evidenceKey)) continue;
    if (evidenceKey) seenEvidence.add(evidenceKey);
    const candidate = nextTestCandidateFromSummary(item, manifest);
    if (candidate) candidates.push(candidate);
  }
  if (manifest) {
    const manifestCandidate = nextTestManifestCandidate(root, manifest, details);
    if (manifestCandidate) candidates.push(manifestCandidate);
  }
  const changelogCandidate = nextTestChangelogCandidate(root, manifest || {});
  if (changelogCandidate) candidates.push(changelogCandidate);
  candidates.push(nextTestFallbackCandidate(root, manifest || {}, details));
  candidates.sort((a, b) => (a.sourcePriority - b.sourcePriority) || (b.score - a.score) || ((b.source?.proofMs || 0) - (a.source?.proofMs || 0)));
  const selected = candidates[0];
  const newestSurface = newestModSurfaceFile(root);
  const warnings = [];
  const proofMs = selected.source?.proofMs || selected.source?.mtimeMs || 0;
  if (proofMs && newestSurface && newestSurface.mtimeMs > proofMs + evidenceAgingGraceMs) {
    warnings.push(`Instructions may be stale: ${newestSurface.relativePath} is newer than ${selected.source.path || selected.source.label}.`);
  }
  if (selected.kind === "session-summary" && !selected.currentVersionMatched) {
    warnings.push("Selected session instructions do not appear to match the current manifest version or workbench build.");
  }
  if (selected.kind === "fallback") {
    warnings.push("No current next-test route was found in sessions, manifest guidance, or changelog evidence.");
  }
  if (selected.result && /crash|unsafe|fail/i.test(selected.result)) {
    warnings.push(`Selected evidence result needs care: ${selected.result}.`);
  }
  const combinedText = releaseGateCompactText(selected);
  if (/dump all actors|dumpallactors/i.test(combinedText)) {
    warnings.push("Dump All Actors appears in the surrounding evidence. Treat it as unsafe/retired, not as a normal next-test step.");
  }
  const suggestedCommand = nextTestSuggestedCommand(selected.commands);
  return {
    ok: true,
    checkedUtc: new Date().toISOString(),
    selectedRoot: subject.selectedRoot,
    root,
    relativeRoot: relFromProject(root),
    name: details.name,
    kind: details.kind,
    manifestPath: details.manifestPath || "",
    manifestRelativePath: details.manifestPath ? relFromProject(details.manifestPath) : "",
    manifest: manifest ? {
      id: manifest.id || "",
      displayName: manifest.displayName || "",
      version: manifest.version || "",
      workbenchBuild: manifest.workbenchBuild || "",
      releaseChannel: manifest.releaseChannel || "",
      confidence: manifest.confidence || ""
    } : null,
    source: selected.source,
    title: selected.title,
    summary: selected.summary,
    setup: selected.setup || [],
    commands: selected.commands || [],
    expected: selected.expected || [],
    stopConditions: selected.stopConditions || [],
    notes: selected.notes || [],
    suggestedCommand,
    freshness: {
      status: warnings.length ? "caution" : "current",
      label: warnings.length ? "Needs review" : "Current",
      newestSurface: newestSurface ? {
        path: newestSurface.relativePath,
        updatedUtc: newestSurface.updatedUtc,
        mtimeMs: newestSurface.mtimeMs
      } : null,
      sourceMtimeMs: selected.source?.mtimeMs || 0
    },
    warnings,
    candidates: candidates.slice(0, 8).map((candidate) => ({
      kind: candidate.kind,
      title: candidate.title,
      source: candidate.source,
      currentVersionMatched: candidate.currentVersionMatched,
      commandCount: candidate.commands?.length || 0,
      score: candidate.score
    })),
    legacyTracker: {
      status: "ignored",
      note: "local/mod-change-sync is intentionally not used as Workbench next-test evidence."
    }
  };
}

function currentTruthReport(inputPath, settings, options = {}) {
  const selected = String(inputPath || settings.SelectedRuntimeModPath || "").trim();
  return runCurrentTruthDrift({
    projectDir,
    path: selected,
    strict: options.strict === true
  });
}

function releaseGateRuntimeHashSnapshot(root, manifest, settings) {
  const runtimeNames = new Set(manifest ? manifestRuntimeFolders({ manifest, modRoot: root }) : []);
  const records = [];
  const addRuntimeFile = (runtimeModName, lane, rootPath, relativePath) => {
    const fingerprint = runtimeFileFingerprint(rootPath, relativePath);
    if (fingerprint) records.push({ runtimeModName, lane, ...fingerprint });
  };
  for (const runtimeModName of runtimeNames) {
    const slot = runtimeWorkspaceSlot(runtimeModName);
    for (const lane of ["source", "stage", "files"]) {
      const rootRecord = slot?.roots?.[lane];
      if (!rootRecord?.root) continue;
      for (const relativePath of runtimeMatchFiles) addRuntimeFile(runtimeModName, lane, rootRecord.root, relativePath);
    }
    const installed = installedRuntimeSummary(settings, runtimeModName);
    if (installed?.folderExists) {
      for (const relativePath of runtimeMatchFiles) addRuntimeFile(runtimeModName, "installed", installed.root, relativePath);
    }
  }
  const byName = new Set([...runtimeNames].map((name) => String(name).toLowerCase()));
  const matchReport = runtimeInstallMatchReport(settings);
  const comparisons = (matchReport.comparisons || [])
    .filter((comparison) => byName.has(String(comparison.mod || "").toLowerCase()));
  const mismatches = comparisons.filter((comparison) => comparison.status !== "match");
  return {
    runtimeNames: [...runtimeNames].sort((a, b) => a.localeCompare(b)),
    records: records.sort((a, b) => (b.mtimeMs || 0) - (a.mtimeMs || 0)),
    newestWorkspace: newestFileRecord(records.filter((record) => record.lane !== "installed").map((record) => record.path)),
    newestInstalled: newestFileRecord(records.filter((record) => record.lane === "installed").map((record) => record.path)),
    comparisons,
    mismatchCount: mismatches.length,
    mismatches: mismatches.slice(0, 12)
  };
}

function releaseGateAssetAliasSet(manifest) {
  const aliases = new Set();
  for (const entry of manifest?.sourceAssets || []) {
    for (const value of [entry?.assetPath, entry?.objectPath, entry?.packagePath, entry?.evidence]) {
      for (const alias of assetPathAliases(value || "")) aliases.add(alias);
    }
  }
  return aliases;
}

function assetRelationshipMatchesRelease(record, root, manifest, settings, aliases = releaseGateAssetAliasSet(manifest)) {
  const session = resolveAssetEvidenceSession(settings, record.sessionPath || "");
  if (session.exists && isInsideOrSame(root, session.path)) return true;
  for (const alias of assetPathAliases(record.assetPath || "")) {
    if (aliases.has(alias)) return true;
  }
  const rootRelative = relFromProject(root).toLowerCase();
  const haystack = `${record.sessionPath || ""} ${record.evidence || ""} ${record.notes || ""} ${record.assetPath || ""}`.replace(/\\/g, "/").toLowerCase();
  return Boolean(rootRelative && haystack.includes(rootRelative));
}

function assetRelationshipEvidenceAge(settings, record, options = {}) {
  const sessionPathRaw = record.sessionPath || "";
  const session = options.session || resolveAssetEvidenceSession(settings, sessionPathRaw);
  if (!sessionPathRaw) return { status: "unknown", message: "No linked session path.", sessionUpdatedUtc: "", newerFile: null };
  if (!session.exists) return { status: "missing", message: "Linked session path was not found.", sessionUpdatedUtc: "", newerFile: null };
  const sessionEvidencePath = fs.statSync(session.path).isDirectory() && fs.existsSync(path.join(session.path, "summary.md"))
    ? path.join(session.path, "summary.md")
    : session.path;
  const sessionStat = fs.statSync(sessionEvidencePath);
  const root = options.root || (() => {
    const manifestPath = nearestManifestPathFrom(sessionEvidencePath);
    if (!manifestPath) return "";
    return path.basename(path.dirname(manifestPath)).toLowerCase() === "manifest" ? path.dirname(path.dirname(manifestPath)) : path.dirname(manifestPath);
  })();
  if (!root) {
    return {
      status: "unknown",
      message: "Linked session exists, but no owning mod manifest was found for freshness comparison.",
      sessionUpdatedUtc: sessionStat.mtime.toISOString(),
      sessionMtimeMs: sessionStat.mtimeMs,
      newerFile: null
    };
  }
  const newest = options.newestSurface || newestModSurfaceFile(root);
  if (newest && newest.mtimeMs > sessionStat.mtimeMs + evidenceAgingGraceMs) {
    return {
      status: "stale",
      message: `Linked session is older than ${newest.relativePath}.`,
      sessionUpdatedUtc: sessionStat.mtime.toISOString(),
      sessionMtimeMs: sessionStat.mtimeMs,
      newerFile: newest
    };
  }
  return {
    status: "current",
    message: "Linked session is current against the owning mod surface.",
    sessionUpdatedUtc: sessionStat.mtime.toISOString(),
    sessionMtimeMs: sessionStat.mtimeMs,
    newerFile: null
  };
}

function releaseGateAssetEvidenceAging(root, manifest, settings, newestSurface) {
  const records = readAssetRelationshipStore(settings).records || [];
  const aliases = releaseGateAssetAliasSet(manifest);
  const relevant = records
    .filter((record) => assetRelationshipMatchesRelease(record, root, manifest, settings, aliases))
    .map((record) => ({
      ...record,
      confidence: normalizeAssetConfidence(record.confidence) || "candidate",
      age: assetRelationshipEvidenceAge(settings, record, { root, newestSurface })
    }));
  const stale = relevant.filter((record) => record.age.status === "stale" && assetConfidenceAtLeast(record.confidence, "runtime-confirmed"));
  const current = relevant.filter((record) => record.age.status === "current");
  return { records: relevant, stale, current };
}

function releaseGateEvidenceAgingReport(subject, details, manifest, evidence, settings) {
  const root = details.root;
  const channel = String(manifest?.releaseChannel || "").toLowerCase();
  const findings = [];
  const add = (level, message, extra = {}) => addReleaseGateItem(findings, level, "evidence-aging", message, extra);
  const latest = latestEvidenceRecord(evidence);
  const newestSurface = newestModSurfaceFile(root);
  const runtimeHashes = releaseGateRuntimeHashSnapshot(root, manifest, settings);
  const assetAging = releaseGateAssetEvidenceAging(root, manifest, settings, newestSurface);
  const staleLevel = releaseGatePackageLevel(channel, "error", "warning", "warning");

  if (!latest) {
    add(releaseGatePackageLevel(channel, "error", "warning", "warning"), "No dated session summary exists, so evidence freshness cannot be checked.");
  } else {
    if (newestSurface && newestSurface.mtimeMs > latest.proofMs + evidenceAgingGraceMs) {
      add(staleLevel, `Latest session evidence (${latest.sessionId || "summary"}) is older than current source/stage/manifest file ${newestSurface.relativePath}. Retest before promoting or sharing.`, {
        path: newestSurface.relativePath,
        latestEvidence: latest.relativePath,
        evidenceUtc: latest.proofUtc,
        changedUtc: newestSurface.updatedUtc
      });
    } else {
      add("ok", "Latest session evidence is current against source/stage/manifest files.");
    }

    if (runtimeHashes.newestInstalled && runtimeHashes.newestInstalled.mtimeMs > latest.proofMs + evidenceAgingGraceMs) {
      add("warning", `Installed runtime file ${runtimeHashes.newestInstalled.relativePath} is newer than the latest session evidence. The game may be loading behavior not covered by that proof.`, {
        path: runtimeHashes.newestInstalled.relativePath,
        evidenceUtc: latest.proofUtc,
        changedUtc: runtimeHashes.newestInstalled.updatedUtc
      });
    }
  }

  if (runtimeHashes.runtimeNames.length && runtimeHashes.mismatchCount) {
    add("warning", `Current source/stage/installed runtime hash comparisons have ${runtimeHashes.mismatchCount} mismatch(es) for ${runtimeHashes.runtimeNames.join(", ")}. Treat older proof as stale until staged and installed files agree.`, {
      runtimeNames: runtimeHashes.runtimeNames.join(", ")
    });
  } else if (runtimeHashes.runtimeNames.length) {
    add("ok", `Current runtime hash comparisons are clean for ${runtimeHashes.runtimeNames.join(", ")}.`);
  } else {
    add("info", "No selected UE4SS runtime folders were found for evidence-aging hash comparison.");
  }

  for (const record of assetAging.stale.slice(0, 12)) {
    add("warning", `Asset confidence '${record.visibleName || record.assetPath || "asset target"}' is ${record.confidence}, but its linked session is older than current mod files. Reconfirm before using it as release proof.`, {
      path: record.age.newerFile?.relativePath || "",
      assetPath: record.assetPath || "",
      sessionPath: record.sessionPath || ""
    });
  }
  if (assetAging.records.length && !assetAging.stale.length) {
    add("ok", `Checked ${assetAging.records.length} asset confidence record(s); no runtime-confirmed/mod-proven stale proof was found.`);
  } else if (!assetAging.records.length) {
    add("info", "No matching local asset confidence records were found for this release surface.");
  }

  const errors = findings.filter((item) => item.level === "error").length;
  const warnings = findings.filter((item) => item.level === "warning").length;
  return {
    ok: true,
    status: errors ? "blocked" : warnings ? "stale" : "current",
    label: errors ? "Evidence is too stale to share" : warnings ? "Evidence needs refresh review" : "Evidence is current",
    latestEvidence: latest,
    newestSurface,
    runtimeHashes,
    assetConfidence: {
      checked: assetAging.records.length,
      current: assetAging.current.length,
      stale: assetAging.stale.length
    },
    findings
  };
}

function releaseGatePackageLevel(channel, stableLevel = "error", scoutLevel = "warning", labLevel = "warning") {
  if (channel === "stable") return stableLevel;
  if (channel === "scout") return scoutLevel;
  return labLevel;
}

function releaseGateManifestFileRecords(root, manifest) {
  const records = [];
  for (const entry of manifest?.files || []) {
    const relativePath = String(entry?.relativePath || "").replace(/\\/g, "/").trim();
    if (!relativePath) {
      records.push({ entry, relativePath: "", exists: false, error: "missing relativePath" });
      continue;
    }
    const fullPath = path.resolve(root, relativePath);
    const ext = path.extname(relativePath).toLowerCase();
    const fileName = path.basename(relativePath);
    const record = {
      entry,
      relativePath,
      fullPath,
      fileName,
      ext,
      basename: path.parse(fileName).name,
      exists: false,
      sizeBytes: null,
      sha256: "",
      role: entry?.installRole || entry?.role || ext.replace(/^\./, "") || "file"
    };
    try {
      assertInside(root, fullPath);
      if (fs.existsSync(fullPath) && fs.statSync(fullPath).isFile()) {
        const stat = fs.statSync(fullPath);
        record.exists = true;
        record.sizeBytes = stat.size;
        record.sha256 = sha256File(fullPath);
      }
    } catch (error) {
      record.error = error.message;
    }
    records.push(record);
  }
  return records;
}

function releaseGatePackageFamilies(records) {
  const families = new Map();
  for (const record of records || []) {
    if (![".pak", ".ucas", ".utoc"].includes(record.ext)) continue;
    if (!families.has(record.basename)) families.set(record.basename, { basename: record.basename, records: [], extensions: new Set() });
    const family = families.get(record.basename);
    family.records.push(record);
    family.extensions.add(record.ext.replace(/^\./, ""));
  }
  return [...families.values()].map((family) => ({
    basename: family.basename,
    records: family.records,
    extensions: [...family.extensions].sort()
  })).sort((a, b) => a.basename.localeCompare(b.basename));
}

function releaseGateSidecarList(value) {
  const raw = Array.isArray(value) ? value : String(value || "").split(/[,\s]+/);
  return raw
    .map((item) => String(item || "").trim().toLowerCase().replace(/^\./, ""))
    .filter(Boolean)
    .sort();
}

function releaseGateProvenance(manifest) {
  const value = manifest?.packageProvenance || manifest?.pakProvenance || manifest?.packagingProvenance || {};
  return value && typeof value === "object" && !Array.isArray(value) ? value : {};
}

function releaseGateArchiveSummary(subject, details, manifest) {
  const root = details.root;
  const channel = String(manifest?.releaseChannel || "").toLowerCase();
  const findings = [];
  const add = (level, message, extra = {}) => addReleaseGateItem(findings, level, "release-archive", message, extra);
  const archivePath = subject?.archivePath || "";
  const releaseShaped = channel === "stable" || channel === "scout";
  const packageReady = manifest?.packageReady === true || releaseShaped;
  const records = releaseGateManifestFileRecords(root, manifest);
  const families = releaseGatePackageFamilies(records);
  const provenance = releaseGateProvenance(manifest);

  if (!archivePath) {
    add(packageReady ? "warning" : "info", "No release .zip/.7z archive was selected. Validate the built dist archive before publishing or uploading.", { path: relFromProject(root) });
  } else {
    const ext = path.extname(archivePath).toLowerCase();
    if (!supportedArchiveExt(archivePath)) add("error", `Release archive extension '${ext}' is not supported. Use .zip or .7z.`);
    const expandedRoot = subject.archiveExtractedRoot || archiveCacheTarget(archivePath);
    const entries = fs.existsSync(expandedRoot) ? fs.readdirSync(expandedRoot, { withFileTypes: true }) : [];
    const rootFiles = entries.filter((entry) => entry.isFile()).map((entry) => entry.name).sort();
    const rootDirs = entries.filter((entry) => entry.isDirectory()).map((entry) => entry.name).sort();
    if (rootFiles.length) add("error", `Archive has loose root file(s): ${rootFiles.slice(0, 8).join(", ")}. Put all release contents under one top-level folder.`);
    if (rootDirs.length !== 1) {
      add("error", `Archive should have exactly one top-level folder; found ${rootDirs.length}.`);
    } else {
      add("ok", `Archive has one top-level folder: ${rootDirs[0]}.`);
      if (manifest?.id && rootDirs[0].toLowerCase() !== String(manifest.id).toLowerCase()) {
        add("warning", `Archive top-level folder '${rootDirs[0]}' does not match manifest id '${manifest.id}'.`);
      }
    }
  }

  if (archivePath && manifest && !fs.existsSync(path.join(root, "mod.json"))) {
    add("error", "Release archive should include mod.json at the top of the mod folder, not only manifest/mod.json.");
  }
  if (archivePath && !fs.existsSync(path.join(root, "README.md"))) add("warning", "Release archive should include README.md at the top of the mod folder.");
  if (archivePath && !fs.existsSync(path.join(root, "CHANGELOG.md"))) add("warning", "Release archive should include CHANGELOG.md at the top of the mod folder.");

  const workspaceShaped = records.filter((record) => /^(source|stage|sessions|notes|manifest)\//i.test(record.relativePath));
  if (archivePath && workspaceShaped.length) {
    add("warning", `Release archive manifest lists workspace-shaped path(s): ${workspaceShaped.slice(0, 6).map((item) => item.relativePath).join(", ")}. Prefer files/pak or files/ue4ss layout for shareable archives.`);
  }
  const pakOutsideFiles = records.filter((record) => [".pak", ".ucas", ".utoc"].includes(record.ext) && !/^files\/pak\//i.test(record.relativePath));
  if (archivePath && pakOutsideFiles.length) {
    add("warning", `Pak/IoStore files should normally live under files/pak/: ${pakOutsideFiles.slice(0, 6).map((item) => item.relativePath).join(", ")}.`);
  }
  const luaOutsideFiles = records.filter((record) => /Scripts\/main\.lua$/i.test(record.relativePath) && !/^files\/ue4ss\//i.test(record.relativePath));
  if (archivePath && luaOutsideFiles.length) {
    add("warning", `UE4SS Lua files should normally live under files/ue4ss/<ModName>/Scripts/: ${luaOutsideFiles.slice(0, 6).map((item) => item.relativePath).join(", ")}.`);
  }

  const missingHash = records.filter((record) => record.exists && (!record.entry?.sha256 || record.entry?.sizeBytes === undefined || record.entry?.sizeBytes === null));
  if (missingHash.length) {
    add(releaseGatePackageLevel(channel), `Manifest file hashes/sizes are incomplete for ${missingHash.length} file(s): ${missingHash.slice(0, 8).map((item) => item.relativePath).join(", ")}.`);
  } else if (records.length) {
    add("ok", `Manifest records SHA-256 and size for ${records.length} file(s).`);
  }

  const needsPakProvenance = families.length > 0
    || /pak|iostore/i.test(String(manifest?.modType || ""))
    || (manifest?.sourceAssets || []).some((asset) => /\/(Game|R5|R5BusinessRules)\//i.test(String(asset?.assetPath || asset?.objectPath || asset?.packagePath || "")));
  for (const family of families) {
    const exts = new Set(family.extensions);
    const hasIoStore = exts.has("ucas") || exts.has("utoc");
    if (hasIoStore && !(exts.has("pak") && exts.has("ucas") && exts.has("utoc"))) {
      add("error", `IoStore family '${family.basename}' must ship .pak, .ucas, and .utoc together; found ${family.extensions.map((item) => `.${item}`).join(", ")}.`);
    } else if (hasIoStore) {
      add("ok", `IoStore family '${family.basename}' includes .pak/.ucas/.utoc sidecars.`);
    }
    if (!hasIoStore && exts.has("pak") && String(manifest?.modType || "").toLowerCase() === "pak-iostore") {
      add("error", `Manifest modType is pak-iostore, but family '${family.basename}' only lists a .pak file.`);
    }
  }

  if (needsPakProvenance && !Object.keys(provenance).length) {
    add(releaseGatePackageLevel(channel, "error", "error", "warning"), "Pak/IoStore mods need packageProvenance before sharing: source container, original basename, packaging tool, version/path, sidecars, and engine evidence.");
  } else if (needsPakProvenance) {
    const sourceType = String(provenance.sourceContainerType || provenance.sourceType || "").toLowerCase();
    const sourceBasename = provenance.sourceContainerBasename || provenance.originalBasename || provenance.sourceContainer || "";
    const tool = String(provenance.packagingTool || provenance.tool || "").toLowerCase();
    const toolVersion = String(provenance.packagingToolVersion || provenance.toolVersion || "");
    const toolPath = String(provenance.packagingToolPath || provenance.toolPath || "");
    const engineEvidence = String(provenance.gameEngineEvidence || provenance.engineEvidence || provenance.windroseBuildEvidence || "");
    const declaredSidecars = releaseGateSidecarList(provenance.outputSidecars || provenance.sidecars || provenance.outputSidecarExtensions);
    const observedSidecars = [...new Set(families.flatMap((family) => family.extensions))].sort();
    const iostoreObserved = observedSidecars.includes("ucas") || observedSidecars.includes("utoc");
    if (!sourceType || sourceType === "unknown") add(releaseGatePackageLevel(channel, "error", "warning", "warning"), "packageProvenance.sourceContainerType should be pak or iostore, not unknown.");
    if (!sourceBasename) add(releaseGatePackageLevel(channel), "packageProvenance should record the original source container basename.");
    if (!tool || tool === "unknown" || tool === "unverified") add(releaseGatePackageLevel(channel, "error", "warning", "warning"), "packageProvenance.packagingTool should name repak or retoc.");
    if (!toolVersion) add(releaseGatePackageLevel(channel), "packageProvenance.packagingToolVersion is missing.");
    if (!toolPath) add(releaseGatePackageLevel(channel, "error", "warning", "warning"), "packageProvenance.packagingToolPath is missing or not recorded.");
    if (!engineEvidence) add(releaseGatePackageLevel(channel, "error", "warning", "warning"), "packageProvenance.gameEngineEvidence should record the checked Windrose build/UE metadata.");
    if (iostoreObserved && sourceType && sourceType !== "iostore") add("error", "IoStore sidecars are present, so packageProvenance.sourceContainerType should be iostore.");
    if (sourceType === "iostore" && tool && tool !== "retoc") add("error", "IoStore-sourced packages should record retoc as the packaging tool unless a newer package-load test proves another route.");
    if (sourceType === "pak" && !iostoreObserved && tool && tool !== "repak") add(releaseGatePackageLevel(channel, "error", "warning", "warning"), "Plain pak-sourced packages should record repak as the packaging tool unless a package-load test proves another route.");
    if (declaredSidecars.length) {
      const missingDeclared = observedSidecars.filter((item) => !declaredSidecars.includes(item));
      if (missingDeclared.length) add(releaseGatePackageLevel(channel), `packageProvenance.outputSidecars omits observed sidecar(s): ${missingDeclared.join(", ")}.`);
    } else if (observedSidecars.length) {
      add(releaseGatePackageLevel(channel), "packageProvenance.outputSidecars should list the shipped sidecars.");
    }
    if (/\b4\.27\b|UE_4\.27/i.test(`${toolVersion} ${toolPath} ${engineEvidence}`)) add("error", "Provenance mentions UE 4.27. Current local evidence does not support requiring UE 4.27 for Windrose.");
    if (/\b5\.7\b|UE_5\.7/i.test(`${toolVersion} ${toolPath}`) && /\b5\.6\b|UE 5\.6|UE5\.6/i.test(engineEvidence)) {
      add("warning", "Packaging tool appears to be UE 5.7 while engine evidence says Windrose UE 5.6.x; require package-load proof before sharing.");
    }
    if (!findings.some((item) => item.level === "error" && item.category === "release-archive")) {
      add("ok", "Package provenance is present for the declared pak/IoStore surface.");
    }
  }

  return {
    archivePath,
    archiveFileName: archivePath ? path.basename(archivePath) : "",
    packageRoot: root,
    packageRelativeRoot: relFromProject(root),
    manifestFiles: records.map((record) => ({
      relativePath: record.relativePath,
      role: record.role,
      exists: record.exists,
      sizeBytes: record.sizeBytes,
      sha256: record.sha256,
      manifestSha256: record.entry?.sha256 || "",
      manifestSizeBytes: record.entry?.sizeBytes ?? null
    })),
    pakFamilies: families.map((family) => ({ basename: family.basename, extensions: family.extensions })),
    provenance,
    findings
  };
}

function releaseGateBuildReleaseNotes(details, manifest, verdict, evidence, archiveSummary) {
  const name = manifest?.displayName || manifest?.id || details.name || "Windrose mod";
  const id = manifest?.id || details.name || "unknown";
  const version = manifest?.version || details.version || "unknown";
  const lines = [
    `# ${name} ${version} Release Notes`,
    "",
    `Mod ID: ${id}`,
    `Release channel: ${manifest?.releaseChannel || "missing"}`,
    `Confidence: ${manifest?.confidence || "missing"}`,
    `Workbench build: ${manifest?.workbenchBuild || "not recorded"}`,
    `Game version/tested date: ${manifest?.gameVersionTested || "not recorded"}`,
    `Release Gate verdict: ${verdict?.label || "not checked"}`,
    "",
    "## Summary",
    manifest?.summary || "Add a short player-facing summary before sharing.",
    "",
    "## Install Targets",
    (manifest?.installTargets || []).length ? (manifest.installTargets || []).map((target) => `- ${target}`).join("\n") : "- not recorded",
    "",
    "## Package Files"
  ];
  const files = archiveSummary?.manifestFiles || [];
  if (files.length) {
    for (const file of files.slice(0, 40)) {
      const hash = file.manifestSha256 || file.sha256 || "";
      const size = file.manifestSizeBytes ?? file.sizeBytes ?? "";
      lines.push(`- ${file.relativePath} (${file.role || "file"}, ${size || "unknown"} bytes, sha256 ${hash ? hash.slice(0, 16) : "missing"})`);
    }
    if (files.length > 40) lines.push(`- ${files.length - 40} more file(s) omitted from this draft.`);
  } else {
    lines.push("- No manifest file list was available.");
  }
  const provenance = archiveSummary?.provenance || {};
  const sourceTrust = communitySourceTrustRecord(manifest || {});
  const entryBehavior = communityEntryBehaviorRecord(manifest || {});
  lines.push(
    "",
    "## Provenance",
    `- Source container type: ${provenance.sourceContainerType || provenance.sourceType || "not recorded"}`,
    `- Source container basename: ${provenance.sourceContainerBasename || provenance.originalBasename || "not recorded"}`,
    `- Packaging tool: ${provenance.packagingTool || provenance.tool || "not recorded"}`,
    `- Packaging tool version: ${provenance.packagingToolVersion || provenance.toolVersion || "not recorded"}`,
    `- Output sidecars: ${releaseGateSidecarList(provenance.outputSidecars || provenance.sidecars || provenance.outputSidecarExtensions).join(", ") || "not recorded"}`,
    `- Engine evidence: ${provenance.gameEngineEvidence || provenance.engineEvidence || provenance.windroseBuildEvidence || "not recorded"}`,
    "",
    "## Community Source And Entry Behavior",
    `- Source trust: ${sourceTrust.status || "not declared"}${sourceTrust.checkedDate ? `, checked ${sourceTrust.checkedDate}` : ""}${sourceTrust.evidenceLabel ? `, ${sourceTrust.evidenceLabel}` : ""}`,
    `- Source URL: ${sourceTrust.sourceUrl || "not recorded"}`,
    `- Entry behavior: ${entryBehavior.kind || "not declared"}`,
    "",
    "## Support Triage",
    "- If a player reports a fatal error after install, ask about DLSS, frame generation, and upscaler state before assuming this package is the only cause. This is a community-claim support hint, not a guaranteed fix.",
    "",
    "## Test Evidence"
  );
  const provenEvidence = (evidence || []).filter((item) => item.exists);
  if (provenEvidence.length) {
    for (const item of provenEvidence.slice(0, 12)) {
      lines.push(`- ${item.sessionId || path.basename(item.summaryPath || "")}: ${item.result || "result not stated"} (${item.summaryPath ? relFromProject(item.summaryPath) : "no path"})`);
    }
  } else {
    lines.push("- No linked session summary was found.");
  }
  lines.push(
    "",
    "## Known Risks",
    (manifest?.knownRisks || []).length ? (manifest.knownRisks || []).map((risk) => `- ${risk}`).join("\n") : "- No knownRisks were listed in mod.json.",
    "",
    "## Uninstall",
    manifest?.uninstall?.notes || `Strategy: ${manifest?.uninstall?.strategy || "not recorded"}. Remove only files listed in mod.json unless a session says otherwise.`
  );
  return lines.join("\n");
}

function releaseArchiveSafeToken(value, fallback = "release") {
  return safeFileStem(String(value || "").trim() || fallback, fallback).replace(/^_+|_+$/g, "") || fallback;
}

function releaseArchiveVersionToken(value) {
  const raw = String(value || "0.0.0").trim().replace(/^v/i, "");
  return releaseArchiveSafeToken(raw || "0.0.0", "0.0.0");
}

function releaseArchiveNormalizeRelative(value) {
  return String(value || "").replace(/\\/g, "/").replace(/^\/+/, "");
}

function releaseArchiveJoin(...parts) {
  return parts
    .map((part) => releaseArchiveNormalizeRelative(part).replace(/^\/+|\/+$/g, ""))
    .filter(Boolean)
    .join("/");
}

function releaseArchivePlanRelative(entry, manifest) {
  const relativePath = releaseArchiveNormalizeRelative(entry?.relativePath || "");
  const basename = path.basename(relativePath);
  const ext = path.extname(relativePath).toLowerCase();
  const role = String(entry?.installRole || entry?.role || "").toLowerCase();
  const target = releaseArchiveNormalizeRelative(entry?.targetFolder || "");
  if (/^files\/(pak|ue4ss)\//i.test(relativePath)) return { relativePath, confidence: "already-release-shaped", notes: "Manifest path already uses release archive layout." };
  if ([".pak", ".ucas", ".utoc"].includes(ext) || role.includes("pak") || /^R5\/Content\/Paks\/~mods$/i.test(target)) {
    return { relativePath: releaseArchiveJoin("files/pak", basename), confidence: "strong", notes: "Pak/IoStore file belongs in files/pak for release archives." };
  }
  const runtimeTarget = target.match(/^ue4ss\/Mods\/([^/]+)(?:\/(.+))?$/i) || target.match(/^R5\/Binaries\/Win64\/ue4ss\/Mods\/([^/]+)(?:\/(.+))?$/i);
  if (runtimeTarget) {
    return {
      relativePath: releaseArchiveJoin("files/ue4ss", runtimeTarget[1], runtimeTarget[2] || "", basename),
      confidence: "strong",
      notes: "UE4SS targetFolder maps cleanly into files/ue4ss for release archives."
    };
  }
  const stagedRuntime = relativePath.match(/^(?:stage|source)\/ue4ss\/([^/]+)\/(.+)$/i);
  if (stagedRuntime) {
    return {
      relativePath: releaseArchiveJoin("files/ue4ss", stagedRuntime[1], stagedRuntime[2]),
      confidence: "inferred",
      notes: "UE4SS path inferred from source/stage layout; confirm the manifest targetFolder before packaging."
    };
  }
  const plannedType = String(manifest?.plannedGeneratedModType || manifest?.modType || "").toLowerCase();
  if (/pak|iostore/.test(plannedType) && basename) {
    return { relativePath: releaseArchiveJoin("files/pak", basename), confidence: "inferred", notes: "Pak/IoStore-like mod type inferred this file should ship under files/pak; review before packaging." };
  }
  return { relativePath: releaseArchiveJoin("files/misc", basename || "unknown-file"), confidence: "needs-review", notes: "Workbench could not infer a clean public archive lane for this manifest file." };
}

function releaseArchivePlanRecords(root, manifest) {
  const records = [];
  for (const entry of manifest?.files || []) {
    const sourceRelativePath = releaseArchiveNormalizeRelative(entry?.relativePath || "");
    if (!sourceRelativePath) continue;
    const sourcePath = path.resolve(root, sourceRelativePath);
    const planned = releaseArchivePlanRelative(entry, manifest);
    const record = {
      kind: "manifest-file",
      sourceRelativePath,
      sourceDisplayPath: releaseArchiveJoin(relFromProject(root), sourceRelativePath),
      sourcePath,
      archiveRelativePath: planned.relativePath,
      archivePath: planned.relativePath,
      installRole: entry.installRole || entry.role || "",
      targetFolder: entry.targetFolder || "",
      confidence: planned.confidence,
      notes: planned.notes,
      exists: false,
      sizeBytes: null,
      sha256: "",
      ext: path.extname(sourceRelativePath).toLowerCase(),
      entry
    };
    try {
      assertInside(root, sourcePath);
      if (fs.existsSync(sourcePath) && fs.statSync(sourcePath).isFile()) {
        const stat = fs.statSync(sourcePath);
        record.exists = true;
        record.sizeBytes = stat.size;
        record.sha256 = sha256File(sourcePath);
      }
    } catch (error) {
      record.error = error.message;
    }
    records.push(record);
  }
  return records;
}

function releaseArchiveDocRecords(root, details, topFolder) {
  const docs = [];
  const manifestSource = details.manifestPath || path.join(root, "manifest", "mod.json");
  docs.push({
    kind: "generated-manifest",
    title: "Generated release mod.json",
    sourceRelativePath: details.manifestPath ? relFromProject(details.manifestPath) : "manifest/mod.json",
    archivePath: releaseArchiveJoin(topFolder, "mod.json"),
    exists: Boolean(details.manifestPath && fs.existsSync(details.manifestPath)),
    required: true,
    notes: "Use the release-manifest preview because it rewrites manifest file paths to files/pak or files/ue4ss.",
    sourcePath: manifestSource
  });
  for (const fileName of ["README.md", "CHANGELOG.md"]) {
    const filePath = path.join(root, fileName);
    docs.push({
      kind: "release-doc",
      title: fileName,
      sourceRelativePath: relFromProject(filePath),
      archivePath: releaseArchiveJoin(topFolder, fileName),
      exists: fs.existsSync(filePath),
      required: true,
      notes: fs.existsSync(filePath) ? "Copy this top-level release document into the archive." : "Create this top-level release document before sharing.",
      sourcePath: filePath
    });
  }
  return docs;
}

function releaseArchiveManifestPreview(manifest, fileRecords) {
  if (!manifest) return null;
  const preview = JSON.parse(JSON.stringify(manifest));
  preview.files = fileRecords.map((record) => {
    const next = { ...(record.entry || {}) };
    next.relativePath = record.archiveRelativePath;
    if (record.exists) {
      next.sizeBytes = record.sizeBytes;
      next.sha256 = record.sha256;
    }
    return next;
  });
  return preview;
}

function releaseArchiveObservedFamilies(fileRecords) {
  const manifestRecords = fileRecords.map((record) => ({
    ...record,
    relativePath: record.archiveRelativePath,
    basename: path.parse(path.basename(record.archiveRelativePath)).name
  }));
  return releaseGatePackageFamilies(manifestRecords);
}

function releaseArchiveProvenanceChecklist(manifest, families, settings) {
  const provenance = releaseGateProvenance(manifest);
  const observedSidecars = [...new Set((families || []).flatMap((family) => family.extensions || []))].sort();
  const hasIoStore = observedSidecars.includes("ucas") || observedSidecars.includes("utoc");
  const pakLike = observedSidecars.length > 0 || /pak|iostore/i.test(String(manifest?.modType || manifest?.plannedGeneratedModType || ""));
  const expectedSourceType = hasIoStore || /iostore/i.test(String(manifest?.modType || manifest?.plannedGeneratedModType || "")) ? "iostore" : (pakLike ? "pak" : "");
  const expectedTool = expectedSourceType === "iostore" ? "retoc" : expectedSourceType === "pak" ? "repak" : "";
  const field = (key, label, value, expected, notes, level = "warning") => ({
    key,
    label,
    value: value || "",
    expected: expected || "",
    status: value ? "present" : pakLike ? "missing" : "not-needed",
    level: value || !pakLike ? "info" : level,
    notes
  });
  const sourceType = String(provenance.sourceContainerType || provenance.sourceType || "").trim();
  const sourceBasename = String(provenance.sourceContainerBasename || provenance.originalBasename || provenance.sourceContainer || "").trim();
  const tool = String(provenance.packagingTool || provenance.tool || "").trim();
  const toolVersion = String(provenance.packagingToolVersion || provenance.toolVersion || "").trim();
  const toolPath = String(provenance.packagingToolPath || provenance.toolPath || "").trim();
  const engineEvidence = String(provenance.gameEngineEvidence || provenance.engineEvidence || provenance.windroseBuildEvidence || "").trim();
  const declaredSidecars = releaseGateSidecarList(provenance.outputSidecars || provenance.sidecars || provenance.outputSidecarExtensions);
  const checklist = [
    field("sourceContainerType", "Source container type", sourceType, expectedSourceType, "Record whether the original cooked source came from a plain pak or IoStore sidecar set."),
    field("sourceContainerBasename", "Original basename", sourceBasename, families?.[0]?.basename || "", "Record the original source container basename before repacking."),
    field("packagingTool", "Packaging tool", tool, expectedTool, "Plain pak routes should use repak; IoStore routes should use retoc unless a package-load test proves otherwise."),
    field("packagingToolVersion", "Tool version", toolVersion, "", "Record the exact repak/retoc version or build used."),
    field("packagingToolPath", "Tool path", toolPath, settings.UnrealPakPath || settings.IoStoreUtilitiesModulePath || "", "Record the exact executable path used for the generated package."),
    field("gameEngineEvidence", "Windrose engine/build evidence", engineEvidence || manifest?.gameVersionTested || "", "Windrose has local UE5.6.1 evidence; do not assume UE4.27 without a newer proof."),
    field("outputSidecars", "Output sidecars", declaredSidecars.join(", "), observedSidecars.join(", "), "List the sidecars that the archive ships, such as pak or pak, ucas, utoc.")
  ];
  for (const item of checklist) {
    if (item.key === "sourceContainerType" && sourceType && expectedSourceType && sourceType.toLowerCase() !== expectedSourceType) {
      item.status = "review";
      item.level = "warning";
      item.notes = `Observed archive shape suggests ${expectedSourceType}, but manifest says ${sourceType}.`;
    }
    if (item.key === "packagingTool" && tool && expectedTool && tool.toLowerCase() !== expectedTool) {
      item.status = "review";
      item.level = "warning";
      item.notes = `Expected ${expectedTool} for this source shape unless package-load evidence proves ${tool}.`;
    }
    if (item.key === "outputSidecars" && observedSidecars.length && declaredSidecars.length) {
      const missing = observedSidecars.filter((sidecar) => !declaredSidecars.includes(sidecar));
      if (missing.length) {
        item.status = "review";
        item.level = "warning";
        item.notes = `Manifest omits observed sidecar(s): ${missing.join(", ")}.`;
      }
    }
  }
  return checklist;
}

function releaseArchiveHelperText(report) {
  const lines = [
    `Release Archive Helper: ${report.name} ${report.version}`,
    `Recommended archive: ${report.recommendedArchiveDisplayPath}`,
    `Top-level folder: ${report.topLevelFolder}`,
    `Readiness: ${report.ready ? "ready to build after human review" : "review needed"} (${report.counts.errors} blocker(s), ${report.counts.warnings} caution(s))`,
    "",
    "Archive shape:",
    ...report.docRecords.map((item) => `  - ${item.archivePath} <= ${item.sourceRelativePath}${item.exists ? "" : " [missing]"}`),
    ...report.fileRecords.slice(0, 80).map((item) => `  - ${releaseArchiveJoin(report.topLevelFolder, item.archiveRelativePath)} <= ${item.sourceDisplayPath}${item.exists ? "" : " [missing]"}${item.confidence === "needs-review" ? " [review path]" : ""}`),
    report.fileRecords.length > 80 ? `  - ${report.fileRecords.length - 80} more file(s) omitted` : "",
    "",
    "Provenance:",
    ...report.provenanceChecklist.map((item) => `  - ${item.label}: ${item.value || "missing"}${item.expected ? ` | expected ${item.expected}` : ""} | ${item.notes}`),
    "",
    "Manual packaging outline:",
    ...report.manualSteps
  ];
  return lines.filter((line) => line !== "").join("\n");
}

function releaseArchiveHelperReport(inputPath, settings) {
  const subject = inspectReleaseSubject(inputPath);
  const details = subject.details;
  const root = details.root;
  const manifest = details.manifestSource === "package" ? details.manifest : null;
  const modId = releaseArchiveSafeToken(manifest?.id || details.name || path.basename(root), "WindroseMod");
  const versionToken = releaseArchiveVersionToken(manifest?.version || details.version || "0.0.0");
  const archiveName = subject.archivePath ? path.basename(subject.archivePath) : `${modId}_v${versionToken}.zip`;
  const topLevelFolder = modId;
  const workspaceRoot = workspaceModRootForPath(root);
  const distPath = subject.archivePath || (workspaceRoot ? path.join(workspaceRoot, "dist", archiveName) : path.join(root, "dist", archiveName));
  const workFolder = subject.archivePath
    ? path.join(path.dirname(subject.archivePath), "_releasework", topLevelFolder)
    : workspaceRoot ? path.join(workspaceRoot, "dist", "_releasework", topLevelFolder) : path.join(root, "dist", "_releasework", topLevelFolder);
  const docRecords = releaseArchiveDocRecords(root, details, topLevelFolder);
  const fileRecords = releaseArchivePlanRecords(root, manifest || {});
  const releaseManifestPreview = releaseArchiveManifestPreview(manifest, fileRecords);
  const families = releaseArchiveObservedFamilies(fileRecords);
  const provenanceChecklist = releaseArchiveProvenanceChecklist(manifest || {}, families, settings);
  const archiveSummary = manifest ? releaseGateArchiveSummary(subject, details, manifest) : { findings: [] };
  const localOnlySweep = subject.archivePath && manifest
    ? localOnlySweepReport({ mode: "release", path: root, maxDepth: 8 })
    : { ok: true, counts: { errors: 0, warnings: 0, info: 0 }, items: [] };
  const findings = [];
  const add = (level, category, message, extra = {}) => findings.push({ level, category, message, ...extra });
  if (!manifest) add("error", "manifest", "No canonical mod.json was found. Create or inspect a manifest-backed mod before shaping a release archive.");
  if (manifest?.releaseChannel === "lab" || manifest?.packageReady === false || manifest?.isInstallable === false) {
    add("warning", "release-state", "Manifest is lab, not package-ready, or not installable. Use this as a planning outline, not a public archive build.");
  }
  for (const doc of docRecords) {
    if (!doc.exists) add(doc.required ? "error" : "warning", "docs", `${path.basename(doc.archivePath)} is missing for the recommended archive shape.`, { path: doc.sourceRelativePath });
  }
  const missingFiles = fileRecords.filter((item) => !item.exists);
  for (const item of missingFiles.slice(0, 20)) add("error", "files", `Manifest file is missing: ${item.sourceRelativePath}`, { path: item.sourceRelativePath });
  if (missingFiles.length > 20) add("error", "files", `${missingFiles.length - 20} more manifest file(s) are missing.`);
  const reviewMappings = fileRecords.filter((item) => item.confidence === "needs-review" || item.confidence === "inferred");
  for (const item of reviewMappings.slice(0, 20)) add(item.confidence === "needs-review" ? "warning" : "info", "layout", `${item.sourceRelativePath} maps to ${item.archiveRelativePath}: ${item.notes}`, { path: item.sourceRelativePath });
  const archivePaths = new Map();
  for (const item of fileRecords) {
    const key = item.archiveRelativePath.toLowerCase();
    if (!archivePaths.has(key)) archivePaths.set(key, []);
    archivePaths.get(key).push(item.sourceRelativePath);
  }
  for (const [archivePath, sources] of archivePaths.entries()) {
    if (sources.length > 1) add("error", "layout", `Multiple manifest files map to ${archivePath}: ${sources.join(", ")}`);
  }
  const plannedManifestFileSet = new Set(fileRecords.map((item) => item.archiveRelativePath.toLowerCase()));
  for (const item of fileRecords) {
    const reason = releaseGateLocalOnlyReason(item.archiveRelativePath, plannedManifestFileSet);
    if (reason) add("error", "package-boundary", `${item.archiveRelativePath} should not be in the planned archive: ${reason}.`, { path: item.archiveRelativePath });
  }
  for (const family of families) {
    const exts = new Set(family.extensions || []);
    const hasIoStore = exts.has("ucas") || exts.has("utoc");
    if (hasIoStore && !(exts.has("pak") && exts.has("ucas") && exts.has("utoc"))) {
      add("error", "sidecars", `IoStore family ${family.basename} is incomplete; archive needs .pak, .ucas, and .utoc together.`);
    }
  }
  for (const item of provenanceChecklist) {
    if (item.level === "warning") add("warning", "provenance", `${item.label}: ${item.status}. ${item.notes}`);
  }
  if (subject.archivePath) {
    for (const item of (localOnlySweep.items || []).filter((entry) => entry.level !== "info").slice(0, 20)) {
      add(item.level, "local-only", `${item.path}: ${item.reason}`, { path: item.path });
    }
  }
  const manualSteps = [
    "Review this plan before running any command; it does not build the archive automatically.",
    `Create staging folder: ${relFromProject(workFolder)}`,
    `Write the release-manifest preview to: ${releaseArchiveJoin(relFromProject(workFolder), "mod.json")}`,
    `Copy README.md and CHANGELOG.md into: ${relFromProject(workFolder)}`,
    "Copy manifest files into the files/pak or files/ue4ss paths shown above.",
    `Create archive after review: ${relFromProject(distPath)}`,
    "Then select that .zip in the Workbench and run Validate Release against the built archive."
  ];
  const counts = {
    errors: findings.filter((item) => item.level === "error").length,
    warnings: findings.filter((item) => item.level === "warning").length,
    info: findings.filter((item) => item.level === "info").length,
    files: fileRecords.length,
    docs: docRecords.length,
    pakFamilies: families.length
  };
  const report = {
    ok: true,
    ready: counts.errors === 0 && counts.warnings === 0,
    checkedUtc: new Date().toISOString(),
    name: manifest?.displayName || details.name,
    id: manifest?.id || "",
    version: manifest?.version || details.version || "",
    root,
    relativeRoot: relFromProject(root),
    selectedArchivePath: subject.archivePath || "",
    recommendedArchiveName: archiveName,
    recommendedArchivePath: distPath,
    recommendedArchiveDisplayPath: relFromProject(distPath),
    workFolder,
    workFolderDisplayPath: relFromProject(workFolder),
    topLevelFolder,
    docRecords,
    fileRecords: fileRecords.map((item) => ({
      kind: item.kind,
      sourceRelativePath: item.sourceRelativePath,
      sourceDisplayPath: item.sourceDisplayPath,
      archiveRelativePath: item.archiveRelativePath,
      archivePath: releaseArchiveJoin(topLevelFolder, item.archiveRelativePath),
      installRole: item.installRole,
      targetFolder: item.targetFolder,
      confidence: item.confidence,
      notes: item.notes,
      exists: item.exists,
      sizeBytes: item.sizeBytes,
      sha256: item.sha256,
      ext: item.ext,
      error: item.error || ""
    })),
    pakFamilies: families.map((family) => ({ basename: family.basename, extensions: family.extensions })),
    provenance: releaseGateProvenance(manifest || {}),
    provenanceChecklist,
    releaseManifestPreview,
    releaseArchiveFindings: archiveSummary.findings || [],
    localOnlySweep: {
      ok: localOnlySweep.ok,
      counts: localOnlySweep.counts,
      blockingItems: (localOnlySweep.items || []).filter((item) => item.level !== "info").slice(0, 40)
    },
    findings,
    manualSteps,
    counts
  };
  report.planText = releaseArchiveHelperText(report);
  return report;
}

function releaseGateLocalOnlyReason(relativePath, manifestFileSet) {
  const relative = String(relativePath || "").replace(/\\/g, "/");
  const lower = relative.toLowerCase();
  const ext = path.extname(lower);
  if (/(^|\/)ue4ss\.log$/i.test(relative)) return "copied game log";
  if (/(^|\/)settings\.json$/i.test(relative) && !manifestFileSet.has(lower)) return "unlisted settings.json may be machine-specific";
  if (/(^|\/)(backups|packagecache|fmodel|saveprofiles|_local_crash_dumps)(\/|$)/i.test(relative)) return "local-only evidence/cache folder";
  if (/(^|\/)(agent edit|character-editor-agent|charactereditoragent|presets|raw)(\/|$)/i.test(lower)) return "local Character Editor Agent raw export or preset folder";
  if (/^_analysis\/(windroseassetlibrary|windrosecompanion|uploaded-mods)(\/|$)/i.test(lower)) return "local-only research/evidence folder";
  if (/^_analysis\/windrosemodworkbench\/sessions(\/|$)/i.test(lower)) return "generated Workbench session evidence";
  if (/\b[a-f0-9]{32}\b/i.test(relative)) return "save UUID or raw Character Editor export identifier";
  if (/(^|\/)(backups|game_zip_backups)\.csv$/i.test(relative)) return "Character Editor backup inventory/list";
  if (/(^|\/)dist\/.+\.(zip|7z|rar|pak|ucas|utoc)$/i.test(relative)) return "generated package output in dist";
  if ([".dmp", ".log", ".tmp", ".bak", ".sav", ".save", ".sqlite", ".db", ".rocksdb", ".uasset", ".uexp", ".ubulk"].includes(ext)) return "local-only, raw game, save, dump, or temporary file";
  if ([".zip", ".7z", ".rar"].includes(ext)) return "archive/package output should not be inside another shareable package";
  if ([".pak", ".ucas", ".utoc"].includes(ext) && !manifestFileSet.has(lower)) return "generated package sidecar is not listed in mod.json files";
  if ([".exe", ".dll", ".pdb"].includes(ext) && !manifestFileSet.has(lower)) return "binary file is not listed in mod.json files";
  return "";
}

function releaseGateRuntimeScriptRecords(root) {
  const records = [];
  const seen = new Set();
  const add = (file, lane) => {
    const resolved = path.resolve(file);
    const key = resolved.toLowerCase();
    if (seen.has(key) || !fs.existsSync(resolved) || !fs.statSync(resolved).isFile()) return;
    seen.add(key);
    const scriptsDir = path.dirname(resolved);
    const runtimeRoot = path.dirname(scriptsDir);
    const relativePath = relFromProject(resolved);
    const modName = path.basename(runtimeRoot);
    records.push({
      file: resolved,
      relativePath,
      lane,
      modName,
      runtimeRoot,
      text: fs.readFileSync(resolved, "utf8"),
      configPath: path.join(scriptsDir, "config.txt"),
      configText: fs.existsSync(path.join(scriptsDir, "config.txt")) ? fs.readFileSync(path.join(scriptsDir, "config.txt"), "utf8") : "",
      runtimeReadmeText: ["README.md", "README.txt"]
        .map((name) => path.join(runtimeRoot, name))
        .filter((candidate) => fs.existsSync(candidate))
        .map((candidate) => fs.readFileSync(candidate, "utf8"))
        .join("\n\n")
    });
  };
  if (fs.existsSync(path.join(root, "Scripts", "main.lua"))) add(path.join(root, "Scripts", "main.lua"), "package-root");
  for (const file of walkFilesLimited(root, 7)) {
    if (!/Scripts[\\/]main\.lua$/i.test(file)) continue;
    const relative = path.relative(root, file).replace(/\\/g, "/");
    if (/^(source|stage|files)\/ue4ss\//i.test(relative)) add(file, relative.split("/")[0].toLowerCase());
  }
  return records;
}

function releaseGateCompactText(value) {
  if (value === undefined || value === null) return "";
  if (typeof value === "string") return value;
  try {
    return JSON.stringify(value);
  } catch {
    return "";
  }
}

function releaseGateRuntimeLevel(channel, stableLevel = "error", scoutLevel = "warning", labLevel = "warning") {
  if (channel === "stable") return stableLevel;
  if (channel === "scout") return scoutLevel;
  return labLevel;
}

function runtimeSafetyPromiseRecords(manifest) {
  const records = [];
  const add = (scope, value) => {
    if (!value || typeof value !== "object" || Array.isArray(value)) return;
    records.push({ scope, value });
  };
  add("manifest", manifest?.runtimeSafety);
  add("manifest", manifest?.safety);
  const variants = manifest?.variants;
  if (Array.isArray(variants)) {
    for (const variant of variants) {
      const name = variant?.id || variant?.name || variant?.runtimeModName || variant?.consoleCommand || `variant-${records.length + 1}`;
      add(`variant ${name}`, variant?.runtimeSafety);
      add(`variant ${name}`, variant?.safety);
    }
  } else if (variants && typeof variants === "object") {
    add("variants", variants.runtimeSafety);
    add("variants", variants.safety);
  }
  if (Array.isArray(manifest?.runtimeTargets)) {
    for (const target of manifest.runtimeTargets) {
      const name = target?.id || target?.name || target?.runtimeModName || target?.consoleCommand || `runtime-target-${records.length + 1}`;
      add(`runtime target ${name}`, target?.runtimeSafety);
      add(`runtime target ${name}`, target?.safety);
    }
  }
  return records;
}

function runtimeSafetyValue(records, keys) {
  for (const record of records || []) {
    for (const key of keys) {
      if (record?.value && Object.prototype.hasOwnProperty.call(record.value, key)) return record.value[key];
    }
  }
  return undefined;
}

function runtimeSafetyBoolean(records, keys) {
  const value = runtimeSafetyValue(records, keys);
  if (typeof value === "boolean") return value;
  if (typeof value === "number") return value !== 0;
  const textValue = String(value ?? "").trim().toLowerCase();
  if (!textValue) return undefined;
  if (/^(true|yes|on|enabled|1)$/.test(textValue)) return true;
  if (/^(false|no|off|disabled|0|none)$/.test(textValue)) return false;
  if (/\b(true|yes|on|enabled)\b/.test(textValue) && !/\b(false|no|off|disabled)\b/.test(textValue)) return true;
  if (/\b(false|no|off|disabled|manual-only|manual only|report-only|read-only)\b/.test(textValue)) return false;
  return undefined;
}

function runtimeSafetyList(records, keys) {
  const value = runtimeSafetyValue(records, keys);
  if (Array.isArray(value)) return value.map((item) => String(item || "").trim()).filter(Boolean);
  if (typeof value === "string") return value.split(/[\r\n,;]+/).map((item) => item.trim()).filter(Boolean);
  return [];
}

function runtimeSafetyKillSwitch(records) {
  const value = runtimeSafetyValue(records, ["killSwitch", "killSwitchHotkey", "disableHotkey"]);
  if (!value) return "";
  if (typeof value === "string") return value.trim();
  if (typeof value === "object") return String(value.hotkey || value.key || value.command || value.marker || "").trim();
  return String(value).trim();
}

function runtimeSafetyHasCaps(records) {
  const value = runtimeSafetyValue(records, ["scanCaps", "caps", "limits", "budgets"]);
  if (value && typeof value === "object") return Object.keys(value).length > 0;
  return runtimeSafetyList(records, ["scanCaps", "caps", "limits", "budgets"]).length > 0;
}

function runtimeSafetyPromiseFindings(records, channel, riskyRuntime, broadDiscovery, mutationSurface, loopsOrHooks) {
  const findings = [];
  const add = (level, message, extra = {}) => addReleaseGateItem(findings, level, "runtime-safety", message, extra);
  const safeModeDefault = runtimeSafetyBoolean(records, ["safeModeDefault", "safeMode"]);
  const startupMutation = runtimeSafetyBoolean(records, ["startupMutation", "startupWrites", "applyOnStartup"]);
  const startupLoops = runtimeSafetyBoolean(records, ["startupLoops", "repeatedLoopsDefault", "loopsDefault", "timersDefault"]);
  const manualOnly = runtimeSafetyBoolean(records, ["manualActivationOnly", "manualHotkeysOnly", "manualCommandsOnly"]);
  const broadDiscoveryDefault = runtimeSafetyBoolean(records, ["broadDiscoveryDefault", "broadScansDefault", "deepDiscoveryDefault"]);
  const protectedCalls = runtimeSafetyBoolean(records, ["protectedCalls", "pcall", "xpcall"]);
  const nilGuards = runtimeSafetyBoolean(records, ["nilGuards", "missingFieldGuards", "staleObjectGuards", "guardedReads"]);
  const mobileMutationAllowed = runtimeSafetyBoolean(records, ["mobileMutationAllowed", "mobileLanMutationCommandsAllowed"]);
  const inventoryMutation = runtimeSafetyBoolean(records, ["inventoryMutation", "saveMutation", "economyMutation", "currencyMutation"]);
  const killSwitch = runtimeSafetyKillSwitch(records);
  const capsPresent = runtimeSafetyHasCaps(records);
  const stableMarkers = runtimeSafetyList(records, ["stableMarkers", "logMarkers", "markers"]);
  const retiredScans = runtimeSafetyList(records, ["retiredUnsafeScans", "retiredScans", "disabledAfterCrashScans"]);

  if (!records.length && riskyRuntime) {
    add(releaseGateRuntimeLevel(channel, "error", "warning", "warning"), "Runtime risk was detected, but no explicit runtimeSafety manifest promises were found.");
    return findings;
  }
  if (!records.length) return findings;

  if (safeModeDefault === false) add(releaseGateRuntimeLevel(channel, "error", "error", "warning"), "runtimeSafety says safe mode is off by default.");
  if (safeModeDefault === true) add("ok", "runtimeSafety declares safe mode on by default.");
  if (riskyRuntime && safeModeDefault === undefined) add(releaseGateRuntimeLevel(channel, "error", "warning", "warning"), "runtimeSafety should declare safeModeDefault for risky runtime work.");

  if (startupMutation === true) add(releaseGateRuntimeLevel(channel, "error", "error", "warning"), "runtimeSafety says startup mutation is enabled.");
  if (startupMutation === false) add("ok", "runtimeSafety declares startup mutation off.");
  if (mutationSurface && startupMutation === undefined) add(releaseGateRuntimeLevel(channel, "error", "warning", "warning"), "runtimeSafety should explicitly declare startupMutation=false for runtime mutation surfaces.");

  if (startupLoops === true) add(releaseGateRuntimeLevel(channel, "error", "warning", "warning"), "runtimeSafety says loops/timers are on by default.");
  if (startupLoops === false) add("ok", "runtimeSafety declares loops/timers off by default.");
  if (loopsOrHooks && startupLoops === undefined && manualOnly !== true) add("warning", "runtimeSafety should declare loops/timers off by default or manual-only activation.");

  if (broadDiscoveryDefault === true) add(releaseGateRuntimeLevel(channel, "error", "error", "warning"), "runtimeSafety says broad/deep discovery is enabled by default.");
  if (broadDiscoveryDefault === false) add("ok", "runtimeSafety declares broad/deep discovery off by default.");
  if (broadDiscovery && broadDiscoveryDefault === undefined) add(releaseGateRuntimeLevel(channel, "error", "warning", "warning"), "runtimeSafety should declare broadDiscoveryDefault=false for broad discovery surfaces.");

  if ((broadDiscovery || loopsOrHooks) && !capsPresent) add(releaseGateRuntimeLevel(channel, "error", "warning", "warning"), "runtimeSafety should declare scanCaps/caps for discovery, hooks, or loops.");
  if (capsPresent) add("ok", "runtimeSafety declares scan/output caps or limits.");

  if ((broadDiscovery || mutationSurface || loopsOrHooks) && protectedCalls === false) add(releaseGateRuntimeLevel(channel, "error", "warning", "warning"), "runtimeSafety says protected calls are absent for risky runtime work.");
  if ((broadDiscovery || mutationSurface || loopsOrHooks) && protectedCalls === undefined) add("warning", "runtimeSafety should declare protectedCalls=true when source uses risky runtime reads, hooks, or mutation.");
  if (protectedCalls === true) add("ok", "runtimeSafety declares protected-call guards.");

  if ((broadDiscovery || mutationSurface || loopsOrHooks) && nilGuards === false) add(releaseGateRuntimeLevel(channel, "error", "warning", "warning"), "runtimeSafety says nil/missing-field guards are absent.");
  if ((broadDiscovery || mutationSurface || loopsOrHooks) && nilGuards === undefined) add("warning", "runtimeSafety should declare nil/missing-field guards for risky runtime work.");
  if (nilGuards === true) add("ok", "runtimeSafety declares nil/missing-field guards.");

  if ((mutationSurface || riskyRuntime) && !killSwitch) add(releaseGateRuntimeLevel(channel, "error", "warning", "warning"), "runtimeSafety should declare a kill/stop command or release-approved hotkey.");
  if (killSwitch && killSwitch.toUpperCase() === `F${12}`) add("error", "runtimeSafety killSwitch uses F12, which is reserved for Steam screenshots.");
  if (killSwitch && killSwitch.toUpperCase() !== `F${12}`) add("ok", `runtimeSafety declares kill switch: ${killSwitch}.`);

  if (mobileMutationAllowed === true) add("error", "runtimeSafety allows Mobile/LAN mutation; mobile access must stay read-only or bounded scout.");
  if (mobileMutationAllowed === false) add("ok", "runtimeSafety declares Mobile/LAN mutation commands disallowed.");
  if (inventoryMutation === true) add(releaseGateRuntimeLevel(channel, "error", "warning", "warning"), "runtimeSafety declares inventory/save/economy mutation; keep this lab-only until strong backup and rollback evidence exists.");

  if (riskyRuntime && stableMarkers.length < 3) add("warning", "runtimeSafety should list stable loaded/begin/end/warning/disabled markers.");
  if (stableMarkers.length >= 3) add("ok", `runtimeSafety lists stable markers: ${stableMarkers.slice(0, 6).join(", ")}.`);
  if (retiredScans.length) add("ok", `runtimeSafety records retired unsafe scan shape(s): ${retiredScans.slice(0, 6).join(", ")}.`);
  return findings;
}

function releaseGateRuntimeSafetyItemMatches(item, root, runtimeNames) {
  const itemPath = item.path ? path.resolve(projectDir, item.path) : "";
  if (itemPath && isInsideOrSame(root, itemPath)) return true;
  const mod = String(item.mod || "").toLowerCase();
  return Boolean(mod && runtimeNames.has(mod));
}

function releaseGateRuntimeSafetyFindings(details, manifest, combinedReadmeText, evidence, settings) {
  const findings = [];
  const add = (level, message, extra = {}) => addReleaseGateItem(findings, level, "runtime-safety", message, extra);
  const root = details.root;
  const channel = String(manifest?.releaseChannel || "").toLowerCase();
  const bridgeSources = manifest ? collectBridgeSourceObjects(manifest) : [];
  const scripts = releaseGateRuntimeScriptRecords(root);
  const runtimeFolders = manifest ? manifestRuntimeFolders({ manifest, modRoot: root, manifestPath: details.manifestPath || "" }) : [];
  const runtimeNames = new Set([
    ...runtimeFolders,
    ...scripts.map((record) => record.modName)
  ].filter(Boolean).map((name) => String(name).toLowerCase()));
  const runtimeLike = scripts.length
    || bridgeSources.length
    || /(ue4ss|runtime|hybrid)/i.test(String(manifest?.modType || details.kind || ""))
    || runtimeFolders.length;
  if (!runtimeLike) {
    add("ok", "No UE4SS/runtime safety surface was detected for this package.");
    return { findings, scriptsChecked: 0, runtimeNames: [...runtimeNames] };
  }
  if (!scripts.length) {
    add(releaseGateRuntimeLevel(channel, "error", "warning", "warning"), "This release looks runtime-shaped, but no selected source/stage/files UE4SS Scripts/main.lua was found for crash-guard inspection.");
  } else {
    add("ok", `Inspected ${scripts.length} selected UE4SS runtime script(s) for release safety.`);
  }

  const manifestSafetyText = releaseGateCompactText({
    knownRisks: manifest?.knownRisks || [],
    runtimeMarkers: manifest?.runtimeMarkers || {},
    testSessions: manifest?.testSessions || [],
    saveRisk: manifest?.saveRisk || {},
    bridgeCommands: manifest?.bridgeCommands || [],
    mobileSafeCommands: manifest?.mobileSafeCommands || [],
    desktopOnlyCommands: manifest?.desktopOnlyCommands || [],
    bridgeCommandAccess: manifest?.bridgeCommandAccess || {},
    variants: manifest?.variants || [],
    runtimeSafety: manifest?.runtimeSafety || manifest?.safety || {}
  });
  const scriptText = scripts.map((record) => record.text).join("\n\n");
  const configText = scripts.map((record) => record.configText).join("\n\n");
  const runtimeReadmeText = scripts.map((record) => record.runtimeReadmeText).join("\n\n");
  const docsText = `${combinedReadmeText}\n${runtimeReadmeText}\n${manifestSafetyText}\n${evidence.map((item) => `${item.result || ""}\n${item.text || ""}`).join("\n")}`;
  const allText = `${scriptText}\n${configText}\n${docsText}`;

  const sourceText = `${scriptText}\n${configText}`;
  const riskyCommands = [];
  const scoutCommands = [];
  for (const source of bridgeSources) {
    const profile = bridgeProfileFromManifestSource({ manifest, manifestPath: details.manifestPath, modRoot: root }, source);
    if (!profile) continue;
    for (const command of profile.safeCommands || []) {
      const tier = inferredBridgeCommandAccess(command, profile);
      if (tier === "scout") scoutCommands.push(`${profile.prefix} ${command}`);
      if (bridgeAccessAtLeast(tier, "mutating-lab")) riskyCommands.push(`${profile.prefix} ${command}`);
    }
  }

  const broadDiscovery = /\b(DumpAllActors|ForEachUObject|FindObjects|FindAllOf|StaticFindObject)\b|dump\s+all\s+actors|all-object|all object|all-property|all property|recursive widget|widget-tree|property catalog/i.test(sourceText);
  const highRiskBroadDiscovery = /\bDumpAllActors\b|dump\s+all\s+actors|FindAllOf\s*\(\s*["']Class["']\s*\)|\bForEachUObject\b|\bFindObjects\b|recursive widget|all-property|all property/i.test(sourceText);
  const activeBroadToggle = /(ENABLE_|ALLOW_|RUN_|AUTO_|USE_)[A-Z0-9_]*(SCAN|DUMP|DISCOVERY|STATIC|LOOKUP|PROBE)[A-Z0-9_]*\s*=\s*(true|1|yes|on)/i.test(configText);
  const safeModePresent = /\b(safe[-_ ]?mode|safeMode|SAFE_MODE|safe_mode)\b/i.test(allText);
  const safeModeOffDefault = /\b(safeMode|SAFE_MODE|safe_mode)\s*[:=]\s*(false|0|off)\b/i.test(configText)
    || /"safeModeDefault"\s*:\s*false/i.test(manifestSafetyText);
  const startupMutationOn = /\b(APPLY_ON_STARTUP|STARTUP_APPLY|AUTO_APPLY|RUN_ON_STARTUP)\s*[:=]\s*(true|1|yes|on)\b/i.test(sourceText);
  const startupMutationOff = /\b(APPLY_ON_STARTUP|STARTUP_APPLY|AUTO_APPLY|RUN_ON_STARTUP)\s*[:=]\s*(false|0|no|off)\b/i.test(sourceText)
    || /"startupMutation"\s*:\s*false/i.test(manifestSafetyText)
    || /startup[^.\n]{0,80}(off|disabled|false|report-only|manual)/i.test(allText);
  const mutationSurface = /(SetPropertyValue|:\s*Set\b|obj\s*\[[^\]]+\]\s*=|MagnetRadius\s*=|Damage\s*=|SkinnedAsset\s*=|Mesh\s*=|Inventory[^.\n]{0,60}=|itemParams[^.\n]{0,60}=|grant[-_ ]?(success|reward|currency)|reward[-_ ]?(grant|apply))/i.test(sourceText);
  const saveRiskSurface = /"saveRisk"\s*:\s*\{[^}]*"(low|medium|high|unknown)"/i.test(manifestSafetyText);
  const loopsOrHooks = /\b(LoopAsync|ExecuteWithDelay|RegisterHook)\b/i.test(sourceText);
  const capsPresent = /\b(MAX_|LIMIT|CAP|BUDGET|SAMPLE_LIMIT|COOLDOWN|INTERVAL|POLL_MS|RATE_LIMIT|MAX[A-Z0-9_]+|max_[a-z0-9_]+)\b/i.test(allText);
  const pcallPresent = /\b(pcall|xpcall)\b/i.test(sourceText);
  const nilGuardPresent = /\b(nil|type\s*\(|IsValid|missing|unavailable|guard|skip|pcall)\b/i.test(sourceText);
  const markersPresent = /\b(begin|end|loaded|warning|failed|skip|disabled-after|command-ack|command-received|last_result|handoff)\b/i.test(allText);
  const retiredUnsafe = /(disabled-after-crash|disabled-after-repeat-crash|retired|unsafe scan|crash-prone|do not re-enable|disabled by default|blocked after crash|crashed-retired)/i.test(allText);
  const labGateDoc = /\b(lab-only|lab only|private lab|controlled test|desktop-only|disabled by default|manual only|manualHotkeysOnly)\b/i.test(allText);
  const killSwitchField = manifestSafetyText.match(/"killSwitch"\s*:\s*"([^"]+)"/i)?.[1] || "";
  const killSwitchHotkey = Boolean(killSwitchField && killSwitchField.toUpperCase() !== `F${12}`)
    || /\bF(?:[1-9]|1[0-1])\b[^.\n]{0,80}\b(kill|disable|disarm|restore|stop)\b/i.test(allText)
    || /\b(kill switch|disable|disarm|restore|stop)\b[^.\n]{0,80}\bF(?:[1-9]|1[0-1])\b/i.test(allText);
  const killSwitchCommand = /\b(disable|disarm|stop|restore|safe)\b/i.test(docsText)
    && /\b(disable|disarm|stop|restore|safe)\b/i.test(sourceText);
  const crashPatternDoc = /(crash protection|crash guard|protected call|pcall|nil|missing-field|begin\/end|begin and end|safe mode|kill switch|retired|disabled-after)/i.test(docsText);
  const riskyRuntime = broadDiscovery || mutationSurface || loopsOrHooks || riskyCommands.length || scoutCommands.length;
  const runtimeSafetyPromises = runtimeSafetyPromiseRecords(manifest);
  findings.push(...runtimeSafetyPromiseFindings(runtimeSafetyPromises, channel, riskyRuntime, broadDiscovery, mutationSurface, loopsOrHooks));

  if (safeModeOffDefault) add(releaseGateRuntimeLevel(channel, "error", "error", "warning"), "Safe mode appears off by default. First boot in a new environment should stay conservative.");
  if (riskyRuntime && !safeModePresent) add(releaseGateRuntimeLevel(channel, "error", "warning", "warning"), "Runtime surface has risky scout/mutation/loop behavior but no obvious safe-mode default or documentation.");
  if (startupMutationOn) add(releaseGateRuntimeLevel(channel, "error", "error", "warning"), "Startup mutation appears enabled by default. Release-shaped runtime tools should boot report-only/manual.");
  if (mutationSurface && !startupMutationOff) add(releaseGateRuntimeLevel(channel, "error", "warning", "warning"), "Runtime mutation surface exists but startup writes are not clearly documented as off by default.");
  if (saveRiskSurface) add(releaseGateRuntimeLevel(channel, "error", "warning", "warning"), "Manifest marks save/world risk; release evidence should prove backup, rollback, and intended multiplayer/server boundary.");
  if ((mutationSurface || riskyCommands.length) && !killSwitchHotkey && !killSwitchCommand) add(releaseGateRuntimeLevel(channel, "error", "warning", "warning"), "Risky runtime behavior needs a documented kill/stop command or release-approved hotkey.");
  if (activeBroadToggle) add(releaseGateRuntimeLevel(channel, "error", "error", "warning"), "Broad scan/dump/discovery config appears enabled by default.");
  if (highRiskBroadDiscovery && !retiredUnsafe && !labGateDoc) add(releaseGateRuntimeLevel(channel, "error", "warning", "warning"), "High-risk broad object discovery appears without an explicit lab gate or retired-scan note.");
  if (broadDiscovery && !capsPresent) add(releaseGateRuntimeLevel(channel, "error", "warning", "warning"), "Broad object discovery appears without obvious scan/output caps.");
  if ((broadDiscovery || loopsOrHooks) && !pcallPresent) add(releaseGateRuntimeLevel(channel, "error", "warning", "warning"), "Runtime discovery/hooks are present without an obvious protected-call pattern.");
  if (broadDiscovery && !nilGuardPresent) add("warning", "Runtime discovery touches live objects without obvious nil/missing-field guards.");
  if (loopsOrHooks && !/(COOLDOWN|INTERVAL|POLL|STOP|DISABLE|ENABLED|MAX_|LIMIT|CAP)/i.test(allText)) add("warning", "Runtime loops/hooks are present without obvious interval, stop, or cap markers.");
  if (riskyRuntime && !markersPresent) add("warning", "Risky runtime work should log stable begin/end/warning/disabled markers.");
  if (riskyRuntime && !crashPatternDoc) add(releaseGateRuntimeLevel(channel, "error", "warning", "warning"), "README or manifest should document the UE4SS crash-protection pattern: kill switch, safe mode, caps, protected calls, guards, and retired unsafe routes.");
  if (retiredUnsafe) add("ok", "Retired or disabled-after-crash scan routes are documented.");
  if (broadDiscovery && capsPresent) add("ok", "Broad discovery references have visible cap/limit/budget markers.");
  if ((broadDiscovery || mutationSurface || loopsOrHooks) && pcallPresent && nilGuardPresent) add("ok", "Runtime source shows protected-call and guard markers around risky work.");
  if (riskyRuntime && (killSwitchHotkey || killSwitchCommand)) add("ok", "Runtime safety surface has an obvious kill switch or disable command.");
  if (riskyRuntime && safeModePresent && !safeModeOffDefault) add("ok", "Safe-mode language is present and not obviously off by default.");

  const selectedPretestSafety = runtimeSafetyReport(settings).items
    .filter((item) => ["error", "warning"].includes(item.level))
    .filter((item) => releaseGateRuntimeSafetyItemMatches(item, root, runtimeNames))
    .slice(0, 12);
  const seenImported = new Set(findings.map((item) => `${item.level}:${item.message}`.toLowerCase()));
  for (const item of selectedPretestSafety) {
    const key = `${item.level}:Pre-test runtime safety: ${item.message}`.toLowerCase();
    if (seenImported.has(key)) continue;
    add(item.level, `Pre-test runtime safety: ${item.message}`, {
      path: item.path,
      mod: item.mod,
      origin: item.origin,
      line: item.line
    });
    seenImported.add(key);
  }
  if (riskyRuntime && !findings.some((item) => item.level === "error" || item.level === "warning")) {
    add("ok", "Runtime safety, crash-guard, kill-switch, safe-mode, cap, and retired-scan checks are clear for the selected release surface.");
  }
  return { findings, scriptsChecked: scripts.length, runtimeNames: [...runtimeNames], explicitSafetyBlocks: runtimeSafetyPromises.length };
}

function releaseGateSensitiveEvidenceFindings(manifest, combinedReadmeText, evidence) {
  const findings = [];
  const add = (level, message, extra = {}) => addReleaseGateItem(findings, level, "test-evidence", message, extra);
  if (!manifest) return findings;
  const manifestText = releaseGateCompactText({
    id: manifest.id,
    displayName: manifest.displayName,
    summary: manifest.summary,
    sourceAssets: manifest.sourceAssets || [],
    knownRisks: manifest.knownRisks || [],
    saveRisk: manifest.saveRisk || {},
    testSessions: manifest.testSessions || [],
    gameplayTargets: manifest.gameplayTargets || [],
    variants: manifest.variants || []
  });
  const evidenceText = (evidence || []).map((item) => `${item.sessionId || ""}\n${item.result || ""}\n${item.summaryPath || ""}\n${item.text || ""}`).join("\n");
  const text = `${manifestText}\n${combinedReadmeText || ""}\n${evidenceText}`;
  const sensitiveTerms = [
    ["save", /\bsave(?:s|game|Risk)?\b|steam cloud|backup/i],
    ["inventory", /\binventor(?:y|ies)\b|itemParams|wallet/i],
    ["fleet", /\bfleet\b|\bship(?:s| loadout)?\b/i],
    ["recipe", /\brecipe(?:s)?\b|crafting/i],
    ["currency", /\bcurrency\b|piastre|guinea|coins?\b/i],
    ["world-storage", /\bworld[-_ ]?storage\b|storage inventory|container inventory/i]
  ];
  const matched = sensitiveTerms.filter(([, pattern]) => pattern.test(text)).map(([label]) => label);
  const saveRiskLevel = String(manifest.saveRisk?.level || "").toLowerCase();
  const evidenceClaim = /\b(evidence|proof|verified|confirmed|observed|tested|report|health|diff|fleet|worlds|inventory|save state)\b/i.test(text);
  const meaningfulClaim = matched.length && (evidenceClaim || (saveRiskLevel && saveRiskLevel !== "none-known"));
  if (!meaningfulClaim) return findings;
  const sourceMatches = [];
  if (/\b(Character Editor|Agent edit|Agent report|Agent health|Agent diff|Agent fleet|Agent worlds|agent `?(report|health|fleet|worlds|diff)|character-editor-evidence)\b/i.test(text)) {
    sourceMatches.push("Character Editor Agent");
  }
  if ((manifest.sourceAssets || []).length || /\bFModel\b|asset library/i.test(text)) sourceMatches.push("FModel/source asset");
  if (/\bUE4SS\b|UE4SS\.log|console bridge|runtime log|session summary|local-confirmed/i.test(text)) sourceMatches.push("UE4SS/session log");
  if (!sourceMatches.length) {
    add("warning", `Save/inventory/fleet/recipe/currency/world-storage claims need a linked evidence source. Matched sensitive surface: ${matched.join(", ")}.`);
  } else {
    add("ok", `Sensitive evidence claims cite linked source(s): ${[...new Set(sourceMatches)].join(", ")}.`);
  }
  if (sourceMatches.includes("Character Editor Agent") && !/\b(report|health|fleet|worlds|diff)\b/i.test(text)) {
    add("warning", "Character Editor Agent evidence is mentioned, but the command/report folder is not named. Link the report, health, fleet, worlds, or diff folder in the session summary.");
  }
  return findings;
}

function conflictRecordKey(record) {
  return path.resolve(record.manifestPath || record.modRoot || "").toLowerCase();
}

function conflictModInfo(record) {
  const manifest = record.manifest || {};
  return {
    id: String(manifest.id || path.basename(record.modRoot || "") || "unknown"),
    displayName: manifest.displayName || manifest.id || path.basename(record.modRoot || "") || "Unknown mod",
    folder: record.modRoot ? relFromProject(record.modRoot) : "",
    manifestPath: record.manifestPath ? relFromProject(record.manifestPath) : "",
    releaseChannel: manifest.releaseChannel || "",
    confidence: manifest.confidence || "",
    version: manifest.version || ""
  };
}

function normalizeConflictKey(value) {
  const text = String(value || "").replace(/\\/g, "/").replace(/\s+/g, " ").trim();
  if (!text) return "";
  return text.replace(/\/+/g, "/").toLowerCase();
}

function normalizeConflictSeverity(value, fallback = "warning") {
  const text = String(value || fallback).toLowerCase();
  if (["blocker", "blocked", "error", "critical"].includes(text)) return "error";
  if (["warning", "caution", "warn"].includes(text)) return "warning";
  return "info";
}

function normalizeCompatibilityStatus(value) {
  const text = String(value || "").trim().toLowerCase();
  if (["compatible", "intentional", "intentional-overlap", "acknowledged", "supported", "compatibility-patch", "coexists"].includes(text)) return text;
  if (["blocked", "incompatible", "conflict", "unsafe"].includes(text)) return "blocked";
  if (text) return text;
  return "unknown";
}

function compatibilityStatusIsIntentional(value) {
  return ["compatible", "intentional", "intentional-overlap", "acknowledged", "supported", "compatibility-patch", "coexists"].includes(normalizeCompatibilityStatus(value));
}

function splitCompatibilityList(value) {
  if (!value) return [];
  if (Array.isArray(value)) return value.flatMap(splitCompatibilityList);
  if (typeof value === "object") return splitCompatibilityList(value.id || value.name || value.modId || value.displayName || value.folder);
  return String(value).split(/[\r\n,;]+/).map((item) => item.trim()).filter(Boolean);
}

function resolveCompatibilityEvidencePath(value) {
  const raw = String(value || "").trim();
  if (!raw || /^https?:\/\//i.test(raw)) return { raw, path: raw, relativePath: raw, exists: false, external: /^https?:\/\//i.test(raw) };
  const candidates = [];
  if (path.isAbsolute(raw)) candidates.push(path.resolve(raw));
  candidates.push(path.resolve(projectDir, raw));
  for (const candidate of candidates) {
    if (!isInsideOrSame(projectDir, candidate)) continue;
    if (fs.existsSync(candidate)) return { raw, path: candidate, relativePath: relFromProject(candidate), exists: true, external: false };
  }
  const fallback = candidates.find((candidate) => isInsideOrSame(projectDir, candidate)) || path.resolve(projectDir, raw);
  return { raw, path: fallback, relativePath: isInsideOrSame(projectDir, fallback) ? relFromProject(fallback) : raw, exists: false, external: false };
}

function conflictModMatchTokens(record) {
  const info = conflictModInfo(record);
  const tokens = new Set([
    info.id,
    info.displayName,
    info.folder,
    path.basename(info.folder || ""),
    info.manifestPath
  ].map((item) => String(item || "").toLowerCase()).filter(Boolean));
  for (const folder of manifestRuntimeFolders(record)) tokens.add(String(folder || "").toLowerCase());
  return tokens;
}

function rawCompatibilityAcknowledgementItems(record) {
  const manifest = record.manifest || {};
  const groups = [];
  const addGroup = (value, source) => {
    if (Array.isArray(value)) groups.push({ value, source });
  };
  addGroup(manifest.compatibilityAcknowledgements, "compatibilityAcknowledgements");
  addGroup(manifest.conflictAcknowledgements, "conflictAcknowledgements");
  addGroup(manifest.overlapNotes, "overlapNotes");
  addGroup(manifest.compatibility?.acknowledgements, "compatibility.acknowledgements");
  addGroup(manifest.compatibility?.acknowledgedOverlaps, "compatibility.acknowledgedOverlaps");
  addGroup(manifest.compatibility?.intentionalOverlaps, "compatibility.intentionalOverlaps");
  addGroup(manifest.compatibility?.overlapNotes, "compatibility.overlapNotes");
  for (const declaration of manifest.conflicts || []) {
    if (declaration && typeof declaration === "object" && (declaration.compatibleWith || declaration.acknowledged || declaration.compatibilityStatus || declaration.status || declaration.evidence || declaration.summaryPath)) {
      groups.push({ value: [declaration], source: "conflicts" });
    }
  }
  return groups.flatMap((group) => group.value.map((item) => ({ item, source: group.source })));
}

function compatibilityAcknowledgementsForRecord(record) {
  const owner = conflictModInfo(record);
  return rawCompatibilityAcknowledgementItems(record)
    .map(({ item, source }) => {
      const value = typeof item === "string" ? { notes: item } : (item || {});
      const evidenceRaw = value.evidence || value.summaryPath || value.sessionPath || value.evidencePath || value.proof || value.link || "";
      const evidence = resolveCompatibilityEvidencePath(evidenceRaw);
      const status = normalizeCompatibilityStatus(value.status || value.compatibilityStatus || value.decision || value.compatibility || (value.acknowledged || value.compatible ? "acknowledged" : ""));
      return {
        owner,
        source,
        id: String(value.id || value.acknowledgementId || value.name || "").trim(),
        kind: String(value.kind || value.conflictKind || value.surface || value.type || "").trim(),
        key: String(value.key || value.conflictKey || value.target || value.assetPath || value.packagePath || value.pakBasename || value.runtimeModName || value.runtimeFolder || value.id || "").trim(),
        mods: splitCompatibilityList(value.mods || value.modIds || value.with || value.targets || value.targetMods || value.compatibleWith || value.mod || value.targetMod),
        status,
        evidence: evidence.relativePath || evidence.raw,
        evidenceExists: evidence.exists,
        evidenceExternal: evidence.external,
        evidenceLabel: String(value.evidenceLabel || value.label || (evidence.exists ? "local-confirmed" : "")).trim(),
        notes: String(value.notes || value.reason || value.explanation || value.summary || "").trim()
      };
    })
    .filter((item) => item.kind || item.key || item.mods.length || item.notes || item.evidence);
}

function compatibilityAcknowledgementMatches(ack, conflict, records) {
  const ackKind = normalizeConflictKey(ack.kind);
  const conflictKind = normalizeConflictKey(conflict.kind);
  if (ackKind && ackKind !== conflictKind && ackKind !== "any" && ackKind !== "all") return false;
  const ackKey = normalizeConflictKey(ack.key);
  const conflictKey = normalizeConflictKey(conflict.key);
  if (ackKey && ackKey !== "*" && conflictKey && !conflictKey.includes(ackKey) && !ackKey.includes(conflictKey)) return false;
  if (!ack.mods.length) return Boolean(ackKind || ackKey || ack.notes || ack.evidence);
  const conflictRecords = records.filter((record) => (conflict.mods || []).some((mod) => {
    const info = conflictModInfo(record);
    return info.id === mod.id && info.folder === mod.folder;
  }));
  const tokens = new Set(conflictRecords.flatMap((record) => [...conflictModMatchTokens(record)]));
  return ack.mods.some((mod) => tokens.has(String(mod || "").toLowerCase()));
}

function acknowledgementSummary(ack) {
  return {
    owner: ack.owner,
    source: ack.source,
    id: ack.id,
    status: ack.status,
    evidence: ack.evidence,
    evidenceExists: ack.evidenceExists,
    evidenceExternal: ack.evidenceExternal,
    evidenceLabel: ack.evidenceLabel,
    notes: ack.notes
  };
}

function applyCompatibilityAcknowledgements(conflicts, records) {
  const acknowledgements = records.flatMap((record) => compatibilityAcknowledgementsForRecord(record));
  return conflicts.map((conflict) => {
    const matches = acknowledgements.filter((ack) => compatibilityAcknowledgementMatches(ack, conflict, records));
    if (!matches.length) return conflict;
    const intentional = matches.some((ack) => compatibilityStatusIsIntentional(ack.status));
    const evidenceBacked = matches.some((ack) => ack.evidenceExists && compatibilityStatusIsIntentional(ack.status));
    const installOverwriteRisk = conflict.kind === "pak-basename" || conflict.kind === "ue4ss-folder";
    let level = conflict.level;
    let message = conflict.message;
    if (level === "warning" && intentional && evidenceBacked && !installOverwriteRisk) {
      level = "info";
      message = `${message} Evidence-backed compatibility acknowledgement is present; keep notes visible for reviewers.`;
    } else if (intentional && !evidenceBacked) {
      message = `${message} Compatibility acknowledgement exists but needs linked local evidence before this overlap can be treated as intentional.`;
    } else if (intentional && installOverwriteRisk) {
      message = `${message} Compatibility acknowledgement noted, but exact install overwrite risks remain blockers.`;
    }
    return {
      ...conflict,
      level,
      originalLevel: conflict.level,
      acknowledged: intentional,
      evidenceBacked,
      acknowledgements: matches.map(acknowledgementSummary)
    };
  });
}

function addConflictIndex(index, kind, key, record, source = "") {
  const normalized = normalizeConflictKey(key);
  if (!normalized) return;
  if (!index.has(kind)) index.set(kind, new Map());
  const byKey = index.get(kind);
  if (!byKey.has(normalized)) byKey.set(normalized, { kind, key: String(key).trim(), entries: [] });
  const group = byKey.get(normalized);
  const duplicate = group.entries.some((entry) => conflictRecordKey(entry.record) === conflictRecordKey(record) && entry.source === source);
  if (!duplicate) group.entries.push({ record, source });
}

function conflictUniqueMods(entries) {
  const byKey = new Map();
  for (const entry of entries) {
    const key = conflictRecordKey(entry.record);
    if (!byKey.has(key)) byKey.set(key, { ...conflictModInfo(entry.record), sources: [] });
    if (entry.source) byKey.get(key).sources.push(entry.source);
  }
  return [...byKey.values()].sort((a, b) => a.displayName.localeCompare(b.displayName));
}

function conflictKindLabel(kind) {
  return {
    "pak-basename": "Pak/IoStore basename",
    "cooked-asset": "Cooked asset path",
    "ue4ss-folder": "UE4SS folder",
    "load-order": "Load-order space",
    "gameplay-target": "Gameplay target",
    "archive-layout": "Built archive layout",
    declared: "Declared conflict"
  }[kind] || kind;
}

function conflictKindLevel(kind, key = "") {
  if (kind === "pak-basename" || kind === "ue4ss-folder") return "error";
  if (kind === "load-order" && /^load-order-band:/i.test(key)) return "info";
  return "warning";
}

function conflictMessage(kind, key, mods) {
  const names = mods.map((mod) => mod.displayName || mod.id).join(", ");
  if (kind === "pak-basename") return `Multiple mods install the same pak/IoStore basename '${key}': ${names}. Only one package family may win cleanly.`;
  if (kind === "ue4ss-folder") return `Multiple mods claim the same UE4SS mod folder '${key}': ${names}. This is an install-time overwrite risk.`;
  if (kind === "cooked-asset") return `Multiple mods reference the same cooked asset path '${key}': ${names}. Check load order or build a compatibility patch.`;
  if (kind === "load-order") return `Multiple mods share ${key}: ${names}. Review intended load order before release.`;
  if (kind === "gameplay-target") return `Multiple mods target the same gameplay area '${key}': ${names}. Review behavior overlap before release.`;
  return `Potential conflict on '${key}': ${names}.`;
}

function conflictRecordFromDetails(details) {
  if (!details?.manifest || details.manifestSource !== "package") return null;
  return {
    modRoot: details.root,
    manifestPath: details.manifestPath || path.join(details.root, "manifest", "mod.json"),
    manifest: details.manifest
  };
}

function addSelectedConflictRecord(records, details) {
  const selected = conflictRecordFromDetails(details);
  if (!selected) return null;
  const selectedKey = conflictRecordKey(selected);
  const exists = records.some((record) => conflictRecordKey(record) === selectedKey || path.resolve(record.modRoot || "").toLowerCase() === path.resolve(selected.modRoot || "").toLowerCase());
  if (!exists) records.push(selected);
  return records.find((record) => conflictRecordKey(record) === selectedKey) || selected;
}

function manifestPakBasenames(manifest) {
  const basenames = new Set();
  for (const entry of manifest?.files || []) {
    const fileName = String(entry?.relativePath || entry?.fileName || entry?.name || "");
    const ext = path.extname(fileName).toLowerCase();
    if ([".pak", ".ucas", ".utoc"].includes(ext)) basenames.add(path.parse(path.basename(fileName)).name);
  }
  return [...basenames];
}

function manifestCookedAssetPaths(manifest) {
  const assets = new Set();
  const add = (value) => {
    const text = String(value || "").replace(/\\/g, "/").trim();
    if (/^\/(game|r5businessrules|r5)\//i.test(text)) assets.add(text);
  };
  for (const entry of manifest?.sourceAssets || []) {
    add(entry?.assetPath);
    add(entry?.objectPath);
    add(entry?.packagePath);
  }
  for (const entry of manifest?.files || []) {
    const relative = String(entry?.relativePath || "").replace(/\\/g, "/");
    if (/\.(uasset|uexp|ubulk)$/i.test(relative)) add(`/${relative.replace(/^.*?Content\//i, "Game/").replace(/\.(uasset|uexp|ubulk)$/i, "")}`);
  }
  return [...assets];
}

function manifestRuntimeFolders(record) {
  const names = new Set(manifestRuntimeModNames(record.manifest));
  for (const source of collectBridgeSourceObjects(record.manifest)) {
    const explicit = source?.runtimeModName || source?.runtimeModFolder || source?.dashboardBridge?.runtimeModName || source?.dashboardBridge?.runtimeModFolder || source?.path || source?.runtimePath;
    if (explicit || firstBridgePrefix(record.manifest, source)) names.add(runtimeModNameFromManifest(record, source));
  }
  for (const lane of ["source", "stage", "files"]) {
    const ue4ssRoot = path.join(record.modRoot || "", lane, "ue4ss");
    if (!fs.existsSync(ue4ssRoot)) continue;
    for (const child of fs.readdirSync(ue4ssRoot, { withFileTypes: true })) {
      if (child.isDirectory() && fs.existsSync(path.join(ue4ssRoot, child.name, "Scripts"))) names.add(child.name);
    }
  }
  return [...names].filter(Boolean);
}

function manifestLoadOrderKeys(manifest) {
  const keys = [];
  const prefix = String(manifest?.loadOrder?.prefix || "").trim();
  if (prefix) {
    keys.push(`load-order-prefix:${prefix}`);
    const number = Number(prefix);
    if (Number.isFinite(number)) keys.push(`load-order-band:${Math.floor(number / 100) * 100}-${Math.floor(number / 100) * 100 + 99}`);
  }
  const hint = String(manifest?.loadOrder?.hint || "").trim();
  if (hint) keys.push(`load-order-hint:${hint}`);
  return keys;
}

function gameplayTargetValuesFromString(keyPath, value) {
  const text = String(value || "").replace(/\s+/g, " ").trim();
  if (!text) return [];
  if (/^\/(game|r5businessrules|r5|script)\//i.test(text)) return [text];
  if (text.length > 180) return [];
  if (/(currency|resource|enemy|merchant|vendor|spawner|loot|recipe|item|target|groups?)/i.test(keyPath) && /[,;\n]/.test(String(value))) {
    return String(value).split(/[,;\n]+/).map((item) => item.trim()).filter((item) => item.length >= 3 && item.length <= 80);
  }
  return [text];
}

function collectGameplayTargets(value, out = [], pathParts = [], depth = 0) {
  if (!value || depth > 7) return out;
  if (Array.isArray(value)) {
    for (const item of value) collectGameplayTargets(item, out, pathParts, depth + 1);
    return out;
  }
  if (typeof value !== "object") {
    const keyPath = pathParts.join(".");
    if (/(gameplay|target|targets|scope|resource|currency|enemy|merchant|vendor|spawner|loot|recipe|buyer|booth|visual|widget|inventory|item|status|effect|asset)/i.test(keyPath)) {
      for (const target of gameplayTargetValuesFromString(keyPath, value)) out.push(`${pathParts[pathParts.length - 1] || "target"}:${target}`);
    }
    return out;
  }
  for (const [key, child] of Object.entries(value)) collectGameplayTargets(child, out, [...pathParts, key], depth + 1);
  return out;
}

function manifestGameplayTargets(manifest) {
  const targets = new Set();
  for (const entry of manifest?.sourceAssets || []) {
    for (const value of [entry?.target, entry?.runtimeTarget, entry?.rowName]) {
      if (value) targets.add(`target:${value}`);
    }
  }
  for (const value of collectGameplayTargets({
    variants: manifest?.variants,
    runtimeTargets: manifest?.runtimeTargets,
    assetTargets: manifest?.assetTargets,
    buildGate: manifest?.buildGate
  })) {
    targets.add(value);
  }
  return [...targets];
}

function declaredConflictItems(records) {
  const byId = new Map();
  for (const record of records) {
    const info = conflictModInfo(record);
    byId.set(info.id.toLowerCase(), record);
    byId.set(info.displayName.toLowerCase(), record);
    byId.set(path.basename(record.modRoot || "").toLowerCase(), record);
    for (const folder of manifestRuntimeFolders(record)) byId.set(folder.toLowerCase(), record);
  }
  const items = [];
  for (const record of records) {
    const manifest = record.manifest || {};
    const owner = conflictModInfo(record);
    for (const declaration of manifest.conflicts || []) {
      const id = String(declaration?.id || declaration?.target || declaration?.modId || "").trim();
      if (!id) continue;
      const matched = byId.get(id.toLowerCase());
      const matchedKey = matched ? conflictRecordKey(matched) : "";
      if (matchedKey && matchedKey === conflictRecordKey(record)) continue;
      const declaredSeverity = normalizeConflictSeverity(declaration.severity, "warning");
      const mods = matched ? conflictUniqueMods([{ record }, { record: matched }]) : [owner];
      const concrete = Boolean(matched);
      const reason = String(declaration.reason || "review compatibility before sharing").trim().replace(/[.]+$/g, "");
      const message = concrete
        ? `${owner.displayName} declares a ${declaredSeverity === "error" ? "blocker" : declaredSeverity} conflict with ${conflictModInfo(matched).displayName}: ${reason || id}.`
        : `${owner.displayName} declares a potential ${declaredSeverity === "error" ? "blocker" : declaredSeverity} conflict pattern '${id}': ${reason}.`;
      items.push({
        level: concrete ? declaredSeverity : "info",
        declaredSeverity,
        kind: "declared",
        key: id,
        message,
        mods,
        concrete
      });
    }
  }
  return items;
}

function conflictSurfaceForRecord(record) {
  const manifest = record.manifest || {};
  return {
    id: manifest.id || "",
    version: manifest.version || "",
    installTargets: (manifest.installTargets || []).map(String).sort(),
    pakBasenames: manifestPakBasenames(manifest).sort(),
    cookedAssetPaths: manifestCookedAssetPaths(manifest).map(normalizeConflictKey).sort(),
    runtimeFolders: manifestRuntimeFolders(record).map((item) => String(item || "").toLowerCase()).sort(),
    loadOrderKeys: manifestLoadOrderKeys(manifest).map(normalizeConflictKey).sort(),
    manifestFilePaths: (manifest.files || []).map((entry) => String(entry?.relativePath || "").replace(/\\/g, "/")).filter(Boolean).sort()
  };
}

function conflictSetDiff(left, right) {
  const rightSet = new Set(right || []);
  return (left || []).filter((item) => !rightSet.has(item));
}

function conflictLatestDistArchive(record) {
  const dist = path.join(record.modRoot || "", "dist");
  if (!fs.existsSync(dist)) return "";
  const archives = walkFilesLimited(dist, 2)
    .filter((file) => supportedArchiveExt(file))
    .map((file) => ({ file, mtimeMs: fs.statSync(file).mtimeMs }))
    .sort((a, b) => b.mtimeMs - a.mtimeMs || a.file.localeCompare(b.file));
  return archives[0]?.file || "";
}

function conflictArchivePathForSubject(subject, selectedRecord) {
  if (subject?.archivePath) return subject.archivePath;
  return selectedRecord ? conflictLatestDistArchive(selectedRecord) : "";
}

function conflictArchiveLayoutComparison(subject, selectedRecord) {
  const archivePath = conflictArchivePathForSubject(subject, selectedRecord);
  const result = {
    checked: false,
    archivePath: archivePath ? relFromProject(archivePath) : "",
    archiveFileName: archivePath ? path.basename(archivePath) : "",
    findings: []
  };
  const add = (level, message, extra = {}) => {
    result.findings.push({
      level,
      kind: "archive-layout",
      label: conflictKindLabel("archive-layout"),
      key: result.archiveFileName || "built archive",
      message,
      mods: selectedRecord ? [conflictModInfo(selectedRecord)] : [],
      ...extra
    });
  };
  if (!selectedRecord) return result;
  if (!archivePath) {
    add("info", "No built .zip/.7z archive was found for layout comparison. This is fine for source-only lab work, but check the built archive before sharing.");
    return result;
  }
  result.checked = true;
  try {
    const archiveDetails = inspectPackage(archivePath);
    const archiveRecord = {
      modRoot: archiveDetails.root,
      manifestPath: archiveDetails.manifestPath || path.join(archiveDetails.root, "mod.json"),
      manifest: archiveDetails.manifest || {}
    };
    const sourceInfo = conflictModInfo(selectedRecord);
    const archiveInfo = conflictModInfo(archiveRecord);
    const sourceSurface = conflictSurfaceForRecord(selectedRecord);
    const archiveSurface = conflictSurfaceForRecord(archiveRecord);
    result.archiveMod = archiveInfo;
    if (sourceSurface.id && archiveSurface.id && sourceSurface.id !== archiveSurface.id) {
      add("error", `Built archive manifest id '${archiveSurface.id}' does not match selected workspace mod '${sourceSurface.id}'.`);
    }
    if (sourceSurface.version && archiveSurface.version && sourceSurface.version !== archiveSurface.version) {
      add("warning", `Built archive version '${archiveSurface.version}' differs from workspace version '${sourceSurface.version}'.`);
    }
    const checks = [
      ["pak basename", "pakBasenames"],
      ["UE4SS folder", "runtimeFolders"],
      ["cooked asset path", "cookedAssetPaths"],
      ["load-order key", "loadOrderKeys"],
      ["manifest file path", "manifestFilePaths"]
    ];
    for (const [label, key] of checks) {
      const onlyInArchive = conflictSetDiff(archiveSurface[key], sourceSurface[key]);
      const missingFromArchive = conflictSetDiff(sourceSurface[key], archiveSurface[key]);
      if (onlyInArchive.length) add("warning", `Built archive has ${label}(s) not in the workspace manifest: ${onlyInArchive.slice(0, 8).join(", ")}.`);
      if (missingFromArchive.length) add("warning", `Built archive is missing workspace ${label}(s): ${missingFromArchive.slice(0, 8).join(", ")}.`);
    }
    if (!result.findings.some((item) => item.level === "error" || item.level === "warning")) {
      add("ok", `Built archive layout matches the selected workspace conflict surface for ${sourceInfo.displayName}.`);
    }
  } catch (error) {
    add("warning", `Could not compare built archive layout: ${error.message}`);
  }
  return result;
}

function workspaceConflictReport(inputPath, settings, options = {}) {
  const subject = options.subject || (inputPath ? inspectReleaseSubject(inputPath) : null);
  const records = workspaceManifestRecords().filter((record) => !manifestIsRetiredRoute(record.manifest));
  const selectedRecord = subject ? addSelectedConflictRecord(records, subject.details) : null;
  const index = new Map();
  for (const record of records) {
    for (const basename of manifestPakBasenames(record.manifest)) addConflictIndex(index, "pak-basename", basename, record, "manifest.files");
    for (const assetPath of manifestCookedAssetPaths(record.manifest)) addConflictIndex(index, "cooked-asset", assetPath, record, "sourceAssets");
    for (const folder of manifestRuntimeFolders(record)) addConflictIndex(index, "ue4ss-folder", folder, record, "ue4ss");
    for (const key of manifestLoadOrderKeys(record.manifest)) addConflictIndex(index, "load-order", key, record, "loadOrder");
    for (const target of manifestGameplayTargets(record.manifest)) addConflictIndex(index, "gameplay-target", target, record, "manifest targets");
  }

  let conflicts = [];
  for (const [kind, groups] of index.entries()) {
    for (const group of groups.values()) {
      const mods = conflictUniqueMods(group.entries);
      if (mods.length <= 1) continue;
      const level = conflictKindLevel(kind, group.key);
      conflicts.push({
        level,
        kind,
        label: conflictKindLabel(kind),
        key: group.key,
        message: conflictMessage(kind, group.key, mods),
        mods
      });
    }
  }
  conflicts.push(...declaredConflictItems(records));
  conflicts = applyCompatibilityAcknowledgements(conflicts, records);
  const archiveLayout = conflictArchiveLayoutComparison(subject, selectedRecord);

  const selectedKey = selectedRecord ? conflictRecordKey(selectedRecord) : "";
  const selectedMod = selectedRecord ? conflictModInfo(selectedRecord) : null;
  const filtered = selectedKey && options.selectedOnly !== false
    ? conflicts.filter((item) => item.mods.some((mod) => {
        const record = records.find((candidate) => conflictModInfo(candidate).id === mod.id && conflictModInfo(candidate).folder === mod.folder);
        return record && conflictRecordKey(record) === selectedKey;
      }))
    : conflicts;
  for (const finding of archiveLayout.findings || []) {
    if (finding.level === "ok") continue;
    filtered.push(finding);
  }
  filtered.sort((a, b) => {
    const rank = { error: 0, warning: 1, info: 2, ok: 3 };
    return (rank[a.level] ?? 9) - (rank[b.level] ?? 9) || a.kind.localeCompare(b.kind) || a.key.localeCompare(b.key);
  });
  const counts = {
    errors: filtered.filter((item) => item.level === "error").length,
    warnings: filtered.filter((item) => item.level === "warning").length,
    info: filtered.filter((item) => item.level === "info").length,
    total: filtered.length
  };
  return {
    ok: true,
    ready: counts.errors === 0 && counts.warnings === 0,
    checkedUtc: new Date().toISOString(),
    selectedRoot: subject?.selectedRoot || "",
    selectedMod,
    selectedOnly: Boolean(selectedKey && options.selectedOnly !== false),
    modsChecked: records.length,
    workspaceConflictCount: conflicts.length,
    archiveLayout,
    acknowledgements: {
      total: records.reduce((sum, record) => sum + compatibilityAcknowledgementsForRecord(record).length, 0),
      matched: filtered.filter((item) => item.acknowledged).length,
      evidenceBacked: filtered.filter((item) => item.evidenceBacked).length
    },
    counts,
    conflicts: filtered
  };
}

function countFilesUnder(folder, maxDepth = 5) {
  return fs.existsSync(folder) ? walkFilesLimited(folder, maxDepth).length : 0;
}

function countPackageFilesUnder(folder, maxDepth = 5) {
  if (!fs.existsSync(folder)) return 0;
  return walkFilesLimited(folder, maxDepth).filter((file) => [".zip", ".7z", ".pak", ".ucas", ".utoc"].includes(path.extname(file).toLowerCase())).length;
}

function firstExistingPath(paths) {
  return paths.find((itemPath) => itemPath && fs.existsSync(itemPath)) || "";
}

function compactDecisionText(value) {
  if (value === undefined || value === null) return "";
  if (typeof value === "string") return value;
  try {
    return JSON.stringify(value);
  } catch {
    return "";
  }
}

function decisionIndexRetiredItems(manifest) {
  const items = [];
  const add = (source, text, pathValue = "") => {
    const clean = String(text || "").replace(/\s+/g, " ").trim();
    if (!clean) return;
    const key = `${source}:${clean}`.toLowerCase();
    if (items.some((item) => item.key === key)) return;
    items.push({ source, text: clean.slice(0, 260), path: pathValue, key });
  };
  const retiredPattern = /\b(retired|deprecated|superseded|historical|ignored local evidence|disabled-after-crash|disabled-after-repeat-crash|do not rerun|do not re-enable|crashed-retired|failed|blocked-before|not package-ready|not installable|old cooked-pak|unsafe)\b/i;
  for (const [key, value] of Object.entries(manifest?.reviewDecisions || {})) {
    add(`reviewDecisions.${key}`, compactDecisionText(value), value?.decisionPath || "");
  }
  for (const artifact of manifest?.labArtifacts || []) {
    add("labArtifacts", `${artifact.role || "lab artifact"}: ${artifact.notes || artifact.relativePath || ""}`, artifact.relativePath || "");
  }
  for (const risk of manifest?.knownRisks || []) {
    if (retiredPattern.test(String(risk))) add("knownRisks", risk);
  }
  for (const session of manifest?.testSessions || []) {
    const text = `${session.sessionId || ""}: ${session.result || ""}`;
    if (retiredPattern.test(text)) add("testSessions", text, session.summaryPath || "");
  }
  for (const asset of manifest?.sourceAssets || []) {
    const text = `${asset.assetPath || ""}: ${asset.changeSummary || ""}`;
    if (retiredPattern.test(text)) add("sourceAssets", text, asset.evidence || "");
  }
  const variantText = compactDecisionText(manifest?.variants || {});
  for (const match of variantText.match(/[^.{}[\]]{0,80}(?:retired|deprecated|superseded|historical|ignored local evidence|disabled-after-crash|disabled-after-repeat-crash|old cooked-pak)[^.{}[\]]{0,120}/gi) || []) {
    add("variants", match);
  }
  return items.map(({ key, ...item }) => item).slice(0, 12);
}

function decisionIndexModRoute(record) {
  const manifest = record.manifest || {};
  const lifecycle = manifestLifecycleInfo(manifest);
  if (lifecycle.retired) {
    return lifecycle.supersededBy ? `retired/historical; use ${lifecycle.supersededBy}` : "retired/historical evidence only";
  }
  const channel = String(manifest.releaseChannel || "").toLowerCase();
  if (manifest.packageReady === false || manifest.isInstallable === false || (manifest.installTargets || []).includes("workbench-only")) {
    if (/pak|iostore/i.test(String(manifest.modType || manifest.summary || ""))) return "source/planning only; not package-ready";
    return "lab/planning only; not shareable";
  }
  if (channel === "scout") return "active scout source; share only with evidence";
  if (channel === "stable") return "release-shaped source; verify with Release Gate";
  if (channel === "lab") return "active lab source; private/local only";
  return "needs release-channel decision";
}

function decisionIndexModWarnings(record, lanes, retiredItems) {
  const manifest = record.manifest || {};
  const warnings = [];
  const lifecycle = manifestLifecycleInfo(manifest);
  if (lifecycle.retired) warnings.push(lifecycle.supersededBy ? `retired; superseded by ${lifecycle.supersededBy}` : "retired/historical");
  const channel = String(manifest.releaseChannel || "").toLowerCase();
  if (channel === "lab") warnings.push("lab channel; do not share as a public mod");
  if (manifest.packageReady === false) warnings.push("packageReady=false");
  if (manifest.isInstallable === false) warnings.push("isInstallable=false");
  if ((manifest.installTargets || []).includes("workbench-only")) warnings.push("workbench-only install target");
  if (lanes.dist.packageFiles) warnings.push(`${lanes.dist.packageFiles} generated package/output file(s) in dist stay local-only`);
  if (lanes.stage.files && (manifest.packageReady === false || manifest.isInstallable === false)) warnings.push("stage exists but current manifest blocks package-ready/installable status");
  if (retiredItems.length) warnings.push(`${retiredItems.length} retired/deferred lesson(s) recorded`);
  const manifestInfo = readPackageManifest(record.modRoot);
  if (manifestInfo.alternateManifest && JSON.stringify(manifestInfo.manifest) !== JSON.stringify(manifestInfo.alternateManifest)) warnings.push("root mod.json differs from manifest/mod.json");
  return warnings;
}

function decisionIndexHistoricalNoteRecords() {
  const roots = [path.join(projectDir, "_analysis"), path.join(projectDir, "mods")];
  const ignored = /[\\/](_analysis[\\/]WindroseAssetLibrary|_analysis[\\/]WindroseModWorkbench|dist|stage|source[\\/]ue4ss|files[\\/]ue4ss|sessions)[\\/]/i;
  const standardsDoc = /[\\/]_analysis[\\/](windrose-(agent-research-and-standards-workflow|community-mod-standard|compatibility-matrix|mod-manifest-schema|mod-release-readiness-audit|mod-release-workflow|mod-workbench-doc-index|mod-decision-index|release-gate-checklist|ethical-modding-policy|save-cloud-safety-notes|fmodel-asset-library-guide|workbench-implementation-backlog|chat-starter-guide)|.*consultant.*)\.md$/i;
  const files = [];
  for (const root of roots) {
    if (!fs.existsSync(root)) continue;
    for (const file of walkFilesLimited(root, 6)) {
      if (!/\.(md|txt)$/i.test(file) || ignored.test(file)) continue;
      const inModNotes = /[\\/]mods[\\/][^\\/]+[\\/]notes[\\/].+\.(md|txt)$/i.test(file);
      const inResearchAnalysis = /[\\/]_analysis[\\/].*(research|catalog|experiment|plan|target|review|sweep|candidate|pak|iostore|ue4ss).*\.(md|txt)$/i.test(file);
      if (standardsDoc.test(file) || (!inModNotes && !inResearchAnalysis)) continue;
      files.push(file);
    }
  }
  const historicalPattern = /\b(retired|deprecated|superseded|historical(?: negative)? evidence|ignored(?: as)? local evidence|rejected route|deferred route|negative evidence|not the active|not current(?: release)?|disabled-after-crash|disabled-after-repeat-crash|do not rerun|do not re-enable|not package-ready|not installable)\b/i;
  const installPattern = /\b(install(?:ed|able|ation)?|package(?:d|-ready)?|pak|iostore|ue4ss|stage[\\/]|dist[\\/]|build\.ps1|Run-Install|copy .*Mods|mods\.txt|enabled\.txt|release source|current source)\b/i;
  const bannerPattern = /\b(current status banner|current status|historical note|retired knowledge|decision|do not treat|not current|local-only evidence|not package-ready|not installable)\b/i;
  const records = [];
  for (const file of files) {
    const stat = fs.statSync(file);
    if (stat.size > 256 * 1024) continue;
    const text = fs.readFileSync(file, "utf8");
    const lines = text.split(/\r?\n/);
    const evidenceLine = lines.find((line, index) => {
      if (!historicalPattern.test(line)) return false;
      const window = lines.slice(Math.max(0, index - 3), index + 4).join(" ");
      return installPattern.test(window);
    });
    if (!evidenceLine) continue;
    const head = text.split(/\r?\n/).slice(0, 24).join("\n");
    const bannerPresent = bannerPattern.test(head);
    records.push({
      path: relFromProject(file),
      bannerPresent,
      recommendation: bannerPresent ? "banner present" : "add a top-of-file status banner before relying on this note",
      sample: evidenceLine.trim().slice(0, 220)
    });
  }
  return records.sort((a, b) => Number(a.bannerPresent) - Number(b.bannerPresent) || a.path.localeCompare(b.path)).slice(0, 120);
}

function decisionIndexMarkdown(report) {
  const lines = [
    "# Windrose Mod Decision Index",
    "",
    `Generated/updated: ${report.checkedDate}`,
    "",
    "Purpose: make the current route, retired lessons, and local-only boundaries visible before a future chat edits a mod or treats old evidence as current release guidance.",
    "",
    "## Rules",
    "",
    "- Treat `currentRoute` as the first summary, not as proof of release readiness.",
    "- Retired or deferred routes are preserved as lessons; they are not install instructions.",
    "- Generated packages, stage outputs, logs, dumps, raw FModel exports, save data, and local Workbench evidence stay out of Git and public archives.",
    "- If an older note contains install/package commands, read its top status banner before using it.",
    "",
    "## Current Mod Routes",
    "",
    "| Mod | Channel | Confidence | Current route | Main warning |",
    "| --- | --- | --- | --- | --- |"
  ];
  for (const mod of report.mods.filter((item) => item.lifecycleStatus !== "retired")) {
    lines.push(`| \`${mod.folder}\` | ${mod.releaseChannel || "missing"} | ${mod.confidence || "missing"} | ${mod.currentRoute} | ${(mod.warnings[0] || "none").replace(/\|/g, "/")} |`);
  }
  const retiredMods = report.mods.filter((item) => item.lifecycleStatus === "retired");
  if (retiredMods.length) {
    lines.push("", "## Retired Or Historical Mod Routes", "", "| Mod | Superseded by | Reason |", "| --- | --- | --- |");
    for (const mod of retiredMods) {
      lines.push(`| \`${mod.folder}\` | ${mod.supersededBy || "not recorded"} | ${(mod.lifecycleReason || mod.currentRoute || "retired/historical").replace(/\|/g, "/")} |`);
    }
  }
  lines.push("", "## Retired Or Deferred Lessons", "");
  for (const mod of report.mods.filter((item) => item.retiredItems.length)) {
    lines.push(`### ${mod.displayName}`);
    for (const item of mod.retiredItems.slice(0, 5)) {
      lines.push(`- ${item.source}: ${item.text}${item.path ? ` (${item.path})` : ""}`);
    }
    lines.push("");
  }
  lines.push("## Historical Note Banner Check", "");
  const missing = report.historicalNotes.filter((item) => !item.bannerPresent);
  if (!missing.length) {
    lines.push("No historical install/package notes currently need a banner.");
  } else {
    for (const item of missing.slice(0, 40)) {
      lines.push(`- \`${item.path}\`: ${item.recommendation}`);
    }
  }
  lines.push("");
  return lines.join("\n");
}

function decisionIndexReport() {
  const records = workspaceManifestRecords();
  const mods = records.map((record) => {
    const manifest = record.manifest || {};
    const modRoot = record.modRoot;
    const lanes = {
      manifest: {
        files: countFilesUnder(path.join(modRoot, "manifest"), 2),
        path: relFromProject(record.manifestPath)
      },
      source: {
        files: countFilesUnder(path.join(modRoot, "source"), 5),
        packageFiles: countPackageFilesUnder(path.join(modRoot, "source"), 5)
      },
      stage: {
        files: countFilesUnder(path.join(modRoot, "stage"), 6),
        packageFiles: countPackageFilesUnder(path.join(modRoot, "stage"), 6)
      },
      dist: {
        files: countFilesUnder(path.join(modRoot, "dist"), 3),
        packageFiles: countPackageFilesUnder(path.join(modRoot, "dist"), 3)
      },
      sessions: {
        files: countFilesUnder(path.join(modRoot, "sessions"), 5),
        latestSummary: relFromProject(firstExistingPath((manifest.testSessions || []).map((item) => releaseGateResolveEvidencePath(modRoot, item.summaryPath || item.path || ""))))
      },
      notes: {
        files: countFilesUnder(path.join(modRoot, "notes"), 3)
      }
    };
    const retiredItems = decisionIndexRetiredItems(manifest);
    const warnings = decisionIndexModWarnings(record, lanes, retiredItems);
    const lifecycle = manifestLifecycleInfo(manifest);
    return {
      folder: path.basename(modRoot),
      modRoot: relFromProject(modRoot),
      id: manifest.id || path.basename(modRoot),
      displayName: manifest.displayName || manifest.id || path.basename(modRoot),
      version: manifest.version || "",
      workbenchBuild: manifest.workbenchBuild || "",
      modType: manifest.modType || "",
      releaseChannel: manifest.releaseChannel || "",
      confidence: manifest.confidence || "",
      lifecycleStatus: lifecycle.status,
      supersededBy: lifecycle.supersededBy,
      lifecycleReason: lifecycle.reason,
      isInstallable: manifest.isInstallable,
      packageReady: manifest.packageReady,
      currentRoute: decisionIndexModRoute(record),
      manifestPath: relFromProject(record.manifestPath),
      readmePath: relFromProject(firstExistingPath([path.join(modRoot, "README.md"), path.join(modRoot, "README.txt")])),
      changelogPath: relFromProject(firstExistingPath([path.join(modRoot, "CHANGELOG.md"), path.join(modRoot, "CHANGELOG.txt")])),
      lanes,
      retiredItems,
      warnings
    };
  }).sort((a, b) => a.folder.localeCompare(b.folder));
  const historicalNotes = decisionIndexHistoricalNoteRecords();
  const activeMods = mods.filter((item) => item.lifecycleStatus !== "retired");
  const counts = {
    mods: mods.length,
    active: activeMods.length,
    retired: mods.filter((item) => item.lifecycleStatus === "retired").length,
    labs: activeMods.filter((item) => item.releaseChannel === "lab").length,
    scouts: activeMods.filter((item) => item.releaseChannel === "scout").length,
    packageReady: activeMods.filter((item) => item.packageReady === true).length,
    withRetiredLessons: mods.filter((item) => item.retiredItems.length).length,
    historicalNotes: historicalNotes.length,
    missingBanners: historicalNotes.filter((item) => !item.bannerPresent).length
  };
  const report = {
    ok: true,
    checkedUtc: new Date().toISOString(),
    checkedDate: new Date().toISOString().slice(0, 10),
    counts,
    mods,
    historicalNotes
  };
  return { ...report, markdown: decisionIndexMarkdown(report) };
}

function cleanupDisplayPath(itemPath) {
  if (!itemPath) return "";
  return isInsideOrSame(projectDir, itemPath) ? relFromProject(itemPath) : itemPath;
}

function cleanupFileRecord(filePath) {
  const stat = fs.statSync(filePath);
  return {
    path: filePath,
    displayPath: cleanupDisplayPath(filePath),
    name: path.basename(filePath),
    sizeBytes: stat.size,
    modifiedUtc: stat.mtime.toISOString(),
    extension: path.extname(filePath).toLowerCase()
  };
}

function cleanupFolderStats(folderPath, maxDepth = 3) {
  if (!folderPath || !fs.existsSync(folderPath)) return { exists: false, files: 0, packageFiles: 0, sizeBytes: 0 };
  const files = walkFilesLimited(folderPath, maxDepth);
  let sizeBytes = 0;
  let packageFiles = 0;
  for (const file of files) {
    try {
      const stat = fs.statSync(file);
      sizeBytes += stat.size;
      if ([".zip", ".7z", ".pak", ".ucas", ".utoc"].includes(path.extname(file).toLowerCase())) packageFiles += 1;
    } catch {}
  }
  const stat = fs.statSync(folderPath);
  return {
    exists: true,
    files: files.length,
    packageFiles,
    sizeBytes,
    modifiedUtc: stat.mtime.toISOString()
  };
}

function cleanupSizeLabel(bytes) {
  const value = Number(bytes || 0);
  if (value >= 1024 * 1024 * 1024) return `${(value / (1024 * 1024 * 1024)).toFixed(1)} GB`;
  if (value >= 1024 * 1024) return `${(value / (1024 * 1024)).toFixed(1)} MB`;
  if (value >= 1024) return `${(value / 1024).toFixed(1)} KB`;
  return `${value} B`;
}

function addCleanupSuggestion(items, level, category, title, targetPath, reason, suggestedAction, extra = {}) {
  const id = safeFileStem(`${category}-${targetPath || title}`, "cleanup").slice(0, 96);
  items.push({
    id,
    level,
    category,
    title,
    path: targetPath || "",
    displayPath: cleanupDisplayPath(targetPath || ""),
    reason,
    suggestedAction,
    destructive: false,
    ...extra
  });
}

function runtimeBackupFolderName(name) {
  return /(^|[._ -])backup($|[._ -])/i.test(name)
    || /\.backup-/i.test(name)
    || /^backup/i.test(name)
    || /(?:^|[._ -])old(?:$|[._ -])/i.test(name)
    || /(?:^|[._ -])retired(?:$|[._ -])/i.test(name);
}

function runtimeModListState(settings) {
  const byName = new Map();
  for (const item of runtimeMods(settings.UE4SSModsPath)) byName.set(item.name.toLowerCase(), item);
  return byName;
}

function retiredRouteCleanupSuggestions(settings, suggestions) {
  const runtimeState = runtimeModListState(settings);
  for (const record of workspaceManifestRecords()) {
    const manifest = record.manifest || {};
    const lifecycle = manifestLifecycleInfo(manifest);
    if (!lifecycle.retired) continue;
    const runtimeNames = manifestRuntimeModNames(manifest);
    const displayName = manifest.displayName || manifest.id || path.basename(record.modRoot);
    addCleanupSuggestion(
      suggestions,
      "info",
      "retired-route",
      `${displayName} is retired/historical`,
      record.modRoot,
      lifecycle.supersededBy ? `Current route is ${lifecycle.supersededBy}.` : (lifecycle.reason || "This route is preserved as historical evidence."),
      "Keep the folder for lessons, but do not use it as a normal install/test source unless a later lab plan explicitly reopens it.",
      { modId: manifest.id || "", supersededBy: lifecycle.supersededBy, manifestPath: relFromProject(record.manifestPath) }
    );
    for (const runtimeName of runtimeNames) {
      const installedPath = path.join(settings.UE4SSModsPath, runtimeName);
      const runtime = runtimeState.get(runtimeName.toLowerCase());
      const folderExists = fs.existsSync(installedPath);
      const enabled = runtime?.modsTxt === "1" || runtime?.enabledTxt === "1";
      if (!folderExists && !runtime) continue;
      addCleanupSuggestion(
        suggestions,
        enabled ? "warning" : "info",
        "retired-runtime-installed",
        `${runtimeName} belongs to retired route ${displayName}`,
        installedPath,
        enabled ? "The retired runtime route appears enabled or listed in UE4SS mod lists." : "The retired runtime folder or mod-list entry is still present.",
        "Review the old-profile comparison need. If none is active, use the Runtime Mods controls to disable/uninstall it after backing up evidence.",
        { modId: manifest.id || "", supersededBy: lifecycle.supersededBy, runtimeName, enabled, folderExists }
      );
    }
  }
}

function liveRuntimeCleanupSuggestions(settings, suggestions) {
  const modsPath = settings.UE4SSModsPath;
  if (!fs.existsSync(modsPath)) return;
  const runtimeState = runtimeModListState(settings);
  for (const entry of fs.readdirSync(modsPath, { withFileTypes: true })) {
    if (!entry.isDirectory()) continue;
    const folderPath = path.join(modsPath, entry.name);
    if (runtimeBackupFolderName(entry.name)) {
      const stats = cleanupFolderStats(folderPath, 4);
      addCleanupSuggestion(
        suggestions,
        "warning",
        "live-ue4ss-backup",
        `Live UE4SS backup folder: ${entry.name}`,
        folderPath,
        `Backup-like folder is sitting beside active UE4SS mods (${stats.files} file(s), ${cleanupSizeLabel(stats.sizeBytes)}).`,
        "After review, move this backup under WindroseModWorkbench/Backups/RuntimeModFolderBackups or an external archive. Do not leave dated backups in the live UE4SS Mods folder.",
        { fileCount: stats.files, sizeBytes: stats.sizeBytes, recommendedArchiveRoot: path.join(backupRoot, "RuntimeModFolderBackups") }
      );
    } else if (/^shared$/i.test(entry.name)) {
      addCleanupSuggestion(
        suggestions,
        "info",
        "live-ue4ss-helper",
        "Shared UE4SS helper folder is live",
        folderPath,
        "Shared folders are hidden from the installed runtime-mod list because they are not standalone mod routes.",
        "Leave this only if active UE4SS mods require it. If it is stale helper evidence, move it after review rather than deleting automatically."
      );
    }
  }

  for (const runtime of runtimeState.values()) {
    if (runtime.folderExists) continue;
    const enabled = runtime.modsTxt === "1" || runtime.enabledTxt === "1";
    addCleanupSuggestion(
      suggestions,
      enabled ? "warning" : "info",
      "stale-runtime-list-entry",
      `Runtime mod-list entry has no folder: ${runtime.name}`,
      path.join(modsPath, runtime.name),
      enabled ? "UE4SS may try to load a runtime mod that no longer has a folder." : "A disabled/listed runtime entry no longer has a matching folder.",
      "Review mods.txt/enabled.txt and remove stale entries only after confirming no rollback or comparison test needs them.",
      { runtimeName: runtime.name, enabled }
    );
  }
}

function generatedSnapshotCleanupSuggestions(suggestions) {
  const packageExts = new Set([".zip", ".7z", ".pak", ".ucas", ".utoc"]);
  const modsRoot = path.join(projectDir, "mods");
  if (fs.existsSync(modsRoot)) {
    for (const entry of fs.readdirSync(modsRoot, { withFileTypes: true })) {
      if (!entry.isDirectory() || entry.name.startsWith("_")) continue;
      const modRoot = path.join(modsRoot, entry.name);
      const distRoot = path.join(modRoot, "dist");
      if (!fs.existsSync(distRoot)) continue;
      const packageFiles = walkFilesLimited(distRoot, 3)
        .filter((file) => packageExts.has(path.extname(file).toLowerCase()))
        .map(cleanupFileRecord)
        .sort((a, b) => String(b.modifiedUtc).localeCompare(String(a.modifiedUtc)));
      if (packageFiles.length <= 1) continue;
      for (const item of packageFiles.slice(1, 10)) {
        addCleanupSuggestion(
          suggestions,
          "info",
          "old-dist-snapshot",
          `Older generated package snapshot: ${item.name}`,
          item.path,
          `${entry.name} has ${packageFiles.length} generated package/output file(s) in dist; this is not the newest by modified time.`,
          "Keep if it is linked to release evidence. Otherwise, after review, move it to external archive or delete manually; never commit generated packages.",
          { modFolder: entry.name, sizeBytes: item.sizeBytes, modifiedUtc: item.modifiedUtc, newestSnapshot: packageFiles[0]?.displayPath || "" }
        );
      }
      if (packageFiles.length > 10) {
        addCleanupSuggestion(
          suggestions,
          "info",
          "old-dist-snapshot",
          `${entry.name} has many generated dist snapshots`,
          distRoot,
          `${packageFiles.length} generated package/output file(s) were found in dist.`,
          "Review this dist folder as a batch. Keep evidence-linked packages only; generated packages stay ignored/local-only.",
          { modFolder: entry.name, packageFileCount: packageFiles.length }
        );
      }
    }
  }

  if (fs.existsSync(packageCacheRoot)) {
    const entries = fs.readdirSync(packageCacheRoot, { withFileTypes: true }).filter((entry) => entry.isDirectory() || entry.isFile());
    for (const entry of entries.slice(0, 30)) {
      const cachePath = path.join(packageCacheRoot, entry.name);
      const stats = entry.isDirectory() ? cleanupFolderStats(cachePath, 4) : { files: 1, packageFiles: packageExts.has(path.extname(entry.name).toLowerCase()) ? 1 : 0, sizeBytes: fs.statSync(cachePath).size, modifiedUtc: fs.statSync(cachePath).mtime.toISOString() };
      addCleanupSuggestion(
        suggestions,
        "info",
        "package-cache-snapshot",
        `Package cache snapshot: ${entry.name}`,
        cachePath,
        `Package cache material is generated/local-only (${stats.files} file(s), ${cleanupSizeLabel(stats.sizeBytes)}).`,
        "Keep only while actively comparing an archive. After review, clear it manually or regenerate it from the original archive when needed.",
        { fileCount: stats.files, packageFiles: stats.packageFiles, sizeBytes: stats.sizeBytes, modifiedUtc: stats.modifiedUtc || "" }
      );
    }
  }
}

function versionedAdminInstallerName(name) {
  return /^(?:Install|Run-Install)-.+-v\d[\w.-]*-Admin\.(?:ps1|cmd)$/i.test(name);
}

function localInstallerCleanupSuggestions(suggestions) {
  const modsRoot = path.join(projectDir, "mods");
  if (!fs.existsSync(modsRoot)) return;
  for (const entry of fs.readdirSync(modsRoot, { withFileTypes: true })) {
    if (!entry.isDirectory() || entry.name.startsWith("_")) continue;
    const modRoot = path.join(modsRoot, entry.name);
    const retiredInstallers = fs.readdirSync(modRoot, { withFileTypes: true })
      .filter((item) => item.isFile() && versionedAdminInstallerName(item.name))
      .map((item) => cleanupFileRecord(path.join(modRoot, item.name)))
      .sort((a, b) => a.name.localeCompare(b.name));
    if (!retiredInstallers.length) continue;
    const examples = retiredInstallers.slice(0, 8).map((item) => item.name);
    addCleanupSuggestion(
      suggestions,
      "warning",
      "retired-local-installer-clutter",
      `${entry.name} has retired versioned installer helper(s)`,
      modRoot,
      `Found ${retiredInstallers.length} old versioned admin installer/runner file(s): ${examples.join(", ")}${retiredInstallers.length > examples.length ? ", ..." : ""}.`,
      "After review, delete these ignored local helpers. Use the Workbench Mods page as the primary install route, keep at most one version-neutral local fallback, and put temporary generated installers under local/.",
      { modFolder: entry.name, fileCount: retiredInstallers.length, examples }
    );
  }
}

function backupPileupCleanupSuggestions(suggestions) {
  if (!fs.existsSync(backupRoot)) return;
  const entries = fs.readdirSync(backupRoot, { withFileTypes: true }).filter((entry) => entry.isDirectory());
  if (entries.length < 12) return;
  const newest = entries
    .map((entry) => {
      const folderPath = path.join(backupRoot, entry.name);
      return { name: entry.name, path: folderPath, modifiedUtc: fs.statSync(folderPath).mtime.toISOString() };
    })
    .sort((a, b) => String(b.modifiedUtc).localeCompare(String(a.modifiedUtc)))
    .slice(0, 5)
    .map((entry) => entry.name)
    .join(", ");
  addCleanupSuggestion(
    suggestions,
    "info",
    "workbench-backup-review",
    "Workbench backup folder has many rollback snapshots",
    backupRoot,
    `${entries.length} backup folder(s) exist. Newest examples: ${newest}.`,
    "Review before removing anything. Keep known rollback points and move older low-value backups to external storage if you want a leaner local workspace.",
    { backupFolderCount: entries.length }
  );
}

function retiredCleanupReport(settings) {
  const suggestions = [];
  retiredRouteCleanupSuggestions(settings, suggestions);
  liveRuntimeCleanupSuggestions(settings, suggestions);
  generatedSnapshotCleanupSuggestions(suggestions);
  localInstallerCleanupSuggestions(suggestions);
  backupPileupCleanupSuggestions(suggestions);
  const order = { warning: 0, info: 1, ok: 2 };
  suggestions.sort((a, b) => (order[a.level] ?? 9) - (order[b.level] ?? 9) || a.category.localeCompare(b.category) || a.title.localeCompare(b.title));
  const counts = {
    total: suggestions.length,
    warnings: suggestions.filter((item) => item.level === "warning").length,
    info: suggestions.filter((item) => item.level === "info").length,
    liveRuntimeBackups: suggestions.filter((item) => item.category === "live-ue4ss-backup").length,
    retiredRoutes: suggestions.filter((item) => item.category === "retired-route").length,
    retiredRuntimeInstalled: suggestions.filter((item) => item.category === "retired-runtime-installed").length,
    generatedSnapshots: suggestions.filter((item) => item.category === "old-dist-snapshot" || item.category === "package-cache-snapshot").length,
    retiredLocalInstallers: suggestions.filter((item) => item.category === "retired-local-installer-clutter").length
  };
  const reviewNotes = [
    "Retired Knowledge Cleanup is suggestion-only. It does not delete, move, disable, or edit mod-list files.",
    "Review live UE4SS backup folders first because they sit beside loadable mods and can confuse test prep.",
    "Review retired runtime folders next; use the current superseding route unless an explicit old-profile comparison is planned.",
    "Generated dist/package-cache snapshots stay local-only. Keep only evidence-linked packages or active comparison caches.",
    "Retired versioned admin installers are local clutter. Keep the Workbench install route primary and at most one version-neutral fallback per mod."
  ];
  return {
    ok: true,
    ready: counts.warnings === 0,
    checkedUtc: new Date().toISOString(),
    counts,
    suggestions,
    reviewNotes,
    roots: {
      ue4ssMods: settings.UE4SSModsPath,
      workbenchBackups: backupRoot,
      packageCache: packageCacheRoot
    }
  };
}

const COMMUNITY_SOURCE_STATUSES = new Set(["nexus", "curseforge", "manual-review", "untrusted", "unknown", "workbench-authored"]);
const ENTRY_BEHAVIOR_KINDS = new Set(["replacement", "hidden-entry-reuse", "new-user-facing-entry", "original-new-entry", "not-applicable", "unknown"]);
const COMMUNITY_EVIDENCE_LABELS = new Set(["local-confirmed", "official-source", "community-claim", "project-contributor-input", "volatile-web-count", "unverified"]);

function normalizeCommunitySourceStatus(value) {
  const raw = String(value || "").trim().toLowerCase();
  if (!raw) return "";
  if (["nexusmods", "nexus-mods", "nexus mods"].includes(raw)) return "nexus";
  if (["manual", "manual-reviewed", "manually-reviewed", "manually reviewed", "manually-reviewed-source"].includes(raw)) return "manual-review";
  if (["raw-discord", "discord-upload", "unknown-download", "unsafe", "not-trusted"].includes(raw)) return "untrusted";
  if (["first-party", "workbench", "local-authored", "workbench-authored"].includes(raw)) return "workbench-authored";
  return raw;
}

function communitySourceTrustRecord(manifest) {
  const raw = manifest?.sourceTrust || manifest?.sourcePolicy || manifest?.importSource || {};
  const links = manifest?.links || {};
  const record = typeof raw === "string" ? { status: raw } : (raw && typeof raw === "object" && !Array.isArray(raw) ? { ...raw } : {});
  if (!record.status) {
    if (links.nexus && !/reference only|no file reuse|research lead|for comparison/i.test(String(links.nexus))) record.status = "nexus";
    else if (links.curseforge && !/reference only|no file reuse|research lead|for comparison/i.test(String(links.curseforge))) record.status = "curseforge";
    else if (manifest?.importedFrom || manifest?.thirdPartySource) record.status = "unknown";
  }
  record.status = normalizeCommunitySourceStatus(record.status || record.trust || record.kind || "");
  record.sourceUrl = record.sourceUrl || record.url || record.projectUrl || links.nexus || links.curseforge || manifest?.importedFrom || manifest?.thirdPartySource || "";
  record.checkedDate = record.checkedDate || record.checked || record.date || "";
  record.evidenceLabel = record.evidenceLabel || record.label || "";
  record.notes = record.notes || "";
  record.permissions = record.permissions || record.permission || "";
  return record;
}

function communityExternalSourceLinks(manifest) {
  const links = manifest?.links || {};
  return [links.nexus, links.curseforge, manifest?.importedFrom, manifest?.thirdPartySource, manifest?.downloadUrl, manifest?.sourceUrl]
    .map((item) => String(item || "").trim())
    .filter(Boolean);
}

function communityManifestLooksImported(manifest, trustRecord = communitySourceTrustRecord(manifest)) {
  if (!manifest) return false;
  const explicit = Boolean(manifest.sourceTrust || manifest.sourcePolicy || manifest.importSource || manifest.importedFrom || manifest.thirdPartySource || manifest.downloadUrl);
  const links = manifest.links || {};
  const nexusImport = Boolean(links.nexus && !/reference only|no file reuse|research lead|for comparison/i.test(String(links.nexus)));
  const curseForgeImport = Boolean(links.curseforge && !/reference only|no file reuse|research lead|for comparison/i.test(String(links.curseforge)));
  return explicit || nexusImport || curseForgeImport || ["nexus", "curseforge", "manual-review", "untrusted", "unknown"].includes(trustRecord.status);
}

function communityEntryBehaviorRecord(manifest) {
  const raw = manifest?.entryBehavior || manifest?.entryPolicy || {};
  const record = typeof raw === "string" ? { kind: raw } : (raw && typeof raw === "object" && !Array.isArray(raw) ? { ...raw } : {});
  record.kind = String(record.kind || record.type || record.mode || "").trim().toLowerCase();
  record.notes = record.notes || "";
  record.evidence = record.evidence || record.evidencePath || record.sessionPath || "";
  return record;
}

function communityEntrySensitiveText(manifest) {
  return releaseGateCompactText({
    modType: manifest?.modType || "",
    summary: manifest?.summary || "",
    variants: manifest?.variants || {},
    sourceAssets: manifest?.sourceAssets || [],
    knownRisks: manifest?.knownRisks || [],
    entryBehavior: manifest?.entryBehavior || {}
  });
}

function communityNeedsEntryBehavior(manifest) {
  return /\b(custom item|new item|item entry|inventory item|container item|storage item|decor|decoration|recipe|craft|crafting|build[- ]?menu|build entry|menu entry|ui entry)\b/i.test(communityEntrySensitiveText(manifest));
}

function communityTargetLeads() {
  return [
    {
      topic: "Terraform tool / shovel range",
      names: ["BP_TerraformTool_Flatten", "BP_TerraformTool_Decrease", "BP_TerraformTool_Increase"],
      evidenceLabel: "community-claim",
      checkedDate: "2026-05-18",
      source: "_analysis/windrose-discord-modding-research-2026-05-18.md",
      status: "candidate-only",
      nextProof: "Confirm the Blueprint names through local FModel exports, mappings/.usmap, and a narrow pak or UE4SS scout before building."
    }
  ];
}

function communityPolicyWarnings(manifest, combinedText = "") {
  const warnings = [];
  const channel = String(manifest?.releaseChannel || "").toLowerCase();
  const releaseShaped = channel === "stable" || channel === "scout";
  const trust = communitySourceTrustRecord(manifest);
  const imported = communityManifestLooksImported(manifest, trust);
  const externalLinks = communityExternalSourceLinks(manifest);
  const add = (level, message) => warnings.push({ level, message });

  if (imported && !trust.status) {
    add(releaseShaped ? "error" : "warning", "Imported/community-sourced mods should declare sourceTrust.status: nexus, curseforge, manual-review, or untrusted.");
  }
  if (trust.status && !COMMUNITY_SOURCE_STATUSES.has(trust.status)) {
    add("warning", `sourceTrust.status '${trust.status}' is not in the current trusted-source vocabulary.`);
  }
  if (trust.status === "untrusted") {
    add(releaseShaped ? "error" : "warning", "sourceTrust.status=untrusted; do not share or import this package without manual review.");
  }
  if (["nexus", "curseforge", "manual-review"].includes(trust.status)) {
    if (!trust.checkedDate) add("warning", "sourceTrust should record checkedDate for dated community-source evidence.");
    if (!trust.evidenceLabel) add("warning", "sourceTrust should record an evidenceLabel such as community-claim, official-source, or local-confirmed.");
    if (trust.evidenceLabel && !COMMUNITY_EVIDENCE_LABELS.has(String(trust.evidenceLabel))) add("warning", `sourceTrust.evidenceLabel '${trust.evidenceLabel}' is not a standard evidence label.`);
  }
  if (trust.status === "manual-review" && !trust.notes && !trust.permissions) {
    add("warning", "manual-review sourceTrust should note what was reviewed, including permissions or redistribution boundaries.");
  }
  const rawDiscord = externalLinks.filter((link) => /discord(?:app)?\.com|cdn\.discordapp\.com/i.test(link));
  if (rawDiscord.length) add(releaseShaped ? "error" : "warning", "Raw Discord links are not trusted import sources; prefer Nexus/CurseForge or record manual review.");

  const entry = communityEntryBehaviorRecord(manifest);
  const needsEntry = communityNeedsEntryBehavior(manifest);
  if (needsEntry && (!entry.kind || entry.kind === "unknown")) {
    add(releaseShaped ? "error" : "warning", "Item/decor/recipe/build-menu/UI-entry work should declare entryBehavior.kind before sharing.");
  }
  if (entry.kind && !ENTRY_BEHAVIOR_KINDS.has(entry.kind)) add("warning", `entryBehavior.kind '${entry.kind}' is not in the current entry-behavior vocabulary.`);
  if (entry.kind === "original-new-entry") {
    const hasProof = (manifest?.testSessions || []).some((session) => !/^(pending|todo|planned|blocked)?$/i.test(String(session?.result || "").trim()))
      || /\boriginal[- ]new[- ]entry\b|\bnew entry\b|\bbuild menu\b|\brecipe\b/i.test(combinedText);
    if (!hasProof) add(releaseShaped ? "error" : "warning", "entryBehavior=original-new-entry needs linked proof; do not claim true new entries from source inspection alone.");
  }
  if (entry.kind === "hidden-entry-reuse" && combinedText && !/\bhidden\b|\breuse\b|\bunreleased\b|\breplaced?\b/i.test(combinedText)) {
    add("warning", "README should explain hidden-entry reuse so players do not mistake it for a fully original new item.");
  }

  return warnings;
}

function releaseGateCommunityFindings(manifest, combinedText) {
  const findings = [];
  const add = (level, message, extra = {}) => addReleaseGateItem(findings, level, "community-source", message, extra);
  if (!manifest) return findings;
  const trust = communitySourceTrustRecord(manifest);
  const entry = communityEntryBehaviorRecord(manifest);
  const imported = communityManifestLooksImported(manifest, trust);
  for (const warning of communityPolicyWarnings(manifest, combinedText)) add(warning.level, warning.message);
  if (!imported) add("info", "No imported/community source trust claim is declared; treating this as local Workbench-authored unless manifest says otherwise.");
  if (trust.status) add("info", `Source trust: ${trust.status}${trust.checkedDate ? ` checked ${trust.checkedDate}` : ""}${trust.evidenceLabel ? ` (${trust.evidenceLabel})` : ""}.`, { path: trust.sourceUrl || "" });
  if (entry.kind) add("info", `Entry behavior: ${entry.kind}${entry.evidence ? ` (${entry.evidence})` : ""}.`);
  add("info", "Support triage: if a player reports a fatal error after install, ask about DLSS, frame generation, and upscaler state before blaming the mod package alone.");
  return findings;
}

function communityResearchReport() {
  const records = workspaceManifestRecords();
  const mods = records.map((record) => {
    const manifest = record.manifest || {};
    const trust = communitySourceTrustRecord(manifest);
    const entry = communityEntryBehaviorRecord(manifest);
    const warnings = communityPolicyWarnings(manifest);
    const needsEntryBehavior = communityNeedsEntryBehavior(manifest);
    return {
      folder: path.basename(record.modRoot),
      id: manifest.id || path.basename(record.modRoot),
      displayName: manifest.displayName || manifest.id || path.basename(record.modRoot),
      releaseChannel: manifest.releaseChannel || "",
      sourceTrust: {
        status: trust.status || (communityManifestLooksImported(manifest, trust) ? "missing" : "workbench-authored"),
        sourceUrl: trust.sourceUrl || "",
        checkedDate: trust.checkedDate || "",
        evidenceLabel: trust.evidenceLabel || "",
        notes: trust.notes || "",
        permissions: trust.permissions || ""
      },
      entryBehavior: {
        kind: entry.kind || (needsEntryBehavior ? "missing" : "not-applicable"),
        notes: entry.notes || "",
        evidence: entry.evidence || ""
      },
      needsEntryBehavior,
      warnings
    };
  }).sort((a, b) => a.folder.localeCompare(b.folder));
  const targetLeads = communityTargetLeads();
  const supportTriage = {
    source: "_analysis/windrose-discord-modding-research-2026-05-18.md",
    evidenceLabel: "community-claim",
    checkedDate: "2026-05-18",
    fatalErrorPrompt: "Ask whether DLSS/frame generation/upscaling is enabled, whether switching to TSR or FSR changes the crash, and whether relevant DLSS DLL removal was attempted from a documented support fix before blaming the package alone.",
    caution: "This is support triage, not a guaranteed fix and not proof that the package is safe."
  };
  const counts = {
    mods: mods.length,
    trusted: mods.filter((mod) => ["nexus", "curseforge", "manual-review", "workbench-authored"].includes(mod.sourceTrust.status)).length,
    untrusted: mods.filter((mod) => mod.sourceTrust.status === "untrusted").length,
    missingSourceTrust: mods.filter((mod) => mod.sourceTrust.status === "missing").length,
    entryBehaviorNeeded: mods.filter((mod) => mod.needsEntryBehavior).length,
    missingEntryBehavior: mods.filter((mod) => mod.needsEntryBehavior && (mod.entryBehavior.kind === "missing" || mod.entryBehavior.kind === "unknown")).length,
    targetLeads: targetLeads.length,
    warnings: mods.reduce((sum, mod) => sum + mod.warnings.filter((item) => item.level !== "info").length, 0)
  };
  return {
    ok: true,
    checkedUtc: new Date().toISOString(),
    checkedDate: new Date().toISOString().slice(0, 10),
    policySource: "_analysis/windrose-community-research-index.md",
    discordResearch: "_analysis/windrose-discord-modding-research-2026-05-18.md",
    counts,
    mods,
    targetLeads,
    supportTriage,
    trustedSourceStatuses: [...COMMUNITY_SOURCE_STATUSES],
    entryBehaviorKinds: [...ENTRY_BEHAVIOR_KINDS]
  };
}

function manifestBackfillToday() {
  return new Date().toISOString().slice(0, 10);
}

function cloneJson(value) {
  return JSON.parse(JSON.stringify(value));
}

function manifestPathValue(target, pathParts, value) {
  if (!target || !Array.isArray(pathParts) || !pathParts.length) return;
  let cursor = target;
  for (const part of pathParts.slice(0, -1)) {
    if (!cursor[part] || typeof cursor[part] !== "object" || Array.isArray(cursor[part])) cursor[part] = {};
    cursor = cursor[part];
  }
  cursor[pathParts[pathParts.length - 1]] = cloneJson(value);
}

function addManifestBackfillSuggestion(suggestions, suggestion) {
  const pathParts = suggestion.pathParts || String(suggestion.fieldPath || "").split(".").filter(Boolean);
  const fieldPath = suggestion.fieldPath || pathParts.join(".");
  suggestions.push({
    id: suggestion.id || safeFileStem(`${suggestion.category || "manifest"}-${fieldPath || suggestions.length}`, "backfill"),
    category: suggestion.category || "manifest",
    label: suggestion.label || fieldPath || "Manifest field",
    fieldPath,
    pathParts,
    level: suggestion.level || (suggestion.safeToApply ? "safe" : "review"),
    safeToApply: suggestion.safeToApply === true,
    reason: suggestion.reason || "",
    evidence: suggestion.evidence || "",
    value: suggestion.value,
    details: suggestion.details || []
  });
}

function manifestBackfillDraftManifest(manifest, suggestions, safeOnly = true) {
  const draft = cloneJson(manifest || {});
  for (const suggestion of suggestions || []) {
    if (safeOnly && !suggestion.safeToApply) continue;
    if (!suggestion.pathParts?.length || suggestion.value === undefined) continue;
    manifestPathValue(draft, suggestion.pathParts, suggestion.value);
  }
  return draft;
}

function manifestBackfillCanWrite(manifestPath) {
  if (!manifestPath) return false;
  const resolved = path.resolve(manifestPath);
  const modsRoot = path.join(projectDir, "mods");
  return isInsideOrSame(modsRoot, resolved) && path.basename(resolved).toLowerCase() === "mod.json";
}

function sourceTrustBackfillValue(manifest, trust, imported) {
  const today = manifestBackfillToday();
  if (!imported || trust.status === "workbench-authored") {
    return {
      ...(manifest.sourceTrust && typeof manifest.sourceTrust === "object" && !Array.isArray(manifest.sourceTrust) ? manifest.sourceTrust : {}),
      status: "workbench-authored",
      sourceUrl: trust.sourceUrl || "",
      checkedDate: trust.checkedDate || today,
      evidenceLabel: trust.evidenceLabel || "local-confirmed",
      notes: trust.notes || "Workbench-authored source in this repo; source trust does not prove runtime behavior.",
      permissions: trust.permissions || "Original hand-authored mod/workbench files; no third-party package reuse declared."
    };
  }
  return {
    status: trust.status || "unknown",
    sourceUrl: trust.sourceUrl || "",
    checkedDate: trust.checkedDate || today,
    evidenceLabel: trust.evidenceLabel || "community-claim",
    notes: trust.notes || "Review the source page/package and record permission or redistribution boundaries before applying.",
    permissions: trust.permissions || ""
  };
}

function addManifestBackfillSourceTrust(suggestions, manifest) {
  const trust = communitySourceTrustRecord(manifest);
  const imported = communityManifestLooksImported(manifest, trust);
  const hasExplicit = Object.prototype.hasOwnProperty.call(manifest || {}, "sourceTrust");
  const needsWorkbenchFields = trust.status === "workbench-authored" && (!trust.checkedDate || !trust.evidenceLabel || !trust.notes);
  if (hasExplicit && trust.status && !needsWorkbenchFields) return;
  const value = sourceTrustBackfillValue(manifest, trust, imported);
  addManifestBackfillSuggestion(suggestions, {
    category: "source-trust",
    label: "Source trust",
    fieldPath: "sourceTrust",
    pathParts: ["sourceTrust"],
    safeToApply: !imported || trust.status === "workbench-authored",
    reason: (!imported || trust.status === "workbench-authored")
      ? "The selected workspace mod is locally Workbench-authored; this can be recorded without claiming gameplay proof."
      : "The mod appears to have an imported/community source. Record this only after a human source and permission review.",
    evidence: imported ? (trust.sourceUrl || "manifest import/link metadata") : relFromProject(projectDir),
    value
  });
}

function addManifestBackfillEntryBehavior(suggestions, manifest) {
  const entry = communityEntryBehaviorRecord(manifest);
  const needsEntry = communityNeedsEntryBehavior(manifest);
  const hasExplicit = Object.prototype.hasOwnProperty.call(manifest || {}, "entryBehavior");
  if (hasExplicit && entry.kind) return;
  const value = needsEntry
    ? {
        kind: entry.kind || "unknown",
        notes: entry.notes || "Classify as replacement, hidden-entry-reuse, new-user-facing-entry, or original-new-entry after asset/session review."
      }
    : {
        kind: "not-applicable",
        notes: entry.notes || "Workbench did not detect item, decor, recipe, build-menu, or UI-entry behavior in the current manifest text."
      };
  addManifestBackfillSuggestion(suggestions, {
    category: "entry-behavior",
    label: "Entry behavior",
    fieldPath: "entryBehavior",
    pathParts: ["entryBehavior"],
    safeToApply: !needsEntry,
    reason: needsEntry
      ? "This mod mentions an entry-like surface, so a person should classify how the entry appears to players."
      : "No entry-like surface was detected, so not-applicable is the conservative metadata value.",
    evidence: needsEntry ? "manifest text mentions item/decor/recipe/build-menu/UI behavior" : "community entry scan",
    value
  });
}

function addManifestBackfillFileHashes(suggestions, root, manifest) {
  if (!Array.isArray(manifest?.files) || !manifest.files.length) return;
  const records = releaseGateManifestFileRecords(root, manifest);
  const updatedFiles = manifest.files.map((entry) => ({ ...entry }));
  const changed = [];
  const missing = [];
  records.forEach((record, index) => {
    if (!record.relativePath) return;
    if (!record.exists) {
      missing.push(record.relativePath);
      return;
    }
    const entry = updatedFiles[index];
    const currentHash = String(entry.sha256 || "").toLowerCase();
    const currentSize = entry.sizeBytes === undefined || entry.sizeBytes === null ? null : Number(entry.sizeBytes);
    if (currentHash !== record.sha256 || currentSize !== record.sizeBytes) {
      entry.sha256 = record.sha256;
      entry.sizeBytes = record.sizeBytes;
      changed.push(`${record.relativePath} (${record.sizeBytes} bytes)`);
    }
  });
  if (changed.length) {
    addManifestBackfillSuggestion(suggestions, {
      category: "file-hashes",
      label: "Manifest file hashes and sizes",
      fieldPath: "files",
      pathParts: ["files"],
      safeToApply: true,
      reason: "The Workbench recalculated SHA-256 and byte size from files that currently exist under the selected mod root.",
      evidence: changed.slice(0, 12).join("; "),
      value: updatedFiles,
      details: changed
    });
  }
  if (missing.length) {
    addManifestBackfillSuggestion(suggestions, {
      category: "file-hashes",
      label: "Missing manifest-listed files",
      fieldPath: "files",
      safeToApply: false,
      reason: "Some manifest-listed files are missing, so the Workbench cannot safely refresh their hashes.",
      evidence: missing.slice(0, 12).join("; "),
      details: missing
    });
  }
}

function manifestBackfillCollectMarkers(manifest) {
  const markers = new Set();
  const addMarker = (value) => {
    const textValue = String(value || "").trim();
    if (textValue) markers.add(textValue);
  };
  const addMarkerBlock = (block) => {
    if (!block || typeof block !== "object") return;
    addMarker(block.version);
    addMarker(block.consoleCommand);
    for (const marker of block.important || block.stableMarkers || block.markers || []) addMarker(marker);
  };
  addMarkerBlock(manifest?.runtimeMarkers);
  for (const source of collectBridgeSourceObjects(manifest)) {
    addMarkerBlock(source?.runtimeMarkers);
    addMarkerBlock(source?.dashboardBridge?.runtimeMarkers);
  }
  return [...markers].slice(0, 16);
}

function manifestBackfillRuntimeDraft(root, details, manifest) {
  const scripts = releaseGateRuntimeScriptRecords(root);
  const scriptText = scripts.map((record) => record.text).join("\n\n");
  const configText = scripts.map((record) => record.configText).join("\n\n");
  const readmeText = `${details?.readmeText || ""}\n${scripts.map((record) => record.runtimeReadmeText).join("\n\n")}`;
  const allText = `${scriptText}\n${configText}\n${readmeText}\n${releaseGateCompactText(manifest || {})}`;
  const sourceText = `${scriptText}\n${configText}`;
  const safeModePresent = /\b(safe[-_ ]?mode|safeMode|SAFE_MODE|safe_mode)\b/i.test(allText);
  const safeModeOffDefault = /\b(safeMode|SAFE_MODE|safe_mode)\s*[:=]\s*(false|0|off)\b/i.test(configText);
  const startupMutationOn = /\b(APPLY_ON_STARTUP|STARTUP_APPLY|AUTO_APPLY|RUN_ON_STARTUP)\s*[:=]\s*(true|1|yes|on)\b/i.test(sourceText);
  const startupMutationOff = /\b(APPLY_ON_STARTUP|STARTUP_APPLY|AUTO_APPLY|RUN_ON_STARTUP)\s*[:=]\s*(false|0|no|off)\b/i.test(sourceText)
    || /startup[^.\n]{0,80}(off|disabled|false|report-only|manual)/i.test(allText);
  const mutationSurface = /(SetPropertyValue|:\s*Set\b|obj\s*\[[^\]]+\]\s*=|Inventory[^.\n]{0,60}=|itemParams[^.\n]{0,60}=|grant[-_ ]?(success|reward|currency)|reward[-_ ]?(grant|apply))/i.test(sourceText);
  const broadDiscovery = /\b(DumpAllActors|ForEachUObject|FindObjects|FindAllOf|StaticFindObject)\b|dump\s+all\s+actors|all-object|all object|all-property|recursive widget|widget-tree/i.test(sourceText);
  const activeBroadToggle = /(ENABLE_|ALLOW_|RUN_|AUTO_|USE_)[A-Z0-9_]*(SCAN|DUMP|DISCOVERY|STATIC|LOOKUP|PROBE)[A-Z0-9_]*\s*=\s*(true|1|yes|on)/i.test(configText);
  const loopsOrHooks = /\b(LoopAsync|ExecuteWithDelay|RegisterHook)\b/i.test(sourceText);
  const capsPresent = /\b(MAX_|LIMIT|CAP|BUDGET|SAMPLE_LIMIT|COOLDOWN|INTERVAL|POLL_MS|RATE_LIMIT|MAX[A-Z0-9_]+|max_[a-z0-9_]+)\b/i.test(allText);
  const pcallPresent = /\b(pcall|xpcall)\b/i.test(sourceText);
  const nilGuardPresent = /\b(nil|type\s*\(|IsValid|missing|unavailable|guard|skip|pcall)\b/i.test(sourceText);
  const retiredUnsafe = /(disabled-after-crash|disabled-after-repeat-crash|retired|unsafe scan|crash-prone|do not re-enable|disabled by default|blocked after crash|crashed-retired)/i.test(allText);
  const disableCommand = /\b(disable|safe|stop|restore|disarm)\b/i.test(readmeText) && /\b(disable|safe|stop|restore|disarm)\b/i.test(sourceText);
  const bridgeSources = collectBridgeSourceObjects(manifest);
  let mobileRisky = false;
  for (const source of bridgeSources) {
    const profile = bridgeProfileFromManifestSource({ manifest, manifestPath: details?.manifestPath || "", modRoot: root }, source);
    if (!profile) continue;
    for (const command of profile.mobileSafeCommands || []) {
      if (bridgeAccessAtLeast(inferredBridgeCommandAccess(command, profile), "mutating-lab")) mobileRisky = true;
    }
  }
  const draft = {
    reviewStatus: "draft-from-workbench-scan",
    reviewNotes: "Confirm these safety promises against source, config, README, and a controlled session before sharing."
  };
  if (safeModePresent || safeModeOffDefault) draft.safeModeDefault = safeModePresent && !safeModeOffDefault;
  if (startupMutationOff || startupMutationOn || !mutationSurface) draft.startupMutation = startupMutationOn ? true : false;
  if (loopsOrHooks) draft.startupLoops = false;
  if (bridgeSources.length || startupMutationOff || !mutationSurface) draft.manualActivationOnly = true;
  if (broadDiscovery || activeBroadToggle) draft.broadDiscoveryDefault = activeBroadToggle ? true : false;
  if (capsPresent) draft.scanCaps = { observed: "Caps, limits, budgets, or cooldown markers were detected; confirm exact numeric values before release." };
  if (pcallPresent) draft.protectedCalls = true;
  if (nilGuardPresent) draft.nilGuards = true;
  if (disableCommand) draft.killSwitch = { command: "disable/safe command detected", marker: "disabled" };
  const markers = manifestBackfillCollectMarkers(manifest);
  if (markers.length) draft.stableMarkers = markers;
  if (retiredUnsafe || /DumpAllActors|dump\s+all\s+actors/i.test(allText)) draft.retiredUnsafeScans = retiredUnsafe ? ["retired unsafe scan documented"] : ["DumpAllActors"];
  if (!mobileRisky) draft.mobileMutationAllowed = false;
  return { draft, scriptsChecked: scripts.length, runtimeLike: Boolean(scripts.length || bridgeSources.length || /ue4ss|runtime|hybrid/i.test(String(manifest?.modType || details?.kind || ""))) };
}

function addManifestBackfillRuntimeSafety(suggestions, root, details, manifest) {
  const explicitRecords = runtimeSafetyPromiseRecords(manifest);
  const runtime = manifestBackfillRuntimeDraft(root, details, manifest);
  if (!runtime.runtimeLike || explicitRecords.length) return;
  addManifestBackfillSuggestion(suggestions, {
    category: "runtime-safety",
    label: "Runtime safety promises",
    fieldPath: "runtimeSafety",
    pathParts: ["runtimeSafety"],
    safeToApply: false,
    reason: "Runtime safety is a promise about behavior. The Workbench can draft from source/config markers, but a person should confirm it before writing it into mod.json.",
    evidence: `${runtime.scriptsChecked} runtime script(s) inspected`,
    value: runtime.draft
  });
}

function addManifestBackfillProvenance(suggestions, root, manifest) {
  const records = releaseGateManifestFileRecords(root, manifest);
  const families = releaseGatePackageFamilies(records);
  const observedSidecars = [...new Set(families.flatMap((family) => family.extensions))].sort();
  const needsPakProvenance = families.length > 0
    || /pak|iostore/i.test(String(manifest?.modType || manifest?.plannedGeneratedModType || ""))
    || (manifest?.sourceAssets || []).some((asset) => /^\/(game|r5|r5businessrules)\//i.test(String(asset?.assetPath || asset?.objectPath || asset?.packagePath || "")));
  if (!needsPakProvenance) return;
  const provenance = releaseGateProvenance(manifest);
  const hasValue = Object.keys(provenance).length > 0;
  const declaredSidecars = releaseGateSidecarList(provenance.outputSidecars || provenance.sidecars || provenance.outputSidecarExtensions);
  const weakValue = (value) => {
    const textValue = String(value || "").trim().toLowerCase();
    return !textValue || ["unknown", "unverified", "not recorded", "n/a", "null"].includes(textValue) || /\bcandidate\b|\bunverified\b/.test(textValue);
  };
  const missingCore = !hasValue
    || weakValue(provenance.gameEngineEvidence)
    || weakValue(provenance.sourceContainerType)
    || weakValue(provenance.sourceContainerBasename)
    || weakValue(provenance.packagingTool)
    || weakValue(provenance.packagingToolVersion)
    || weakValue(provenance.packagingToolPath)
    || !declaredSidecars.length;
  const missingObservedSidecars = observedSidecars.filter((item) => !declaredSidecars.includes(item));
  if (!missingCore && !missingObservedSidecars.length) return;
  const draftSidecars = observedSidecars.length ? observedSidecars : declaredSidecars;
  const iostoreObserved = draftSidecars.includes("ucas") || draftSidecars.includes("utoc");
  const draft = {
    ...provenance,
    gameEngineEvidence: weakValue(provenance.gameEngineEvidence) ? "Windrose executable metadata observed as UE 5.6.1 on 2026-05-18" : provenance.gameEngineEvidence,
    sourceContainerType: weakValue(provenance.sourceContainerType) ? (iostoreObserved ? "iostore" : draftSidecars.includes("pak") ? "pak" : "unknown") : provenance.sourceContainerType,
    sourceContainerBasename: weakValue(provenance.sourceContainerBasename) ? (families.length === 1 ? families[0].basename : "unknown") : provenance.sourceContainerBasename,
    packagingTool: weakValue(provenance.packagingTool || provenance.tool) ? (iostoreObserved ? "retoc" : draftSidecars.includes("pak") ? "repak" : "unknown") : (provenance.packagingTool || provenance.tool),
    packagingToolVersion: weakValue(provenance.packagingToolVersion || provenance.toolVersion) ? "" : (provenance.packagingToolVersion || provenance.toolVersion),
    packagingToolPath: provenance.packagingToolPath || provenance.toolPath || "",
    outputSidecars: [...new Set([...declaredSidecars, ...observedSidecars])].sort(),
    notes: provenance.notes || "Workbench draft only. Confirm original source container, packaging tool, version/path, and package-load evidence before release."
  };
  addManifestBackfillSuggestion(suggestions, {
    category: "package-provenance",
    label: "Package provenance",
    fieldPath: "packageProvenance",
    pathParts: ["packageProvenance"],
    safeToApply: false,
    reason: "The Workbench can infer observed sidecars and known engine evidence, but source container and packaging tool facts need human proof.",
    evidence: observedSidecars.length ? `Observed sidecars: ${observedSidecars.join(", ")}` : "Pak/IoStore-shaped manifest or source asset targets",
    value: draft
  });
}

function addManifestBackfillAssetLinks(suggestions, settings, manifest) {
  const assets = Array.isArray(manifest?.sourceAssets) ? manifest.sourceAssets : [];
  if (!assets.length) return;
  let relationshipReport = null;
  try {
    relationshipReport = listAssetRelationships(settings);
  } catch {
    relationshipReport = null;
  }
  const byAssetPath = relationshipReport?.byAssetPath || {};
  const updatedAssets = assets.map((asset) => ({ ...asset }));
  const linked = [];
  const missing = [];
  assets.forEach((asset, index) => {
    const assetPath = String(asset?.assetPath || asset?.objectPath || asset?.packagePath || "").toLowerCase();
    if (!assetPath) return;
    const relationship = byAssetPath[assetPath];
    if (relationship && (!asset.confidence || !asset.evidence)) {
      if (!updatedAssets[index].confidence && relationship.confidence) updatedAssets[index].confidence = relationship.confidence;
      if (!updatedAssets[index].evidenceLabel && relationship.evidenceLabel) updatedAssets[index].evidenceLabel = relationship.evidenceLabel;
      if (!updatedAssets[index].evidence && (relationship.sessionPath || relationship.evidenceSource)) {
        updatedAssets[index].evidence = relationship.sessionPath || relationship.evidenceSource;
      }
      linked.push(asset.assetPath || asset.objectPath || asset.packagePath);
    } else if (!asset.confidence || !asset.evidence) {
      missing.push(asset.assetPath || asset.objectPath || asset.packagePath);
    }
  });
  if (linked.length) {
    addManifestBackfillSuggestion(suggestions, {
      category: "asset-confidence",
      label: "Asset confidence links",
      fieldPath: "sourceAssets",
      pathParts: ["sourceAssets"],
      safeToApply: false,
      reason: "Local asset relationship records can seed sourceAssets confidence, but a person should confirm what belongs in tracked manifest metadata.",
      evidence: linked.slice(0, 12).join("; "),
      value: updatedAssets,
      details: linked
    });
  }
  if (missing.length) {
    addManifestBackfillSuggestion(suggestions, {
      category: "asset-confidence",
      label: "Source assets needing confidence",
      fieldPath: "sourceAssets",
      safeToApply: false,
      reason: "Some sourceAssets still need confidence and evidence links. Use the Asset Confidence panel or a session summary before promoting them.",
      evidence: missing.slice(0, 12).join("; "),
      details: missing
    });
  }
}

function manifestBackfillReport(inputPath, settings) {
  const subject = inspectReleaseSubject(inputPath || settings.SelectedRuntimeModPath);
  const details = subject.details;
  const root = details.root;
  const manifest = details.manifestSource === "package" ? details.manifest : null;
  if (!manifest) {
    return {
      ok: true,
      checkedUtc: new Date().toISOString(),
      selectedRoot: subject.selectedRoot,
      root,
      relativeRoot: relFromProject(root),
      manifestPath: details.manifestPath || "",
      canApply: false,
      applyBlockedReason: "No canonical mod.json was found.",
      counts: { safe: 0, review: 0, info: 1, total: 0 },
      suggestions: [],
      safeDraftManifest: null
    };
  }
  const suggestions = [];
  addManifestBackfillSourceTrust(suggestions, manifest);
  addManifestBackfillEntryBehavior(suggestions, manifest);
  addManifestBackfillFileHashes(suggestions, root, manifest);
  addManifestBackfillProvenance(suggestions, root, manifest);
  addManifestBackfillRuntimeSafety(suggestions, root, details, manifest);
  addManifestBackfillAssetLinks(suggestions, settings, manifest);
  const safeDraftManifest = manifestBackfillDraftManifest(manifest, suggestions, true);
  const canApply = manifestBackfillCanWrite(details.manifestPath) && suggestions.some((item) => item.safeToApply);
  const counts = {
    safe: suggestions.filter((item) => item.safeToApply).length,
    review: suggestions.filter((item) => !item.safeToApply && item.level !== "info").length,
    info: suggestions.filter((item) => item.level === "info").length,
    total: suggestions.length
  };
  return {
    ok: true,
    checkedUtc: new Date().toISOString(),
    selectedRoot: subject.selectedRoot,
    root,
    relativeRoot: relFromProject(root),
    name: details.name,
    kind: details.kind,
    manifestPath: details.manifestPath || "",
    manifestRelativePath: relFromProject(details.manifestPath || ""),
    canApply,
    applyBlockedReason: !manifestBackfillCanWrite(details.manifestPath)
      ? "Safe apply is only allowed for workspace mod manifests under mods/."
      : suggestions.some((item) => item.safeToApply) ? "" : "No safe auto-apply suggestions are available.",
    counts,
    suggestions,
    safeDraftManifest
  };
}

function applyManifestBackfill(inputPath, settings) {
  const report = manifestBackfillReport(inputPath || settings.SelectedRuntimeModPath, settings);
  if (!report.canApply) throw new Error(report.applyBlockedReason || "No safe manifest backfills are available.");
  const manifestPath = path.resolve(report.manifestPath);
  if (!manifestBackfillCanWrite(manifestPath)) throw new Error("Refusing to edit a manifest outside mods/.");
  const manifest = readJsonIfExists(manifestPath);
  if (!manifest) throw new Error("Could not reread mod.json before applying backfills.");
  const applied = report.suggestions.filter((item) => item.safeToApply && item.pathParts?.length && item.value !== undefined);
  const nextManifest = manifestBackfillDraftManifest(manifest, applied, false);
  fs.writeFileSync(manifestPath, `${JSON.stringify(nextManifest, null, 2)}\n`, "utf8");
  writeStatus(`Applied ${applied.length} safe manifest backfill(s) to ${relFromProject(manifestPath)}.`);
  return {
    ok: true,
    manifestPath,
    applied: applied.map((item) => ({ fieldPath: item.fieldPath, label: item.label, reason: item.reason })),
    report: manifestBackfillReport(inputPath || report.root, settings)
  };
}

function releaseGateSubjectProfiles(subject, details, manifest) {
  const record = { manifest, manifestPath: details.manifestPath, modRoot: details.root };
  const profiles = [];
  const add = (profile) => {
    if (!profile) return;
    const idKey = String(profile.id || "").toLowerCase();
    const prefixKey = String(profile.prefix || "").toLowerCase();
    const runtimeKey = String(profile.runtimeModName || "").toLowerCase();
    if (profiles.some((item) => {
      const itemId = String(item.id || "").toLowerCase();
      const itemPrefix = String(item.prefix || "").toLowerCase();
      const itemRuntime = String(item.runtimeModName || "").toLowerCase();
      return (idKey && itemId === idKey) || (prefixKey && runtimeKey && itemPrefix === prefixKey && itemRuntime === runtimeKey);
    })) return;
    profiles.push(profile);
  };
  for (const source of collectBridgeSourceObjects(manifest)) add(bridgeProfileFromManifestSource(record, source));

  const knownProfiles = Object.values(allBridgeProfiles());
  for (const runtimeName of manifestRuntimeFolders(record)) {
    const runtimeKey = String(runtimeName || "").toLowerCase();
    const known = knownProfiles.find((profile) => {
      return profile.runtimeModName.toLowerCase() === runtimeKey
        || profile.id.toLowerCase() === runtimeKey
        || profile.prefix.toLowerCase() === runtimeKey;
    });
    if (known) add(known);
  }
  const selectedRuntimeName = runtimeNameFromWorkbenchPath(subject.selectedRoot || details.root);
  if (selectedRuntimeName) {
    const selectedKey = selectedRuntimeName.toLowerCase();
    const known = knownProfiles.find((profile) => {
      return profile.runtimeModName.toLowerCase() === selectedKey
        || profile.id.toLowerCase() === selectedKey
        || profile.prefix.toLowerCase() === selectedKey;
    });
    if (known) add(known);
  }
  return profiles;
}

function releaseGatePreTestFindingLevel(channel, category) {
  if (category.status === "clear") return "ok";
  if (category.id === "restart-state" || category.id === "pending-ack") return "warning";
  if (category.id === "source-stage-installed" && /not installed/i.test(category.message || "")) return "warning";
  const releaseShaped = channel === "stable" || channel === "scout";
  if (releaseShaped && category.status === "blocked") return "error";
  return "warning";
}

function slimReleaseGatePreTestReport(report) {
  return {
    profile: report.profile,
    status: report.status,
    ready: report.ready,
    truthGate: report.truthGate,
    restart: report.restart,
    process: {
      checked: report.process?.checked,
      running: report.process?.running,
      names: report.process?.names || []
    },
    bridge: {
      dashboardBridgeEnabled: report.bridge?.dashboardBridgeEnabled,
      scriptsPath: report.bridge?.scriptsPath || "",
      pending: report.bridge?.pending ? {
        path: report.bridge.pending.path || "",
        command: report.bridge.pending.console_line || report.bridge.pending.command || report.bridge.pending.id || ""
      } : null,
      ack: report.bridge?.ack ? {
        path: report.bridge.ack.path || "",
        status: report.bridge.ack.status || "",
        error: report.bridge.ack.error || ""
      } : null
    },
    installMatchCounts: report.installMatchCounts,
    profileMarkerCounts: report.profileMarkerCounts,
    safetyCounts: report.safetyCounts,
    counts: report.counts
  };
}

function releaseGatePreTestTruthSummary(subject, details, manifest, settings) {
  const channel = String(manifest?.releaseChannel || "").toLowerCase();
  const findings = [];
  const reports = [];
  const profiles = releaseGateSubjectProfiles(subject, details, manifest);
  const runtimeNames = manifestRuntimeFolders({ manifest, manifestPath: details.manifestPath, modRoot: details.root });
  if (!profiles.length) {
    findings.push({
      level: runtimeNames.length ? "warning" : "ok",
      category: "pre-test-truth",
      message: runtimeNames.length
        ? `Runtime folder(s) ${runtimeNames.join(", ")} were detected, but no console/dashboard profile could be matched for before-test truth checks.`
        : "No UE4SS runtime profile was declared for this mod, so no before-test runtime cross-check was needed."
    });
  }

  for (const profile of profiles) {
    try {
      const report = gameplayTestPrepReport(settings, {
        profile: profile.id || profile.prefix || profile.runtimeModName,
        modPath: subject.selectedRoot || details.root,
        sessionLabel: `${profile.id || profile.prefix || profile.runtimeModName}_release_gate`
      });
      reports.push(slimReleaseGatePreTestReport(report));
      for (const category of report.truthGate?.categories || []) {
        if (category.status === "clear") continue;
        const detailsText = (category.details || []).filter(Boolean).slice(0, 2).join(" | ");
        findings.push({
          level: releaseGatePreTestFindingLevel(channel, category),
          category: "pre-test-truth",
          message: `${report.profile.displayName}: ${category.label}: ${category.message}${detailsText ? ` Details: ${detailsText}` : ""}`,
          profile: report.profile.id,
          mod: report.profile.runtimeModName
        });
      }
    } catch (err) {
      findings.push({
        level: "warning",
        category: "pre-test-truth",
        message: `Before-test truth checks could not run for ${profile.displayName || profile.runtimeModName || profile.id}: ${err.message}`,
        profile: profile.id || "",
        mod: profile.runtimeModName || ""
      });
    }
  }

  if (profiles.length && !findings.length) {
    findings.push({
      level: "ok",
      category: "pre-test-truth",
      message: "Before-test truth gate is clear for the selected runtime profile(s)."
    });
  }
  const errors = findings.filter((item) => item.level === "error").length;
  const warnings = findings.filter((item) => item.level === "warning").length;
  return {
    ok: true,
    status: errors ? "blocked" : warnings ? "caution" : "clear",
    profilesChecked: profiles.length,
    runtimeNames,
    findings,
    reports
  };
}

function releaseGateReport(inputPath, settings) {
  const subject = inspectReleaseSubject(inputPath);
  const details = subject.details;
  const root = details.root;
  const manifest = details.manifestSource === "package" ? details.manifest : null;
  const items = [];
  const add = (level, category, message, extra = {}) => addReleaseGateItem(items, level, category, message, extra);
  const channel = String(manifest?.releaseChannel || "").toLowerCase();
  const confidence = String(manifest?.confidence || "").toLowerCase();
  const releaseShaped = channel === "stable" || channel === "scout";
  const { readmes, changelogs, combinedText } = releaseGateReadmeFiles(details);

  if (subject.selectedNestedSource) {
    add("info", "manifest-package", "Selected source is inside a workspace mod; release gate evaluated the owning mod folder.", { path: relFromProject(root) });
  }
  for (const item of details.health || []) {
    if (item.level === "ok") continue;
    add(item.level, "manifest-package", item.message);
  }
  if (!manifest) {
    add("error", "release-channel", "No canonical mod.json was found, so release channel and confidence cannot be trusted.");
  } else {
    if (!["stable", "scout", "lab"].includes(channel)) add("error", "release-channel", "releaseChannel must be stable, scout, or lab before sharing.");
    if (channel === "lab") add("error", "release-channel", "releaseChannel=lab means private/local only. Do not share this as a public mod yet.");
    if (!confidence) add("error", "release-channel", "confidence is missing; use candidate, linked, runtime-confirmed, or mod-proven.");
    if (channel === "stable" && confidence !== "mod-proven") add("error", "release-channel", "Stable release requires confidence=mod-proven.");
    if (channel === "scout" && !["runtime-confirmed", "mod-proven"].includes(confidence)) add("warning", "release-channel", "Scout releases should have runtime-confirmed evidence before sharing as a useful diagnostic.");
    if (manifest.isInstallable === false || manifest.packageReady === false) add("error", "release-channel", "Manifest says this is not installable or package-ready yet.");
    if ((manifest.installTargets || []).includes("workbench-only")) add("error", "release-channel", "installTargets includes workbench-only; this is not a shareable Windrose mod package.");
    if (!manifest.gameVersionTested) add(channel === "stable" ? "error" : "warning", "release-channel", "gameVersionTested or a tested date should be recorded before sharing.");
  }

  if (!readmes.length) {
    add("error", "readme-transparency", "README.md is missing.");
  } else {
    if (!/(^|\n)\s*#{1,3}\s*(How It Works|Reviewer Notes)\b/i.test(combinedText)) {
      add(releaseShaped ? "error" : "warning", "readme-transparency", "README should include a plain-language How It Works or Reviewer Notes section.");
    }
    if (!includesAnyText(combinedText, ["risk", "safety", "known risk", "rollback", "uninstall", "crash", "save", "multiplayer", "server"])) {
      add(releaseShaped ? "error" : "warning", "readme-transparency", "README should explain safety/risk, rollback/uninstall, save, multiplayer, or crash boundaries in plain language.");
    }
  }
  if (!changelogs.length) add("warning", "readme-transparency", "CHANGELOG.md is missing or not visible to the package inspector.");
  if (manifest?.knownRisks?.length && !includesAnyText(combinedText, ["known risk", "risk", "caution", "warning"])) {
    add("warning", "readme-transparency", "Manifest has knownRisks but README does not visibly discuss risks.");
  }
  if (manifest?.saveRisk && String(manifest.saveRisk.level || "").toLowerCase() !== "none-known" && !includesAnyText(combinedText, ["save", "backup", "steam cloud"])) {
    add("warning", "readme-transparency", "Manifest saveRisk should be mirrored in README save/backup guidance.");
  }

  const evidence = manifest ? releaseGateSessionEvidence(root, manifest) : [];
  const evidenceWithFiles = evidence.filter((item) => item.exists);
  const nonPendingEvidence = evidenceWithFiles.filter((item) => !/^(pending|todo|planned|blocked)?$/i.test(String(item.result || "").trim()));
  if (!evidence.length) {
    add(releaseShaped ? "error" : "warning", "test-evidence", "No testSessions entries or sessions/summary.md evidence found.");
  } else if (!evidenceWithFiles.length) {
    add(releaseShaped ? "error" : "warning", "test-evidence", "Test evidence is declared, but no referenced summary file was found.");
  } else if (!nonPendingEvidence.length) {
    add(releaseShaped ? "error" : "warning", "test-evidence", "Only pending/unclear test evidence was found; sharing needs a controlled result summary.");
  } else {
    add("ok", "test-evidence", `Found ${nonPendingEvidence.length} non-pending test evidence record(s).`);
  }
  if (channel === "stable" && confidence !== "mod-proven") {
    add("error", "test-evidence", "Stable sharing needs behavior proof, not only package presence or source inspection.");
  }
  items.push(...releaseGateSensitiveEvidenceFindings(manifest, combinedText, evidence));
  items.push(...releaseGateCommunityFindings(manifest, combinedText));

  const runtimeSafety = manifest
    ? releaseGateRuntimeSafetyFindings(details, manifest, combinedText, evidence, settings)
    : { findings: [], scriptsChecked: 0, runtimeNames: [] };
  items.push(...runtimeSafety.findings);

  const preTestTruth = manifest
    ? releaseGatePreTestTruthSummary(subject, details, manifest, settings)
    : { ok: true, status: "blocked", profilesChecked: 0, runtimeNames: [], findings: [], reports: [] };
  items.push(...preTestTruth.findings);

  const evidenceAging = manifest
    ? releaseGateEvidenceAgingReport(subject, details, manifest, evidence, settings)
    : { ok: true, status: "blocked", label: "Evidence age not checked", latestEvidence: null, newestSurface: null, runtimeHashes: { runtimeNames: [], records: [], comparisons: [], mismatchCount: 0, mismatches: [] }, assetConfidence: { checked: 0, current: 0, stale: 0 }, findings: [] };
  items.push(...evidenceAging.findings);

  const currentTruth = manifest
    ? currentTruthReport(root, settings, { strict: channel === "stable" })
    : { ok: true, status: "error", counts: { errors: 0, warnings: 0, info: 0, ok: 0 }, mods: [] };
  for (const modTruth of currentTruth.mods || []) {
    for (const finding of modTruth.findings || []) {
      if (finding.level === "ok") continue;
      add(finding.level, "current-truth", `${modTruth.displayName}: ${finding.message}`, { path: finding.path || modTruth.modRoot, category: finding.category });
    }
  }
  if (manifest && !(currentTruth.mods || []).some((modTruth) => (modTruth.findings || []).some((finding) => finding.level !== "ok"))) {
    add("ok", "current-truth", "Current truth card, manifest, README, session, audit, and decision-index sources are aligned.");
  }

  const localOnlySweep = manifest
    ? localOnlySweepReport({ mode: "release", path: root, maxDepth: 8 })
    : { ok: true, mode: "release", counts: { errors: 0, warnings: 0, info: 0 }, items: [] };
  for (const item of (localOnlySweep.items || []).slice(0, 40)) {
    add(item.level, "local-only-sweep", `${item.path}: ${item.reason}`, { path: item.path, localOnlyType: item.type });
  }
  if (manifest && !(localOnlySweep.items || []).some((item) => item.level !== "info")) {
    add("ok", "local-only-sweep", "Local-only pre-commit/release sweep found no blocking files in this release boundary.");
  }

  const releaseArchive = releaseGateArchiveSummary(subject, details, manifest);
  items.push(...releaseArchive.findings);

  const bridgeSources = manifest ? collectBridgeSourceObjects(manifest) : [];
  let commandProfiles = 0;
  const seenProfileKeys = new Set();
  const seenReadmeCommandLines = new Set();
  for (const source of bridgeSources) {
    const profile = bridgeProfileFromManifestSource({ manifest, manifestPath: details.manifestPath, modRoot: root }, source);
    if (!profile) continue;
    const profileKey = `${profile.id}:${profile.prefix}:${profile.runtimeModName}`.toLowerCase();
    if (seenProfileKeys.has(profileKey)) continue;
    seenProfileKeys.add(profileKey);
    commandProfiles += 1;
    const commands = [...profile.safeCommands].sort();
    const commandLines = commands.map((command) => `${profile.prefix} ${command}`);
    const hasAccessPolicy = [
      source?.commandAccess,
      source?.bridgeCommandAccess,
      source?.dashboardBridge?.commandAccess,
      source?.dashboardBridge?.bridgeCommandAccess,
      source?.dashboardBridge?.commandAccessTiers,
      manifest?.variants?.commandAccess,
      manifest?.variants?.bridgeCommandAccess
    ].some(Boolean);
    if (commands.length && !hasAccessPolicy && channel !== "lab") add("error", "command-risk", `${profile.prefix} commands do not declare command access tiers.`);
    const serverRisk = commands.filter((command) => inferredBridgeCommandAccess(command, profile) === "server-risk");
    const mutating = commands.filter((command) => inferredBridgeCommandAccess(command, profile) === "mutating-lab");
    const mobileRisky = [...profile.mobileSafeCommands].filter((command) => bridgeAccessAtLeast(inferredBridgeCommandAccess(command, profile), "mutating-lab"));
    if (serverRisk.length) add("error", "command-risk", `${profile.prefix} exposes server-risk commands: ${serverRisk.map((command) => `${profile.prefix} ${command}`).join(", ")}.`);
    if (mutating.length && channel !== "lab") add("error", "command-risk", `${profile.prefix} exposes mutating-lab commands outside a lab release: ${mutating.map((command) => `${profile.prefix} ${command}`).join(", ")}.`);
    if (mutating.length && channel === "lab") add("warning", "command-risk", `${profile.prefix} has mutating-lab commands; keep them desktop-confirmed and private: ${mutating.map((command) => `${profile.prefix} ${command}`).join(", ")}.`);
    if (mobileRisky.length) add("error", "command-risk", `${profile.prefix} mobile-safe list includes mutating/server-risk commands: ${mobileRisky.map((command) => `${profile.prefix} ${command}`).join(", ")}.`);
    for (const line of commandLines.slice(0, 40)) {
      const lineKey = line.toLowerCase();
      if (seenReadmeCommandLines.has(lineKey)) continue;
      seenReadmeCommandLines.add(lineKey);
      if (combinedText && !includesAnyText(combinedText, [line])) add(releaseShaped ? "error" : "warning", "readme-transparency", `README does not document command '${line}'.`);
    }
    const riskyLines = [...serverRisk, ...mutating].map((command) => `${profile.prefix} ${command}`);
    for (const line of riskyLines) {
      if (!includesAnyText(combinedText, [line]) || !includesAnyText(combinedText, ["desktop-only", "lab", "server-risk", "mutating-lab", "blocked", "private"])) {
        add("warning", "command-risk", `Risky command '${line}' needs explicit README documentation and boundary language.`);
      }
    }
  }
  if (!commandProfiles) add("info", "command-risk", "No console/dashboard command profiles declared for this mod.");

  const conflictReport = workspaceConflictReport(inputPath, settings, { subject });
  if (!conflictReport.conflicts.length) {
    add("ok", "conflict-check", "No workspace conflicts were detected for this mod.");
  } else {
    for (const conflict of conflictReport.conflicts.slice(0, 40)) {
      add(conflict.level, "conflict-check", conflict.message, {
        kind: conflict.kind,
        conflictKey: conflict.key,
        mod: conflict.mods.map((mod) => mod.displayName || mod.id).join(", "),
        acknowledged: conflict.acknowledged === true,
        evidenceBacked: conflict.evidenceBacked === true,
        originalLevel: conflict.originalLevel || conflict.level
      });
    }
    if (conflictReport.conflicts.length > 40) add("warning", "conflict-check", `${conflictReport.conflicts.length - 40} more conflict finding(s) were omitted from the release view.`);
  }

  const manifestFileSet = releaseGateManifestFileSet(manifest);
  const localOnly = [];
  for (const file of walkFiles(root)) {
    const relative = path.relative(root, file).replace(/\\/g, "/");
    const reason = releaseGateLocalOnlyReason(relative, manifestFileSet);
    if (reason) localOnly.push({ relativePath: relative, reason });
  }
  for (const item of localOnly.slice(0, 20)) {
    add("error", "package-boundary", `${item.relativePath} should not be in a shareable source/package boundary: ${item.reason}.`, { path: item.relativePath });
  }
  if (localOnly.length > 20) add("error", "package-boundary", `${localOnly.length - 20} more local-only/generated file(s) were found.`);
  if (!localOnly.length) add("ok", "package-boundary", "No generated packages, raw local evidence, logs, dumps, saves, or unlisted sidecars were found inside this boundary.");

  const categories = [
    releaseGateCategory("release-channel", "Release channel and confidence", items, "Release channel and confidence are coherent."),
    releaseGateCategory("readme-transparency", "README commands and risks", items, "README transparency checks are clear."),
    releaseGateCategory("test-evidence", "Test evidence", items, "Test evidence is present."),
    releaseGateCategory("evidence-aging", "Evidence age and drift", items, "Evidence is current against source, stage, installed runtime, and asset confidence records."),
    releaseGateCategory("current-truth", "Current truth drift", items, "Current truth card and durable route docs are aligned."),
    releaseGateCategory("runtime-safety", "Runtime safety and crash guards", items, "Runtime safety checks are clear."),
    releaseGateCategory("pre-test-truth", "Before-test truth gate", items, "Before-test runtime truth checks are clear."),
    releaseGateCategory("command-risk", "Command risk tiers", items, "Command risk surface is documented and acceptable."),
    releaseGateCategory("community-source", "Community source and entry behavior", items, "Community source trust, entry behavior, and support triage are clear."),
    releaseGateCategory("conflict-check", "Conflict check", items, "No workspace conflicts were detected for this mod."),
    releaseGateCategory("release-archive", "Release archive, hashes, and provenance", items, "Release archive layout, hashes, sidecars, and provenance are clear."),
    releaseGateCategory("local-only-sweep", "Local-only pre-commit/release sweep", items, "Local-only sweep is clear."),
    releaseGateCategory("package-boundary", "Generated/local evidence exclusion", items, "Generated packages and local evidence are excluded."),
    releaseGateCategory("manifest-package", "Manifest, files, and uninstall", items, "Manifest/package checks are clear.")
  ];
  const verdict = combineReleaseGate(categories, manifest);
  const releaseNotes = releaseGateBuildReleaseNotes(details, manifest, verdict, evidence, releaseArchive);
  const counts = {
    errors: items.filter((item) => item.level === "error").length,
    warnings: items.filter((item) => item.level === "warning").length,
    info: items.filter((item) => item.level === "info").length,
    ok: items.filter((item) => item.level === "ok").length
  };
  return {
    ok: true,
    shareable: verdict.status === "shareable",
    checkedUtc: new Date().toISOString(),
    selectedRoot: subject.selectedRoot,
    root,
    relativeRoot: relFromProject(root),
    name: details.name,
    kind: details.kind,
    version: details.version,
    manifestPath: details.manifestPath || "",
    releaseChannel: manifest?.releaseChannel || "",
    confidence: manifest?.confidence || "",
    packageReady: manifest?.packageReady,
    isInstallable: manifest?.isInstallable,
    verdict,
    categories,
    items,
    evidence,
    evidenceAging,
    currentTruth,
    runtimeSafety,
    preTestTruth,
    localOnlySweep,
    releaseArchive,
    releaseNotes,
    conflictReport,
    counts
  };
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
  const lifecycleForPackage = (itemPath) => manifestLifecycleInfo(readPackageManifest(itemPath).manifest || {});
  const displayKindForPackage = (itemPath) => {
    const manifestInfo = readPackageManifest(itemPath);
    const manifest = manifestInfo.manifest || {};
    if (manifest.modType === "ue4ss-lua") {
      if ((manifest.installTargets || []).includes("workbench-utility") || manifest.variants?.utilityType) return "Lua utility";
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
  const addSource = (itemPath, kind, name = path.basename(itemPath), ownerPackage = itemPath) => {
    if (!itemPath || isIgnored(itemPath)) return;
    const lifecycle = lifecycleForPackage(ownerPackage);
    sources.set(itemPath, {
      name,
      path: itemPath,
      kind,
      lifecycleStatus: lifecycle.status,
      retired: lifecycle.retired,
      supersededBy: lifecycle.supersededBy,
      lifecycleReason: lifecycle.reason
    });
  };
  const addDirectArchives = (folder, ownerPackage = folder) => {
    if (!fs.existsSync(folder)) return;
    for (const entry of fs.readdirSync(folder, { withFileTypes: true })) {
      if (!entry.isFile()) continue;
      const ext = path.extname(entry.name).toLowerCase();
      if (ext === ".zip" || ext === ".7z") addSource(path.join(folder, entry.name), "Archive", entry.name, ownerPackage);
    }
  };

  if (fs.existsSync(modsRoot)) {
    for (const entry of fs.readdirSync(modsRoot, { withFileTypes: true })) {
      if (!entry.isDirectory()) continue;
      const modFolder = path.join(modsRoot, entry.name);
      if (isIgnored(modFolder)) continue;
      if (looksLikePackage(modFolder)) {
        const packageKind = displayKindForPackage(modFolder);
        addSource(modFolder, packageKind.replace(/^Lua checker$/, "Lua checker package").replace(/^Lua runtime mod$/, "Lua runtime package").replace(/^Lua utility$/, "Lua utility package"), entry.name, modFolder);
      }

      const sourceUe4ss = path.join(modFolder, "source", "ue4ss");
      if (fs.existsSync(sourceUe4ss)) {
        for (const child of fs.readdirSync(sourceUe4ss, { withFileTypes: true })) {
          const runtimePath = path.join(sourceUe4ss, child.name);
          if (child.isDirectory() && fs.existsSync(path.join(runtimePath, "Scripts"))) {
            const parentKind = displayKindForPackage(modFolder);
            const childKind = /scout|checker|check|diagnostic/i.test(child.name) || parentKind === "Lua checker"
              ? "Lua checker source"
              : parentKind === "Lua utility"
                ? "Lua utility source"
                : parentKind === "Pak package" || parentKind === "Lua runtime mod"
                ? "Lua runtime source"
                  : parentKind;
            addSource(runtimePath, childKind, child.name, modFolder);
          }
        }
      }

      const distFolder = path.join(modFolder, "dist");
      if (fs.existsSync(distFolder)) {
        addDirectArchives(distFolder, modFolder);
        for (const child of fs.readdirSync(distFolder, { withFileTypes: true })) {
          const releasePath = path.join(distFolder, child.name);
          if (child.isDirectory() && !internalPackageNames.has(child.name.toLowerCase()) && looksLikePackage(releasePath)) {
            addSource(releasePath, displayKindForPackage(releasePath), child.name, releasePath);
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
  if (!fs.existsSync(path.join(projectDir, "WINDROSE_MOD_WORKBENCH_REWRITE_PLAN.md"))) add("error", "Workbench charter is missing from the workspace root.");
  const rootReadme = path.join(projectDir, "README.md");
  if (fs.existsSync(rootReadme) && !fs.readFileSync(rootReadme, "utf8").includes("WINDROSE_MOD_WORKBENCH_REWRITE_PLAN.md")) {
    add("warning", "Root README Start Here list does not mention the Workbench charter.");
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
          if (manifestIsRetiredRoute(manifest) && check.message.startsWith("Manifest lifecycle is retired/historical")) {
            add("info", `${entry.name}: ${check.message}`, { mod: entry.name, path: manifestInfo.path ? rel(manifestInfo.path) : rel(modFolder) });
            continue;
          }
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

function localOnlySweepReport(options = {}) {
  const scriptPath = path.join(rootDir, "Tools", "local-only-sweep.js");
  if (!fs.existsSync(scriptPath)) {
    return {
      ok: false,
      checkedUtc: new Date().toISOString(),
      projectDir,
      mode: options.mode || "pre-commit",
      counts: { errors: 1, warnings: 0, info: 0, filesScanned: 0, directoriesFlagged: 0 },
      items: [{ level: "error", path: relFromProject(scriptPath), reason: "Local-only sweep script is missing.", type: "file" }]
    };
  }
  const args = [scriptPath, "--json", "--mode", options.mode || "pre-commit"];
  if (options.path) args.push("--path", options.path);
  if (options.maxDepth) args.push("--max-depth", String(options.maxDepth));
  const result = childProcess.spawnSync(process.execPath, args, {
    cwd: projectDir,
    encoding: "utf8",
    windowsHide: true,
    timeout: 45000,
    maxBuffer: 12 * 1024 * 1024
  });
  if (result.error) {
    return {
      ok: false,
      checkedUtc: new Date().toISOString(),
      projectDir,
      mode: options.mode || "pre-commit",
      counts: { errors: 1, warnings: 0, info: 0, filesScanned: 0, directoriesFlagged: 0 },
      items: [{ level: "error", path: relFromProject(scriptPath), reason: `Local-only sweep failed to run: ${result.error.message}`, type: "file" }]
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
      mode: options.mode || "pre-commit",
      counts: { errors: 1, warnings: 0, info: 0, filesScanned: 0, directoriesFlagged: 0 },
      items: [{ level: "error", path: relFromProject(scriptPath), reason: `Local-only sweep returned unreadable output: ${error.message}`, type: "file" }]
    };
  }
}

function assertLocalOnlySweepClean(options = {}) {
  const sweep = localOnlySweepReport(options);
  if (!sweep.ok) {
    const first = (sweep.items || []).find((item) => item.level === "error") || (sweep.items || [])[0];
    throw new Error(`Local-only sweep blocked this Git action: ${first?.path || "unknown path"} (${first?.reason || "unknown issue"})`);
  }
  return sweep;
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

function sessionRoot(settings) {
  const root = settings.SessionsRoot || path.join(projectDir, "_analysis", "WindroseModWorkbench", "sessions");
  assertInside(projectDir, root);
  return root;
}

function splitSessionLines(value) {
  if (!value) return [];
  if (Array.isArray(value)) return value.flatMap(splitSessionLines);
  return String(value)
    .split(/\r?\n/)
    .map((line) => line.trim())
    .filter(Boolean);
}

function sessionText(value, fallback = "not recorded") {
  const textValue = Array.isArray(value) ? splitSessionLines(value).join("; ") : String(value || "").trim();
  return textValue || fallback;
}

function markdownBullets(items, empty = "- not recorded") {
  const lines = splitSessionLines(items);
  return lines.length ? lines.map((line) => `- ${line}`) : [empty];
}

function markdownCode(lines, empty = "not recorded") {
  const values = splitSessionLines(lines);
  return ["```text", ...(values.length ? values : [empty]), "```"];
}

function sessionReviewInput(body = {}, profile = null) {
  const allowedResults = new Set(["pending", "pass", "fail", "inconclusive", "crash-unsafe"]);
  const allowedConfidence = new Set(["candidate", "linked", "runtime-confirmed", "mod-proven"]);
  const result = String(body.result || "pending").trim().toLowerCase();
  const confidenceBefore = String(body.confidenceBefore || profile?.confidence || "").trim();
  const confidenceAfter = String(body.confidenceAfter || confidenceBefore || "candidate").trim();
  return {
    tester: sessionText(body.tester || "Brian"),
    goal: sessionText(body.goal || body.testGoal || "", ""),
    requestUnderstood: sessionText(body.requestUnderstood || "", ""),
    gameplayPurpose: sessionText(body.gameplayPurpose || "", ""),
    assumptions: splitSessionLines(body.assumptions),
    confidenceBefore: allowedConfidence.has(confidenceBefore) ? confidenceBefore : (confidenceBefore || "candidate"),
    confidenceAfter: allowedConfidence.has(confidenceAfter) ? confidenceAfter : (confidenceAfter || "candidate"),
    result: allowedResults.has(result) ? result : "pending",
    decision: sessionText(body.decision || "continue", "continue"),
    mode: sessionText(body.mode || body.worldType || "", ""),
    world: sessionText(body.world || "", ""),
    location: sessionText(body.location || "", ""),
    restartedBeforeTest: sessionText(body.restartedBeforeTest || "", ""),
    restartReason: sessionText(body.restartReason || "", ""),
    backupAvailable: sessionText(body.backupAvailable || "", ""),
    steamCloudState: sessionText(body.steamCloudState || "unknown", "unknown"),
    saveBackupPath: sessionText(body.saveBackupPath || "", ""),
    expectedBehavior: sessionText(body.expectedBehavior || "", ""),
    expectedEvidence: sessionText(body.expectedEvidence || "", ""),
    observedBehavior: sessionText(body.observedBehavior || "", ""),
    importantMarkers: splitSessionLines(body.importantMarkers),
    unexpectedWarnings: splitSessionLines(body.unexpectedWarnings),
    proofClaim: sessionText(body.proofClaim || "", ""),
    proofLimitations: splitSessionLines(body.proofLimitations || body.doesNotProve),
    knownRisks: splitSessionLines(body.knownRisks),
    assetTargets: splitSessionLines(body.assetTargets),
    promoteAssetConfidence: body.promoteAssetConfidence === true,
    nextAction: sessionText(body.nextAction || "", ""),
    openQuestions: splitSessionLines(body.openQuestions),
    mirrorToModSessions: body.mirrorToModSessions === true
  };
}

function resultLabel(result) {
  return {
    pending: "pending",
    pass: "pass",
    fail: "fail",
    inconclusive: "inconclusive",
    "crash-unsafe": "crash/unsafe"
  }[result] || result || "pending";
}

function manifestSummaryFromPath(manifestPath) {
  const manifest = readJsonIfExists(manifestPath) || {};
  return {
    id: manifest.id || "",
    displayName: manifest.displayName || "",
    version: manifest.version || "",
    releaseChannel: manifest.releaseChannel || "",
    confidence: manifest.confidence || "",
    gameVersionTested: manifest.gameVersionTested || "",
    installTargets: manifest.installTargets || [],
    serverSupport: manifest.serverSupport || "",
    requiresAllPlayers: manifest.requiresAllPlayers || ""
  };
}

function writeJsonArtifact(folder, fileName, value) {
  const target = path.join(folder, fileName);
  fs.writeFileSync(target, JSON.stringify(value, null, 2), "utf8");
  return target;
}

function installSessionSummaryMarkdown(session, installedMods, installedPakFiles) {
  const copied = session.result?.copied || session.result?.installed || [];
  const enabled = session.result?.enabledRuntimeMods || [];
  const backup = session.backup;
  return [
    `# ${session.sessionId}`,
    "",
    "Result: install-session",
    "",
    "## What This Proves",
    "",
    "- The Workbench copied or installed the listed files during this local install action.",
    "- The installed-file snapshot records sizes and SHA-256 hashes where available.",
    "- This is install safety evidence only. It does not prove in-game behavior.",
    "",
    "## Session Identity",
    "",
    `Mod ID: ${session.mod.id || "unknown"}`,
    `Mod: ${session.mod.displayName || "unknown"}`,
    `Version: ${session.mod.version || "unknown"}`,
    `Release channel: ${session.mod.releaseChannel || "unknown"}`,
    `Confidence before test: ${session.mod.confidence || "unknown"}`,
    `Manifest: ${session.manifestPath || "none"}`,
    `Created UTC: ${session.createdUtc}`,
    "",
    "## Install Result",
    "",
    `Action: ${session.action}`,
    `Backup path: ${backup?.path || "none"}`,
    `Enabled runtime mods: ${enabled.length ? enabled.join(", ") : "none"}`,
    "",
    "## Installed Files",
    "",
    ...markdownCode(copied.map((item) => `${item.role || item.name || "file"} | ${item.to || item.targetPath || item.path || ""} | ${item.sizeBytes ?? item.length ?? ""} bytes | ${item.sha256 || ""}`), "No copied files recorded."),
    "",
    "## Installed Runtime Snapshot",
    "",
    ...markdownCode((installedMods || []).map((mod) => `${mod.name} | enabled=${mod.modsTxt === "1" || mod.enabledTxt === "1"} | version=${mod.version || "unknown"}`), "No runtime mods were found."),
    "",
    "## Installed Pak Snapshot",
    "",
    ...markdownCode((installedPakFiles || []).map((pak) => `${pak.name} | family=${pak.family} | bytes=${pak.length}`), "No pak files were found in ~mods."),
    "",
    "## Release Gate Note",
    "",
    "A gameplay test session is still required before this mod can be called working, stable, or behavior-proven."
  ].join("\n");
}

function createInstallSession(settings, details, result, options = {}) {
  const root = sessionRoot(settings);
  const stamp = new Date().toISOString().slice(0, 19).replace(/[-:]/g, "").replace("T", "-");
  const safeId = String(details.manifest?.id || details.name || "mod").replace(/[^A-Za-z0-9_.-]+/g, "_");
  const folder = path.join(root, `${stamp}_${safeId}_install`);
  assertInside(root, folder);
  fs.mkdirSync(folder, { recursive: true });
  const installedMods = runtimeMods(settings.UE4SSModsPath);
  const installedPakFiles = installedPaks(settings.PaksModsPath);
  const session = {
    sessionId: path.basename(folder),
    path: folder,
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
    backup: options.backup || null,
    result
  };
  writeJsonArtifact(folder, "session.json", session);
  writeJsonArtifact(folder, "installed-files.json", result.copied || result.installed || result);
  writeJsonArtifact(folder, "installed-mods.json", installedMods);
  writeJsonArtifact(folder, "installed-paks.json", installedPakFiles);
  const summary = installSessionSummaryMarkdown(session, installedMods, installedPakFiles);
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

function normalizeUe4ssLogText(text) {
  return String(text || "")
    .replace(/\r\n|\r/g, "\n")
    .replace(/(?=\[\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}\.\d+\])/g, "\n")
    .split("\n")
    .map((line) => line.trim())
    .filter(Boolean);
}

function readProjectLogLines(settings) {
  if (!fs.existsSync(settings.LastLogCopyPath)) return [];
  return normalizeUe4ssLogText(fs.readFileSync(settings.LastLogCopyPath, "utf8"));
}

function summarizeUe4ssLogLines(lines, profiles = Object.values(allBridgeProfiles())) {
  const errorLines = [];
  const bridgeLines = [];
  const markerCounts = [];
  for (const line of lines) {
    if (/error|warn|crash|fatal|exception/i.test(line)) errorLines.push(line);
    if (/dashboard-bridge|dashboard-command|command-received|command-ack|console-|handoff/i.test(line)) bridgeLines.push(line);
  }
  for (const profile of profiles) {
    const needles = [
      profile.runtimeModName,
      profile.prefix,
      profile.runtimeMarkers?.version,
      ...(profile.runtimeMarkers?.important || [])
    ].filter(Boolean);
    let count = 0;
    for (const line of lines) {
      if (needles.some((needle) => line.toLowerCase().includes(String(needle).toLowerCase()))) count += 1;
    }
    markerCounts.push({
      profile: profile.id,
      displayName: profile.displayName,
      runtimeModName: profile.runtimeModName,
      prefix: profile.prefix,
      lines: count
    });
  }
  return {
    totalLines: lines.length,
    errorsWarningsCrashes: errorLines.length,
    bridgeLines: bridgeLines.length,
    markerCounts: markerCounts.sort((a, b) => b.lines - a.lines || a.displayName.localeCompare(b.displayName)),
    recentErrors: errorLines.slice(-40),
    recentBridgeLines: bridgeLines.slice(-60)
  };
}

function collectProfileTextValues(value, out = []) {
  if (value === null || value === undefined) return out;
  if (Array.isArray(value)) {
    for (const item of value) collectProfileTextValues(item, out);
    return out;
  }
  if (typeof value === "object") {
    for (const item of Object.values(value)) collectProfileTextValues(item, out);
    return out;
  }
  const text = String(value).trim();
  if (text) out.push(text);
  return out;
}

function uniqueProfileTextValues(values) {
  const seen = new Set();
  const result = [];
  for (const value of values || []) {
    const text = String(value || "").trim();
    const key = text.toLowerCase();
    if (!text || seen.has(key)) continue;
    seen.add(key);
    result.push(text);
  }
  return result;
}

function runtimeMarkerGroups(markers = {}) {
  const groups = {
    version: [],
    consoleCommand: [],
    start: [],
    end: [],
    important: [],
    error: [],
    warning: [],
    other: []
  };
  for (const [key, value] of Object.entries(markers || {})) {
    const normalized = String(key || "").replace(/[_ -]+/g, "").toLowerCase();
    const group = normalized === "version" ? "version"
      : normalized === "consolecommand" ? "consoleCommand"
        : normalized === "start" || normalized === "startmarkers" ? "start"
          : normalized === "end" || normalized === "endmarkers" ? "end"
            : normalized === "important" || normalized === "importantmarkers" ? "important"
              : normalized === "error" || normalized === "errors" || normalized === "errormarkers" ? "error"
                : normalized === "warning" || normalized === "warnings" || normalized === "warningmarkers" ? "warning"
                  : "other";
    groups[group].push(...collectProfileTextValues(value));
  }
  for (const key of Object.keys(groups)) groups[key] = uniqueProfileTextValues(groups[key]);
  return groups;
}

function markerNeedlesForCoverage(groups) {
  return uniqueProfileTextValues([
    ...groups.version,
    ...groups.start,
    ...groups.end,
    ...groups.error,
    ...groups.warning,
    ...groups.important,
    ...groups.other
  ]);
}

function textHasNeedle(text, needle) {
  if (!needle) return true;
  return String(text || "").toLowerCase().includes(String(needle).toLowerCase());
}

function readOptionalTextFile(filePath, maxBytes = 512 * 1024) {
  const result = {
    path: filePath,
    relativePath: relFromProject(filePath),
    exists: false,
    sizeBytes: 0,
    truncated: false,
    text: "",
    error: ""
  };
  if (!filePath || !fs.existsSync(filePath) || !fs.statSync(filePath).isFile()) return result;
  try {
    const stat = fs.statSync(filePath);
    result.exists = true;
    result.sizeBytes = stat.size;
    result.truncated = stat.size > maxBytes;
    if (!result.truncated) {
      result.text = fs.readFileSync(filePath, "utf8");
    } else {
      const fd = fs.openSync(filePath, "r");
      try {
        const buffer = Buffer.alloc(maxBytes);
        fs.readSync(fd, buffer, 0, maxBytes, 0);
        result.text = buffer.toString("utf8");
      } finally {
        fs.closeSync(fd);
      }
    }
  } catch (error) {
    result.error = error.message;
  }
  return result;
}

function manifestRootForProfile(profile) {
  if (!profile.manifestPath) return "";
  const manifestDir = path.dirname(profile.manifestPath);
  return path.basename(manifestDir).toLowerCase() === "manifest" ? path.dirname(manifestDir) : manifestDir;
}

function profileRuntimeTextBundle(settings, profile) {
  const workspaceSlot = runtimeWorkspaceSlot(profile.runtimeModName);
  const intended = workspaceSlot?.roots.stage || workspaceSlot?.roots.source || workspaceSlot?.roots.files || null;
  const installed = installedRuntimeSummary(settings, profile.runtimeModName);
  const runtimeRoot = intended?.root || installed?.root || "";
  const main = runtimeRoot ? readOptionalTextFile(path.join(runtimeRoot, "Scripts", "main.lua")) : readOptionalTextFile("");
  const config = runtimeRoot ? readOptionalTextFile(path.join(runtimeRoot, "Scripts", "config.txt")) : readOptionalTextFile("");
  const readmes = [];
  if (runtimeRoot) {
    readmes.push(readOptionalTextFile(path.join(runtimeRoot, "README.txt")));
    readmes.push(readOptionalTextFile(path.join(runtimeRoot, "README.md")));
  }
  const manifestRoot = manifestRootForProfile(profile);
  if (manifestRoot) {
    readmes.push(readOptionalTextFile(path.join(manifestRoot, "README.md")));
    readmes.push(readOptionalTextFile(path.join(manifestRoot, "README.txt")));
  }
  const uniqueReadmes = [];
  const seen = new Set();
  for (const readme of readmes) {
    if (!readme.exists) continue;
    const key = readme.path.toLowerCase();
    if (seen.has(key)) continue;
    seen.add(key);
    uniqueReadmes.push(readme);
  }
  const mainText = main.text || "";
  const configText = config.text || "";
  const readmeText = uniqueReadmes.map((item) => item.text).join("\n");
  return {
    workspaceSlot,
    intended,
    installed,
    runtimeRoot,
    manifestRoot,
    main,
    config,
    readmes: uniqueReadmes,
    mainText,
    configText,
    readmeText,
    allText: [mainText, configText, readmeText].join("\n")
  };
}

function manifestBridgePrefixesForProfile(profile) {
  const manifest = readJsonIfExists(profile.manifestPath);
  if (!manifest) return [];
  const prefixes = new Set();
  const addPrefix = (value) => {
    const match = String(value || "").trim().match(/^([A-Za-z0-9_-]+)/);
    if (match) prefixes.add(match[1].toLowerCase());
  };
  addPrefix(manifest.runtimeMarkers?.consoleCommand);
  addPrefix(manifest.variants?.consoleCommand);
  addPrefix(manifest.variants?.labConsoleCommand);
  for (const source of collectBridgeSourceObjects(manifest)) {
    addPrefix(source.consoleCommand);
    addPrefix(source.labConsoleCommand);
    addPrefix(source.dashboardBridge?.consoleCommand);
    for (const commandSource of [
      source.bridgeCommands,
      source.labBridgeCommands,
      source.testCommands,
      source.mobileSafeCommands,
      source.mobileSafeBridgeCommands,
      source.desktopOnlyCommands,
      source.desktopOnlyBridgeCommands,
      source.dashboardBridge?.bridgeCommands
    ]) {
      for (const item of splitCommandishList(commandSource)) {
        const match = item.match(/^([A-Za-z0-9_-]+)\s+[A-Za-z0-9_-]+/);
        if (match) prefixes.add(match[1].toLowerCase());
      }
    }
  }
  return [...prefixes].sort((a, b) => a.localeCompare(b));
}

function addProfileMarkerItem(items, level, profile, message, extra = {}) {
  items.push({
    level,
    profile: profile.id,
    mod: profile.runtimeModName,
    prefix: profile.prefix,
    message,
    ...extra
  });
}

function profileOwnedMarkerReport(settings, options = {}) {
  const requested = String(options.profile || "").trim().toLowerCase();
  const profiles = Object.values(allBridgeProfiles())
    .filter((profile) => {
      if (!requested) return true;
      return [profile.id, profile.prefix, profile.runtimeModName].some((value) => String(value || "").toLowerCase() === requested);
    })
    .sort((a, b) => a.displayName.localeCompare(b.displayName));
  const items = [];
  const profileSummaries = [];
  const prefixOwners = new Map();
  const serverText = fs.existsSync(__filename) ? fs.readFileSync(__filename, "utf8") : "";
  const add = (level, profile, message, extra = {}) => addProfileMarkerItem(items, level, profile, message, extra);

  for (const profile of profiles) {
    const before = items.length;
    const groups = runtimeMarkerGroups(profile.runtimeMarkers || {});
    const markerNeedles = markerNeedlesForCoverage(groups);
    const bundle = profileRuntimeTextBundle(settings, profile);
    const bridgeStatus = consoleBridgeStatus(settings, profile);
    const manifestPrefixes = manifestBridgePrefixesForProfile(profile);
    const prefixKey = profile.prefix.toLowerCase();
    const dashboardBridgeEnabled = profileUsesDashboardBridge(profile);
    if (!prefixOwners.has(prefixKey)) prefixOwners.set(prefixKey, []);
    prefixOwners.get(prefixKey).push(profile.id);

    if (!profile.manifestPath) {
      add("warning", profile, "Bridge profile is built into the dashboard but has no owning mod.json path. Move ownership into the mod manifest before treating the profile as release-shaped.");
    }
    if (!groups.version.length) {
      add("warning", profile, "Profile has no runtimeMarkers.version value, so log proof cannot tie the runtime to a named build.", { path: relFromProject(profile.manifestPath || "") });
    }
    if (groups.consoleCommand.length && groups.consoleCommand[0].toLowerCase() !== prefixKey) {
      add("error", profile, `runtimeMarkers.consoleCommand is '${groups.consoleCommand[0]}' but the dashboard profile prefix is '${profile.prefix}'.`, { path: relFromProject(profile.manifestPath || "") });
    }
    if (manifestPrefixes.length > 1 && !groups.consoleCommand.some((command) => command.toLowerCase() === prefixKey)) {
      add("warning", profile, `Manifest declares multiple bridge prefixes (${manifestPrefixes.join(", ")}). Split them into explicit dashboard profiles or this profile only validates '${profile.prefix}'.`, { path: relFromProject(profile.manifestPath || "") });
    } else if (manifestPrefixes.length === 1 && manifestPrefixes[0] !== prefixKey) {
      add("error", profile, `Manifest bridge command prefix '${manifestPrefixes[0]}' does not match dashboard prefix '${profile.prefix}'.`, { path: relFromProject(profile.manifestPath || "") });
    } else if (!groups.consoleCommand.length && !manifestPrefixes.includes(prefixKey)) {
      add("warning", profile, "No manifest console prefix declaration was found. Add runtimeMarkers.consoleCommand or a profile bridge command prefix so markers have a clear owner.", { path: relFromProject(profile.manifestPath || "") });
    }

    const requiredCommands = dashboardBridgeEnabled ? ["ping", "cockpit", "handoff"] : ["help", "status", "report"];
    for (const command of requiredCommands) {
      if (!profile.safeCommands.has(command)) add("error", profile, `Required bridge command '${profile.prefix} ${command}' is missing from the profile allowlist.`);
    }
    if (dashboardBridgeEnabled) {
      for (const command of ["session", "mark"]) {
        if (!profile.safeCommands.has(command)) {
          add("warning", profile, `Test-session command '${profile.prefix} ${command}' is missing from the profile allowlist.`);
        } else if (!profile.commandsWithArgs.has(command)) {
          add("warning", profile, `Test-session command '${profile.prefix} ${command}' is allowlisted but does not allow arguments.`);
        }
      }
    }

    const commandFileName = path.basename(profile.commandFile || "");
    const ackFileName = path.basename(profile.ackFile || "");
    if (dashboardBridgeEnabled && !profile.commandFile) add("error", profile, "Profile does not define a dashboard command file.");
    if (dashboardBridgeEnabled && !profile.ackFile) add("error", profile, "Profile does not define an acknowledgement file.");
    if (!bundle.main.exists) {
      add("warning", profile, "No source/stage/installed Scripts/main.lua was found for this profile. The Workbench cannot verify script-owned bridge markers.", { path: bundle.runtimeRoot ? relFromProject(bundle.runtimeRoot) : "" });
    } else {
      if (dashboardBridgeEnabled && !textHasNeedle(bundle.mainText, profile.magic)) add("warning", profile, `Scripts/main.lua does not mention command magic '${profile.magic}'.`, { path: bundle.main.relativePath });
      if (dashboardBridgeEnabled && !textHasNeedle(bundle.mainText, profile.ackMagic)) add("warning", profile, `Scripts/main.lua does not mention ack magic '${profile.ackMagic}'.`, { path: bundle.main.relativePath });
      if (dashboardBridgeEnabled && commandFileName && !textHasNeedle(bundle.mainText, commandFileName)) add("warning", profile, `Scripts/main.lua does not mention command file '${commandFileName}'.`, { path: bundle.main.relativePath });
      if (dashboardBridgeEnabled && ackFileName && !textHasNeedle(bundle.mainText, ackFileName)) add("warning", profile, `Scripts/main.lua does not mention ack file '${ackFileName}'.`, { path: bundle.main.relativePath });
      for (const version of groups.version) {
        if (!textHasNeedle(bundle.mainText, version)) add("warning", profile, `Scripts/main.lua does not mention runtime marker version '${version}'.`, { path: bundle.main.relativePath });
      }
    }

    if (!bundle.readmes.length) {
      add("warning", profile, "No README was found beside the runtime or mod manifest. Reviewers will not have a plain-language command/marker explanation.", { path: bundle.runtimeRoot ? relFromProject(bundle.runtimeRoot) : "" });
    } else {
      for (const command of requiredCommands) {
        const consoleLine = `${profile.prefix} ${command}`;
        if (!textHasNeedle(bundle.readmeText, consoleLine)) add("warning", profile, `README does not mention '${consoleLine}'.`, { path: bundle.readmes[0].relativePath });
      }
      for (const version of groups.version) {
        if (!textHasNeedle(bundle.readmeText, version)) add("warning", profile, `README does not mention runtime marker version '${version}'.`, { path: bundle.readmes[0].relativePath });
      }
      if (dashboardBridgeEnabled && commandFileName && !textHasNeedle(bundle.readmeText, commandFileName)) add("warning", profile, `README does not mention dashboard command file '${commandFileName}'.`, { path: bundle.readmes[0].relativePath });
      if (dashboardBridgeEnabled && ackFileName && !textHasNeedle(bundle.readmeText, ackFileName)) add("warning", profile, `README does not mention acknowledgement file '${ackFileName}'.`, { path: bundle.readmes[0].relativePath });
    }

    const handoffNeedles = uniqueProfileTextValues([
      profile.runtimeModName,
      dashboardBridgeEnabled ? profile.magic : "",
      dashboardBridgeEnabled ? profile.ackMagic : "",
      ...groups.version,
      ...requiredCommands.map((command) => `${profile.prefix} ${command}`)
    ]);
    const missingHandoffCore = handoffNeedles.filter((needle) => !textHasNeedle(serverText, needle));
    if (missingHandoffCore.length) {
      add("warning", profile, `Copy + Prepare Analysis handoff does not search for: ${missingHandoffCore.slice(0, 8).join(", ")}.`, { path: relFromProject(__filename) });
    }
    const missingImportant = markerNeedles.filter((needle) => !textHasNeedle(serverText, needle));
    if (missingImportant.length) {
      add("warning", profile, `Handoff patterns miss ${missingImportant.length} runtime marker(s), including: ${missingImportant.slice(0, 6).join(", ")}.`, { path: relFromProject(__filename), missingMarkerCount: missingImportant.length });
    }

    const mobileAllowed = new Set(mobileBridgeCommandsForProfile(profile));
    for (const command of profile.mobileSafeCommands || []) {
      const accessTier = inferredBridgeCommandAccess(command, profile);
      if (bridgeAccessAtLeast(accessTier, "mutating-lab")) {
        add("error", profile, `Mobile-safe command '${profile.prefix} ${command}' is classified as ${accessTier}. Mobile/LAN should not expose mutating or server-risk commands.`);
      } else if (!mobileAllowed.has(command)) {
        add("warning", profile, `Manifest marks '${profile.prefix} ${command}' mobile-safe, but the dashboard mobile filter does not expose it.`);
      }
    }
    const blockedServerRisk = [...profile.safeCommands]
      .map((command) => bridgeCommandDescriptor(profile, command))
      .filter((item) => item.serverRiskBlocked);
    if (blockedServerRisk.length) {
      add("warning", profile, `Profile allowlist includes server-risk commands blocked by normal routing: ${blockedServerRisk.map((item) => item.consoleLine).slice(0, 8).join(", ")}.`);
    }

    if (bridgeStatus.pending) {
      add("warning", profile, `A pending dashboard command exists for this profile: ${bridgeStatus.pending.console_line || bridgeStatus.pending.command || bridgeStatus.pending.id || "unknown"}.`, { path: relFromProject(bridgeStatus.pending.path || bridgeStatus.commandPath) });
    }
    if (bridgeStatus.ack && /error|fail/i.test(`${bridgeStatus.ack.status || ""} ${bridgeStatus.ack.error || ""}`)) {
      add("warning", profile, `Last dashboard acknowledgement looks failed: ${bridgeStatus.ack.status || bridgeStatus.ack.error || "unknown"}.`, { path: relFromProject(bridgeStatus.ack.path || bridgeStatus.ackPath) });
    }

    const profileItems = items.slice(before);
    profileSummaries.push({
      id: profile.id,
      displayName: profile.displayName,
      runtimeModName: profile.runtimeModName,
      prefix: profile.prefix,
      dashboardBridgeEnabled,
      source: profile.source || "built-in",
      manifestPath: profile.manifestPath || "",
      releaseChannel: profile.releaseChannel || "",
      markerCounts: {
        version: groups.version.length,
        important: groups.important.length,
        start: groups.start.length,
        end: groups.end.length,
        error: groups.error.length,
        warning: groups.warning.length,
        other: groups.other.length
      },
      commandFile: profile.commandFile || "",
      ackFile: profile.ackFile || "",
      mobileSafeCommands: [...(profile.mobileSafeCommands || [])].sort().map((command) => `${profile.prefix} ${command}`),
      errors: profileItems.filter((item) => item.level === "error").length,
      warnings: profileItems.filter((item) => item.level === "warning").length
    });
  }

  for (const [prefix, owners] of prefixOwners.entries()) {
    const uniqueOwners = uniqueProfileTextValues(owners);
    if (uniqueOwners.length > 1) {
      const profile = profiles.find((item) => item.prefix.toLowerCase() === prefix);
      if (profile) add("error", profile, `Console prefix '${prefix}' is owned by multiple dashboard profiles: ${uniqueOwners.join(", ")}.`);
    }
  }

  const errors = items.filter((item) => item.level === "error").length;
  const warnings = items.filter((item) => item.level === "warning").length;
  const info = items.filter((item) => item.level === "info").length;
  return {
    ok: true,
    ready: errors === 0 && warnings === 0,
    healthy: errors === 0,
    checkedUtc: new Date().toISOString(),
    profilesChecked: profiles.length,
    counts: { errors, warnings, info },
    profiles: profileSummaries,
    items
  };
}

function profileMarkerReportHandoffLines(report) {
  const status = report.ready ? "clean" : (report.healthy ? "needs warning review" : "blocked by errors");
  const lines = [
    "## Profile-Owned Marker Check",
    "",
    `Status: ${status}`,
    `Profiles checked: ${report.profilesChecked}`,
    `Errors: ${report.counts.errors}`,
    `Warnings: ${report.counts.warnings}`,
    ""
  ];
  const importantItems = (report.items || []).filter((item) => item.level !== "info").slice(0, 80);
  if (!importantItems.length) {
    lines.push("- No profile marker drift found by the automated check.", "");
    return lines;
  }
  for (const item of importantItems) {
    const subject = [item.mod, item.prefix].filter(Boolean).join(" / ");
    const location = item.path ? ` (${item.path})` : "";
    lines.push(`- ${item.level.toUpperCase()} ${subject}: ${item.message}${location}`);
  }
  lines.push("");
  return lines;
}

function createLogHandoff(settings) {
  const logPath = settings.LastLogCopyPath;
  if (!fs.existsSync(logPath)) throw new Error(`Project log was not found at ${logPath}`);
  const text = fs.readFileSync(logPath, "utf8");
  const lines = normalizeUe4ssLogText(text);

  // Modding rule: when a UE4SS mod adds or changes log markers, scout block names,
  // console diagnostics, hotkey-removal markers, or version/load lines, update this handoff profile before
  // testing. Copy + Prepare Analysis is only useful if these patterns can see
  // the lines Codex needs to review.
  const interestingPatterns = [
    /error|warn|crash|fatal/i,
    /Starting Lua mod 'PirateTreasureDelusion'/i,
    /\[PirateTreasureDelusion\] loaded /i,
    /v0\.75\.1-stale-root-surface-guard-hotfix|v0\.75-stale-root-surface-guard|v0\.74-visible-paint-narrowing|v0\.73-broad-paint-diagnostic|v0\.72-delayed-hover-cue|v0\.71-visibility-repaint-tuning|v0\.70-rum-surface-guard|v0\.69-false-treasure-directions|v0\.68-timed-buff-feel-tuning|v0\.67-low-clunk-tooltip-paint|v0\.66\.1-timed-buff-message-pool-fix|v0\.66-timed-buff-message-tuning|v0\.65-local-timed-buff|v0\.64-ttl-proof|v0\.63-food-status-rum-trigger|v0\.62\.1-console-only-rum-scout|v0\.62-narrow-rum-long-effect-scout|v0\.61-rum-long-effect-scout|v0\.60-drunk-status-scout|v0\.59-trigger-lifecycle|v0\.58-connected-lore-state|v0\.57\.1-helmet-scout-disabled|v0\.57-helmet-identity-scout|v0\.56\.1-command-surface-cleanup|v0\.56-low-impact-tooltip-watch|v0\.55-trigger-gated-tooltip-paint|v0\.54-conquistador-trigger-registry|v0\.53-currency-lore-framework|v0\.51-guarded-slot-count-paint|v0\.50-currency-target-dossier|v0\.49-piastre-hunt-focus|v0\.48-treasure-hunt-watch|v0\.47-dashboard-command-surface|v0\.46-research-targets|v0\.45-dashboard-bridge|v0\.44-cockpit-safety-truth|v0\.43-test-cockpit|v0\.42-effects-shallow-safe|v0\.41-console-enabler-compatible|v0\.40-no-console-hotkey|v0\.39-loaded-goals|v0\.38-console-goals|v0\.37-console-workflow|v0\.36-console-interface|v0\.35-source-stage-log-sync|v0\.30-status-row-field-scout|v0\.29-status-effect-row-scout|v0\.28-status-buff-widget-scout|v0\.27-status-effects-ui-scout|v0\.26-f6-equipment-index-window|v0\.25-f6-head-tail-widget-sample|v0\.24-f6-per-class-widget-sample|v0\.23-f6-global-slot-sample|v0\.22-f6-safe-panel-counts|v0\.21-f5-marker-only-f6-widget-scout|v0\.20-freeze-safe-head-trigger-candidate|v0\.20-head-trigger-candidate-scout|v0\.19-equipment-panel-widget-tree-scout|v0\.18-split-equipment-ui-scout|v0\.17-head-equipment-ui-scout|v0\.16-focused-equipment-slot-scout/i,
    /focused-marker|helmet-identity|helmet_identity|helmet-identity-candidate|helmet-identity-array|helmet-identity-equipment|console-helmet|head-trigger-candidate|head-trigger-candidate-scout|focused-equipment-scout|focused equipment scout|focused-equipment|focused-value|equipment ui\/viewmodel|equipment panel widget-tree|equipment-panel-widget|equipment-widget-global|class_index|class_total|index_window|equipment-panel-text|equipment_ui_key|equipment_panel_widget_tree|split_ui_scout/i,
    /equipment-status-class-hunt|equipment\/status class\/function hunt/i,
    /R5PlayerEquipment|R5EquipmentComponent|R5PlayerCharacter\.Equipment/i,
    /EquipmentItems|EquipmentSlotsView|ReplicatedEquippedItemsArray|R5BLInventorySlotView|equipment-array|equipment-value|DefaultEquipment/i,
    /BP_InventoryEquipmentManager_SC|WBP_PlayerEquipment_Panel|WBP_InventorySlot_Default|WBP_InventorySlot_Base|WBP_VirtualSlot|PlayerEquipmentWidget|R5DefaultInventoryVM|DA_InventoryAndEquipment_IP/i,
    /status\/effects ui scout|status-effect-ui-text|status-effect-ui-class|status effect row scout|status-effect-row|drunk status ui scout|drunk-status-ui-text|drunk-status-ui-class|drunk status row scout|drunk-status-row|drunk-status-candidate|drunk-status-scout|drunk_status|rum-long-effect-candidate|rum_long_effect|rum_long_effect_freshness|rum-trigger-reset|local_timed_buff|local-timed-buff|rum-delusion-buff-active|rum-delusion-buff-expired|currency-lore timed-buff-message|false_treasure_directions|rum_delusion_default|TimedBuff|RUM_DELUSION_TIMED_BUFF_SECONDS|food_status_runtime_only|required_surface=long-effect-tooltip|inventory_item_tooltip_allowed=false|source=rum_long_effect|reason=rum-long-effect-fresh|long-effect-tooltip|mode=long-effect-focused|path_candidates|text_reads|stopped_early|status row field scout|status-row-object|status-row-field|status-row-field-prop|status-row-field-scout skipped|status buff widget scout|status-buff-widget|status-buff-widget-value|status-buff-widget-prop|status-buff-widget-class|status-buff-widget-scout skipped|struct-probe|disabled-after-crash|WBP_CharacterStats_ScreenBig|WBP_CharacterBuff|WBP_CharacterBuffDescription|BP_HFSM_InventoryAndEquipment|BP_LongEffectPanelMounter_SC|BP_AdditionalStatsScreenEffects_SC|WBP_LongEffectsPanel/i,
    /console-interface|console-status|console-event|console-goals|console-cockpit|console-research|console-currency|console-triggers|console-helmet|console-drunk|console-rum-long-effect|console-local-timed-buff|console-delayed-paint|console-mark|console-route|console-handoff|dashboard-bridge|dashboard-command|dashboard_command|dashboard_bridge|console_command|RegisterConsoleCommandHandler|ptd ping|ptd cockpit|ptd now|ptd awesome|ptd next|ptd goals|ptd research|ptd currency|ptd currencies|ptd coins|ptd wallet|ptd trigger|ptd triggers|ptd helm|ptd helmet|ptd drunk|ptd alcohol|ptd drink|ptd buff|ptd timer|ptd targets|ptd evidence|ptd cue|ptd delay|ptd delayed|ptd hunt|ptd piastre|ptd guinea|ptd arm|ptd watch|ptd treasure|ptd stop|ptd disarm|ptd route|ptd session|ptd_v075_surface|ptd_v075_surface_guard|ptd_v074_tune|ptd_v074_paint_tuning|ptd_v073_broad|ptd_v073_broad_paint|ptd_v072_cue|ptd_v072_delayed_hover|ptd_v071_visibility|ptd_v070_surface|ptd_v070_surface_guard|ptd_v069_treasure|ptd_v069_treasure_msgs|ptd_v068_feel|ptd_v068_feel_window|ptd_v067_clunk|ptd_v067_low_clunk|ptd_v0661_msg|ptd_v0661_msg_pool|ptd_v066_msg|ptd_v066_timed_buff_tuning|ptd_v065_buff|ptd_v064_ttl|ptd_v062_rum_narrow|ptd_v061_rum_long|ptd_v060_drunk_scout|ptd_v059_trigger_lifecycle|ptd_v058_helmet_only_blocked_no_effects|ptd mark|screenshot_toolbelt_visible|screenshot_inventory_visible|screenshot_visible_missed|ptd handoff|ptd status|ptd safe|ptd paint|ptd equipment|ptd panel|ptd effects|ptd classes|trigger-observed|trigger target|trigger-reset|trigger-stale|trigger_freshness|age_seconds|expires_in|ttl_seconds|remaining_seconds|paint-gate|paint_gate|blocked-trigger-gate|trigger_gating|trigger_require_for_paint|local_timed_buff|local-timed-buff|rum-delusion-buff-active|rum-delusion-buff-expired|delayed-paint armed|delayed-paint firing|delayed_hover_cue|delayed_paint_seconds|currency-lore timed-buff-message|false_treasure_directions|rum_delusion_default|TimedBuff|RUM_DELUSION_TIMED_BUFF_SECONDS|visible_paint_tuning|narrowed_from_v073|stale_root_surface_guard|target-tooltip-root-skip|reason=already-painted|root_id|surface_hint|no-fresh-tooltip-root|skip_already_painted_tooltip_roots|MAX_TOOLTIP_ROOTS=2|MAX_DISPLAY_PAINTS=2|display_paint_retry_ms=0,150,300,600|helmet-identity|helmet_identity|helmet_identity_scout|conquistador_helmet|drunk_consumable_status|DA_EID_Armor_Conquistador_Base_Head|DA_EID_Armor_Mask_Senkamati_T03|EquipData\.Armor\.Conquistador\.Base\.Head|EquipData\.Armor\.Mask\.Senkamati\.T03|treasure-hunt|piastre_hunt|slot_badge_piastre|currency-lore|currency_lore|CurrencyLoreTooltipFramework|CurrencyLoreTooltipMessages|CurrencyLoreMarketState|direct-market-state|direct-message|activeThemeIds|drowned_merchant_default|harbor_ledger|itemParams|DA_DID_Misc_CoinPiastre|DA_DID_Misc_CoinGuinea|runtime-hotkeys disabled|hotkeys=removed|file-log enabled|file-log failed/i,
    /Starting Lua mod 'WR_BoardingCompletionScout'|\[WR_BoardingCompletionScout\]|boarding-completion-scout|boarding-snapshot|boarding-object|boarding-field|boarding-text|boarding-class|BP_AIShip_Ketch_BlackbeardLeader|R5ScenarioComponent_ForShip|R5ScenarioEventComponent|R5BLInventoryView|BP_Mob_Crew_.*Blackbeard|GA_PlayerControlledBoarding|R5BoardingParams|R5BoardingChestParams/i,
    /Starting Lua mod 'WR_EveryShipIsAWhale'|\[WR_EveryShipIsAWhale\]|v015-reward-grant-path-disabled|reward-grant-path disabled|ENABLE_REWARD_GRANT_PATH|boarding-scout-evidence-lane|v014-ui-scout-disabled-after-repeat-crash|v013-ui-count-parser-guard|v012-narrow-ui-correlation|v011-currency-lore-state-bridge|v010-guarded-ui-currency-correlation|v009-character-editor-currency-map|v008-ui-currency-scout|v007-no-static-lookup|v006-safe-discover|v005-dashboard-console-bridge|v004-runtime-inventory-scan-hardening|v003-runtime-game-thread-polling|ARMED|DISARMED|REWARD-DETECTED|grant-success|grant-failed|grant-verify-failed|window-expired|piastre-slot|piastre-tracking|piastre-ref-found|piastre-slots-found|tracked-piastre|total-piastre|currency-target|currency-secondary|poll-failed|LoopAsync unavailable|whale ping|whale cockpit|whale status|whale discover|whale discovery|whale ui|whale currency|whale lore|whale lore-clear|currency-lore-state|direct-market-state|whale arm|whale poll|whale disarm|whale route|whale handoff|console-interface|console-status|console-event|console-goals|console-route|console-cockpit|console-mark|console-handoff|dashboard-bridge|dashboard-command|dashboard_command|discovery-mode|discovery-skip|discovery-class|piastre-scan-class|static-piastre-lookup|ui-currency|ui-currency-target|ui-currency-tooltip-root|ui-currency-tooltip-amount|ui-currency-guarded-summary|mode=narrow|multiple-tooltip-counts|focus-count-not-visible|ui-currency-guarded-candidate|ui-currency-guarded-skip|disabled-after-repeat-crash|ui-scout-disabled-after-repeat-crash/i,
    /Starting Lua mod 'AlphaGoatProject'|\[AlphaGoatProject\]|v003-dashboard-console-bridge-apex-goats|v002-runtime-goat-population-strength-aggression-pass|agp ping|agp cockpit|agp status|agp report|agp apply|agp apex|agp hunt|agp handoff|goat-candidate|field-change|goat-health|goat-damage|goat-aggressive|goat-aggro-range|goat-attack-range|goat-spawn-count|goat-respawn-target|apply-pass|apex-profile|console-interface|console-status|console-event|console-goals|console-route|console-cockpit|console-mark|console-handoff|dashboard-bridge|dashboard-command|dashboard_command/i,
    /Starting Lua mod 'WR_FollowTheBall'|\[WR_FollowTheBall\]|v002-merged-magnet-cockpit-lab|v001-marker-target-lab|v001-goathorn-visual-target-lab|ball ping|ball cockpit|ball status|ball target|ball targets|ball report|ball arm|ball disarm|ball hunt|ball handoff|ball magnet-status|ball magnet-report|ball magnet-tests|ball magnet-apply|ball magnet-next|ball magnet-mark|target-set|target-not-chosen|visual-target|visual-target-report|visual-target-selected|candidate-report|candidate class=|ARMED|DISARMED|pull-tick|class-hunt|move-method-failed|magnet-cockpit ready|magnet-pass-summary|magnet-test-step|magnet-test-mark|magnet-ability-hook|magnet-cdo-scan|MagnetRadius|GA_Loot_AutoPickup|R5Ability_Loot_AutoPickup|console-interface|console-status|console-event|console-goals|console-route|console-cockpit|console-mark|console-handoff|dashboard-bridge|dashboard-command|dashboard_command/i,
    /Starting Lua mod 'WR_MagneticLootRadius'|\[WR_MagneticLootRadius\]|v003-test-cockpit|v002-cdo-hook-hardened|v001-magnet-radius-runtime|magloot ping|magloot cockpit|magloot status|magloot report|magloot scan|magloot apply|magloot disable|magloot enable|magloot next|magloot prev|magloot profile|magloot test|magloot tests|magloot session|magloot mark|magloot handoff|MAGLOOT-DASHBOARD|test-plan|test-step|test-session|test-mark|pass-summary|sample magnet|class defaults|cdo-scan|static-ability-lookup|ability-hook|MagnetRadius|GA_Loot_AutoPickup|R5Ability_Loot_AutoPickup/i,
    /Starting Lua mod 'TradeNetworkScout'|\[TradeNetworkScout\]|v006-console-only-progression-scout|v005-read-only-progression-scout|v004-exact-field-expansion|v003-currency-character-editor-targets|v002-market-contract-discovery|v001-lab-discovery-pass-1|runtime-hotkeys disabled|hotkeys=removed|console-interface registered|console-event|tns progress|tns assets|tns objects|tns exact|tns disable|progression-scout|progression-target|progression-prop|progression-array|progression-array-entry|outpost_progression_giver|recipe_loot_unlock_researcher|progression_live_R5ItemGroupRecipeListVM|asset-scout|trade-object-scout|exact-field-scout|exact-target|exact-prop|exact-array|exact-array-entry|field-probe|authority-function-scout|target-asset|asset-summary|trade-object|authority-func|authority-hunt|class-scan|session-start|disabled scans|market|contract|permit|delivery|restock|unlock|package|container|crate|localization|R5BLLootParams|R5BaseCraftUIParams|R5RecipeListVM|R5InventoryComponent|RecipeCost|RecipeResult|LootData|RecipesLists|CraftInventoriesData|DA_RD_CID_TradeOutpost_ClayT01_01|DA_CID_TradeOutpost_ClayT01|DA_LT_TradeOutpost_ClayT01|DA_DID_Misc_TradeContact_Resources/i,
    /Starting Lua mod 'TradeNetworkDrownedMerchantVisual'|\[TradeNetworkDrownedMerchantVisual\]|v005-apply-crash-guard|v004-mesh-direct-and-ui-scout|v003-project-rules-compliance|v002-dashboard-console-bridge|v001-drowned-booth-visual-proof|tn ping|tn cockpit|tn status|tn report|tn apply|tn rebuild|tn portrait|tn ui|tn restore|tn handoff|console-interface|console-status|console-event|console-goals|console-route|console-cockpit|console-mark|console-handoff|dashboard-bridge|dashboard-command|drowned merchant visual|buyer-scan|booth-scan|apply-scan|apply buyer|mesh-step|composite-step|rebuild-scan|rebuild buyer|refresh-method|trade ui portrait scout|ui-candidate|direct_mesh|directMesh|v004_mesh_policy|v005_crash_guard|BP_AnimatedActor_Buyer_01|BP_AnimatedActor_Buyer_02|BP_AnimatedActor_Buyer_03|SK_Drowned_Male_01|MI_Drowned_Male_Medium/i,
    /Starting Lua mod 'WR_DrownedBusinessRulesScout'|\[WR_DrownedBusinessRulesScout\]|v001-read-only-loadobject|drownedbr help|drownedbr status|drownedbr report|drownedbr disable|drownedbr enable|console-interface registered command=drownedbr|Drowned BusinessRules runtime load scout start|Drowned BusinessRules runtime load scout end|target-begin|target-found|target-miss|target-end|static-found|static-miss|load-found|load-miss|LootTableId|LootTableType|LootData|LootModifiers/i,
    /Starting Lua mod 'WR_DrownedRuntimeScout'|\[WR_DrownedRuntimeScout\]|v001-narrow-read-only|drownedrt help|drownedrt status|drownedrt report|drownedrt disable|drownedrt enable|console-interface registered command=drownedrt|Drowned runtime scout start|Drowned runtime scout end|class-begin|class-end|object|class-scan|FindAllOf-missing|BP_Mob_Drowned_Naked_C|BP_Mob_Drowned_Armored_C|BP_Mob_Drowned_Spitter_C|BP_Mob_Crab_Drowned_C|R5BLGameplaySpawner/i,
    /GE_Wpn_Shared_Bleed_StatusEffect|GE_Wpn_Shared_Weakness_StatusEffect|GameplayCue\.StatusEffect/i,
    /equipment-entry .*?(Head|Hat|Helmet|Mask|Slot|Item)/i,
    /HeadSlot|HeadItem|Hat|Helmet|Mask|head item/i,
    /paint-gate|paint_gate|blocked-trigger-gate|target-tooltip-root|display-paint|display-repaint|guarded-display-and-slot-paint|icon-count-paint|icon-count-repaint|tooltip_counts|icon_paints|no_inventory_writes|stop_after_paint|reason=painted|slot badge|ambiguous/i
  ];
  const trackedMarkerNotes = [
    "errors, warnings, crashes, fatal lines",
    "PirateTreasureDelusion load/version lines",
    "PirateTreasureDelusion v0.75.1-stale-root-surface-guard-hotfix/v0.75-stale-root-surface-guard/v0.74-visible-paint-narrowing/v0.73-broad-paint-diagnostic/v0.72-delayed-hover-cue/v0.71-visibility-repaint-tuning/v0.70-rum-surface-guard/v0.69-false-treasure-directions/v0.68-timed-buff-feel-tuning/v0.67-low-clunk-tooltip-paint/v0.66.1-timed-buff-message-pool-fix/v0.66-timed-buff-message-tuning/v0.65-local-timed-buff/v0.64-ttl-proof/v0.63-food-status-rum-trigger/v0.62.1-console-only-rum-scout/v0.62-narrow-rum-long-effect-scout/v0.61-rum-long-effect-scout/v0.60-drunk-status-scout/v0.59-trigger-lifecycle/v0.58/v0.57.1/v0.57/v0.56.1/v0.56/v0.55/v0.54/v0.53/v0.51/v0.50/v0.49/v0.48/v0.47/v0.46/v0.45/v0.44/v0.43/v0.42/v0.41/v0.40/v0.39/v0.38/v0.37/v0.36/v0.35/v0.30 version lines, v0.75.1 helper-scope hotfix markers, v0.75 stale-root surface guard markers, v0.74 visible-paint narrowing markers, v0.73 broad-paint diagnostic markers, v0.72 delayed hover cue markers, v0.71 visibility repaint markers, v0.70 surface-guard markers, v0.69 false_treasure_directions markers, v0.68/v0.67 low-clunk timed-buff markers, v0.66.1/v0.66 TimedBuff rum_delusion_default markers, local timed buff markers, food-status Rum trigger markers, narrow rum long-effect scout markers, path_candidates/text_reads/stopped_early metrics, drunk/alcohol status scout markers, trigger lifecycle reset/fresh/stale/expiry markers, connected lore state direct-message markers, helmet identity disabled/crash markers, command-surface cleanup markers, low-impact stop-after-paint markers, Conquistador trigger and paint-gate markers, CurrencyLoreTooltipFramework and currency lore markers, disabled guarded slot badge markers, console workflow markers, currency target dossier markers, Piastre-focused hunt markers, treasure-hunt watch markers, research-target markers, dashboard command-surface markers, dashboard bridge markers, ConsoleEnablerMod compatibility, console-only hotkey-removal markers, loaded-mod console goals, cockpit summaries, console-interface registration, screenshot_* markers, and ptd status/action summaries",
    "helmet identity, focused-equipment-scout, equipment panel widget-tree scout, equipment-ui scout, and equipment-status-class-hunt blocks",
    "R5PlayerEquipment / EquipmentItems / EquipmentSlotsView references",
    "ReplicatedEquippedItemsArray and R5BLInventorySlotView references",
    "equipment UI/view-model and custom slot names such as WBP_PlayerEquipment_Panel and WBP_InventorySlot_Default",
    "status-effect UI text lines, Character Info buff widgets, and GE names when testing status/effect paths",
    "Boarding Completion Scout lines including console/dashboard arm windows, boarding snapshots, ship/scenario/inventory objects, and class/function hunt output",
    "Every ship is a Whale runtime lines including v015 reward-grant-path disabled markers, v014/v013/v012/v011/v010/v009/v008/v007/v006/v005/v004/v003 load, Whale console/dashboard bridge markers, whale lore and lore-clear state markers, safe-discover, Character Editor currency targets, static-lookup skip, guarded UI currency correlation markers, disabled-after-repeat-crash markers, whale arm/poll disabled markers, Piastre slot discovery/tracking, and any deliberately enabled REWARD-DETECTED/grant-success/grant failure markers",
    "AlphaGoatProject lines including v003/v002 load, AGP console/dashboard bridge markers, agp report/apply/apex/hunt/handoff output, goat-candidate lines, field-change lines, aggression/range/spawn/respawn markers, apex-profile, and errors or crashes",
    "Follow the Ball lines including v002/v001 load, ball console/dashboard bridge markers, merged magnet cockpit markers, ball magnet-report/tests/apply/next/mark flow, MagnetRadius samples, visual-target/visual-target-selected, report-only target previews, target-set, target-not-chosen blocks, candidate-report/candidate class lines, ARMED/DISARMED, pull-tick moved counts, class-hunt output, movement failures, and errors or crashes",
    "Magnetic Loot Radius lines including v003/v002/v001 load, magloot console/dashboard bridge markers, test-plan/test-step/session/mark lines, safe-mode report/apply flow, class default object scans, MagnetRadius samples, ability-hook retries, and errors or crashes",
    "TradeNetworkScout lines including v006/v005/v004/v003/v002/v001 load, runtime-hotkeys disabled, hotkeys=removed, console-interface registered, tns progress/assets/objects/exact/disable, progression-scout, progression-target/prop/array snapshots, console/dashboard asset-scout, trade-object-scout, exact-field-scout, disabled scans, target assets, trade objects, exact RecipeCost/RecipeResult/LootData/RecipesLists/CraftInventoriesData output, market/contract/permit/delivery/package terms, and any deliberately re-enabled authority function output",
    "TradeNetwork Drowned Merchant visual module lines including TradeNetworkDrownedMerchantVisual v005/v004/v003/v002/v001 load, tn console/dashboard bridge markers, report/apply/rebuild/portrait/restore commands, module_enabled status, booth-scan, buyer-scan, apply-scan, mesh-step and composite-step breadcrumbs, rebuild-scan, direct mesh evidence, refresh-method lines, trade UI portrait scout output, drowned mesh/material evidence, and errors or crashes",
    "Drowned BusinessRules Scout lines including v001-read-only-loadobject load, drownedbr console-only status/report/disable/enable commands, console-interface registered command=drownedbr, target-begin/target-found/target-miss/target-end, StaticFindObject/LoadAsset evidence, LootTableId, LootTableType, LootData, LootModifiers, and errors or crashes",
    "Drowned Runtime Scout lines including v001-narrow-read-only load, drownedrt console-only status/report/disable/enable commands, console-interface registered command=drownedrt, class-begin/class-end/object summaries, Drowned mob classes, R5BLGameplaySpawner class-family markers, FindAllOf-missing, and errors or crashes",
    "HeadSlot / HeadItem / Hat / Helmet / Mask references",
    "tooltip paint-gate, blocked-trigger-gate, display-paint, display-repaint, currency-lore, disabled guarded icon-count-paint, icon-count-repaint, tooltip_counts, icon_paints, and ambiguous-skip lines"
  ];
  const interesting = lines.filter((line) => interestingPatterns.some((pattern) => pattern.test(line)));
  const profileMarkerReport = profileOwnedMarkerReport(settings);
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
    "Current PTD v0.75.1 route: treat ptd_v075_surface as the v0.75 inventory-surface visibility proof rerun after the helper-scope hotfix, not a trigger, Rum, performance, or basic paint test. Preserve the Rum surface guard, no-hotkey testing, icon_paints=0, no inventory/save/status mutation, and the v0.74 toolbelt visible control. Focus on target-tooltip-root root_id/surface_hint, target-tooltip-root-skip reason=already-painted, no-fresh-tooltip-root, screenshot_toolbelt_visible, screenshot_inventory_visible, and screenshot_visible_missed.",
    "Recorded PTD v0.74 result: treat ptd_v074_tune as a mixed runtime proof. Toolbelt Piastre was visibly painted with screenshot_toolbelt_visible; inventory Piastre logged target=2, roots=2, display_paints=2, icon_paints=0 but was not visibly confirmed and was marked screenshot_visible_missed. Preserve the Rum surface guard, no-hotkey testing, icon_paints=0, and no inventory/save/status mutation. Next PTD analysis should isolate inventory tooltip surface selection, stale/offscreen tooltip roots, duplicate tooltip roots, and focus timing before adding triggers or broader behavior.",
    "For Pirate Treasure Delusion v0.75.1 specifically, focus first on whether the helper-scope hotfix lets the existing inventory-surface visibility route reach target-tooltip-root/display-paint evidence again: ptd session ptd_v075_surface reset, blocked/no-buff Piastre proof, optional ordinary Rum Bottle inventory item tooltip negative check with ptd drunk, required_surface=long-effect-tooltip, inventory_item_tooltip_allowed=false, ptd drunk while the active Rum Bottle long-effect/status tooltip is visible, ptd buff, local_timed_buff state/ttl_seconds=120/remaining_seconds, first toolbelt Piastre as the visible control, then inventory Piastre as the target surface, ptd cue piastre 5 or ptd piastre 5 while the buff is active, delayed-paint armed/firing, target-tooltip-root, root_id, surface_hint, amount_state, target-tooltip-root-skip reason=already-painted, display-paint skipped reason=no-fresh-tooltip-root, currency-lore timed-buff-message, false_treasure_directions, TimedBuff, reason=rum-delusion-buff-active, stale_root_surface_guard=true, trace_tooltip_surfaces=true, skip_already_painted_tooltip_roots=true, MAX_TOOLTIP_ROOTS=2, MAX_DISPLAY_PAINTS=2, display_paint_retry_ms=0,150,300,600, display-repaint delay_ms=0/150/300/600, screenshot_toolbelt_visible, screenshot_inventory_visible, screenshot_visible_missed, console-local-timed-buff, console-delayed-paint, ptd triggers, ptd handoff, local-only screenshot labels, and CPU/memory or player-feel notes from optional perf capture label ptd_v075_surface_guard.",
    "For Pirate Treasure Delusion v0.74 specifically, focus first on visible-paint narrowing for the proven Rum surface guard route: ptd session ptd_v074_tune reset, blocked/no-buff Piastre proof, optional ordinary Rum Bottle inventory item tooltip negative check with ptd drunk, required_surface=long-effect-tooltip, inventory_item_tooltip_allowed=false, ptd drunk while the active Rum Bottle long-effect/status tooltip is visible, ptd buff, local_timed_buff state/ttl_seconds=120/remaining_seconds, ptd cue piastre 5 or ptd piastre 5 while the buff is active, delayed-paint armed/firing, currency-lore timed-buff-message, false_treasure_directions, TimedBuff, reason=rum-delusion-buff-active, visible_paint_tuning=true, narrowed_from_v073=true, MAX_TOOLTIP_ROOTS=2, MAX_DISPLAY_PAINTS=2, display_paint_retry_ms=0,150,300,600, display-repaint delay_ms=0/150/300/600, screenshot_toolbelt_visible, screenshot_inventory_visible, screenshot_visible_missed, console-local-timed-buff, console-delayed-paint, ptd triggers, ptd handoff, humor/readability notes, local-only screenshot labels, and CPU/memory or player-feel notes from perf capture label ptd_v074_paint_tuning.",
    "Analyze the copied UE4SS.log after my in-game mod test. If this is a Pirate Treasure Delusion test, focus on the latest v0.75.1 helper-scope hotfix and v0.75 stale-root surface guard, v0.74 visible-paint narrowing, v0.73 broad-paint diagnostic, v0.72 delayed hover cue, v0.71 visibility repaint tuning, v0.70 Rum surface guard, v0.69 false treasure directions, and v0.63 food-status Rum trigger, v0.62.1 console-only Rum Bottle long-effect scout, v0.61 Rum Bottle long-effect scout, v0.60 drunk/alcohol status scout, v0.59 trigger lifecycle, v0.58 helmet-only blocked no-effects route, v0.58 connected-lore-state direct-message bridge, v0.57.1 helmet-scout-disabled recovery, v0.57 helmet identity crash evidence, v0.56.1 command-surface cleanup, v0.56 low-impact tooltip watch, v0.55 trigger-gated tooltip paint, v0.54 Conquistador trigger registry, v0.53 CurrencyLoreTooltipFramework, v0.51 disabled guarded slot badge paint, v0.50 currency target dossier, v0.49 Piastre-focused treasure hunt workflow, v0.48 treasure-hunt watch workflow, v0.47 dashboard command-surface workflow, v0.46 research-target workflow, v0.45 dashboard bridge, and v0.44/v0.43 test cockpit workflow: ConsoleEnablerMod load, F10/Tilde console access, dashboard dropdown commands, dashboard-bridge watching/command-received/command-ack markers for current-path commands ptd ping, ptd cockpit, ptd session ptd_v075_surface reset, ptd session ptd_v074_tune reset, ptd cue piastre 5, ptd piastre 5, delayed-paint armed/firing, stale_root_surface_guard=true, trace_tooltip_surfaces=true, skip_already_painted_tooltip_roots=true, target-tooltip-root, target-tooltip-root-skip reason=already-painted, root_id, surface_hint, no-fresh-tooltip-root, visible_paint_tuning=true, narrowed_from_v073=true, MAX_TOOLTIP_ROOTS=2, MAX_DISPLAY_PAINTS=2, display_paint_retry_ms=0,150,300,600, screenshot_toolbelt_visible, screenshot_inventory_visible, screenshot_visible_missed, console-delayed-paint, ptd piastre blocked/no-rum proof, ptd drunk, ptd config, ptd triggers, ptd helm as disabled-after-crash evidence, ptd piastre for blocked/allowed tooltip checks, ptd effects only when deliberately refreshing the proven status/effect route, ptd guinea only when rechecking the proven allowed tooltip route, ptd handoff, ptd_v073_broad comparison markers, ptd session ptd_v072_cue reset, ptd session ptd_v062_rum_narrow reset, ptd session ptd_v061_rum_long reset, ptd alcohol, ptd drink, ptd session ptd_v059_trigger_lifecycle reset, compatibility/lab commands ptd currency, ptd research, ptd hunt, ptd stop, ptd paint, ptd equipment, ptd panel, ptd classes, and ptd helm only as disabled-after-crash evidence, rum-long-effect-candidate and rum_long_effect lines, rum_long_effect_freshness, rum-trigger-reset, food_status_runtime_only, source=rum_long_effect, reason=rum-long-effect-fresh, mode=long-effect-focused, path_candidates, text_reads, stopped_early, drunk-status-ui and drunk-status-candidate lines, drunk_status console summaries, helmet-identity disabled-after-crash lines, console-helmet lines, trigger-observed lines, paint-gate or blocked-trigger-gate lines, console-triggers lines, Conquistador/Bulwark status-row evidence, trigger target/status/cockpit output, currency-lore framework loaded/status/themes/active/pool/id/market/provider/direct-message lines, direct-market-state lines, Drowned Merchant and Whale market state file notes, console-currency lines, ptd currency/currencies/coins/wallet output, Agent Edit export label, maxStackSize=9999, Piastre and Guinea itemParams, item.itemParams/count save-facing field notes, no_inventory_writes safety lines, treasure-hunt armed/tick/disarmed/blocked markers including target=piastre or target=guinea, stop_after_paint=true, treasure-hunt disarmed reason=painted, target-tooltip-root lines, display-paint/display-repaint lines, guarded icon-count-paint/icon-count-repaint lines, tooltip_counts, icon_paints, ambiguous/no-guarded-candidate skips, console-research lines, ptd research/targets/evidence output, WBP_Tooltip_Item_C, txt_ItemName, txt_Amount, WBP_Currency_Item_C, dashboard command ids, runtime-hotkeys disabled and hotkeys=removed markers, console-event command IDs, session labels, console-cockpit summaries, the cockpit effects safety line such as effects_mode=shallow-safe, console-goals output, enabled UE4SS mods listed by ptd goals/cockpit, console-mark labels, console-route output, console-handoff markers, ptd status/action summaries, focused equipment scout command=ptd_equipment blocks, equipment panel widget-tree command=ptd_panel lines, equipment-widget-global samples with class_index/class_total/index_window, status/effects UI command=ptd_effects text lines, status-effect-row lines, status-row-field-scout skipped and status-buff-widget-scout skipped markers, WBP_CharacterStats_ScreenBig / WBP_CharacterBuff / WBP_CharacterBuffDescription evidence, custom inventory slot widget class counts, R5PlayerEquipment, tooltip paint results, next-best-command lines, and any errors or crashes. If this is an Every ship is a Whale! boarding test, focus on WR_EveryShipIsAWhale v015/v014/v013/v012/v011/v010/v009/v008/v007/v006/v005/v004/v003 load, console-interface registration, dashboard-bridge watching/command-received/command-ack markers, whale cockpit/status/goals/route/handoff output, Character Editor currency target markers, safe-discover markers such as discovery-mode safe-shallow, discovery-skip, discovery-class begin/end, piastre-scan-class begin/end, static-piastre-lookup skipped, whale lore/currency-lore-state markers, Whale-owned CurrencyLoreMarketState writes/clears, direct-market-state PTD follow-up markers, guarded UI currency scout markers such as ui-currency-target, ui-currency-tooltip-root, ui-currency-tooltip-amount, ui-currency-guarded-summary, ui-currency-guarded-candidate, ui-currency-guarded-skip, mode=narrow, multiple-tooltip-counts, focus_count, elapsed_ms, disabled-after-repeat-crash markers, reward-grant-path disabled markers from F9/whale arm/whale poll in v015 default config, and no ui-currency-class begin marker in v014+ default config, console-event command IDs, session labels, console-mark labels, whale arm/poll disabled markers, any deliberately enabled ARMED/DISARMED, Piastre slot discovery, piastre-tracking source/owner/module/score, any deliberately enabled REWARD-DETECTED, grant-success or grant-failed markers, final Piastre counts, and any errors or crashes. If this is an Alpha Goat Project test, focus on AlphaGoatProject v003/v002 load, console-interface registration, dashboard-bridge watching/command-received/command-ack markers, agp cockpit/status/goals/route/handoff output, console-event command IDs, session labels, console-mark labels, agp report/apply/apex/hunt command results, goat-candidate lines, field-change lines for goat-health/goat-damage/goat-aggressive/goat-aggro-range/goat-attack-range/goat-spawn-count/goat-respawn-target, apex-profile output, apply-pass summaries, counts for goat_matches/spawner_matches/components_touched/fields_changed, and any errors or crashes. If this is a Boarding Completion Scout test, focus on WR_BoardingCompletionScout F9 arm windows, boarding-hook fire and boarding-hook-param lines, boarding-snapshot timing, active ship/scenario/inventory objects, boarding-text lines, class/function hunt output, and whether Whale v015 stayed reward-grant disabled. If this is a TradeNetworkScout test, focus on v006/v005/v004/v003 load, runtime-hotkeys disabled, hotkeys=removed, console-interface registered, tns progress/assets/objects/exact/disable commands, progression-scout output, progression-target/progression-prop/progression-array/progression-array-entry lines, outpost_progression_giver, recipe_loot_unlock_researcher, progression_live_R5ItemGroupRecipeListVM, console/dashboard asset-scout target resolution, trade-object-scout loaded objects, exact-field-scout output, exact-target/exact-prop/exact-array/exact-array-entry/field-probe lines, RecipeCost/RecipeResult/LootData/RecipesLists/CraftInventoriesData/output inventory values, disabled-scan markers, price/stock/output/quantity fields, market/contract/permit/delivery/package/unlock evidence, warnings, missing end markers, crashes, and any deliberately re-enabled authority/server/buy/craft functions. If this is a TradeNetwork drowned merchant visual test, focus on TradeNetworkDrownedMerchantVisual v005/v004/v003/v002/v001 load, console-interface registration, dashboard-bridge watching/command-received/command-ack markers, tn cockpit/status/goals/route/handoff output, console-event command IDs, session labels, target-specific report/apply/rebuild/portrait/restore evidence, booth-scan, buyer-scan, apply-scan, apply buyer lines, mesh-step and composite-step breadcrumbs, direct Mesh/SkinnedAsset/material evidence, refresh-method skip lines, trade UI portrait scout lines, mesh/composite/material/weapon visibility logs, interaction component state, no AI/combat/faction/loot side effects, trade UI unchanged notes, and any errors or crashes.",
    "If this is a Follow the Ball test, focus on WR_FollowTheBall v002/v001 load, console-interface registration, dashboard-bridge watching/command-received/command-ack markers, ball cockpit/status/goals/route/handoff output, merged magnet cockpit output from ball magnet-status/report/tests/apply/next/mark, magnet-cockpit ready, magnet-pass-summary, magnet_readable/magnet_changed/magnet_already, magnet-cdo-scan/cdo-target, magnet-ability-hook, MagnetRadius, GA_Loot_AutoPickup/R5Ability_Loot_AutoPickup, then ball targets output as a report-only preview, visual-target and visual-target-selected lines for Galen/JohnDoe/boars, target-set coordinates after ball target, target-not-chosen blocks if arming was tried early, candidate-report begin/end, goat horn or dropped-item candidate class lines, ARMED/DISARMED, pull-tick scanned/matched/moved counts, class-hunt output, move-method-failed markers, and any errors or crashes.",
    "",
    "## Current Focus",
    "",
    "- Pirate Treasure Delusion v0.75.1 route: rerun inventory-surface visibility after the helper-scope hotfix, with stale-root skip/root_id/surface_hint evidence while preserving the v0.74 toolbelt visible control, safety, and no-clunk behavior",
    "- Pirate Treasure Delusion v0.75.1 helper-scope hotfix, v0.75 stale-root surface guard, v0.74 visible-paint narrowing, v0.73 broad-paint diagnostic, v0.72 delayed hover cue, v0.71 visibility repaint tuning, v0.70 Rum surface guard, v0.69 false treasure directions, v0.68 timed-buff feel tuning, v0.67 low-clunk tooltip paint, v0.66.1 TimedBuff message-pool fix, v0.66 TimedBuff rum_delusion_default message tuning, v0.65 PTD-local timed buff, v0.64 TTL proof, v0.63 food-status Rum trigger, v0.62.1 console-only Rum Bottle long-effect scout, v0.62 narrow Rum Bottle long-effect scout, v0.61 Rum Bottle long-effect scout, v0.60 drunk/alcohol status scout, v0.59 trigger lifecycle, v0.58 helmet-only blocked no-effects route, v0.58 connected-lore-state direct-message bridge, v0.57.1 helmet-scout-disabled recovery, v0.57 helmet identity crash evidence, v0.56.1 command-surface cleanup, v0.56 low-impact tooltip watch, v0.55 trigger-gated tooltip paint, v0.54 Conquistador trigger registry, v0.53 CurrencyLoreTooltipFramework, v0.51 disabled guarded slot badge paint, v0.50 currency target dossier, v0.49 Piastre-focused hunt, v0.48 treasure-hunt watch, v0.47 dashboard command surface, v0.46 research targets, v0.45 dashboard bridge, v0.44/v0.43 cockpit workflow, shallow-safe effects workflow, screenshot_* markers, and console-only hotkey-removal markers",
    "- Head-slot equipment trigger research",
    "- Every ship is a Whale! boarding-completion reward research",
    "- WR_EveryShipIsAWhale v015 reward-grant-path disabled, Boarding Completion Scout evidence lane, v014 UI scout disabled-after-repeat-crash, v013 UI count parser guard, v012 narrow UI correlation, v011 currency lore state bridge, v010 guarded UI currency correlation, Character Editor currency map, safe discovery, dashboard bridge, and PTD lore bridge test",
    "- AlphaGoatProject v003 dashboard console bridge and apex goat population/aggression test",
    "- WR_FollowTheBall v002 merged magnet cockpit and goat-horn visual-target dropped-item pull test",
    "- WR_MagneticLootRadius v003 historical standalone pickup magnet radius evidence",
    "- WR_BoardingCompletionScout console/dashboard log capture",
    "- TradeNetworkScout v006 console-only progression comparison plus exact-field discovery",
    "- TradeNetwork Drowned Merchant visual module harness v005 crash-guarded mesh-first apply, direct Mesh detection, module_enabled gate, disabled rebuild refresh by default, read-only portrait scout, dashboard console bridge, screenshot-key reservation, and drowned booth visual proof",
    "- ptd equipment head-equipment scout blocks",
    "- ptd panel equipment widget-tree and global custom slot scout blocks",
    "- ptd effects Character Info effects/status text scout plus grouped effect-row, grouped row field, and buff-widget data/source scout",
    "- ptd paint Piastre/Guinea tooltip paint behavior",
    "",
    ...profileMarkerReportHandoffLines(profileMarkerReport),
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
  return {
    path: handoffPath,
    interestingLineCount: interesting.length,
    recentInterestingLines: interesting.slice(-80),
    profileMarkerCounts: profileMarkerReport.counts,
    profileMarkerItems: profileMarkerReport.items.slice(0, 80)
  };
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
      "trigger",
      "triggers",
      "helm",
      "helmet",
      "head",
      "drunk",
      "alcohol",
      "drink",
      "booze",
      "buff",
      "timer",
      "timed",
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
      "lore",
      "currency-lore",
      "market",
      "lore-clear",
      "clear-lore",
      "market-clear",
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
      "mode",
      "magnet-help",
      "magnet-status",
      "magnet-cockpit",
      "magnet-config",
      "magnet-safe",
      "magnet-handoff",
      "magnet-report",
      "magnet-scan",
      "magnet-tests",
      "magnet-testplan",
      "magnet-plan",
      "magnet-session",
      "magnet-mark",
      "magnet-note",
      "magnet-apply",
      "magnet-next",
      "magnet-prev",
      "magnet-previous",
      "magnet-profile",
      "magnet-test",
      "magnet-step",
      "magnet-control",
      "magnet-disable",
      "magnet-enable",
      "magnet-set",
      "magnet-radius",
      "magnet-interaction"
    ]),
    commandsWithArgs: new Set([
      "session",
      "mark",
      "mode",
      "magnet-session",
      "magnet-mark",
      "magnet-note",
      "magnet-profile",
      "magnet-test",
      "magnet-step",
      "magnet-set",
      "magnet-radius",
      "magnet-interaction"
    ])
  },
  magneticloot: {
    id: "magneticloot",
    displayName: "Magnetic Loot Radius",
    runtimeModName: "WR_MagneticLootRadius",
    prefix: "magloot",
    magic: "MAGLOOT-DASHBOARD-COMMAND v1",
    ackMagic: "MAGLOOT-DASHBOARD-ACK v1",
    safeCommands: new Set([
      "help",
      "ping",
      "cockpit",
      "now",
      "status",
      "config",
      "safe",
      "safety",
      "handoff",
      "report",
      "scan",
      "f10",
      "apply",
      "f8",
      "next",
      "f9",
      "prev",
      "previous",
      "profile",
      "test",
      "step",
      "control",
      "tests",
      "testplan",
      "plan",
      "session",
      "mark",
      "note",
      "disable",
      "off",
      "f7",
      "enable",
      "on",
      "set",
      "radius",
      "interaction"
    ]),
    commandsWithArgs: new Set(["set", "radius", "interaction", "profile", "test", "step", "session", "mark", "note"])
  },
  tradenetwork: {
    id: "tradenetwork",
    displayName: "TradeNetwork: Drowned Merchant Visual Module",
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

const bridgeProfileCommandDefaults = new Set([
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

const bridgeProfileArgDefaults = new Set(["session", "mark", "note", "profile", "test", "step", "set", "radius", "interaction", "mode", "hunt"]);

const bridgeAccessTiers = ["read-only", "scout", "mutating-lab", "server-risk"];
const bridgeAccessRank = Object.fromEntries(bridgeAccessTiers.map((tier, index) => [tier, index]));
const bridgeReadOnlyCommands = new Set([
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
  "note",
  "handoff",
  "status",
  "config",
  "safe",
  "safety",
  "awesome"
]);
const bridgeScoutCommandWords = new Set([
  "assets",
  "classes",
  "coins",
  "currency",
  "currencies",
  "discover",
  "discovery",
  "effects",
  "equipment",
  "evidence",
  "helm",
  "panel",
  "portrait",
  "report",
  "report-animals",
  "report-food",
  "report-resources",
  "research",
  "scan",
  "target",
  "target-report",
  "targets",
  "test",
  "testplan",
  "tests",
  "trigger",
  "triggers",
  "ui",
  "visual-targets",
  "wallet"
]);
const bridgeMutatingCommandWords = new Set([
  "apply",
  "apply-animals",
  "apply-food",
  "apply-resources",
  "apex",
  "arm",
  "boost",
  "cease",
  "control",
  "disable",
  "disarm",
  "enable",
  "f4",
  "f7",
  "f8",
  "f9",
  "f11",
  "hunt",
  "interaction",
  "kill",
  "loop-off",
  "loop-on",
  "loopoff",
  "loopon",
  "mode",
  "off",
  "on",
  "paint",
  "piastre",
  "piastres",
  "prev",
  "previous",
  "profile",
  "pull",
  "radius",
  "rebuild",
  "rebuild-animals",
  "rebuild-food",
  "rebuild-resources",
  "restore",
  "set",
  "set-target",
  "step",
  "stop",
  "strengthen",
  "tick",
  "treasure",
  "watch"
]);
const bridgeServerRiskCommandWords = new Set([
  "dupe",
  "duplicate",
  "give",
  "grant",
  "inventory",
  "inventory-write",
  "save",
  "save-write",
  "spawn",
  "wallet-set"
]);

const bridgeProfileAccessOverrides = {
  ptd: {
    "scout": ["research", "currency", "currencies", "coins", "wallet", "trigger", "triggers", "helm", "targets", "evidence", "paint", "piastre", "piastres", "guinea", "guineas", "equipment", "panel", "effects", "classes"],
    "mutating-lab": ["hunt", "arm", "watch", "treasure", "stop", "disarm", "cease", "f4", "f5", "f6", "f7", "f8"]
  },
  whale: {
    "read-only": ["ui", "currency"],
    "scout": ["discover", "discovery", "scan", "f11"],
    "mutating-lab": ["disarm"],
    "server-risk": ["arm", "f9", "poll"]
  },
  alphagoat: {
    "scout": ["report", "scan", "classes", "f10"],
    "mutating-lab": ["apply", "f8", "apex", "strengthen", "boost", "hunt", "loop-on", "loopon", "loop-off", "loopoff", "f9"]
  },
  followtheball: {
    "read-only": ["magnet-status", "magnet-cockpit", "magnet-config", "magnet-safe", "magnet-handoff", "magnet-session", "magnet-mark", "magnet-note"],
    "scout": ["target", "targets", "target-report", "visual-targets", "report", "scan", "classes", "f10", "f11", "magnet-report", "magnet-scan", "magnet-tests", "magnet-testplan", "magnet-plan"],
    "mutating-lab": ["set-target", "arm", "f9", "disarm", "stop", "kill", "f7", "pull", "tick", "hunt", "mode", "f8", "magnet-apply", "magnet-next", "magnet-prev", "magnet-previous", "magnet-profile", "magnet-test", "magnet-step", "magnet-control", "magnet-disable", "magnet-enable", "magnet-set", "magnet-radius", "magnet-interaction"]
  },
  magneticloot: {
    "scout": ["report", "scan", "tests", "testplan", "test", "profile", "next", "prev", "previous"],
    "mutating-lab": ["apply", "f8", "next", "f9", "prev", "previous", "profile", "test", "step", "control", "disable", "off", "f7", "enable", "on", "set", "radius", "interaction"]
  },
  tradenetwork: {
    "scout": ["assets", "report", "scan", "report-resources", "report-food", "report-animals", "portrait", "ui"],
    "mutating-lab": ["apply", "f9", "apply-resources", "apply-food", "apply-animals", "rebuild", "rebuild-resources", "rebuild-food", "rebuild-animals", "restore", "f11", "disable", "f7", "enable"]
  }
};

function normalizeBridgeAccessTier(value, fallback = "scout") {
  const raw = String(value || "").trim().toLowerCase().replace(/_/g, "-");
  const aliases = {
    "readonly": "read-only",
    "read": "read-only",
    "diagnostic": "read-only",
    "diagnostic-only": "read-only",
    "report": "read-only",
    "read-only": "read-only",
    "scout": "scout",
    "scan": "scout",
    "ui-only": "scout",
    "display-only": "scout",
    "lab": "mutating-lab",
    "lab-only": "mutating-lab",
    "mutation": "mutating-lab",
    "mutating": "mutating-lab",
    "mutating-lab": "mutating-lab",
    "server": "server-risk",
    "server-risk": "server-risk",
    "economy": "server-risk",
    "inventory": "server-risk",
    "save": "server-risk"
  };
  return aliases[raw] || (bridgeAccessTiers.includes(raw) ? raw : fallback);
}

function commandAccessMapFromObject(value, prefix) {
  const map = new Map();
  if (!value || typeof value !== "object" || Array.isArray(value)) return map;
  for (const [key, tier] of Object.entries(value)) {
    for (const item of parseManifestCommands(key, prefix)) {
      map.set(item.command, normalizeBridgeAccessTier(tier, "scout"));
    }
  }
  return map;
}

function mergeCommandAccess(target, source, replace = true) {
  for (const [command, tier] of source || []) {
    if (replace || !target.has(command)) target.set(command, tier);
  }
  return target;
}

function profileAccessOverride(profile, command) {
  const overrides = bridgeProfileAccessOverrides[profile.id] || bridgeProfileAccessOverrides[String(profile.prefix || "").toLowerCase()];
  if (!overrides) return "";
  for (const tier of [...bridgeAccessTiers].reverse()) {
    if ((overrides[tier] || []).includes(command)) return tier;
  }
  return "";
}

function inferredBridgeCommandAccess(command, profile = {}) {
  const normalized = String(command || "").trim().toLowerCase();
  const explicit = profile.commandAccess instanceof Map ? profile.commandAccess.get(normalized) : "";
  if (explicit) return normalizeBridgeAccessTier(explicit, "scout");
  const override = profileAccessOverride(profile, normalized);
  if (override) return override;
  if (bridgeServerRiskCommandWords.has(normalized)) return "server-risk";
  if (bridgeMutatingCommandWords.has(normalized)) return "mutating-lab";
  if (bridgeScoutCommandWords.has(normalized)) return "scout";
  if (bridgeReadOnlyCommands.has(normalized)) return "read-only";
  if (/^f\d+$/i.test(normalized)) return "mutating-lab";
  return "scout";
}

function bridgeAccessAtLeast(tier, minimum) {
  return (bridgeAccessRank[tier] ?? bridgeAccessRank["scout"]) >= (bridgeAccessRank[minimum] ?? 0);
}

function bridgeCommandDescriptor(profile, command) {
  const accessTier = inferredBridgeCommandAccess(command, profile);
  return {
    command,
    consoleLine: `${profile.prefix} ${command}`,
    accessTier,
    requiresConfirmation: bridgeAccessAtLeast(accessTier, "mutating-lab"),
    serverRiskBlocked: accessTier === "server-risk" && !ALLOW_SERVER_RISK_BRIDGE_COMMANDS
  };
}

function readJsonIfExists(filePath) {
  if (!fs.existsSync(filePath)) return null;
  try {
    return JSON.parse(fs.readFileSync(filePath, "utf8"));
  } catch {
    return null;
  }
}

function workspaceManifestRecords() {
  const modsRoot = path.join(projectDir, "mods");
  if (!fs.existsSync(modsRoot)) return [];
  const records = [];
  for (const entry of fs.readdirSync(modsRoot, { withFileTypes: true })) {
    if (!entry.isDirectory() || entry.name.startsWith("_")) continue;
    const modRoot = path.join(modsRoot, entry.name);
    const manifestPath = path.join(modRoot, "manifest", "mod.json");
    const fallbackPath = path.join(modRoot, "mod.json");
    const selected = fs.existsSync(manifestPath) ? manifestPath : fallbackPath;
    const manifest = readJsonIfExists(selected);
    if (!manifest) continue;
    records.push({ modRoot, manifestPath: selected, manifest });
  }
  return records;
}

function collectBridgeSourceObjects(value, out = [], depth = 0) {
  if (!value || depth > 8) return out;
  if (Array.isArray(value)) {
    for (const item of value) collectBridgeSourceObjects(item, out, depth + 1);
    return out;
  }
  if (typeof value !== "object") return out;
  const hasBridgeShape = [
    "consoleCommand",
    "labConsoleCommand",
    "dashboardProfile",
    "dashboardCommandFile",
    "dashboardAckFile",
    "dashboardBridge",
    "bridgeCommands",
    "labBridgeCommands",
    "testCommands",
    "mobileSafeCommands",
    "mobileSafeBridgeCommands",
    "desktopOnlyCommands",
    "desktopOnlyBridgeCommands"
  ].some((key) => Object.prototype.hasOwnProperty.call(value, key));
  if (hasBridgeShape) out.push(value);
  for (const child of Object.values(value)) collectBridgeSourceObjects(child, out, depth + 1);
  return out;
}

function firstBridgePrefix(manifest, source) {
  const values = [
    source?.consoleCommand,
    source?.labConsoleCommand,
    manifest?.runtimeMarkers?.consoleCommand,
    manifest?.variants?.consoleCommand,
    manifest?.variants?.labConsoleCommand
  ];
  for (const value of values) {
    const match = String(value || "").trim().match(/^([A-Za-z0-9_-]+)/);
    if (match) return match[1].toLowerCase();
  }
  const commands = [
    source?.bridgeCommands,
    source?.labBridgeCommands,
    source?.testCommands,
    source?.mobileSafeCommands,
    source?.mobileSafeBridgeCommands,
    manifest?.variants?.bridgeCommands,
    manifest?.variants?.labBridgeCommands,
    manifest?.variants?.testCommands,
    manifest?.runtimeMarkers?.important
  ];
  for (const value of commands) {
    for (const item of splitCommandishList(value)) {
      const match = item.match(/^([A-Za-z0-9_-]+)\s+[A-Za-z0-9_-]+/);
      if (match) return match[1].toLowerCase();
    }
  }
  return "";
}

function splitCommandishList(value) {
  if (!value) return [];
  if (Array.isArray(value)) return value.flatMap(splitCommandishList);
  return String(value)
    .split(/[\r\n,;]+/)
    .map((item) => item.trim())
    .filter(Boolean);
}

function disabledSetting(value) {
  return value === false || /^(false|0|no|off|disabled|console-only)$/i.test(String(value || "").trim());
}

function sourceDashboardBridgeEnabled(source = {}) {
  const dashboardBridge = source?.dashboardBridge || {};
  return !disabledSetting(source.dashboardBridgeEnabled)
    && !disabledSetting(source.fileBridgeEnabled)
    && !disabledSetting(dashboardBridge.enabled)
    && !disabledSetting(dashboardBridge.fileBridgeEnabled);
}

function profileUsesDashboardBridge(profile = {}) {
  return profile.dashboardBridgeEnabled !== false;
}

function parseManifestCommands(value, prefix) {
  const commands = [];
  for (const item of splitCommandishList(value)) {
    let text = item.replace(/[<>]/g, "").replace(/\s+/g, " ").trim();
    if (prefix && new RegExp(`^${escapeRegExp(prefix)}(\\s|$)`, "i").test(text)) {
      text = text.replace(new RegExp(`^${escapeRegExp(prefix)}\\s*`, "i"), "").trim();
    }
    const match = text.match(/^([A-Za-z0-9_-]+)/);
    if (!match) continue;
    const command = match[1].toLowerCase();
    if (/^\d+$/.test(command)) continue;
    commands.push({ command, hasArgs: /\s/.test(text) || /<[^>]+>/.test(item) });
  }
  return commands;
}

function runtimeModNameFromManifest(record, source) {
  const names = manifestRuntimeModNames(record.manifest);
  if (names.length) return names[0];
  const dashboardBridge = source?.dashboardBridge || {};
  for (const value of [source?.runtimeModName, source?.runtimeModFolder, dashboardBridge.runtimeModName, dashboardBridge.runtimeModFolder]) {
    if (value) return String(value);
  }
  const sourcePath = String(source?.path || source?.runtimePath || record.manifest?.variants?.labRuntimeArtifact || "").replace(/\\/g, "/");
  const match = sourcePath.match(/(?:^|\/)(?:source|stage|files)\/ue4ss\/([^/]+)/i);
  if (match) return match[1];
  const fileTarget = (record.manifest.files || [])
    .map((item) => String(item.targetFolder || ""))
    .find((target) => /ue4ss[\\/]Mods[\\/][^\\/]+/i.test(target));
  if (fileTarget) {
    const targetMatch = fileTarget.replace(/\\/g, "/").match(/ue4ss\/Mods\/([^/]+)/i);
    if (targetMatch) return targetMatch[1];
  }
  return String(record.manifest.id || path.basename(record.modRoot)).replace(/_v\d+$/i, "");
}

function bridgeProfileIdForManifest(manifest, source, prefix, runtimeModName) {
  const dashboardBridge = source?.dashboardBridge || {};
  const requested = source?.dashboardProfile || dashboardBridge.profileId || manifest?.variants?.dashboardProfile;
  if (requested) return safeFileStem(requested, prefix || "bridge").toLowerCase();
  const builtIn = Object.values(bridgeProfiles).find((profile) => {
    return profile.prefix.toLowerCase() === String(prefix || "").toLowerCase()
      || profile.runtimeModName.toLowerCase() === String(runtimeModName || "").toLowerCase();
  });
  if (builtIn) return builtIn.id;
  return safeFileStem(prefix || manifest?.id || "bridge", "bridge").toLowerCase();
}

function bridgeProfileFromManifestSource(record, source) {
  const manifest = record.manifest;
  const prefix = firstBridgePrefix(manifest, source);
  if (!prefix) return null;
  const dashboardBridge = source?.dashboardBridge || {};
  const runtimeModName = runtimeModNameFromManifest(record, source);
  const id = bridgeProfileIdForManifest(manifest, source, prefix, runtimeModName);
  const dashboardBridgeEnabled = sourceDashboardBridgeEnabled(source);
  const commandFile = source?.dashboardCommandFile || dashboardBridge.commandFile || manifest?.variants?.dashboardCommandFile || "Scripts/dashboard-command.txt";
  const ackFile = source?.dashboardAckFile || dashboardBridge.ackFile || manifest?.variants?.dashboardAckFile || "Scripts/dashboard-command-ack.txt";
  const safeCommands = new Set(dashboardBridgeEnabled ? bridgeProfileCommandDefaults : ["help"]);
  const commandsWithArgs = new Set(dashboardBridgeEnabled ? bridgeProfileArgDefaults : []);
  const mobileSafeCommands = new Set();
  const desktopOnlyCommands = new Set();
  const commandAccess = new Map();
  for (const commandSource of [
    source?.bridgeCommands,
    source?.labBridgeCommands,
    source?.testCommands,
    source?.mobileSafeCommands,
    source?.mobileSafeBridgeCommands,
    manifest?.variants?.bridgeCommands,
    manifest?.variants?.labBridgeCommands,
    manifest?.variants?.testCommands
  ]) {
    for (const item of parseManifestCommands(commandSource, prefix)) {
      safeCommands.add(item.command);
      if (item.hasArgs) commandsWithArgs.add(item.command);
    }
  }
  for (const commandSource of [source?.mobileSafeCommands, source?.mobileSafeBridgeCommands, manifest?.variants?.mobileSafeCommands]) {
    for (const item of parseManifestCommands(commandSource, prefix)) {
      safeCommands.add(item.command);
      mobileSafeCommands.add(item.command);
      if (item.hasArgs) commandsWithArgs.add(item.command);
    }
  }
  for (const commandSource of [source?.desktopOnlyCommands, source?.desktopOnlyBridgeCommands, manifest?.variants?.desktopOnlyCommands]) {
    for (const item of parseManifestCommands(commandSource, prefix)) {
      safeCommands.add(item.command);
      desktopOnlyCommands.add(item.command);
      if (!commandAccess.has(item.command)) commandAccess.set(item.command, "mutating-lab");
      if (item.hasArgs) commandsWithArgs.add(item.command);
    }
  }
  for (const accessSource of [
    source?.commandAccess,
    source?.bridgeCommandAccess,
    source?.dashboardBridge?.commandAccess,
    source?.dashboardBridge?.bridgeCommandAccess,
    source?.dashboardBridge?.commandAccessTiers,
    manifest?.variants?.commandAccess,
    manifest?.variants?.bridgeCommandAccess
  ]) {
    mergeCommandAccess(commandAccess, commandAccessMapFromObject(accessSource, prefix));
  }
  const runtimeMarkers = { ...(manifest.runtimeMarkers || {}), ...(dashboardBridge.runtimeMarkers || {}), ...(source.runtimeMarkers || {}) };
  for (const line of runtimeMarkers.important || []) {
    const regex = new RegExp(`\\b${escapeRegExp(prefix)}\\s+([A-Za-z0-9_-]+)\\b`, "ig");
    let match;
    while ((match = regex.exec(String(line || ""))) !== null) safeCommands.add(match[1].toLowerCase());
  }
  return {
    id,
    displayName: source.displayName || dashboardBridge.displayName || manifest.displayName || runtimeModName || id,
    runtimeModName,
    prefix,
    dashboardBridgeEnabled,
    magic: dashboardBridge.commandMagic || `${prefix.toUpperCase()}-DASHBOARD-COMMAND v1`,
    ackMagic: dashboardBridge.ackMagic || `${prefix.toUpperCase()}-DASHBOARD-ACK v1`,
    commandFile,
    ackFile,
    safeCommands,
    commandsWithArgs,
    mobileSafeCommands,
    desktopOnlyCommands,
    commandAccess,
    runtimeMarkers,
    manifestPath: record.manifestPath,
    releaseChannel: manifest.releaseChannel || "",
    confidence: manifest.confidence || "",
    source: "manifest"
  };
}

function cloneBridgeProfile(profile) {
  return {
    ...profile,
    safeCommands: new Set(profile.safeCommands || []),
    commandsWithArgs: new Set(profile.commandsWithArgs || []),
    mobileSafeCommands: new Set(profile.mobileSafeCommands || []),
    desktopOnlyCommands: new Set(profile.desktopOnlyCommands || []),
    commandAccess: new Map(profile.commandAccess || []),
    dashboardBridgeEnabled: profile.dashboardBridgeEnabled !== false,
    source: profile.source || "built-in"
  };
}

function mergeBridgeProfile(base, extra) {
  const merged = cloneBridgeProfile(base);
  for (const command of extra.safeCommands || []) merged.safeCommands.add(command);
  for (const command of extra.commandsWithArgs || []) merged.commandsWithArgs.add(command);
  for (const command of extra.mobileSafeCommands || []) merged.mobileSafeCommands.add(command);
  for (const command of extra.desktopOnlyCommands || []) merged.desktopOnlyCommands.add(command);
  mergeCommandAccess(merged.commandAccess, extra.commandAccess || new Map());
  merged.runtimeMarkers = { ...(merged.runtimeMarkers || {}), ...(extra.runtimeMarkers || {}) };
  merged.manifestPath = extra.manifestPath || merged.manifestPath || "";
  merged.releaseChannel = extra.releaseChannel || merged.releaseChannel || "";
  merged.confidence = extra.confidence || merged.confidence || "";
  merged.commandFile = extra.commandFile || merged.commandFile;
  merged.ackFile = extra.ackFile || merged.ackFile;
  merged.magic = extra.magic || merged.magic;
  merged.ackMagic = extra.ackMagic || merged.ackMagic;
  merged.dashboardBridgeEnabled = extra.dashboardBridgeEnabled === false ? false : merged.dashboardBridgeEnabled !== false;
  merged.source = merged.source === "built-in" ? "built-in+manifest" : merged.source;
  return merged;
}

function allBridgeProfiles() {
  const profiles = {};
  for (const [key, profile] of Object.entries(bridgeProfiles)) profiles[key] = cloneBridgeProfile(profile);
  for (const record of workspaceManifestRecords()) {
    for (const source of collectBridgeSourceObjects(record.manifest)) {
      const profile = bridgeProfileFromManifestSource(record, source);
      if (!profile) continue;
      profiles[profile.id] = profiles[profile.id] ? mergeBridgeProfile(profiles[profile.id], profile) : profile;
    }
  }
  return profiles;
}

function bridgeProfileByKey(key, options = {}) {
  const profiles = allBridgeProfiles();
  const raw = String(key || "").trim().toLowerCase();
  const found = Object.values(profiles).find((profile) => {
    return profile.id.toLowerCase() === raw
      || profile.prefix.toLowerCase() === raw
      || profile.runtimeModName.toLowerCase() === raw;
  });
  if (found) return found;
  if (options.strict) throw new Error(`Unknown bridge profile: ${key}`);
  return profiles.ptd || Object.values(profiles)[0];
}

function preferredBridgeProfile(settings) {
  const profiles = allBridgeProfiles();
  const selected = String(settings.SelectedRuntimeModPath || "").toLowerCase();
  if (selected.includes("wr_drownedbusinessrulesscout") || selected.includes("drownedbusinessrules") || selected.includes("drownedbr")) return profiles.drownedbr || profiles.ptd;
  if (selected.includes("wr_drownedruntimescout") || selected.includes("drownedruntime") || selected.includes("drownedrt")) return profiles.drownedrt || profiles.ptd;
  if (selected.includes("wr_magneticlootradius") || selected.includes("magneticloot") || selected.includes("lootradius") || selected.includes("magloot")) return profiles.magneticloot;
  if (selected.includes("wr_followtheball") || selected.includes("followtheball") || selected.includes("follow_the_ball")) return profiles.followtheball;
  if (selected.includes("alphagoatproject") || selected.includes("alpha_goat") || selected.includes("goat")) return profiles.alphagoat;
  if (selected.includes("tradenetworkdrownedmerchantvisual") || selected.includes("tradenetwork") || selected.includes("drownedmerchant")) return profiles.tradenetwork;
  if (selected.includes("everyshipisawhale") || selected.includes("whale")) return profiles.whale;
  if (selected.includes("piratetreasuredelusion")) return profiles.ptd;
  const installed = runtimeMods(settings.UE4SSModsPath);
  for (const profile of Object.values(profiles)) {
    if (installed.some((mod) => mod.name === profile.runtimeModName)) return profile;
  }
  return profiles.ptd || Object.values(profiles)[0];
}

function bridgeProfileForCommand(settings, input) {
  const raw = String(input || "").trim();
  for (const profile of Object.values(allBridgeProfiles())) {
    if (new RegExp(`^${escapeRegExp(profile.prefix)}(\\s|$)`, "i").test(raw)) return profile;
  }
  return preferredBridgeProfile(settings);
}

function bridgeScriptFilePath(scriptsPath, value, fallback) {
  const cleaned = String(value || fallback || "")
    .replace(/\\/g, "/")
    .replace(/^\/+/, "")
    .replace(/^Scripts\//i, "");
  const parts = cleaned.split("/").filter(Boolean);
  const target = parts.length ? path.join(scriptsPath, ...parts) : path.join(scriptsPath, fallback);
  assertInside(scriptsPath, target);
  return target;
}

function bridgePaths(settings, profile) {
  const scriptsPath = path.join(settings.UE4SSModsPath, profile.runtimeModName, "Scripts");
  assertInside(settings.UE4SSModsPath, scriptsPath);
  return {
    scriptsPath,
    commandPath: bridgeScriptFilePath(scriptsPath, profile.commandFile, "dashboard-command.txt"),
    ackPath: bridgeScriptFilePath(scriptsPath, profile.ackFile, "dashboard-command-ack.txt")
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
  const accessTier = inferredBridgeCommandAccess(command, profile);
  return {
    profile,
    command,
    args,
    accessTier,
    requiresConfirmation: bridgeAccessAtLeast(accessTier, "mutating-lab"),
    consoleLine: `${profile.prefix} ${command}${args ? ` ${args}` : ""}`
  };
}

function assertBridgeAccessGrant(normalized, options = {}) {
  const tier = normalized.accessTier || inferredBridgeCommandAccess(normalized.command, normalized.profile);
  if (tier === "server-risk") {
    if (!ALLOW_SERVER_RISK_BRIDGE_COMMANDS) {
      throw new Error(`${normalized.consoleLine} is server-risk and is blocked by default. Server-risk bridge commands require a private lab session and WINDROSE_ALLOW_SERVER_RISK_BRIDGE=1.`);
    }
    if (!options.allowServerRisk) {
      throw new Error(`${normalized.consoleLine} is server-risk. Confirm this is a private lab session before queueing it.`);
    }
  }
  if (bridgeAccessAtLeast(tier, "mutating-lab") && !options.allowLabCommand && !options.allowServerRisk) {
    throw new Error(`${normalized.consoleLine} is a ${tier} command. Confirm the lab command from the desktop dashboard before queueing it.`);
  }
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
    `access_tier=${normalized.accessTier || "scout"}`,
    ""
  ].join("\n");
}

function consoleBridgeStatus(settings, profile = preferredBridgeProfile(settings)) {
  const paths = bridgePaths(settings, profile);
  const runtime = runtimeMods(settings.UE4SSModsPath).find((mod) => mod.name === profile.runtimeModName) || null;
  const profiles = allBridgeProfiles();
  const dashboardBridgeEnabled = profileUsesDashboardBridge(profile);
  return {
    ok: true,
    profile: profile.id,
    prefix: profile.prefix,
    displayName: profile.displayName,
    dashboardBridgeEnabled,
    source: profile.source || "built-in",
    manifestPath: profile.manifestPath || "",
    releaseChannel: profile.releaseChannel || "",
    confidence: profile.confidence || "",
    runtimeMarkers: profile.runtimeMarkers || {},
    scriptsPath: paths.scriptsPath,
    commandPath: paths.commandPath,
    ackPath: paths.ackPath,
    scriptsFolderExists: fs.existsSync(paths.scriptsPath),
    installed: runtime,
    pending: dashboardBridgeEnabled ? readBridgeFile(paths.commandPath) : null,
    ack: dashboardBridgeEnabled ? readBridgeFile(paths.ackPath) : null,
    allowedCommands: [...profile.safeCommands].sort().map((command) => `${profile.prefix} ${command}`),
    commandOptions: [...profile.safeCommands].sort().map((command) => bridgeCommandDescriptor(profile, command)),
    profiles: Object.values(profiles).map((item) => ({
      id: item.id,
      prefix: item.prefix,
      displayName: item.displayName,
      runtimeModName: item.runtimeModName,
      dashboardBridgeEnabled: profileUsesDashboardBridge(item),
      source: item.source || "built-in",
      manifestPath: item.manifestPath || "",
      allowedCommands: [...item.safeCommands].sort().map((command) => `${item.prefix} ${command}`),
      commandOptions: [...item.safeCommands].sort().map((command) => bridgeCommandDescriptor(item, command)),
      desktopOnlyCommands: [...(item.desktopOnlyCommands || [])].sort().map((command) => `${item.prefix} ${command}`)
    }))
  };
}

function queueConsoleBridgeCommand(settings, input, options = {}) {
  const normalized = normalizeBridgeCommand(settings, input);
  if (!profileUsesDashboardBridge(normalized.profile)) {
    throw new Error(`${normalized.profile.displayName} is a console-only runtime profile. Run '${normalized.consoleLine}' in the UE4SS console; the file-backed dashboard bridge is intentionally disabled.`);
  }
  assertBridgeAccessGrant(normalized, options);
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
  if (!profileUsesDashboardBridge(profile)) {
    writeStatus(`No file-backed dashboard bridge to clear for console-only profile ${profile.displayName}.`);
    return consoleBridgeStatus(settings, profile);
  }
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
  ptd: new Set(["research", "currency", "currencies", "coins", "wallet", "trigger", "triggers", "targets", "evidence"]),
  whale: new Set([]),
  alphagoat: new Set(["report"]),
  followtheball: new Set(["target", "targets", "report", "magnet-status", "magnet-cockpit", "magnet-config", "magnet-safe", "magnet-report", "magnet-tests", "magnet-session", "magnet-mark", "magnet-handoff"]),
  magneticloot: new Set(["report", "tests", "next", "mark"]),
  tradenetwork: new Set(["assets", "report", "report-resources", "report-food", "report-animals", "portrait", "ui"])
};

function mobileBridgeCommandsForProfile(profile) {
  const extras = mobileBridgeCommandExtras[profile.id] || new Set();
  const manifestMobile = profile.mobileSafeCommands || new Set();
  const desktopOnly = profile.desktopOnlyCommands || new Set();
  return [...profile.safeCommands].filter((command) => {
    if (desktopOnly.has(command)) return false;
    const accessTier = inferredBridgeCommandAccess(command, profile);
    if (bridgeAccessAtLeast(accessTier, "mutating-lab")) return false;
    const mobileListed = mobileCommonBridgeCommands.has(command) || extras.has(command) || manifestMobile.has(command);
    if (!mobileListed) return false;
    return accessTier === "read-only" || extras.has(command) || manifestMobile.has(command);
  }).sort();
}

function mobileConsoleBridgeStatus(settings, profile = preferredBridgeProfile(settings)) {
  const profiles = allBridgeProfiles();
  return {
    ...consoleBridgeStatus(settings, profile),
    mobileLimited: true,
    allowedCommands: mobileBridgeCommandsForProfile(profile).map((command) => `${profile.prefix} ${command}`),
    commandOptions: mobileBridgeCommandsForProfile(profile).map((command) => bridgeCommandDescriptor(profile, command)),
    profiles: Object.values(profiles).map((item) => ({
      id: item.id,
      prefix: item.prefix,
      displayName: item.displayName,
      runtimeModName: item.runtimeModName,
      dashboardBridgeEnabled: profileUsesDashboardBridge(item),
      source: item.source || "built-in",
      allowedCommands: mobileBridgeCommandsForProfile(item).map((command) => `${item.prefix} ${command}`),
      commandOptions: mobileBridgeCommandsForProfile(item).map((command) => bridgeCommandDescriptor(item, command))
    }))
  };
}

function mobileBridgeProfileFromUrl(settings, url) {
  const requested = String(url.searchParams.get("profile") || "").trim();
  return requested ? bridgeProfileByKey(requested, { strict: true }) : preferredBridgeProfile(settings);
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

function fileMeta(filePath, extra = {}) {
  const stat = fs.statSync(filePath);
  return {
    name: path.basename(filePath),
    path: filePath,
    relativePath: relFromProject(filePath),
    sizeBytes: stat.size,
    updatedUtc: stat.mtime.toISOString(),
    ...extra
  };
}

function folderMeta(folderPath, extra = {}) {
  const files = walkFilesLimited(folderPath, 4);
  const bytes = files.reduce((sum, file) => {
    try {
      return sum + fs.statSync(file).size;
    } catch {
      return sum;
    }
  }, 0);
  return {
    name: path.basename(folderPath),
    path: folderPath,
    relativePath: relFromProject(folderPath),
    fileCount: files.length,
    sizeBytes: bytes,
    ...extra
  };
}

function newestCrashDumps(settings, limit = 8) {
  if (!fs.existsSync(settings.UE4SSPath)) return [];
  return fs.readdirSync(settings.UE4SSPath, { withFileTypes: true })
    .filter((entry) => entry.isFile() && /\.dmp$/i.test(entry.name))
    .map((entry) => fileMeta(path.join(settings.UE4SSPath, entry.name), { kind: "crash-dump-metadata-only" }))
    .sort((a, b) => String(b.updatedUtc).localeCompare(String(a.updatedUtc)))
    .slice(0, limit);
}

function debugArtifacts(settings) {
  const categories = [];
  const addCategory = (name, items, note = "") => categories.push({ name, note, items: items.filter(Boolean) });

  const logs = [];
  const liveLog = path.join(settings.UE4SSPath, "UE4SS.log");
  if (fs.existsSync(liveLog)) logs.push(fileMeta(liveLog, { kind: "live-ue4ss-log" }));
  if (fs.existsSync(settings.LastLogCopyPath)) logs.push(fileMeta(settings.LastLogCopyPath, { kind: "project-log-copy" }));
  if (fs.existsSync(settings.UE4SSModsPath)) {
    for (const mod of runtimeMods(settings.UE4SSModsPath)) {
      const scripts = path.join(settings.UE4SSModsPath, mod.name, "Scripts");
      if (!fs.existsSync(scripts)) continue;
      for (const entry of fs.readdirSync(scripts, { withFileTypes: true })) {
        if (entry.isFile() && /\.log$/i.test(entry.name)) {
          logs.push(fileMeta(path.join(scripts, entry.name), { kind: "per-mod-log", mod: mod.name }));
        }
      }
    }
  }
  addCategory("Logs", logs, "Text logs are safe to copy into gameplay sessions.");

  const dumps = [];
  for (const name of ["UE4SS_ObjectDump.txt", "UE4SS_ObjectDump.csv", "UE4SS_FunctionDump.txt"]) {
    const target = path.join(settings.UE4SSPath, name);
    if (fs.existsSync(target)) dumps.push(fileMeta(target, { kind: "ue4ss-dump" }));
  }
  for (const name of ["CXXHeaderDump", "UHTHeaderDump", "Mods/shared/types", "Mods\\shared\\types"]) {
    const target = path.join(settings.UE4SSPath, ...name.split(/[\\/]/).filter(Boolean));
    if (fs.existsSync(target) && fs.statSync(target).isDirectory()) dumps.push(folderMeta(target, { kind: "ue4ss-generated-folder" }));
  }
  if (fs.existsSync(settings.UE4SSPath)) {
    for (const file of walkFilesLimited(settings.UE4SSPath, 2)) {
      if (/\.usmap$/i.test(file)) dumps.push(fileMeta(file, { kind: "usmap" }));
    }
  }
  addCategory("Dumps And Type Artifacts", dumps, "Keep generated dumps local unless a small excerpt is deliberately copied into notes.");

  addCategory("Crash Dumps", newestCrashDumps(settings), "Crash dumps are metadata-only here; do not commit .dmp files.");

  const sessionRoot = settings.SessionsRoot || path.join(projectDir, "_analysis", "WindroseModWorkbench", "sessions");
  const sessions = fs.existsSync(sessionRoot)
    ? fs.readdirSync(sessionRoot, { withFileTypes: true })
      .filter((entry) => entry.isDirectory())
      .map((entry) => folderMeta(path.join(sessionRoot, entry.name), { kind: "session" }))
      .sort((a, b) => String(b.name).localeCompare(String(a.name)))
      .slice(0, 12)
    : [];
  addCategory("Sessions", sessions, "Install and gameplay sessions are separate evidence folders.");

  const totalItems = categories.reduce((sum, category) => sum + category.items.length, 0);
  const totalBytes = categories.reduce((sum, category) => sum + category.items.reduce((inner, item) => inner + (item.sizeBytes || 0), 0), 0);
  return {
    ok: true,
    checkedUtc: new Date().toISOString(),
    ue4ssPath: settings.UE4SSPath,
    modsPath: settings.UE4SSModsPath,
    localOnlyPolicy: "Crash dumps, generated UE4SS dumps, pak/iostore files, and raw game-owned assets stay local unless explicitly sanitized.",
    counts: { categories: categories.length, items: totalItems, bytes: totalBytes },
    categories
  };
}

function projectUe4ssScriptFiles(settings) {
  const files = [];
  const add = (file, origin) => {
    if (fs.existsSync(file)) files.push({ file, origin, relativePath: relFromProject(file) });
  };
  const modsRoot = path.join(projectDir, "mods");
  if (fs.existsSync(modsRoot)) {
    for (const modDir of fs.readdirSync(modsRoot, { withFileTypes: true })) {
      if (!modDir.isDirectory() || modDir.name.startsWith("_")) continue;
      const modRoot = path.join(modsRoot, modDir.name);
      for (const file of walkFilesLimited(modRoot, 6)) {
        if (/Scripts[\\/]main\.lua$/i.test(file) && /[\\\/](source|stage|files)[\\\/]ue4ss[\\\/]/i.test(file)) add(file, "workspace");
      }
    }
  }
  if (fs.existsSync(settings.UE4SSModsPath)) {
    for (const mod of runtimeMods(settings.UE4SSModsPath)) {
      const main = path.join(settings.UE4SSModsPath, mod.name, "Scripts", "main.lua");
      if (fs.existsSync(main)) add(main, "installed");
    }
  }
  const seen = new Set();
  return files.filter((item) => {
    const key = item.file.toLowerCase();
    if (seen.has(key)) return false;
    seen.add(key);
    return true;
  });
}

function addRuntimeSafetyItem(items, level, message, file, extra = {}) {
  items.push({
    level,
    message,
    path: file ? relFromProject(file) : "",
    ...extra
  });
}

function runtimeSafetyReport(settings) {
  const items = [];
  const scripts = projectUe4ssScriptFiles(settings);
  const manifestRecords = workspaceManifestRecords();
  const screenshotKeyPattern = new RegExp("\\bF" + "12\\b", "i");
  const screenshotKeyPolicyLine = (line) => /(unused|reserved|do not bind|don't bind|intentionally unused|screenshot)/i.test(line);
  const screenshotKeyLines = (text) => String(text || "")
    .split(/\r?\n/)
    .map((line, index, lines) => ({ line, index, lines }))
    .filter((item) => screenshotKeyPattern.test(item.line));
  const activeScreenshotKeyLine = (item) => {
    if (screenshotKeyPolicyLine(item.line)) return false;
    const nearby = item.lines.slice(Math.max(0, item.index - 3), item.index + 4).join(" ");
    return /(RegisterKeyBind|hotkey|keybind|bind|key|control|command|desktopOnly|mobileSafe)/i.test(nearby);
  };
  for (const record of manifestRecords) {
    const text = fs.readFileSync(record.manifestPath, "utf8");
    const activeLine = screenshotKeyLines(text).find(activeScreenshotKeyLine);
    if (activeLine) addRuntimeSafetyItem(items, "error", "Steam screenshot key appears in an active manifest hotkey/control field.", record.manifestPath, { mod: record.manifest.displayName || record.manifest.id || "", line: activeLine.index + 1 });
    if (/ue4ss/i.test(String(record.manifest.modType || record.manifest.summary || "")) && !record.manifest.runtimeMarkers) {
      addRuntimeSafetyItem(items, "warning", "UE4SS manifest has no runtimeMarkers block for log handoff discovery.", record.manifestPath, { mod: record.manifest.displayName || record.manifest.id || "" });
    }
    const safetyRecords = runtimeSafetyPromiseRecords(record.manifest);
    const looksRuntime = /ue4ss|runtime|hybrid/i.test(String(record.manifest.modType || record.manifest.summary || "")) || collectBridgeSourceObjects(record.manifest).length;
    if (looksRuntime && !safetyRecords.length) {
      addRuntimeSafetyItem(items, "warning", "Runtime-shaped manifest has no explicit runtimeSafety safety-promise block.", record.manifestPath, { mod: record.manifest.displayName || record.manifest.id || "" });
    } else if (safetyRecords.length) {
      const safeModeDefault = runtimeSafetyBoolean(safetyRecords, ["safeModeDefault", "safeMode"]);
      const startupMutation = runtimeSafetyBoolean(safetyRecords, ["startupMutation", "startupWrites", "applyOnStartup"]);
      const broadDiscoveryDefault = runtimeSafetyBoolean(safetyRecords, ["broadDiscoveryDefault", "broadScansDefault", "deepDiscoveryDefault"]);
      const mobileMutationAllowed = runtimeSafetyBoolean(safetyRecords, ["mobileMutationAllowed", "mobileLanMutationCommandsAllowed"]);
      const killSwitch = runtimeSafetyKillSwitch(safetyRecords);
      if (safeModeDefault === false) addRuntimeSafetyItem(items, "warning", "runtimeSafety.safeModeDefault is false.", record.manifestPath, { mod: record.manifest.displayName || record.manifest.id || "" });
      if (startupMutation === true) addRuntimeSafetyItem(items, "warning", "runtimeSafety.startupMutation is true.", record.manifestPath, { mod: record.manifest.displayName || record.manifest.id || "" });
      if (broadDiscoveryDefault === true) addRuntimeSafetyItem(items, "warning", "runtimeSafety broad discovery is enabled by default.", record.manifestPath, { mod: record.manifest.displayName || record.manifest.id || "" });
      if (mobileMutationAllowed === true) addRuntimeSafetyItem(items, "error", "runtimeSafety allows Mobile/LAN mutation.", record.manifestPath, { mod: record.manifest.displayName || record.manifest.id || "" });
      if (killSwitch && String(killSwitch).toUpperCase() === `F${12}`) addRuntimeSafetyItem(items, "error", "runtimeSafety killSwitch uses F12, which is reserved for Steam screenshots.", record.manifestPath, { mod: record.manifest.displayName || record.manifest.id || "" });
    }
  }
  for (const script of scripts) {
    let text = "";
    try {
      text = fs.readFileSync(script.file, "utf8");
    } catch (error) {
      addRuntimeSafetyItem(items, "error", `Could not read Lua script: ${error.message}`, script.file);
      continue;
    }
    const modName = script.file.split(/[\\/]/).slice(-3, -2)[0] || path.basename(path.dirname(path.dirname(script.file)));
    const lower = text.toLowerCase();
    const keyLines = screenshotKeyLines(text);
    const activeLine = keyLines.find(activeScreenshotKeyLine);
    const configPath = path.join(path.dirname(script.file), "config.txt");
    const configText = fs.existsSync(configPath) ? fs.readFileSync(configPath, "utf8") : "";
    const combinedText = `${text}\n${configText}`;
    if (activeLine) {
      addRuntimeSafetyItem(items, "error", "Lua script binds or controls the Steam screenshot key.", script.file, { mod: modName, origin: script.origin, line: activeLine.index + 1 });
    } else if (keyLines.some((item) => !screenshotKeyPolicyLine(item.line))) {
      addRuntimeSafetyItem(items, "warning", "Lua script mentions the Steam screenshot key without an obvious reserved/unused policy on that line.", script.file, { mod: modName, origin: script.origin });
    }
    if (/(APPLY_ON_STARTUP|STARTUP_APPLY|AUTO_APPLY|RUN_ON_STARTUP)\s*=\s*true/i.test(text)) {
      addRuntimeSafetyItem(items, "warning", "Startup mutation appears enabled. Standards expect startup writes off by default.", script.file, { mod: modName, origin: script.origin });
    }
    if (/(ENABLE_DEEP_DISCOVERY|DEEP_DISCOVERY|ENABLE_STATUS_STRUCT_PROBE|USE_STATIC_FIND_OBJECT|STATIC_LOOKUP|STATIC_FIND)\s*=\s*true/i.test(text)) {
      addRuntimeSafetyItem(items, "warning", "Broad/deep discovery or static lookup appears enabled by default.", script.file, { mod: modName, origin: script.origin });
    }
    if (/\bDumpAllActors\b|\bdump\s+all\s+actors\b/i.test(combinedText)) {
      addRuntimeSafetyItem(items, "warning", "Dump All Actors is referenced by this runtime mod/config; this route recently crashed Windrose and should stay lab-only or disabled.", script.file, { mod: modName, origin: script.origin });
    }
    if (/\bForEachUObject\b|\bFindObjects\b|\bStaticFindObject\b/i.test(text) && !/(MAX_|LIMIT|CAP|BUDGET|disabled-after|safeMode|safe_mode)/i.test(text)) {
      addRuntimeSafetyItem(items, "warning", "Broad object/static lookup API appears without obvious caps or safe-mode markers.", script.file, { mod: modName, origin: script.origin });
    }
    if (/safeMode\s*=\s*false|SAFE_MODE\s*=\s*false/i.test(configText)) {
      addRuntimeSafetyItem(items, "warning", "config.txt appears to turn safe mode off. First boot in a new environment should stay conservative.", configPath, { mod: modName, origin: script.origin });
    }
    if (/(ENABLE_|ALLOW_|RUN_|AUTO_).*(SCAN|DUMP|APPLY|MUTATION|DISCOVERY)\s*=\s*true/i.test(configText)) {
      addRuntimeSafetyItem(items, "warning", "config.txt appears to enable scan/dump/apply/discovery behavior before a test.", configPath, { mod: modName, origin: script.origin });
    }
    const findAllCount = (text.match(/\bFindAllOf\b/g) || []).length;
    if (findAllCount >= 5 && !/(MAX_|LIMIT|CAP|BUDGET)/i.test(text)) {
      addRuntimeSafetyItem(items, "warning", `FindAllOf appears ${findAllCount} times without an obvious cap marker. Keep discovery narrow and capped.`, script.file, { mod: modName, origin: script.origin });
    }
    if (/\bRegisterHook\b/.test(text) && !/\bpcall\b/.test(text)) {
      addRuntimeSafetyItem(items, "warning", "RegisterHook is present without an obvious pcall guard.", script.file, { mod: modName, origin: script.origin });
    }
    if (/\b(LoopAsync|ExecuteWithDelay)\b/.test(text) && !/(MAX_|LIMIT|CAP|STOP|DISABLE|ENABLED|INTERVAL|POLL)/i.test(text)) {
      addRuntimeSafetyItem(items, "warning", "Loop or delay work is present without obvious interval/cap/stop markers.", script.file, { mod: modName, origin: script.origin });
    }
    const hasDashboardBridge = /dashboard-command|dashboard-bridge/i.test(text);
    const hasConsoleHandler = /RegisterConsoleCommandHandler/i.test(text);
    if (hasDashboardBridge && !/console-handoff|handoff/i.test(text)) {
      addRuntimeSafetyItem(items, "warning", "Bridge-enabled script does not expose an obvious handoff command or marker.", script.file, { mod: modName, origin: script.origin });
    }
    if ((hasDashboardBridge || hasConsoleHandler) && !/access_tier|commandAccess|bridgeCommandAccess/i.test(text)) {
      addRuntimeSafetyItem(items, "info", "Command-enabled script has no in-script command access tier marker. Keep tiers declared in mod.json and mirrored in README.", script.file, { mod: modName, origin: script.origin });
    }
    if (!/(io\.open|\.log|file-log|file_log)/i.test(text)) {
      addRuntimeSafetyItem(items, "info", "No per-mod file log marker found. Scouts should keep a small dedicated log when practical.", script.file, { mod: modName, origin: script.origin });
    }
    if (/(SetPropertyValue|:Set|= true|= false|MagnetRadius|Damage|Mesh|SkinnedAsset|Inventory|itemParams)/i.test(text)
      && !/(kill|disable|disarm|safe|restore|off|enabled\s*=\s*false)/i.test(lower)) {
      addRuntimeSafetyItem(items, "warning", "Script appears to mutate runtime state without an obvious kill switch or restore path.", script.file, { mod: modName, origin: script.origin });
    }
  }
  if (!scripts.length) addRuntimeSafetyItem(items, "info", "No UE4SS Lua scripts were found in workspace or installed Mods.", "");
  const errors = items.filter((item) => item.level === "error").length;
  const warnings = items.filter((item) => item.level === "warning").length;
  return {
    ok: true,
    healthy: errors === 0,
    checkedUtc: new Date().toISOString(),
    scriptsChecked: scripts.length,
    counts: { errors, warnings, info: items.filter((item) => item.level === "info").length },
    items
  };
}

const runtimeMatchFiles = ["Scripts/main.lua", "Scripts/config.txt", "README.txt", "README.md"];

function runtimeFileFingerprint(root, relativePath) {
  if (!root) return null;
  const file = path.join(root, ...relativePath.split("/"));
  if (!fs.existsSync(file) || !fs.statSync(file).isFile()) return null;
  const stat = fs.statSync(file);
  return {
    path: file,
    relativePath: relFromProject(file),
    sizeBytes: stat.size,
    updatedUtc: stat.mtime.toISOString(),
    mtimeMs: stat.mtimeMs,
    sha256: sha256File(file)
  };
}

function compareRuntimeFile(leftRoot, rightRoot, leftLabel, rightLabel, relativePath) {
  const left = runtimeFileFingerprint(leftRoot, relativePath);
  const right = runtimeFileFingerprint(rightRoot, relativePath);
  if (!left && !right) return null;
  const status = !left ? `missing-${leftLabel}`
    : !right ? `missing-${rightLabel}`
      : left.sha256 === right.sha256 ? "match" : "different";
  return { relativePath, leftLabel, rightLabel, status, left, right };
}

function discoverWorkspaceRuntimeRoots() {
  const records = [];
  const modsRoot = path.join(projectDir, "mods");
  if (!fs.existsSync(modsRoot)) return records;
  for (const modDir of fs.readdirSync(modsRoot, { withFileTypes: true })) {
    if (!modDir.isDirectory() || modDir.name.startsWith("_")) continue;
    const modRoot = path.join(modsRoot, modDir.name);
    for (const lane of ["source", "stage", "files"]) {
      const ue4ssRoot = path.join(modRoot, lane, "ue4ss");
      if (!fs.existsSync(ue4ssRoot)) continue;
      for (const child of fs.readdirSync(ue4ssRoot, { withFileTypes: true })) {
        if (!child.isDirectory()) continue;
        const runtimeRoot = path.join(ue4ssRoot, child.name);
        if (!fs.existsSync(path.join(runtimeRoot, "Scripts"))) continue;
        records.push({ modFolder: modDir.name, lane, runtimeModName: child.name, root: runtimeRoot });
      }
    }
  }
  return records;
}

function addRuntimeMatchItem(items, level, message, extra = {}) {
  items.push({ level, message, ...extra });
}

function runtimeInstallMatchReport(settings) {
  const items = [];
  const comparisons = [];
  const byName = new Map();
  const ensure = (name) => {
    if (!byName.has(name)) byName.set(name, { name, roots: {}, installed: null });
    return byName.get(name);
  };

  for (const record of discoverWorkspaceRuntimeRoots()) {
    const slot = ensure(record.runtimeModName);
    slot.roots[record.lane] = record;
    slot.modFolder = slot.modFolder || record.modFolder;
  }

  for (const mod of runtimeMods(settings.UE4SSModsPath)) {
    const slot = ensure(mod.name);
    slot.installed = {
      ...mod,
      root: path.join(settings.UE4SSModsPath, mod.name)
    };
  }

  for (const slot of [...byName.values()].sort((a, b) => a.name.localeCompare(b.name))) {
    const source = slot.roots.source;
    const stage = slot.roots.stage;
    const files = slot.roots.files;
    const intended = stage || source || files || null;
    const installed = slot.installed;
    const enabled = installed && (installed.modsTxt === "1" || installed.enabledTxt === "1");

    if (source && stage) {
      for (const relativePath of runtimeMatchFiles) {
        const comparison = compareRuntimeFile(source.root, stage.root, "source", "stage", relativePath);
        if (!comparison) continue;
        comparisons.push({ mod: slot.name, ...comparison });
        if (comparison.status === "different") {
          const subject = /Scripts\//i.test(relativePath) ? "runtime file" : "reviewer note";
          addRuntimeMatchItem(items, "warning", `${slot.name} ${subject} ${relativePath} differs between source and stage. Stage may be stale before install.`, { mod: slot.name, path: comparison.right?.relativePath || comparison.left?.relativePath || "" });
        }
      }
    } else if (source && !stage) {
      addRuntimeMatchItem(items, "info", `${slot.name} has source/ue4ss but no staged runtime folder. Install checks will compare source directly to installed files.`, { mod: slot.name, path: relFromProject(source.root) });
    }

    if (intended && installed?.folderExists) {
      for (const relativePath of runtimeMatchFiles) {
        const comparison = compareRuntimeFile(intended.root, installed.root, intended.lane, "installed", relativePath);
        if (!comparison) continue;
        comparisons.push({ mod: slot.name, ...comparison });
        if (comparison.status === "different") {
          const consequence = /Scripts\/(main\.lua|config\.txt)$/i.test(relativePath)
            ? "The game may load stale runtime code or config."
            : "The code may match, but installed reviewer notes are stale.";
          addRuntimeMatchItem(items, "warning", `${slot.name} installed ${relativePath} does not match ${intended.lane}. ${consequence}`, { mod: slot.name, path: comparison.right?.relativePath || comparison.left?.relativePath || "" });
        } else if (comparison.status === `missing-${intended.lane}`) {
          addRuntimeMatchItem(items, "warning", `${slot.name} installed ${relativePath} exists but the intended ${intended.lane} file is missing.`, { mod: slot.name, path: comparison.right?.relativePath || "" });
        } else if (comparison.status === "missing-installed" && relativePath === "Scripts/main.lua") {
          addRuntimeMatchItem(items, enabled ? "error" : "warning", `${slot.name} installed runtime folder is missing Scripts/main.lua.`, { mod: slot.name, path: relFromProject(installed.root) });
        }
      }
      if (intended && installed.version && getRuntimeModVersion(intended.root) !== installed.version) {
        addRuntimeMatchItem(items, "warning", `${slot.name} installed version '${installed.version}' differs from ${intended.lane} version '${getRuntimeModVersion(intended.root)}'.`, { mod: slot.name, path: relFromProject(installed.root) });
      }
    } else if (intended && !installed?.folderExists) {
      addRuntimeMatchItem(items, "info", `${slot.name} has a workspace runtime folder but is not installed in UE4SS Mods.`, { mod: slot.name, path: relFromProject(intended.root) });
    } else if (enabled && !intended) {
      addRuntimeMatchItem(items, "warning", `${slot.name} is enabled in UE4SS but has no matching source/stage runtime folder in this workspace.`, { mod: slot.name, path: relFromProject(installed.root) });
    } else if (installed?.folderExists && !intended) {
      addRuntimeMatchItem(items, "info", `${slot.name} is installed locally but has no matching source/stage runtime folder in this workspace.`, { mod: slot.name, path: relFromProject(installed.root) });
    }

    if (enabled && !installed.folderExists) {
      addRuntimeMatchItem(items, "error", `${slot.name} is enabled in UE4SS mod lists but its runtime folder is missing.`, { mod: slot.name, path: settings.UE4SSModsPath });
    }
  }

  if (!byName.size) addRuntimeMatchItem(items, "info", "No workspace or installed UE4SS runtime mods were found.", {});
  const errors = items.filter((item) => item.level === "error").length;
  const warnings = items.filter((item) => item.level === "warning").length;
  const stale = comparisons.filter((item) => item.status === "different").length;
  const matched = comparisons.filter((item) => item.status === "match").length;
  return {
    ok: true,
    ready: errors === 0 && warnings === 0,
    checkedUtc: new Date().toISOString(),
    modsChecked: byName.size,
    counts: { errors, warnings, info: items.filter((item) => item.level === "info").length, matched, stale, compared: comparisons.length },
    items,
    comparisons
  };
}

function runtimeModIsEnabled(mod) {
  return !!mod && (mod.modsTxt === "1" || mod.enabledTxt === "1");
}

function runtimeWorkspaceSlot(runtimeModName) {
  const target = String(runtimeModName || "").toLowerCase();
  if (!target) return null;
  const slot = { name: runtimeModName, roots: {}, modFolder: "" };
  for (const record of discoverWorkspaceRuntimeRoots()) {
    if (record.runtimeModName.toLowerCase() !== target) continue;
    slot.name = record.runtimeModName;
    slot.roots[record.lane] = record;
    slot.modFolder = slot.modFolder || record.modFolder;
  }
  return Object.keys(slot.roots).length ? slot : null;
}

function runtimeNameFromWorkbenchPath(inputPath) {
  const raw = String(inputPath || "").trim();
  if (!raw) return "";
  const normalized = raw.replace(/\\/g, "/");
  const laneMatch = normalized.match(/(?:^|\/)(?:source|stage|files)\/ue4ss\/([^/]+)/i);
  if (laneMatch) return laneMatch[1];
  try {
    const resolved = path.resolve(raw);
    if (fs.existsSync(path.join(resolved, "Scripts"))) return path.basename(resolved);
    const manifestInfo = readPackageManifest(resolved);
    const names = manifestInfo.manifest ? manifestRuntimeModNames(manifestInfo.manifest) : [];
    return names[0] || "";
  } catch {
    return "";
  }
}

function runtimeRootSummary(record) {
  if (!record) return null;
  const root = record.root || "";
  return {
    lane: record.lane || "",
    modFolder: record.modFolder || "",
    runtimeModName: record.runtimeModName || record.name || "",
    path: root,
    relativePath: root ? relFromProject(root) : "",
    version: root ? getRuntimeModVersion(root) : "",
    exists: root ? fs.existsSync(root) : false
  };
}

function installedRuntimeSummary(settings, runtimeModName) {
  const installed = runtimeMods(settings.UE4SSModsPath)
    .find((mod) => mod.name.toLowerCase() === String(runtimeModName || "").toLowerCase());
  if (!installed) return null;
  const root = path.join(settings.UE4SSModsPath, installed.name);
  return {
    ...installed,
    root,
    path: root,
    relativePath: relFromProject(root),
    enabled: runtimeModIsEnabled(installed)
  };
}

function newestRuntimeCodeTime(root) {
  if (!root) return null;
  let newest = null;
  for (const relativePath of ["Scripts/main.lua", "Scripts/config.txt"]) {
    const file = path.join(root, ...relativePath.split("/"));
    if (!fs.existsSync(file)) continue;
    const mtime = fs.statSync(file).mtime;
    if (!newest || mtime > newest) newest = mtime;
  }
  return newest;
}

function readTextTail(filePath, maxBytes = 4 * 1024 * 1024) {
  if (!filePath || !fs.existsSync(filePath)) return "";
  const stat = fs.statSync(filePath);
  if (stat.size <= maxBytes) return fs.readFileSync(filePath, "utf8");
  const fd = fs.openSync(filePath, "r");
  try {
    const buffer = Buffer.alloc(maxBytes);
    fs.readSync(fd, buffer, 0, maxBytes, stat.size - maxBytes);
    return buffer.toString("utf8");
  } finally {
    fs.closeSync(fd);
  }
}

function windroseProcessStatus() {
  const names = ["R5-Win64-Shipping.exe", "R5.exe", "Windrose.exe"];
  const processes = [];
  let checkedAny = false;
  if (process.platform !== "win32") {
    return { ok: true, checked: false, running: false, processes, note: "Process check is only implemented for Windows." };
  }
  for (const name of names) {
    const result = childProcess.spawnSync("tasklist", ["/FI", `IMAGENAME eq ${name}`, "/FO", "CSV", "/NH"], {
      encoding: "utf8",
      windowsHide: true,
      timeout: 5000
    });
    if (result.error || result.status !== 0) continue;
    checkedAny = true;
    for (const line of String(result.stdout || "").split(/\r?\n/)) {
      const match = line.match(/^"([^"]+)","(\d+)"/);
      if (match) processes.push({ imageName: match[1], pid: Number(match[2]) });
    }
  }
  if (!checkedAny) {
    return { ok: true, checked: false, running: false, processes, note: "Process check could not read Windows task list." };
  }
  return {
    ok: true,
    checked: true,
    running: processes.length > 0,
    processes,
    note: processes.length ? "Windrose appears to be running." : "No Windrose/R5 process was found."
  };
}

function latestProfileLogEvidence(settings, profile, installedRoot = "") {
  const candidates = [
    { kind: "live", path: path.join(settings.UE4SSPath, "UE4SS.log") },
    { kind: "project-copy", path: settings.LastLogCopyPath }
  ].filter((item) => item.path && fs.existsSync(item.path));
  const selected = candidates[0] || null;
  if (!selected) {
    return { found: false, path: "", kind: "", markerLines: 0, recentMatches: [], note: "No UE4SS log is available yet." };
  }
  const stat = fs.statSync(selected.path);
  const lines = normalizeUe4ssLogText(readTextTail(selected.path));
  const needles = [
    `Starting Lua mod '${profile.runtimeModName}'`,
    `[${profile.runtimeModName}]`,
    profile.runtimeMarkers?.version,
    profile.magic,
    profile.ackMagic,
    "dashboard-bridge",
    "console-interface",
    `${profile.prefix} ping`,
    `${profile.prefix} cockpit`,
    `${profile.prefix} handoff`
  ].filter(Boolean);
  const matches = lines.filter((line) => needles.some((needle) => line.toLowerCase().includes(String(needle).toLowerCase())));
  const newestCodeTime = newestRuntimeCodeTime(installedRoot);
  return {
    found: true,
    kind: selected.kind,
    path: selected.path,
    relativePath: relFromProject(selected.path),
    sizeBytes: stat.size,
    updatedUtc: stat.mtime.toISOString(),
    markerLines: matches.length,
    recentMatches: matches.slice(-16),
    newerThanInstalledRuntimeCode: newestCodeTime ? stat.mtime >= newestCodeTime : null,
    note: matches.length ? "Current log contains profile/load markers." : "Current log does not yet prove this profile loaded."
  };
}

function commandDescriptorsForPlan(settings, commands) {
  return (commands || []).map((consoleLine) => {
    try {
      const normalized = normalizeBridgeCommand(settings, consoleLine);
      return {
        consoleLine: normalized.consoleLine,
        command: normalized.command,
        args: normalized.args,
        accessTier: normalized.accessTier,
        requiresConfirmation: normalized.requiresConfirmation,
        serverRiskBlocked: normalized.accessTier === "server-risk" && !ALLOW_SERVER_RISK_BRIDGE_COMMANDS
      };
    } catch (error) {
      return { consoleLine, command: "", args: "", accessTier: "unknown", requiresConfirmation: false, serverRiskBlocked: false, error: error.message };
    }
  });
}

function addTestPrepItem(items, level, message, extra = {}) {
  items.push({ level, message, ...extra });
}

function testPrepTruthCategory(id, label, status, message, details = []) {
  return { id, label, status, message, details: details.filter(Boolean) };
}

function combineTestPrepTruthGate(categories) {
  const blocked = categories.filter((item) => item.status === "blocked");
  const cautions = categories.filter((item) => item.status === "caution");
  const status = blocked.length ? "blocked" : cautions.length ? "ready-with-cautions" : "ready";
  const label = status === "blocked" ? "Blocked"
    : status === "ready-with-cautions" ? "Ready with cautions"
      : "Ready";
  const summary = blocked.length
    ? `${blocked.length} blocking truth gate item(s) need attention before this test.`
    : cautions.length
      ? `${cautions.length} truth gate area(s) have cautions; proceed only as a deliberate lab test.`
      : "Source, install, profile markers, command risk, restart state, and runtime safety checks are clear.";
  return { status, label, summary, categories };
}

function gameplayTestPrepReport(settings, body = {}) {
  const profile = body.profile ? bridgeProfileByKey(body.profile, { strict: true }) : bridgeProfileForCommand(settings, body.command || "");
  const selectedPathRuntimeName = runtimeNameFromWorkbenchPath(body.modPath || settings.SelectedRuntimeModPath);
  const sessionLabel = safeFileStem(body.sessionLabel || `${profile.id}_prep`, "gameplay_prep").slice(0, 72);
  const planned = gameplayBridgeCommandPlan(settings, profile, sessionLabel, body.command || "");
  const commandPlan = planned.commands;
  const commandDescriptors = commandDescriptorsForPlan(settings, commandPlan);
  const installMatch = runtimeInstallMatchReport(settings);
  const safety = runtimeSafetyReport(settings);
  const profileMarkers = profileOwnedMarkerReport(settings, { profile: profile.id });
  const installedMods = runtimeMods(settings.UE4SSModsPath);
  const installed = installedRuntimeSummary(settings, profile.runtimeModName);
  const workspaceSlot = runtimeWorkspaceSlot(profile.runtimeModName);
  const intended = workspaceSlot?.roots.stage || workspaceSlot?.roots.source || workspaceSlot?.roots.files || null;
  const bridgeStatus = consoleBridgeStatus(settings, profile);
  const dashboardBridgeEnabled = profileUsesDashboardBridge(profile);
  const processStatus = windroseProcessStatus();
  const logEvidence = latestProfileLogEvidence(settings, profile, installed?.root || "");
  const items = [];

  const selectedMatchItems = installMatch.items.filter((item) => String(item.mod || "").toLowerCase() === profile.runtimeModName.toLowerCase());
  const selectedComparisons = installMatch.comparisons.filter((item) => String(item.mod || "").toLowerCase() === profile.runtimeModName.toLowerCase());
  const selectedSafetyItems = safety.items.filter((item) => {
    const mod = String(item.mod || "").toLowerCase();
    const itemPath = String(item.path || "").toLowerCase();
    const runtimeName = profile.runtimeModName.toLowerCase();
    return mod === runtimeName || itemPath.includes(runtimeName.toLowerCase()) || itemPath.includes(profile.id.toLowerCase());
  });
  const selectedCodeStale = selectedComparisons.some((item) => item.status === "different" && /Scripts\/(main\.lua|config\.txt)$/i.test(item.relativePath));
  const sourceStageCodeStale = selectedComparisons.some((item) => item.leftLabel === "source" && item.rightLabel === "stage" && item.status === "different" && /Scripts\/(main\.lua|config\.txt)$/i.test(item.relativePath));
  const installedCodeMissing = selectedComparisons.some((item) => item.status === "missing-installed" && /Scripts\/main\.lua$/i.test(item.relativePath));

  addTestPrepItem(items, "info", `Selected profile: ${profile.displayName} (${profile.prefix}); runtime folder ${profile.runtimeModName}.`, { mod: profile.runtimeModName });
  if (selectedPathRuntimeName && selectedPathRuntimeName.toLowerCase() !== profile.runtimeModName.toLowerCase()) {
    addTestPrepItem(
      items,
      body.command ? "info" : "warning",
      `Selected source path points to ${selectedPathRuntimeName}, while this prep is using ${profile.runtimeModName}. Type the command prefix for the mod you want to test.`,
      { mod: profile.runtimeModName }
    );
  }
  if (profile.releaseChannel === "lab") {
    addTestPrepItem(items, "warning", "Selected profile is lab-channel. Keep this to private/local testing and avoid presenting the result as release proof.", { mod: profile.runtimeModName });
  } else if (profile.releaseChannel) {
    addTestPrepItem(items, "info", `Manifest release channel is ${profile.releaseChannel}; confidence is ${profile.confidence || "unknown"}.`, { mod: profile.runtimeModName });
  }

  if (!workspaceSlot) {
    addTestPrepItem(items, "warning", "No matching workspace source/stage runtime folder was found for the selected profile. The test can only prove the installed copy.", { mod: profile.runtimeModName });
  } else {
    const lanes = Object.keys(workspaceSlot.roots).sort().join(", ");
    addTestPrepItem(items, "info", `Workspace runtime lanes found: ${lanes}.`, { mod: profile.runtimeModName, path: relFromProject(intended.root) });
  }

  if (!installed?.folderExists) {
    addTestPrepItem(items, "error", "Selected runtime mod is not installed in the live UE4SS Mods folder.", { mod: profile.runtimeModName, path: settings.UE4SSModsPath });
  } else if (!installed.enabled) {
    addTestPrepItem(items, "error", "Selected runtime mod is installed but not enabled in UE4SS mod lists.", { mod: profile.runtimeModName, path: installed.relativePath });
  } else if (selectedCodeStale || installedCodeMissing) {
    addTestPrepItem(items, "warning", "Installed runtime code/config does not match the intended workspace build. Reinstall before trusting the next gameplay test.", { mod: profile.runtimeModName, path: installed.relativePath });
  } else {
    addTestPrepItem(items, "info", "Selected runtime mod is installed and enabled; code/config match checks did not find a stale installed script.", { mod: profile.runtimeModName, path: installed.relativePath });
  }

  if (sourceStageCodeStale) {
    addTestPrepItem(items, "warning", "Source and stage code/config differ. Stage or reinstall before testing so source, stage, and installed code tell the same story.", { mod: profile.runtimeModName });
  }

  for (const item of selectedMatchItems.filter((item) => item.level !== "info").slice(0, 12)) {
    addTestPrepItem(items, item.level, item.message, { mod: item.mod || profile.runtimeModName, path: item.path || "" });
  }
  for (const item of selectedSafetyItems.filter((item) => item.level !== "info").slice(0, 12)) {
    addTestPrepItem(items, item.level, `Runtime safety: ${item.message}`, { mod: item.mod || profile.runtimeModName, path: item.path || "" });
  }
  for (const item of profileMarkers.items.filter((item) => item.level !== "info").slice(0, 12)) {
    addTestPrepItem(items, item.level, `Profile markers: ${item.message}`, { mod: item.mod || profile.runtimeModName, path: item.path || "" });
  }

  if (!bridgeStatus.scriptsFolderExists) {
    addTestPrepItem(items, "error", `${dashboardBridgeEnabled ? "Dashboard bridge" : "Console-only runtime"} Scripts folder is missing for the selected profile.`, { mod: profile.runtimeModName, path: bridgeStatus.scriptsPath });
  }
  if (bridgeStatus.pending) {
    addTestPrepItem(items, "warning", "A dashboard bridge command is already pending. Clear it or wait for acknowledgement before starting a clean test.", { mod: profile.runtimeModName, path: bridgeStatus.pending.path });
  }
  if (planned.commandError) {
    addTestPrepItem(items, "warning", planned.commandError, { mod: profile.runtimeModName });
  }

  for (const command of commandDescriptors) {
    if (command.error) {
      addTestPrepItem(items, "error", `Command plan entry is not valid: ${command.consoleLine} (${command.error})`, { mod: profile.runtimeModName });
    } else if (command.serverRiskBlocked) {
      addTestPrepItem(items, "error", `${command.consoleLine} is server-risk and blocked from normal Workbench routing.`, { mod: profile.runtimeModName });
    } else if (command.requiresConfirmation) {
      addTestPrepItem(items, "warning", `${command.consoleLine} is ${command.accessTier}; run only from a deliberate desktop lab test.`, { mod: profile.runtimeModName });
    }
  }

  const expectedUtility = installedMods.find((mod) => mod.name === "ConsoleEnablerMod");
  if (expectedUtility && runtimeModIsEnabled(expectedUtility)) {
    addTestPrepItem(items, "info", "ConsoleEnablerMod is enabled for visible-console smoke checks.", { mod: "ConsoleEnablerMod" });
  }
  const otherEnabled = installedMods.filter((mod) => runtimeModIsEnabled(mod) && mod.name !== profile.runtimeModName && mod.name !== "ConsoleEnablerMod");
  if (otherEnabled.length) {
    addTestPrepItem(items, "warning", `Other UE4SS mods are enabled during this test: ${otherEnabled.map((mod) => mod.name).join(", ")}. Keep that in mind before blaming the selected mod.`, { mod: profile.runtimeModName });
  }

  if (processStatus.running) {
    addTestPrepItem(items, "warning", "Windrose appears to be running. Restart before trusting any install, enable/disable, or config change made after launch.", { mod: profile.runtimeModName });
  } else if (processStatus.checked) {
    addTestPrepItem(items, "info", "Windrose does not appear to be running; the next launch can prove the current installed files.", { mod: profile.runtimeModName });
  }

  if (!logEvidence.found) {
    addTestPrepItem(items, "info", "No current UE4SS log proof exists yet. After launch, run the command ladder and copy logs before reviewing results.", { mod: profile.runtimeModName });
  } else if (logEvidence.markerLines === 0) {
    addTestPrepItem(items, "info", "Current UE4SS log has no selected-profile markers yet. The next test must prove load/version with fresh log lines.", { mod: profile.runtimeModName, path: logEvidence.relativePath });
  } else if (logEvidence.newerThanInstalledRuntimeCode === false) {
    addTestPrepItem(items, "warning", "Current UE4SS log is older than the installed script/config files, so it cannot prove the latest runtime files loaded.", { mod: profile.runtimeModName, path: logEvidence.relativePath });
  } else {
    addTestPrepItem(items, "info", `Current UE4SS log has ${logEvidence.markerLines} selected-profile marker line(s).`, { mod: profile.runtimeModName, path: logEvidence.relativePath });
  }

  const expectedLogMarkers = [
    `Starting Lua mod '${profile.runtimeModName}'`,
    `[${profile.runtimeModName}]`,
    profile.runtimeMarkers?.version,
    dashboardBridgeEnabled ? "dashboard-bridge watching" : "console-interface registered",
    dashboardBridgeEnabled ? "command-received" : `${profile.prefix} status`,
    dashboardBridgeEnabled ? "command-ack" : `${profile.prefix} report`,
    dashboardBridgeEnabled ? `${profile.prefix} ping` : "",
    dashboardBridgeEnabled ? `${profile.prefix} cockpit` : "",
    dashboardBridgeEnabled ? `${profile.prefix} handoff` : ""
  ].filter(Boolean);

  let restartAction = "Run the command ladder, then copy logs and review the session evidence.";
  let restartRequired = false;
  if (!installed?.folderExists) {
    restartAction = "Install the selected runtime mod, then launch Windrose for a fresh load proof.";
    restartRequired = true;
  } else if (!installed.enabled) {
    restartAction = "Enable the selected runtime mod, then restart Windrose before testing.";
    restartRequired = true;
  } else if (selectedCodeStale || installedCodeMissing || sourceStageCodeStale) {
    restartAction = "Stage/reinstall the selected runtime mod, then restart Windrose before testing.";
    restartRequired = true;
  } else if (processStatus.running) {
    restartAction = "Restart Windrose if any install/config/mod-list change happened after this process started; otherwise run a fresh session marker before the test.";
    restartRequired = true;
  } else {
    restartAction = "Launch Windrose fresh, run the command ladder, then copy logs for review.";
  }

  const selectedMatchErrors = selectedMatchItems.filter((item) => item.level === "error");
  const selectedMatchWarnings = selectedMatchItems.filter((item) => item.level === "warning");
  const selectedSafetyErrors = selectedSafetyItems.filter((item) => item.level === "error");
  const selectedSafetyWarnings = selectedSafetyItems.filter((item) => item.level === "warning");
  const commandErrors = commandDescriptors.filter((item) => item.error || item.serverRiskBlocked);
  const commandWarnings = commandDescriptors.filter((item) => item.requiresConfirmation && !item.serverRiskBlocked);
  const ackLooksFailed = bridgeStatus.ack && /error|fail/i.test(`${bridgeStatus.ack.status || ""} ${bridgeStatus.ack.error || ""}`);
  const truthCategories = [
    testPrepTruthCategory(
      "source-stage-installed",
      "Source/stage/installed files",
      (!installed?.folderExists || !installed.enabled || installedCodeMissing || selectedMatchErrors.length) ? "blocked" : (selectedCodeStale || sourceStageCodeStale || !workspaceSlot || selectedMatchWarnings.length ? "caution" : "clear"),
      !installed?.folderExists ? "Selected runtime mod is not installed."
        : !installed.enabled ? "Selected runtime mod is installed but disabled."
          : installedCodeMissing ? "Installed runtime code is missing."
            : selectedCodeStale || sourceStageCodeStale ? "Runtime files do not all match; reinstall or stage before trusting the test."
              : !workspaceSlot ? "No workspace runtime folder was found; the test can only prove the installed copy."
                : "Source/stage/installed runtime checks are clear.",
      selectedMatchItems.filter((item) => item.level !== "info").slice(0, 4).map((item) => item.message)
    ),
    testPrepTruthCategory(
      "profile-markers",
      "Profile markers",
      profileMarkers.counts.errors ? "blocked" : profileMarkers.counts.warnings ? "caution" : "clear",
      profileMarkers.counts.errors ? "Profile marker ownership has blocking errors."
        : profileMarkers.counts.warnings ? "Profile marker ownership has drift warnings."
          : "Profile ID, prefix, runtime markers, README claims, and handoff coverage agree.",
      profileMarkers.items.filter((item) => item.level !== "info").slice(0, 4).map((item) => item.message)
    ),
    testPrepTruthCategory(
      "command-risk",
      "Command risk tiers",
      commandErrors.length ? "blocked" : (planned.commandError || commandWarnings.length ? "caution" : "clear"),
      commandErrors.length ? "One or more planned commands is invalid or server-risk blocked."
        : planned.commandError ? "Requested command could not be added to the ladder."
          : commandWarnings.length ? "One or more planned commands needs deliberate desktop lab handling."
            : "Planned command ladder is within the allowed risk surface.",
      [...commandErrors, ...commandWarnings].slice(0, 4).map((item) => item.error ? `${item.consoleLine}: ${item.error}` : `${item.consoleLine} is ${item.accessTier}`)
    ),
    testPrepTruthCategory(
      "pending-ack",
      "Pending command and acknowledgement",
      !bridgeStatus.scriptsFolderExists ? "blocked" : (bridgeStatus.pending || ackLooksFailed ? "caution" : "clear"),
      !bridgeStatus.scriptsFolderExists ? "Selected runtime Scripts folder is missing."
        : !dashboardBridgeEnabled ? "Console-only profile; no file-backed pending command or acknowledgement is expected."
          : bridgeStatus.pending ? "A dashboard command is already pending."
            : ackLooksFailed ? "The last acknowledgement looks failed."
              : "No pending command or failed acknowledgement is blocking this test.",
      [
        bridgeStatus.pending ? `Pending: ${bridgeStatus.pending.console_line || bridgeStatus.pending.command || bridgeStatus.pending.id || "unknown"}` : "",
        ackLooksFailed ? `Ack: ${bridgeStatus.ack.status || bridgeStatus.ack.error || "unknown"}` : ""
      ]
    ),
    testPrepTruthCategory(
      "restart-state",
      "Windrose restart state",
      "blocked",
      "placeholder"
    ),
    testPrepTruthCategory(
      "runtime-safety",
      "Broad scans and crash-prone config",
      selectedSafetyErrors.length ? "blocked" : selectedSafetyWarnings.length ? "caution" : "clear",
      selectedSafetyErrors.length ? "Runtime safety check found blocking issues."
        : selectedSafetyWarnings.length ? "Runtime safety check found caution items."
          : "No selected-profile broad scan, crash-prone config, or unsafe runtime pattern warnings.",
      selectedSafetyItems.filter((item) => item.level !== "info").slice(0, 4).map((item) => item.message)
    )
  ];
  truthCategories[4] = testPrepTruthCategory(
    "restart-state",
    "Windrose restart state",
    processStatus.running || restartRequired ? "caution" : "clear",
    processStatus.running ? "Windrose appears to be running; restart if files, config, or mod lists changed after launch."
      : restartRequired ? "A fresh launch or restart is needed before this test can prove the intended files."
        : "Windrose process/restart state is clear for a fresh launch test.",
    [restartAction]
  );
  const truthGate = combineTestPrepTruthGate(truthCategories);

  const errors = items.filter((item) => item.level === "error").length;
  const warnings = items.filter((item) => item.level === "warning").length;
  return {
    ok: true,
    ready: truthGate.status !== "blocked",
    status: truthGate.status,
    truthGate,
    checkedUtc: new Date().toISOString(),
    profile: {
      id: profile.id,
      displayName: profile.displayName,
      runtimeModName: profile.runtimeModName,
      prefix: profile.prefix,
      dashboardBridgeEnabled,
      releaseChannel: profile.releaseChannel || "",
      confidence: profile.confidence || "",
      manifestPath: profile.manifestPath || ""
    },
    selectedRuntime: {
      source: runtimeRootSummary(workspaceSlot?.roots.source),
      stage: runtimeRootSummary(workspaceSlot?.roots.stage),
      files: runtimeRootSummary(workspaceSlot?.roots.files),
      intended: runtimeRootSummary(intended),
      installed
    },
    restart: { required: restartRequired, action: restartAction },
    process: processStatus,
    logEvidence,
    bridge: {
      scriptsPath: bridgeStatus.scriptsPath,
      commandPath: bridgeStatus.commandPath,
      ackPath: bridgeStatus.ackPath,
      dashboardBridgeEnabled,
      pending: bridgeStatus.pending,
      ack: bridgeStatus.ack
    },
    commandPlan,
    commandDescriptors,
    expectedLogMarkers: [...new Set(expectedLogMarkers)].slice(0, 24),
    enabledRuntimeMods: installedMods.filter(runtimeModIsEnabled).map((mod) => ({ name: mod.name, version: mod.version })),
    selectedMatchItems,
    selectedSafetyItems,
    selectedProfileMarkerItems: profileMarkers.items,
    counts: { errors, warnings, info: items.filter((item) => item.level === "info").length },
    installMatchCounts: installMatch.counts,
    safetyCounts: safety.counts,
    profileMarkerCounts: profileMarkers.counts,
    items
  };
}

function copyTextArtifact(source, target, maxBytes = 2 * 1024 * 1024) {
  if (!fs.existsSync(source)) return null;
  const stat = fs.statSync(source);
  fs.mkdirSync(path.dirname(target), { recursive: true });
  if (stat.size <= maxBytes) {
    fs.copyFileSync(source, target);
  } else {
    const fd = fs.openSync(source, "r");
    try {
      const buffer = Buffer.alloc(maxBytes);
      fs.readSync(fd, buffer, 0, maxBytes, stat.size - maxBytes);
      fs.writeFileSync(target, `# Tail copy from ${source}; original bytes=${stat.size}\n\n${buffer.toString("utf8")}`, "utf8");
    } finally {
      fs.closeSync(fd);
    }
  }
  return fileMeta(target, { sourcePath: source, sourceBytes: stat.size, truncated: stat.size > maxBytes });
}

function copyRuntimeLogArtifacts(settings, folder, profile) {
  const copied = [];
  const candidates = [];
  if (profile) {
    const scriptsPath = bridgePaths(settings, profile).scriptsPath;
    if (fs.existsSync(scriptsPath)) {
      for (const entry of fs.readdirSync(scriptsPath, { withFileTypes: true })) {
        if (entry.isFile() && /\.log$/i.test(entry.name)) candidates.push(path.join(scriptsPath, entry.name));
      }
    }
  }
  if (fs.existsSync(settings.UE4SSModsPath)) {
    for (const mod of runtimeMods(settings.UE4SSModsPath)) {
      const scripts = path.join(settings.UE4SSModsPath, mod.name, "Scripts");
      if (!fs.existsSync(scripts)) continue;
      for (const entry of fs.readdirSync(scripts, { withFileTypes: true })) {
        if (entry.isFile() && /\.log$/i.test(entry.name)) candidates.push(path.join(scripts, entry.name));
      }
    }
  }
  const seen = new Set();
  for (const source of candidates) {
    const key = source.toLowerCase();
    if (seen.has(key)) continue;
    seen.add(key);
    const dest = path.join(folder, "per-mod-logs", safeFileStem(path.basename(path.dirname(path.dirname(source)))) + "_" + path.basename(source));
    const meta = copyTextArtifact(source, dest);
    if (meta) copied.push(meta);
  }
  return copied;
}

function readJsonArtifact(folder, fileName, fallback = null) {
  return readJsonIfExists(path.join(folder, fileName)) ?? fallback;
}

function resolveSessionFolder(settings, value = "") {
  const root = sessionRoot(settings);
  const raw = String(value || settings.CurrentSessionPath || "").trim();
  if (!raw) throw new Error("No gameplay session folder is selected.");
  const candidate = path.isAbsolute(raw) ? path.resolve(raw) : path.resolve(root, raw);
  assertInside(root, candidate);
  if (!fs.existsSync(candidate) || !fs.statSync(candidate).isDirectory()) throw new Error(`Gameplay session folder not found: ${candidate}`);
  if (!fs.existsSync(path.join(candidate, "session.json"))) throw new Error(`Gameplay session is missing session.json: ${candidate}`);
  return candidate;
}

function selectedSessionMarkerLines(logSummary, profile) {
  const prefix = String(profile?.prefix || "").toLowerCase();
  const runtime = String(profile?.runtimeModName || "").toLowerCase();
  const lines = [
    ...(logSummary?.recentBridgeLines || []),
    ...(logSummary?.recentErrors || [])
  ];
  return [...new Set(lines)]
    .filter((line) => {
      const lower = String(line || "").toLowerCase();
      return lower.includes(prefix) || lower.includes(runtime) || /error|warn|crash|fatal|exception/i.test(line);
    })
    .slice(-40);
}

function sessionProofClaim(review) {
  if (review.proofClaim) return review.proofClaim;
  if (review.result === "pass") return "The observed result matched the expected behavior recorded for this session.";
  if (review.result === "fail") return "This session proves the tested path did not meet the expected behavior.";
  if (review.result === "crash-unsafe") return "This session proves the tested path is unsafe or crash-prone in the tested conditions.";
  if (review.result === "inconclusive") return "This session does not prove the intended behavior; evidence was incomplete or ambiguous.";
  return "No proof claim yet. Finalize this summary after the in-game test and log review.";
}

function companionCaptureSummary(accessMode) {
  if (accessMode?.mode === "lan-mobile") return "Mobile/LAN mode was available; this slice records bridge status but does not copy separate phone-side captures.";
  return "No Companion/mobile capture was available for this desktop-only session.";
}

function gameplaySessionSummaryMarkdown(session, context, options = {}) {
  const review = session.review || sessionReviewInput({}, session.profile || {});
  const profile = session.profile || {};
  const manifest = session.manifest || manifestSummaryFromPath(profile.manifestPath || "");
  const sanitized = options.sanitized === true;
  const testPrep = context.testPrep || session.testPrep || {};
  const logSummary = context.logSummary || session.logSummary || {};
  const conflictReport = context.conflictReport || session.conflictReport || {};
  const crashDumps = context.crashDumps || session.crashDumps || [];
  const installedMods = context.installedMods || session.installedMods || [];
  const installedPaksSnapshot = context.installedPaks || session.installedPaks || [];
  const characterEditorEvidence = context.characterEditorEvidence || session.characterEditorEvidence || {};
  const markerLines = selectedSessionMarkerLines(logSummary, profile);
  const conflictCounts = conflictReport.counts || {};
  const result = resultLabel(review.result);
  const truthGate = testPrep.truthGate || {};
  const commandPlan = session.commandPlan || [];
  const commandDescriptors = testPrep.commandDescriptors || [];
  const commandLines = commandDescriptors.length
    ? commandDescriptors.map((item) => `${item.consoleLine}${item.accessTier ? ` [${item.accessTier}]` : ""}${item.requiresConfirmation ? " [desktop-confirm]" : ""}${item.serverRiskBlocked ? " [blocked]" : ""}`)
    : commandPlan;
  return [
    `# ${session.sessionId}`,
    "",
    `Result: ${result}`,
    `Status: ${result}`,
    `Confidence before test: ${review.confidenceBefore}`,
    `Confidence after test: ${review.confidenceAfter}`,
    `Decision: ${review.decision}`,
    "",
    "## What This Test Proves",
    "",
    sessionProofClaim(review),
    "",
    "## What This Test Does Not Prove",
    "",
    ...markdownBullets(review.proofLimitations, "- not recorded"),
    "",
    "## Session Identity",
    "",
    `Date: ${session.createdUtc}`,
    `Tester: ${review.tester}`,
    `Mod ID: ${manifest.id || "unknown"}`,
    `Mod or tool under test: ${manifest.displayName || profile.displayName || profile.runtimeModName || "unknown"}`,
    `Version: ${manifest.version || "unknown"}`,
    `Runtime profile: ${profile.displayName || "unknown"} (${profile.prefix || "unknown"})`,
    `Runtime mod folder: ${profile.runtimeModName || "unknown"}`,
    `Release channel: ${manifest.releaseChannel || "unknown"}`,
    `Goal: ${sessionText(review.goal)}`,
    `Request understood as: ${sessionText(review.requestUnderstood)}`,
    `Gameplay purpose: ${sessionText(review.gameplayPurpose)}`,
    "",
    "Assumptions to verify:",
    "",
    ...markdownBullets(review.assumptions),
    "",
    "## Environment",
    "",
    `Game version/build or test date: ${manifest.gameVersionTested || "not recorded"}`,
    `Mode: ${sessionText(review.mode)}`,
    `World/save: ${sessionText(review.world)}`,
    `Location: ${sessionText(review.location)}`,
    `Restarted before test: ${sessionText(review.restartedBeforeTest)}`,
    `Restart/no-restart reason: ${sessionText(review.restartReason || session.restartAction)}`,
    `Backup or rollback available: ${sessionText(review.backupAvailable)}`,
    `Steam Cloud state: ${sessionText(review.steamCloudState)}`,
    `Save/profile backup path: ${sessionText(review.saveBackupPath)}`,
    `Access mode: ${session.accessMode?.mode || "unknown"} - ${session.accessMode?.allowedSurface || ""}`,
    `Companion captures: ${companionCaptureSummary(session.accessMode)}`,
    "",
    "## Installed Mods Snapshot",
    "",
    ...markdownCode(installedMods.map((mod) => `${mod.name} | enabled=${mod.modsTxt === "1" || mod.enabledTxt === "1"} | version=${mod.version || "unknown"}`), "No runtime mods were found."),
    "",
    "Installed pak/IoStore files:",
    "",
    ...markdownCode(installedPaksSnapshot.map((pak) => `${pak.name} | family=${pak.family} | bytes=${pak.length}`), "No pak or IoStore files were found in ~mods."),
    "",
    "## Before-Test Truth Gate",
    "",
    `Verdict: ${truthGate.label || session.testPrepStatus || "not recorded"}`,
    truthGate.summary || "",
    "",
    ...((truthGate.categories || []).flatMap((category) => [
      `- ${category.status}: ${category.label} - ${category.message}`,
      ...((category.details || []).slice(0, 4).map((detail) => `  - ${detail}`))
    ])),
    "",
    "## Expected Result",
    "",
    sessionText(review.expectedBehavior),
    "",
    "Evidence that should prove it:",
    "",
    ...markdownBullets(review.expectedEvidence),
    "",
    "## Observed Result",
    "",
    sessionText(review.observedBehavior),
    "",
    "Important counts, values, or log markers:",
    "",
    ...markdownCode(review.importantMarkers.length ? review.importantMarkers : markerLines, "No important markers recorded yet."),
    "",
    "Unexpected warnings/errors/crashes:",
    "",
    ...markdownCode(review.unexpectedWarnings.length ? review.unexpectedWarnings : (logSummary.recentErrors || []), "No unexpected warnings/errors/crashes recorded."),
    "",
    `Newest crash dump/log timestamp checked: ${crashDumps[0]?.lastWriteTime || crashDumps[0]?.mtime || "none recorded"}`,
    `Crash dump metadata records: ${crashDumps.length}`,
    "",
    "## Character Editor Agent Evidence",
    "",
    ...characterEditorEvidenceMarkdown(characterEditorEvidence, sanitized),
    "",
    "## Command And Handoff Coverage",
    "",
    profileUsesDashboardBridge(profile) ? "Bridge command ladder:" : "Console command ladder:",
    "",
    ...markdownCode(commandLines, "No command ladder recorded."),
    "",
    `Queued first marker: ${session.queued ? session.queued.consoleLine : "no"}`,
    `Queue issue: ${session.queueError || "none"}`,
    `Command note: ${session.commandError || "none"}`,
    `Pending command cleared: ${testPrep.bridge?.pending ? "no" : "yes/none"}`,
    `Ack status/result: ${testPrep.bridge?.ack?.status || "none"}`,
    "",
    "Expected log proof:",
    "",
    ...markdownBullets(testPrep.expectedLogMarkers || []),
    "",
    "## Evidence Files",
    "",
    `Raw/local session folder: ${sanitized ? "retained in ignored Workbench session area" : session.path}`,
    `Sanitized mod summary: ${sanitized ? "this file" : session.mirroredSummaryPath || "not mirrored"}`,
    `Copied artifacts: ${(session.copied || []).length}`,
    `Normalized log lines: ${logSummary.totalLines ?? 0}`,
    `Errors/warnings/crashes: ${logSummary.errorsWarningsCrashes ?? 0}`,
    `Runtime stale comparisons: ${session.runtimeInstallMatchCounts?.stale ?? 0}`,
    `Runtime install warnings: ${session.runtimeInstallMatchCounts?.warnings ?? 0}`,
    `Profile marker errors/warnings: ${session.profileMarkerCounts?.errors ?? 0}/${session.profileMarkerCounts?.warnings ?? 0}`,
    `Conflict blockers/cautions/info: ${conflictCounts.errors ?? 0}/${conflictCounts.warnings ?? 0}/${conflictCounts.info ?? 0}`,
    `Asset confidence promotion requested: ${review.promoteAssetConfidence ? "yes" : "no"}`,
    `Asset confidence promotions applied: ${session.assetConfidencePromotions?.counts?.applied ?? 0}`,
    "",
    "Asset targets named for confidence tracking:",
    "",
    ...markdownBullets(review.assetTargets),
    "",
    "## Known Risks",
    "",
    ...markdownBullets(review.knownRisks),
    "",
    "## Notes For Next Session",
    "",
    `Next action: ${sessionText(review.nextAction)}`,
    "",
    "Questions still open:",
    "",
    ...markdownBullets(review.openQuestions),
    "",
    "## Next Review Prompt",
    "",
    `Analyze this gameplay test session. Decide whether the result supports '${review.confidenceAfter}' confidence, whether the Release Gate evidence is sufficient, and whether the mod should continue, be revised and retested, retired, or promoted. Focus on the command ladder, before-test truth gate, runtime install match report, normalized UE4SS log, per-mod logs, safety report, profile marker check, conflict report, and crash dump metadata.`
  ].filter((line) => line !== undefined && line !== null).join("\n").replace(/\n{3,}/g, "\n\n");
}

function loadGameplaySessionContext(folder, session) {
  return {
    bridgeStatus: readJsonArtifact(folder, "bridge-status.json", {}),
    testPrep: readJsonArtifact(folder, "test-prep.json", session.testPrep || {}),
    runtimeInstallMatch: readJsonArtifact(folder, "runtime-install-match.json", {}),
    safety: readJsonArtifact(folder, "runtime-safety.json", {}),
    profileMarkers: readJsonArtifact(folder, "profile-marker-check.json", {}),
    crashDumps: readJsonArtifact(folder, "crash-dumps.json", session.crashDumps || []),
    installedMods: readJsonArtifact(folder, "installed-mods.json", session.installedMods || []),
    installedPaks: readJsonArtifact(folder, "installed-paks.json", session.installedPaks || []),
    logSummary: readJsonArtifact(folder, "log-summary.json", session.logSummary || {}),
    conflictReport: readJsonArtifact(folder, "conflict-report.json", session.conflictReport || {}),
    characterEditorEvidence: readJsonArtifact(folder, "character-editor-evidence.json", session.characterEditorEvidence || {})
  };
}

function mirrorSummaryToModSessions(profile, session, summary) {
  const modRoot = manifestRootForProfile(profile);
  if (!modRoot || !isInsideOrSame(path.join(projectDir, "mods"), modRoot)) return "";
  const folder = path.join(modRoot, "sessions", session.sessionId);
  assertInside(modRoot, folder);
  fs.mkdirSync(folder, { recursive: true });
  const target = path.join(folder, "summary.md");
  fs.writeFileSync(target, summary, "utf8");
  return target;
}

function writeGameplaySessionSummary(folder, session, context, options = {}) {
  const summary = gameplaySessionSummaryMarkdown(session, context);
  const localPath = path.join(folder, "summary.md");
  fs.writeFileSync(localPath, summary, "utf8");
  let mirroredSummaryPath = session.mirroredSummaryPath || "";
  if (options.mirrorToModSessions) {
    mirroredSummaryPath = mirrorSummaryToModSessions(session.profile || {}, session, gameplaySessionSummaryMarkdown(session, context, { sanitized: true }));
    if (mirroredSummaryPath) {
      session.mirroredSummaryPath = mirroredSummaryPath;
      fs.writeFileSync(path.join(folder, "summary.md"), gameplaySessionSummaryMarkdown(session, context), "utf8");
    }
  }
  return { localPath, mirroredSummaryPath };
}

function gameplayBridgeCommandPlan(settings, profile, sessionId, requestedCommand = "") {
  const sessionLabel = safeFileStem(sessionId.replace(/_gameplay$/i, ""), "gameplay_session").slice(0, 72);
  const commands = profileUsesDashboardBridge(profile)
    ? [
      `${profile.prefix} session ${sessionLabel}`,
      `${profile.prefix} ping`,
      `${profile.prefix} cockpit`
    ]
    : [
      `${profile.prefix} status`,
      profile.safeCommands.has("report") ? `${profile.prefix} report` : ""
    ].filter(Boolean);
  let commandError = "";
  if (requestedCommand) {
    try {
      commands.push(normalizeBridgeCommand(settings, requestedCommand).consoleLine);
    } catch (error) {
      commandError = error.message;
    }
  }
  if (profileUsesDashboardBridge(profile)) commands.push(`${profile.prefix} handoff`);
  return { commands: [...new Set(commands)], commandError };
}

function createGameplayTestSession(settings, body = {}) {
  const profile = bridgeProfileForCommand(settings, body.command || "");
  const root = sessionRoot(settings);
  fs.mkdirSync(root, { recursive: true });
  const stamp = new Date().toISOString().slice(0, 19).replace(/[-:]/g, "").replace("T", "-");
  const sessionId = `${stamp}_${safeFileStem(profile.id, "ue4ss")}_gameplay`;
  const folder = path.join(root, sessionId);
  assertInside(root, folder);
  fs.mkdirSync(folder, { recursive: true });
  const manifest = manifestSummaryFromPath(profile.manifestPath || "");
  const review = sessionReviewInput(body, profile);

  const planned = gameplayBridgeCommandPlan(settings, profile, sessionId, body.command || "");
  const commandPlan = planned.commands;
  let queued = null;
  let queueError = "";
  if (!profileUsesDashboardBridge(profile)) {
    queueError = "Console-only profile; run the command ladder manually in the UE4SS console.";
  } else if (body.queueFirst !== false) {
    try {
      queued = queueConsoleBridgeCommand(settings, commandPlan[0]).queued || null;
    } catch (error) {
      queueError = error.message;
    }
  }

  const liveLog = path.join(settings.UE4SSPath, "UE4SS.log");
  const copied = [];
  const liveCopy = copyTextArtifact(liveLog, path.join(folder, "UE4SS.live.log"), 8 * 1024 * 1024);
  if (liveCopy) copied.push(liveCopy);
  const projectCopy = copyTextArtifact(settings.LastLogCopyPath, path.join(folder, "UE4SS.project-copy.log"), 8 * 1024 * 1024);
  if (projectCopy) copied.push(projectCopy);
  copied.push(...copyRuntimeLogArtifacts(settings, folder, profile));

  const primaryLog = liveCopy ? path.join(folder, "UE4SS.live.log") : projectCopy ? path.join(folder, "UE4SS.project-copy.log") : "";
  const logLines = primaryLog ? normalizeUe4ssLogText(fs.readFileSync(primaryLog, "utf8")) : [];
  fs.writeFileSync(path.join(folder, "UE4SS.normalized.log"), `${logLines.join("\n")}\n`, "utf8");
  const logSummary = summarizeUe4ssLogLines(logLines, [profile]);
  const bridgeStatus = consoleBridgeStatus(settings, profile);
  const runtimeInstallMatch = runtimeInstallMatchReport(settings);
  const safety = runtimeSafetyReport(settings);
  const profileMarkers = profileOwnedMarkerReport(settings, { profile: profile.id });
  const testPrep = gameplayTestPrepReport(settings, body);
  const crashDumps = newestCrashDumps(settings);
  const installed = runtimeMods(settings.UE4SSModsPath);
  const installedPakFiles = installedPaks(settings.PaksModsPath);
  const manifestRoot = manifestRootForProfile(profile);
  const conflictReport = manifestRoot ? workspaceConflictReport(manifestRoot, settings) : { ok: true, ready: true, counts: { errors: 0, warnings: 0, info: 0, total: 0 }, conflicts: [] };
  const characterEditorEvidence = characterEditorEvidenceReport(settings);
  const session = {
    ok: true,
    sessionId,
    path: folder,
    createdUtc: new Date().toISOString(),
    action: "gameplay-test",
    accessMode: mobileInfo(false),
    profile: {
      id: profile.id,
      prefix: profile.prefix,
      displayName: profile.displayName,
      runtimeModName: profile.runtimeModName,
      dashboardBridgeEnabled: profileUsesDashboardBridge(profile),
      manifestPath: profile.manifestPath || "",
      releaseChannel: profile.releaseChannel || "",
      confidence: profile.confidence || manifest.confidence || ""
    },
    manifest,
    review,
    queued,
    queueError,
    commandError: planned.commandError,
    copied,
    commandPlan,
    logSummary,
    crashDumps,
    testPrepStatus: testPrep.status,
    testPrepCounts: testPrep.counts,
    restartAction: testPrep.restart?.action || "",
    runtimeInstallMatchCounts: runtimeInstallMatch.counts,
    safetyCounts: safety.counts,
    profileMarkerCounts: profileMarkers.counts,
    installedMods: installed,
    installedPaks: installedPakFiles,
    characterEditorEvidence: characterEditorEvidenceSessionSummary(characterEditorEvidence),
    conflictCounts: conflictReport.counts,
    conflictReport,
    testPrep
  };
  writeJsonArtifact(folder, "session.json", session);
  writeJsonArtifact(folder, "bridge-status.json", bridgeStatus);
  writeJsonArtifact(folder, "test-prep.json", testPrep);
  writeJsonArtifact(folder, "runtime-install-match.json", runtimeInstallMatch);
  writeJsonArtifact(folder, "runtime-safety.json", safety);
  writeJsonArtifact(folder, "profile-marker-check.json", profileMarkers);
  writeJsonArtifact(folder, "crash-dumps.json", crashDumps);
  writeJsonArtifact(folder, "installed-mods.json", installed);
  writeJsonArtifact(folder, "installed-paks.json", installedPakFiles);
  writeJsonArtifact(folder, "log-summary.json", logSummary);
  writeJsonArtifact(folder, "conflict-report.json", conflictReport);
  writeJsonArtifact(folder, "character-editor-evidence.json", characterEditorEvidence);
  fs.writeFileSync(path.join(folder, "bridge-commands.txt"), `${commandPlan.join("\n")}\n`, "utf8");
  const context = loadGameplaySessionContext(folder, session);
  const written = writeGameplaySessionSummary(folder, session, context, { mirrorToModSessions: false });
  writeJsonArtifact(folder, "session.json", session);
  saveSettings({ ...settings, CurrentSessionPath: folder });
  settings.CurrentSessionPath = folder;
  writeStatus(`Created gameplay test session snapshot: ${folder}`);
  session.summaryPath = written.localPath;
  return session;
}

function finalizeGameplayTestSession(settings, body = {}) {
  const folder = resolveSessionFolder(settings, body.path || body.sessionPath || body.folder || "");
  const session = readJsonArtifact(folder, "session.json", null);
  if (!session || session.action !== "gameplay-test") throw new Error(`Not a gameplay test session: ${folder}`);
  const profile = session.profile || {};
  const existingReview = session.review || {};
  const profileForReview = { ...profile, confidence: profile.confidence || session.manifest?.confidence || existingReview.confidenceBefore || "" };
  const reviewBody = { ...existingReview, ...body };
  const mergedReview = sessionReviewInput(reviewBody, profileForReview);
  session.review = mergedReview;
  session.finalizedUtc = new Date().toISOString();
  const context = loadGameplaySessionContext(folder, session);
  const written = writeGameplaySessionSummary(folder, session, context, { mirrorToModSessions: mergedReview.mirrorToModSessions });
  session.summaryPath = written.localPath;
  session.mirroredSummaryPath = written.mirroredSummaryPath || session.mirroredSummaryPath || "";
  let assetConfidencePromotions = session.assetConfidencePromotions || null;
  if (mergedReview.promoteAssetConfidence) {
    try {
      assetConfidencePromotions = applyAssetSessionSuggestions(settings, {
        path: session.mirroredSummaryPath || written.localPath,
        confidence: mergedReview.confidenceAfter,
        assetTargets: mergedReview.assetTargets,
        source: "gameplay-session-finalize"
      });
      session.assetConfidencePromotions = {
        ok: true,
        targetConfidence: assetConfidencePromotions.targetConfidence,
        sessionPath: assetConfidencePromotions.sessionPath,
        manifestPath: assetConfidencePromotions.manifestPath,
        counts: assetConfidencePromotions.counts,
        applied: assetConfidencePromotions.applied
      };
      writeJsonArtifact(folder, "asset-confidence-promotions.json", session.assetConfidencePromotions);
    } catch (error) {
      assetConfidencePromotions = { ok: false, error: error.message, counts: { suggestions: 0, applied: 0, skipped: 0 } };
      session.assetConfidencePromotions = assetConfidencePromotions;
      writeJsonArtifact(folder, "asset-confidence-promotions.json", session.assetConfidencePromotions);
    }
    const refreshedWritten = writeGameplaySessionSummary(folder, session, context, { mirrorToModSessions: mergedReview.mirrorToModSessions });
    session.summaryPath = refreshedWritten.localPath;
    session.mirroredSummaryPath = refreshedWritten.mirroredSummaryPath || session.mirroredSummaryPath || "";
  }
  writeJsonArtifact(folder, "session.json", session);
  writeStatus(`Finalized gameplay test session summary: ${written.localPath}${session.mirroredSummaryPath ? `; mirrored=${session.mirroredSummaryPath}` : ""}`);
  return {
    ...session,
    summaryPath: written.localPath,
    mirroredSummaryPath: session.mirroredSummaryPath || "",
    assetConfidencePromotions,
    summaryText: fs.readFileSync(written.localPath, "utf8")
  };
}

function markdownScalarField(text, label) {
  const pattern = new RegExp(`^\\s*(?:[-*]\\s*)?${escapeRegExp(label)}:\\s*(.*)$`, "im");
  const match = String(text || "").match(pattern);
  return match ? match[1].trim() : "";
}

function markdownSectionText(text, heading, fallback = "") {
  const pattern = new RegExp(`^##\\s+${escapeRegExp(heading)}\\s*\\r?\\n([\\s\\S]*?)(?=\\r?\\n##\\s+|$)`, "im");
  const match = String(text || "").match(pattern);
  if (!match) return fallback;
  return match[1]
    .split(/\r?\n/)
    .map((line) => line.replace(/^[-*]\s+/, "").trim())
    .filter((line) => line && line !== "```text" && line !== "```")
    .join("\n")
    .trim() || fallback;
}

function sessionSummaryParsedFields(text) {
  const result = markdownScalarField(text, "Result") || markdownScalarField(text, "Status") || "summary";
  const proofClaim = markdownSectionText(text, "What This Test Proves", "");
  return {
    result,
    action: /install-session/i.test(result) ? "install" : (/pass|fail|inconclusive|crash|pending/i.test(result) ? "gameplay-test" : "summary"),
    modId: markdownScalarField(text, "Mod ID"),
    modDisplayName: markdownScalarField(text, "Mod or tool under test") || markdownScalarField(text, "Mod"),
    version: markdownScalarField(text, "Version"),
    releaseChannel: markdownScalarField(text, "Release channel"),
    confidenceBefore: markdownScalarField(text, "Confidence before test"),
    confidenceAfter: markdownScalarField(text, "Confidence after test"),
    decision: markdownScalarField(text, "Decision"),
    createdUtc: markdownScalarField(text, "Date") || markdownScalarField(text, "Created UTC"),
    goal: markdownScalarField(text, "Goal"),
    proofClaim,
    proofLimitations: markdownSectionText(text, "What This Test Does Not Prove", ""),
    expectedBehavior: markdownSectionText(text, "Expected Result", ""),
    observedBehavior: markdownSectionText(text, "Observed Result", ""),
    nextAction: markdownScalarField(text, "Next action")
  };
}

function sessionHistoryModIdentity(inputPath = "") {
  const raw = String(inputPath || "").trim();
  if (!raw) return null;
  const candidate = path.isAbsolute(raw) ? path.resolve(raw) : path.resolve(projectDir, raw);
  if (!isInsideOrSame(projectDir, candidate)) return null;
  const manifestPath = nearestManifestPathFrom(candidate);
  if (!manifestPath) return null;
  const manifest = readJsonIfExists(manifestPath) || {};
  const modRoot = path.basename(path.dirname(manifestPath)).toLowerCase() === "manifest" ? path.dirname(path.dirname(manifestPath)) : path.dirname(manifestPath);
  return {
    id: manifest.id || "",
    displayName: manifest.displayName || "",
    version: manifest.version || "",
    modRoot,
    modRootRel: relFromProject(modRoot),
    folder: path.basename(modRoot),
    manifestPath
  };
}

function sessionHistoryRecordFromSummary(settings, summaryPath, options = {}) {
  if (!summaryPath || !fs.existsSync(summaryPath)) return null;
  const folder = path.dirname(summaryPath);
  const stat = fs.statSync(summaryPath);
  const session = readJsonArtifact(folder, "session.json", null);
  const text = readTextIfExists(summaryPath, 512 * 1024);
  const parsed = sessionSummaryParsedFields(text);
  const optionManifest = options.modRoot ? (readPackageManifest(options.modRoot).manifest || {}) : {};
  const profile = session?.profile || {};
  const manifest = session?.manifest || session?.mod || optionManifest || {};
  const review = session?.review || {};
  const modRoot = options.modRoot || manifestRootForProfile(profile) || "";
  const action = session?.action || parsed.action || "summary";
  const result = review.result || parsed.result || (action === "install" ? "install-session" : "pending");
  const sessionId = session?.sessionId || path.basename(folder);
  const localSession = Boolean(session && isInsideOrSame(sessionRoot(settings), folder));
  const canReopen = Boolean(localSession && action === "gameplay-test");
  const proofClaim = (review.proofClaim || session) ? sessionProofClaim(review) : (parsed.proofClaim || sessionProofClaim(review));
  return {
    sessionId,
    source: options.source || (localSession ? "workbench-local" : "mod-summary"),
    sources: [options.source || (localSession ? "workbench-local" : "mod-summary")],
    action,
    result,
    createdUtc: session?.createdUtc || parsed.createdUtc || stat.birthtime.toISOString(),
    finalizedUtc: session?.finalizedUtc || "",
    modifiedUtc: stat.mtime.toISOString(),
    modId: manifest.id || parsed.modId || "",
    modDisplayName: manifest.displayName || parsed.modDisplayName || profile.displayName || "",
    version: manifest.version || parsed.version || "",
    releaseChannel: manifest.releaseChannel || parsed.releaseChannel || profile.releaseChannel || "",
    confidenceBefore: review.confidenceBefore || parsed.confidenceBefore || "",
    confidenceAfter: review.confidenceAfter || parsed.confidenceAfter || "",
    decision: review.decision || parsed.decision || "",
    goal: review.goal || parsed.goal || "",
    proofClaim,
    proofLimitations: splitSessionLines(review.proofLimitations).join("\n") || parsed.proofLimitations || "",
    observedBehavior: review.observedBehavior || parsed.observedBehavior || "",
    expectedBehavior: review.expectedBehavior || parsed.expectedBehavior || "",
    nextAction: review.nextAction || parsed.nextAction || "",
    profileId: profile.id || "",
    profilePrefix: profile.prefix || "",
    modRoot: modRoot ? relFromProject(modRoot) : (options.modRoot ? relFromProject(options.modRoot) : ""),
    path: folder,
    relativePath: relFromProject(folder),
    summaryPath,
    relativeSummaryPath: relFromProject(summaryPath),
    sessionJsonPath: session ? path.join(folder, "session.json") : "",
    mirroredSummaryPath: session?.mirroredSummaryPath || (options.source === "mod-summary" ? summaryPath : ""),
    copiedCount: (session?.copied || []).length,
    canReopen,
    localSession,
    summarySizeBytes: stat.size
  };
}

function mergeSessionHistoryRecord(records, incoming) {
  if (!incoming) return;
  const key = incoming.sessionId.toLowerCase();
  const existing = records.get(key);
  if (!existing) {
    records.set(key, incoming);
    return;
  }
  existing.sources = [...new Set([...(existing.sources || [existing.source]), ...(incoming.sources || [incoming.source])])];
  if (incoming.source === "mod-summary") existing.mirroredSummaryPath = incoming.summaryPath;
  if (!existing.modId && incoming.modId) existing.modId = incoming.modId;
  if (!existing.modDisplayName && incoming.modDisplayName) existing.modDisplayName = incoming.modDisplayName;
  if (!existing.modRoot && incoming.modRoot) existing.modRoot = incoming.modRoot;
  if (!existing.canReopen && incoming.canReopen) {
    for (const [keyName, value] of Object.entries(incoming)) existing[keyName] = value;
  }
}

function sessionHistoryRecords(settings, options = {}) {
  const records = new Map();
  const localRoot = sessionRoot(settings);
  if (fs.existsSync(localRoot)) {
    for (const entry of fs.readdirSync(localRoot, { withFileTypes: true })) {
      if (!entry.isDirectory()) continue;
      const summaryPath = path.join(localRoot, entry.name, "summary.md");
      if (fs.existsSync(summaryPath)) mergeSessionHistoryRecord(records, sessionHistoryRecordFromSummary(settings, summaryPath, { source: "workbench-local" }));
    }
  }

  const modsRoot = path.join(projectDir, "mods");
  if (fs.existsSync(modsRoot)) {
    for (const modEntry of fs.readdirSync(modsRoot, { withFileTypes: true })) {
      if (!modEntry.isDirectory() || modEntry.name.startsWith("_")) continue;
      const modRoot = path.join(modsRoot, modEntry.name);
      const sessionsFolder = path.join(modRoot, "sessions");
      if (!fs.existsSync(sessionsFolder)) continue;
      for (const sessionEntry of fs.readdirSync(sessionsFolder, { withFileTypes: true })) {
        if (!sessionEntry.isDirectory()) continue;
        const summaryPath = path.join(sessionsFolder, sessionEntry.name, "summary.md");
        if (fs.existsSync(summaryPath)) mergeSessionHistoryRecord(records, sessionHistoryRecordFromSummary(settings, summaryPath, { source: "mod-summary", modRoot }));
      }
    }
  }

  const selected = sessionHistoryModIdentity(options.modPath || "");
  const scope = String(options.scope || "selected").toLowerCase();
  const kind = String(options.kind || "all").toLowerCase();
  const query = String(options.query || "").trim().toLowerCase();
  const selectedKeys = selected ? [selected.id, selected.displayName, selected.folder, selected.modRootRel].filter(Boolean).map((item) => item.toLowerCase()) : [];
  const matchesSelected = (record) => {
    if (!selected) return true;
    const haystack = [record.modId, record.modDisplayName, record.modRoot, record.relativeSummaryPath, record.summaryPath].filter(Boolean).join("\n").toLowerCase();
    return selectedKeys.some((key) => haystack.includes(key));
  };
  const matchesQuery = (record) => {
    if (!query) return true;
    const haystack = [
      record.sessionId,
      record.modId,
      record.modDisplayName,
      record.version,
      record.result,
      record.decision,
      record.goal,
      record.proofClaim,
      record.observedBehavior,
      record.nextAction,
      record.relativeSummaryPath
    ].filter(Boolean).join("\n").toLowerCase();
    return haystack.includes(query);
  };
  const matchesKind = (record) => {
    if (kind === "gameplay") return record.action === "gameplay-test";
    if (kind === "install") return record.action === "install";
    if (kind === "reopenable") return record.canReopen;
    return true;
  };
  const filtered = [...records.values()]
    .filter((record) => (scope === "all" || matchesSelected(record)) && matchesKind(record) && matchesQuery(record))
    .sort((a, b) => String(b.modifiedUtc || b.createdUtc).localeCompare(String(a.modifiedUtc || a.createdUtc)));
  const limit = Math.min(Math.max(Number(options.limit || 80) || 80, 1), 250);
  return {
    ok: true,
    selectedMod: selected,
    scope,
    kind,
    query,
    counts: {
      total: records.size,
      shown: Math.min(filtered.length, limit),
      matching: filtered.length,
      reopenable: filtered.filter((record) => record.canReopen).length,
      local: filtered.filter((record) => record.localSession).length,
      modSummaries: filtered.filter((record) => (record.sources || []).includes("mod-summary")).length
    },
    records: filtered.slice(0, limit)
  };
}

function resolveSessionHistorySummaryPath(settings, inputPath = "") {
  const raw = String(inputPath || "").trim();
  if (!raw) throw new Error("No session summary path was selected.");
  const candidate = path.isAbsolute(raw) ? path.resolve(raw) : path.resolve(projectDir, raw);
  const allowedRoots = [sessionRoot(settings), path.join(projectDir, "mods")];
  if (!allowedRoots.some((root) => isInsideOrSame(root, candidate))) {
    throw new Error(`Refusing session history path outside Workbench session/mod evidence roots: ${candidate}`);
  }
  let summaryPath = candidate;
  if (fs.existsSync(candidate) && fs.statSync(candidate).isDirectory()) summaryPath = path.join(candidate, "summary.md");
  if (path.basename(summaryPath).toLowerCase() === "session.json") summaryPath = path.join(path.dirname(summaryPath), "summary.md");
  if (path.basename(summaryPath).toLowerCase() !== "summary.md") throw new Error("Session history can only open summary.md or its containing session folder.");
  if (!fs.existsSync(summaryPath)) throw new Error(`Session summary not found: ${summaryPath}`);
  return summaryPath;
}

function openSessionHistoryRecord(settings, body = {}) {
  const requestedSummaryPath = resolveSessionHistorySummaryPath(settings, body.path || body.summaryPath || body.folder || "");
  let summaryPath = requestedSummaryPath;
  let folder = path.dirname(summaryPath);
  let session = readJsonArtifact(folder, "session.json", null);
  if (!session) {
    const mirroredId = path.basename(folder);
    const localFolder = path.join(sessionRoot(settings), mirroredId);
    if (fs.existsSync(path.join(localFolder, "session.json")) && fs.existsSync(path.join(localFolder, "summary.md"))) {
      folder = localFolder;
      summaryPath = path.join(localFolder, "summary.md");
      session = readJsonArtifact(folder, "session.json", null);
    }
  }
  const record = sessionHistoryRecordFromSummary(settings, summaryPath, { source: isInsideOrSame(sessionRoot(settings), summaryPath) ? "workbench-local" : "mod-summary" });
  const summaryText = readTextIfExists(summaryPath, 1024 * 1024);
  const canReopen = Boolean(session && session.action === "gameplay-test" && isInsideOrSame(sessionRoot(settings), folder));
  const shouldReopen = body.reopen !== false && canReopen;
  if (shouldReopen) {
    saveSettings({ ...settings, CurrentSessionPath: folder });
    settings.CurrentSessionPath = folder;
  }
  if (session) {
    session.path = folder;
    session.summaryPath = summaryPath;
    session.summaryText = summaryText;
  }
  return {
    ok: true,
    opened: shouldReopen,
    canReopen,
    readOnly: !canReopen,
    record,
    session,
    summaryPath,
    requestedSummaryPath,
    summaryText
  };
}

function bridgeSmokeTest(settings, body = {}) {
  const profile = body.profile ? bridgeProfileByKey(body.profile, { strict: true }) : bridgeProfileForCommand(settings, body.command || "");
  const checks = [];
  const add = (level, message, extra = {}) => checks.push({ level, message, ...extra });
  const status = consoleBridgeStatus(settings, profile);
  const queueRequested = body.queue !== false;
  add(status.installed ? "ok" : "warning", status.installed ? `${profile.runtimeModName} is installed.` : `${profile.runtimeModName} is not installed.`, { path: status.scriptsPath });
  add(status.scriptsFolderExists ? "ok" : (queueRequested ? "error" : "warning"), status.scriptsFolderExists ? "Scripts folder is present." : "Scripts folder is missing.", { path: status.scriptsPath });
  add(status.pending ? (queueRequested ? "error" : "warning") : "ok", status.pending ? "A command is already pending; smoke test did not queue a new ping." : "No pending command was present.");
  if (status.ack) add("info", `Last acknowledgement: ${status.ack.status || "unknown"} ${status.ack.command || ""}`.trim());
  let queued = null;
  let queueError = "";
  if (!status.pending && queueRequested) {
    try {
      const result = queueConsoleBridgeCommand(settings, `${profile.prefix} ping`);
      queued = result.queued;
      add("ok", `Queued ping smoke command: ${queued.consoleLine}; waiting for game acknowledgement.`, { id: queued.id, status: "queued-pending-ack" });
    } catch (error) {
      queueError = error.message;
      add("error", `Could not queue ping smoke command: ${error.message}`);
    }
  }
  const passed = checks.every((check) => check.level !== "error");
  return {
    ok: true,
    passed,
    checkedUtc: new Date().toISOString(),
    profile: profile.id,
    displayName: profile.displayName,
    queued,
    queueError,
    checks,
    bridge: consoleBridgeStatus(settings, profile)
  };
}

function ue4ssLogHelperSnippet() {
  return [
    "-- Windrose UE4SS test-log helper scaffold",
    "-- Replace MOD_NAME, MOD_VERSION, PREFIX, MAGIC, and ACK_MAGIC for the mod.",
    "local MOD_NAME = \"WR_YourRuntimeMod\"",
    "local MOD_VERSION = \"v001-lab\"",
    "local PREFIX = \"yourmod\"",
    "local MAGIC = \"YOURMOD-DASHBOARD-COMMAND v1\"",
    "local ACK_MAGIC = \"YOURMOD-DASHBOARD-ACK v1\"",
    "",
    "local function script_file(name)",
    "    return debug.getinfo(1, \"S\").source:gsub(\"^@\", \"\"):gsub(\"main%.lua$\", name)",
    "end",
    "",
    "local LOG_PATH = script_file(MOD_NAME .. \".log\")",
    "local COMMAND_PATH = script_file(\"dashboard-command.txt\")",
    "local ACK_PATH = script_file(\"dashboard-command-ack.txt\")",
    "",
    "local function append_file(path, text)",
    "    local file = io.open(path, \"a\")",
    "    if file then file:write(text .. \"\\n\"); file:close() end",
    "end",
    "",
    "local function log(line)",
    "    local text = \"[\" .. MOD_NAME .. \"] \" .. tostring(line)",
    "    print(text)",
    "    append_file(LOG_PATH, os.date(\"!%Y-%m-%dT%H:%M:%SZ \") .. text)",
    "end",
    "",
    "local function mark(name, fields)",
    "    local parts = { tostring(name) }",
    "    for key, value in pairs(fields or {}) do",
    "        parts[#parts + 1] = tostring(key) .. \"=\" .. tostring(value)",
    "    end",
    "    log(table.concat(parts, \" \"))",
    "end",
    "",
    "local function guarded(label, fn)",
    "    local ok, result = pcall(fn)",
    "    if ok then mark(label .. \" end\", { status = \"ok\" }); return result end",
    "    mark(label .. \" error\", { message = tostring(result) })",
    "    return nil",
    "end",
    "",
    "-- Use a tiny allowlist and mirror these commands in mod.json bridgeCommandAccess.",
    "-- Tiers: read-only, scout, mutating-lab, server-risk. Mobile/LAN must not run mutating-lab or server-risk commands.",
    "local handlers = {",
    "    ping = function(args, id) return \"pong \" .. MOD_VERSION end,",
    "    cockpit = function(args, id) mark(\"console-cockpit\", { version = MOD_VERSION }); return \"cockpit written\" end,",
    "    handoff = function(args, id) mark(\"console-handoff\", { version = MOD_VERSION }); return \"handoff marker written\" end,",
    "    session = function(args, id) mark(\"test-session\", { label = args or \"\" }); return \"session marked\" end,",
    "    mark = function(args, id) mark(\"test-mark\", { label = args or \"\" }); return \"mark written\" end",
    "}",
    "",
    "local function read_all(path)",
    "    local file = io.open(path, \"r\")",
    "    if not file then return nil end",
    "    local text = file:read(\"*a\")",
    "    file:close()",
    "    return text",
    "end",
    "",
    "local function parse_kv(text)",
    "    local data = {}",
    "    for line in tostring(text or \"\"):gmatch(\"[^\\r\\n]+\") do",
    "        local key, value = line:match(\"^([A-Za-z0-9_]+)=(.*)$\")",
    "        if key then data[key] = value end",
    "    end",
    "    return data",
    "end",
    "",
    "local function write_ack(id, command, status, message)",
    "    local body = table.concat({",
    "        ACK_MAGIC,",
    "        \"id=\" .. tostring(id or \"\"),",
    "        \"created_utc=\" .. os.date(\"!%Y-%m-%dT%H:%M:%SZ\"),",
    "        \"command=\" .. tostring(command or \"\"),",
    "        \"status=\" .. tostring(status or \"ok\"),",
    "        \"message=\" .. tostring(message or \"\"),",
    "        \"\"",
    "    }, \"\\n\")",
    "    local file = io.open(ACK_PATH, \"w\")",
    "    if file then file:write(body); file:close() end",
    "end",
    "",
    "local function poll_dashboard_bridge()",
    "    local text = read_all(COMMAND_PATH)",
    "    if not text or text == \"\" then return end",
    "    if not text:find(MAGIC, 1, true) then return end",
    "    local data = parse_kv(text)",
    "    local command = tostring(data.command or \"\"):lower()",
    "    local handler = handlers[command]",
    "    mark(\"dashboard-bridge command-received\", { id = data.id or \"\", command = command, access_tier = data.access_tier or \"\" })",
    "    local result = handler and guarded(\"command-\" .. command, function() return handler(data.args or \"\", data.id or \"\") end) or \"unknown command\"",
    "    write_ack(data.id or \"\", command, handler and \"ok\" or \"error\", result)",
    "    os.remove(COMMAND_PATH)",
    "end",
    "",
    "log(MOD_VERSION .. \" loaded\")",
    "mark(\"console-interface registered\", { command = PREFIX })",
    "mark(\"dashboard-bridge watching\", { command_file = COMMAND_PATH })",
    "-- Call poll_dashboard_bridge() from a safe interval/tick path with a clear stop condition.",
    "-- Do not bind the Steam screenshot key; keep it reserved for screenshots."
  ].join("\n");
}

async function handleMobileApi(req, res, url) {
  const settings = readSettings();
  if (req.method === "GET" && url.pathname === "/api/mobile/info") {
    return json(res, 200, mobileInfo(isLocalRequest(req)));
  }
  let body = {};
  if (req.method === "POST") {
    if (!isLocalRequest(req) && lanAccessEnabled() && !requireMobileAuth(req, res, url, {})) return;
    body = await readBody(req, MOBILE_JSON_BODY_LIMIT_BYTES);
  } else if (!requireMobileAuth(req, res, url, body)) {
    return;
  }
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

function characterEditorAgentRoot(settings) {
  const root = String(settings.CharacterEditorAgentRoot || "").trim()
    || path.join(os.homedir(), "OneDrive", "Documents", "Agent edit");
  return path.resolve(root);
}

function characterEditorExportsRoot(settings) {
  const root = characterEditorAgentRoot(settings);
  const exportsRoot = path.join(root, "exports");
  return fs.existsSync(exportsRoot) ? exportsRoot : root;
}

function characterEditorCommandFromFolder(folderName) {
  const match = String(folderName || "").match(/^windrose-(report|health|fleet|worlds|diff)-/i);
  return match ? match[1].toLowerCase() : "";
}

function sanitizeCharacterEvidenceText(value) {
  return String(value ?? "")
    .replace(/[A-Za-z]:\\Users\\[^\\\r\n]+(?:\\[^,\r\n]*)?/g, "[local-user-path]")
    .replace(/[A-Fa-f0-9]{8}-[A-Fa-f0-9]{4}-[A-Fa-f0-9]{4}-[A-Fa-f0-9]{4}-[A-Fa-f0-9]{12}/g, "[save-id]")
    .replace(/\b[A-Fa-f0-9]{32}\b/g, "[save-id]")
    .replace(/SaveProfiles-[A-Za-z0-9_.-]+/g, "SaveProfiles-[local]")
    .slice(0, 1200);
}

function isCharacterEvidenceLocalOnlyFile(filePath) {
  const normalized = String(filePath || "").replace(/\\/g, "/").toLowerCase();
  const base = path.basename(normalized);
  const ext = path.extname(base);
  return normalized.includes("/raw/")
    || normalized.includes("/presets/")
    || /(^|[/-])(backup|backups|game_zip_backups|saveprofiles|preset)/i.test(base)
    || /\b[a-f0-9]{32}\b/i.test(base)
    || [".json", ".sav", ".save", ".zip", ".7z", ".bak", ".db", ".sqlite"].includes(ext);
}

function parseCsvLine(line) {
  const cells = [];
  let current = "";
  let quoted = false;
  for (let i = 0; i < String(line || "").length; i += 1) {
    const ch = line[i];
    if (ch === '"' && quoted && line[i + 1] === '"') {
      current += '"';
      i += 1;
    } else if (ch === '"') {
      quoted = !quoted;
    } else if (ch === "," && !quoted) {
      cells.push(current);
      current = "";
    } else {
      current += ch;
    }
  }
  cells.push(current);
  return cells;
}

function characterEvidenceCsvLabel(fileName) {
  const base = String(fileName || "").toLowerCase();
  if (base === "save_health.csv") return "Save health records";
  if (base === "fleet_report.csv") return "Fleet summary records";
  if (base === "ship_loadout.csv") return "Ship loadout records";
  if (base === "ship_slot_compatibility.csv") return "Ship slot compatibility rows";
  if (base === "world_storage_inventory.csv") return "World-storage inventory rows";
  if (base === "diff_summary.csv") return "Diff summary rows";
  if (base === "inventory_delta.csv") return "Inventory delta rows";
  if (base === "facts_delta.csv") return "Fact delta rows";
  if (base === "recipes_delta.csv") return "Recipe delta rows";
  if (base === "completion_summary.csv") return "Completion summary rows";
  if (base === "missing_recipes.csv") return "Missing recipe rows";
  if (base === "missing_recipe_papers.csv") return "Missing recipe-paper rows";
  if (base === "adventure_report.csv") return "Adventure report rows";
  if (base === "discoveries_report.csv") return "Discovery report rows";
  if (base === "quests_report.csv") return "Quest report rows";
  return `${fileName} rows`;
}

function summarizeCharacterEvidenceCsv(filePath, exportsRoot) {
  const stat = fs.statSync(filePath);
  const rawText = fs.readFileSync(filePath, "utf8").replace(/^\uFEFF/, "");
  const lines = rawText.split(/\r?\n/).filter((line) => line.trim() !== "");
  const header = lines.length ? parseCsvLine(lines[0]).map((cell) => sanitizeCharacterEvidenceText(cell).slice(0, 80)) : [];
  const rows = Math.max(0, lines.length - 1);
  const name = path.basename(filePath);
  const relativePath = path.relative(exportsRoot, filePath).replace(/\\/g, "/");
  const metadataOnly = /(^|_)(backup|backups)|game_zip_backups/i.test(name);
  return {
    name,
    relativePath,
    kind: "csv",
    bytes: stat.size,
    lastWriteTime: stat.mtime.toISOString(),
    rows,
    columns: header.length,
    header: metadataOnly ? [] : header.slice(0, 16),
    contentPolicy: metadataOnly ? "metadata-only; backup lists stay local-only" : "distilled row/column facts only",
    highlights: [`${characterEvidenceCsvLabel(name)}: ${rows} row(s)`]
  };
}

function summarizeCharacterEvidenceText(filePath, exportsRoot) {
  const stat = fs.statSync(filePath);
  const text = fs.readFileSync(filePath, "utf8");
  const lines = text.split(/\r?\n/)
    .map((line) => sanitizeCharacterEvidenceText(line).trim())
    .filter(Boolean)
    .slice(0, 8);
  return {
    name: path.basename(filePath),
    relativePath: path.relative(exportsRoot, filePath).replace(/\\/g, "/"),
    kind: "text",
    bytes: stat.size,
    lastWriteTime: stat.mtime.toISOString(),
    rows: lines.length,
    columns: 0,
    header: [],
    contentPolicy: "sanitized short note preview",
    highlights: lines.length ? lines : [`${path.basename(filePath)} has no non-empty note lines.`]
  };
}

function characterEditorEvidenceReport(settings) {
  const root = characterEditorAgentRoot(settings);
  const exportsRoot = characterEditorExportsRoot(settings);
  const exists = fs.existsSync(root);
  const exportsExists = fs.existsSync(exportsRoot);
  const warnings = [];
  const policy = "Read-only local Character Editor Agent evidence. The dashboard imports only distilled CSV/TXT facts; raw JSON, presets, save UUIDs, account paths, copied saves, and backup inventories stay local-only and out of Git.";
  if (!exists) {
    warnings.push(`Character Editor Agent root was not found: ${root}`);
    return {
      ok: true,
      exists: false,
      root,
      exportsRoot,
      checkedUtc: new Date().toISOString(),
      policy,
      warnings,
      commands: [],
      facts: []
    };
  }
  if (!exportsExists) warnings.push(`Agent exports folder was not found: ${exportsRoot}`);
  const commandNames = ["report", "health", "fleet", "worlds", "diff"];
  const candidates = new Map(commandNames.map((command) => [command, []]));
  if (exportsExists) {
    for (const entry of fs.readdirSync(exportsRoot, { withFileTypes: true })) {
      if (!entry.isDirectory()) continue;
      const command = characterEditorCommandFromFolder(entry.name);
      if (!command || !candidates.has(command)) continue;
      const fullPath = path.join(exportsRoot, entry.name);
      const stat = fs.statSync(fullPath);
      candidates.get(command).push({ name: entry.name, path: fullPath, lastWriteTime: stat.mtime.toISOString(), mtimeMs: stat.mtimeMs });
    }
  }

  const commands = [];
  const allFacts = [];
  for (const command of commandNames) {
    const folders = candidates.get(command).sort((a, b) => b.mtimeMs - a.mtimeMs || b.name.localeCompare(a.name));
    const latest = folders[0] || null;
    if (!latest) {
      commands.push({ command, exists: false, folderName: "", folderRelativePath: "", lastWriteTime: "", files: [], excludedLocalOnlyFiles: 0, highlights: [] });
      warnings.push(`No Agent ${command} export folder was found.`);
      continue;
    }
    const directFiles = fs.readdirSync(latest.path, { withFileTypes: true })
      .filter((entry) => entry.isFile())
      .map((entry) => path.join(latest.path, entry.name));
    const summarized = [];
    const excludedSet = new Set();
    for (const filePath of directFiles) {
      const ext = path.extname(filePath).toLowerCase();
      try {
        if (ext === ".csv") summarized.push(summarizeCharacterEvidenceCsv(filePath, exportsRoot));
        else if (ext === ".txt") summarized.push(summarizeCharacterEvidenceText(filePath, exportsRoot));
        else if (isCharacterEvidenceLocalOnlyFile(filePath)) excludedSet.add(path.resolve(filePath).toLowerCase());
      } catch (error) {
        warnings.push(`Could not summarize ${path.basename(filePath)} in Agent ${command}: ${error.message}`);
      }
    }
    const nestedFiles = walkFilesLimited(latest.path, 3).filter((filePath) => isCharacterEvidenceLocalOnlyFile(filePath));
    for (const filePath of nestedFiles) excludedSet.add(path.resolve(filePath).toLowerCase());
    const excludedLocalOnlyFiles = excludedSet.size;
    const highlights = summarized.flatMap((file) => file.highlights || []);
    allFacts.push(...highlights.map((fact) => `${command}: ${fact}`));
    commands.push({
      command,
      exists: true,
      folderName: latest.name,
      folderRelativePath: path.relative(exportsRoot, latest.path).replace(/\\/g, "/"),
      lastWriteTime: latest.lastWriteTime,
      folderCount: folders.length,
      files: summarized,
      excludedLocalOnlyFiles,
      highlights
    });
  }
  if (commands.some((command) => command.excludedLocalOnlyFiles > 0)) {
    warnings.push("Raw JSON, backup, preset, save-id, or copied-save material is present and intentionally excluded from the Workbench evidence view.");
  }
  return {
    ok: true,
    exists,
    root,
    exportsRoot,
    checkedUtc: new Date().toISOString(),
    policy,
    warnings,
    commands,
    facts: allFacts.slice(0, 80)
  };
}

function characterEditorEvidenceSessionSummary(report) {
  return {
    exists: report.exists,
    checkedUtc: report.checkedUtc,
    latestFolders: (report.commands || [])
      .filter((command) => command.exists)
      .map((command) => ({ command: command.command, folderName: command.folderName, lastWriteTime: command.lastWriteTime })),
    facts: (report.facts || []).slice(0, 30),
    warnings: report.warnings || [],
    policy: report.policy
  };
}

function characterEditorEvidenceMarkdown(report, sanitized = false) {
  if (!report?.exists) {
    return [
      "Agent evidence: not available",
      ...(report?.warnings?.length ? markdownBullets(report.warnings) : ["- Agent root was not found or has no exports."])
    ];
  }
  const commandRecords = (report.commands || []).length
    ? report.commands
    : (report.latestFolders || []).map((item) => ({ ...item, exists: true }));
  const latest = commandRecords
    .filter((command) => command.exists)
    .map((command) => `${command.command}: ${command.folderName}`);
  return [
    `Agent root: ${sanitized ? "retained in local Agent edit folder" : report.root || "not recorded"}`,
    `Exports root: ${sanitized ? "local-only exports folder" : report.exportsRoot || "not recorded"}`,
    `Policy: ${report.policy || "distilled facts only; raw exports stay local-only"}`,
    "",
    "Latest Agent folders:",
    "",
    ...markdownCode(latest, "No latest Agent command folders were detected."),
    "",
    "Distilled Agent conclusions:",
    "",
    ...markdownCode((report.facts || []).slice(0, 30), "No distilled Agent facts were available."),
    ...(report.warnings?.length ? ["", "Agent evidence cautions:", "", ...markdownBullets(report.warnings)] : [])
  ];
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

function assetRelationshipRoot(settings) {
  const folder = path.join(settings.AssetResearchRoot, "relationships");
  assertInside(projectDir, folder);
  fs.mkdirSync(folder, { recursive: true });
  return folder;
}

function assetRelationshipPath(settings) {
  return path.join(assetRelationshipRoot(settings), "asset-relationships.json");
}

function assetConfidenceLevels() {
  return ["candidate", "linked", "runtime-confirmed", "mod-proven"];
}

function normalizeAssetConfidence(value) {
  const raw = String(value || "candidate").trim().toLowerCase();
  if (assetConfidenceLevels().includes(raw)) return raw;
  if (raw.startsWith("runtime-confirmed")) return "runtime-confirmed";
  if (raw.startsWith("mod-proven")) return "mod-proven";
  if (raw === "catalog-only" || raw === "path-only" || raw === "cache-only") return "candidate";
  return "";
}

function assetConfidenceRank(value) {
  const normalized = normalizeAssetConfidence(value);
  return assetConfidenceLevels().indexOf(normalized);
}

function assetConfidenceAtLeast(value, minimum) {
  return assetConfidenceRank(value) >= assetConfidenceRank(minimum);
}

function assetConfidenceNext(value) {
  const rank = Math.max(0, assetConfidenceRank(value));
  return assetConfidenceLevels()[Math.min(rank + 1, assetConfidenceLevels().length - 1)];
}

function assetPathAliases(value) {
  const raw = String(value || "").trim().replace(/\\/g, "/");
  if (!raw) return [];
  const trimmed = raw.replace(/\.json$/i, "");
  const aliases = new Set([raw.toLowerCase(), trimmed.toLowerCase()]);
  const withoutLeading = trimmed.replace(/^\/+/, "");
  if (/^r5\/content\//i.test(withoutLeading)) {
    aliases.add(`/game/${withoutLeading.replace(/^r5\/content\//i, "")}`.toLowerCase());
  }
  if (/^content\//i.test(withoutLeading)) {
    aliases.add(`/game/${withoutLeading.replace(/^content\//i, "")}`.toLowerCase());
  }
  if (/^\/game\//i.test(trimmed)) {
    const rest = trimmed.replace(/^\/game\//i, "");
    aliases.add(`r5/content/${rest}`.toLowerCase());
    aliases.add(`r5/content/${rest}.json`.toLowerCase());
  }
  if (/^\/r5businessrules\//i.test(trimmed)) {
    const rest = trimmed.replace(/^\/r5businessrules\//i, "");
    aliases.add(`r5businessrules/${rest}`.toLowerCase());
    aliases.add(`r5businessrules/${rest}.json`.toLowerCase());
  }
  return [...aliases].filter(Boolean);
}

function assetRelationshipRelativePath(settings, value) {
  const raw = String(value || "").trim();
  if (!raw) return "";
  const fmodelRoot = path.resolve(settings.FModelExportsPath || "");
  const resolved = path.resolve(raw);
  if (path.isAbsolute(raw) && fmodelRoot && isInsideOrSame(fmodelRoot, resolved)) {
    return path.relative(fmodelRoot, resolved).replace(/\\/g, "/");
  }
  return raw.replace(/\\/g, "/");
}

function assetRelationshipKey(record) {
  const topic = String(record.topic || "general").toLowerCase();
  const assetPath = String(record.assetPath || "").toLowerCase();
  const visibleName = String(record.visibleName || "").toLowerCase();
  return `${topic}|${assetPath || visibleName}`;
}

function assetRelationshipWorkflow(settings, record) {
  const confidence = normalizeAssetConfidence(record.confidence) || "candidate";
  const nextConfidence = assetConfidenceNext(confidence);
  const sessionPathRaw = record.sessionPath || "";
  const session = resolveAssetEvidenceSession(settings, sessionPathRaw);
  const hasSession = Boolean(sessionPathRaw && session.exists);
  const sessionMissing = Boolean(sessionPathRaw && !session.exists);
  const age = assetRelationshipEvidenceAge(settings, record, { session });
  const evidenceLevel = confidence === "mod-proven" && !hasSession ? "error"
    : assetConfidenceAtLeast(confidence, "runtime-confirmed") && !hasSession ? "warning"
      : assetConfidenceAtLeast(confidence, "runtime-confirmed") && age.status === "stale" ? "warning"
      : sessionMissing ? "warning"
        : "ok";
  const nextAction = {
    candidate: "Link a source export, saved search, or note before runtime proof.",
    linked: "Run a read-only runtime session that names this asset path or loaded class.",
    "runtime-confirmed": "Run a behavior-changing mod test session that proves the intended result.",
    "mod-proven": "Keep README, release notes, and evidence tied to this proof session."
  }[confidence] || "Record the next piece of evidence.";
  return {
    confidence,
    rank: assetConfidenceRank(confidence),
    nextConfidence,
    nextAction,
    sessionPath: sessionPathRaw,
    sessionExists: hasSession,
    evidenceStatus: evidenceLevel,
    evidenceAgeStatus: age.status,
    evidenceAgeMessage: age.message,
    evidenceSessionUpdatedUtc: age.sessionUpdatedUtc,
    evidenceNewerFile: age.newerFile,
    evidenceMessage: hasSession ? (age.status === "stale" ? age.message : "Linked session evidence exists.")
      : sessionPathRaw ? "Linked session path was not found."
        : assetConfidenceAtLeast(confidence, "runtime-confirmed") ? "Runtime-confirmed and mod-proven records should link a session summary."
          : "No session evidence linked yet."
  };
}

function assetRelationshipIndex(records) {
  const byAssetPath = {};
  for (const record of records || []) {
    if (!record.assetPath) continue;
    for (const key of assetPathAliases(record.assetPath)) {
      if (!byAssetPath[key] || assetConfidenceRank(record.confidence) > assetConfidenceRank(byAssetPath[key].confidence)) {
        byAssetPath[key] = record;
      }
    }
  }
  return byAssetPath;
}

function assetRelationshipCounts(records) {
  const counts = {
    total: records.length,
    confidence: {},
    evidence: {},
    topics: {}
  };
  for (const record of records || []) {
    const confidence = normalizeAssetConfidence(record.confidence) || "candidate";
    const evidence = record.workflow?.evidenceAgeStatus || record.workflow?.evidenceStatus || "unknown";
    const topic = String(record.topic || "general").trim() || "general";
    counts.confidence[confidence] = (counts.confidence[confidence] || 0) + 1;
    counts.evidence[evidence] = (counts.evidence[evidence] || 0) + 1;
    counts.topics[topic] = (counts.topics[topic] || 0) + 1;
  }
  return counts;
}

function readAssetRelationshipStore(settings) {
  const target = assetRelationshipPath(settings);
  if (!fs.existsSync(target)) {
    return {
      generated: "",
      updated: "",
      confidenceLevels: assetConfidenceLevels(),
      records: []
    };
  }
  try {
    const value = JSON.parse(fs.readFileSync(target, "utf8"));
    return {
      generated: value.generated || "",
      updated: value.updated || "",
      confidenceLevels: assetConfidenceLevels(),
      records: Array.isArray(value.records) ? value.records : []
    };
  } catch {
    return {
      generated: "",
      updated: "",
      confidenceLevels: assetConfidenceLevels(),
      records: []
    };
  }
}

function writeAssetRelationshipStore(settings, store) {
  const target = assetRelationshipPath(settings);
  const value = {
    generated: store.generated || new Date().toISOString(),
    updated: new Date().toISOString(),
    confidenceLevels: assetConfidenceLevels(),
    policy: "Local-only asset/name relationship confidence records. Store paths, evidence links, and conclusions, not extracted game content.",
    records: (store.records || []).sort((a, b) => {
      const confidenceRank = new Map(assetConfidenceLevels().map((level, index) => [level, index]));
      return (confidenceRank.get(b.confidence) ?? 0) - (confidenceRank.get(a.confidence) ?? 0)
        || String(b.updated || "").localeCompare(String(a.updated || ""))
        || String(a.assetPath || "").localeCompare(String(b.assetPath || ""));
    })
  };
  fs.writeFileSync(target, JSON.stringify(value, null, 2), "utf8");
  return target;
}

function resolveAssetEvidenceSession(settings, value) {
  const raw = String(value || "").trim();
  if (!raw) return { path: "", exists: false };
  const candidates = [];
  if (path.isAbsolute(raw)) candidates.push(path.resolve(raw));
  candidates.push(path.resolve(projectDir, raw));
  candidates.push(path.resolve(sessionRoot(settings), raw));
  for (const candidate of candidates) {
    if (!isInsideOrSame(projectDir, candidate)) continue;
    if (fs.existsSync(candidate)) return { path: candidate, exists: true };
  }
  const fallback = candidates.find((candidate) => isInsideOrSame(projectDir, candidate)) || path.resolve(projectDir, raw);
  return { path: fallback, exists: false };
}

function listAssetRelationships(settings, options = {}) {
  const store = readAssetRelationshipStore(settings);
  const topic = String(options.topic || "").trim().toLowerCase();
  const query = String(options.query || "").trim().toLowerCase();
  const rawConfidenceFilter = String(options.confidence || "").trim();
  const confidenceFilter = rawConfidenceFilter ? normalizeAssetConfidence(rawConfidenceFilter) || "" : "";
  const evidenceFilter = String(options.evidence || "").trim().toLowerCase();
  const limit = Math.max(1, Math.min(500, Number(options.limit || 200)));
  const allRecords = (store.records || []).map((record) => ({
    ...record,
    recordKey: assetRelationshipKey(record),
    confidence: normalizeAssetConfidence(record.confidence) || "candidate",
    workflow: assetRelationshipWorkflow(settings, record)
  }));
  let records = allRecords;
  if (topic) records = records.filter((record) => String(record.topic || "").toLowerCase().includes(topic));
  if (confidenceFilter) records = records.filter((record) => record.confidence === confidenceFilter);
  if (evidenceFilter) {
    records = records.filter((record) => {
      const workflow = record.workflow || {};
      if (evidenceFilter === "needs-session") return assetConfidenceAtLeast(record.confidence, "runtime-confirmed") && !workflow.sessionExists;
      if (evidenceFilter === "missing-session") return Boolean(workflow.sessionPath) && !workflow.sessionExists;
      if (evidenceFilter === "attention") return workflow.evidenceStatus === "error" || workflow.evidenceStatus === "warning" || workflow.evidenceAgeStatus === "stale";
      return workflow.evidenceStatus === evidenceFilter || workflow.evidenceAgeStatus === evidenceFilter;
    });
  }
  if (query) {
    records = records.filter((record) => {
      const haystack = `${record.topic || ""} ${record.visibleName || ""} ${record.assetPath || ""} ${record.assetClass || ""} ${record.runtimeClass || ""} ${record.notes || ""} ${record.sessionPath || ""}`.toLowerCase();
      return haystack.includes(query);
    });
  }
  const shown = records.slice(0, limit);
  return {
    ok: true,
    path: assetRelationshipPath(settings),
    policy: "Local-only relationship confidence records. Promote only distilled paths, evidence links, and conclusions.",
    confidenceLevels: assetConfidenceLevels(),
    filters: {
      topic,
      query,
      confidence: confidenceFilter,
      evidence: evidenceFilter,
      limit
    },
    count: shown.length,
    total: allRecords.length,
    filtered: records.length,
    counts: assetRelationshipCounts(allRecords),
    shownCounts: assetRelationshipCounts(shown),
    topics: Object.entries(assetRelationshipCounts(allRecords).topics)
      .map(([name, count]) => ({ name, count }))
      .sort((a, b) => b.count - a.count || a.name.localeCompare(b.name)),
    records: shown,
    byAssetPath: assetRelationshipIndex(allRecords)
  };
}

function saveAssetRelationship(settings, body = {}) {
  const assetPath = assetRelationshipRelativePath(settings, body.assetPath || body.path || body.relativePath);
  const visibleName = String(body.visibleName || "").trim();
  if (!assetPath && !visibleName) throw new Error("Choose an asset path or enter a visible name before saving a confidence record.");
  const confidence = normalizeAssetConfidence(body.confidence);
  if (!confidence) throw new Error(`Unknown asset confidence '${body.confidence}'. Use ${assetConfidenceLevels().join(", ")}.`);
  const sessionPathRaw = String(body.sessionPath || body.summaryPath || "").trim();
  const session = resolveAssetEvidenceSession(settings, sessionPathRaw);
  if (confidence === "mod-proven" && !session.exists) {
    throw new Error("mod-proven asset confidence requires an existing linked session summary or session folder.");
  }
  const now = new Date().toISOString();
  const store = readAssetRelationshipStore(settings);
  const originalKey = String(body.recordKey || body.originalKey || "").trim();
  const nextRecord = {
    topic: String(body.topic || "general").trim() || "general",
    visibleName,
    assetPath,
    assetClass: String(body.assetClass || "").trim(),
    runtimeClass: String(body.runtimeClass || "").trim(),
    confidence,
    evidenceLabel: String(body.evidenceLabel || (confidence === "candidate" ? "unverified" : "local-confirmed")).trim(),
    evidenceSource: String(body.evidenceSource || "").trim(),
    sessionPath: session.exists ? relFromProject(session.path) : sessionPathRaw,
    notes: String(body.notes || "").trim(),
    created: now,
    updated: now
  };
  const key = assetRelationshipKey(nextRecord);
  let updated = false;
  const records = (store.records || []).map((record) => {
    const recordKey = assetRelationshipKey(record);
    if (originalKey ? recordKey !== originalKey : recordKey !== key) return record;
    updated = true;
    return { ...record, ...nextRecord, created: record.created || now, updated: now };
  });
  if (!updated) records.push(nextRecord);
  const target = writeAssetRelationshipStore(settings, { ...store, records });
  writeStatus(`Saved asset relationship confidence '${confidence}' for '${assetPath || visibleName}' to ${target}.`);
  const relationships = listAssetRelationships(settings);
  const savedKey = assetRelationshipKey(nextRecord);
  return {
    ok: true,
    path: target,
    record: relationships.records.find((record) => record.recordKey === savedKey) || { ...nextRecord, recordKey: savedKey },
    ...relationships
  };
}

function sourceAssetPath(asset) {
  return String(asset?.assetPath || asset?.objectPath || asset?.packagePath || asset?.path || "").trim();
}

function sourceAssetClass(asset) {
  return String(asset?.assetClass || asset?.class || asset?.runtimeClass || "").trim();
}

function visibleNameFromAssetPath(assetPath, fallback = "") {
  const raw = String(assetPath || fallback || "").trim();
  const last = raw.split(/[\\/]/).filter(Boolean).pop() || raw;
  return last.replace(/\.json$/i, "") || "asset target";
}

function readTextIfExists(filePath, maxBytes = 2 * 1024 * 1024) {
  if (!filePath || !fs.existsSync(filePath)) return "";
  const stat = fs.statSync(filePath);
  if (!stat.isFile()) return "";
  return fs.readFileSync(filePath, "utf8").slice(0, maxBytes);
}

function nearestManifestPathFrom(startPath) {
  if (!startPath) return "";
  let folder = startPath;
  try {
    if (fs.existsSync(folder) && !fs.statSync(folder).isDirectory()) folder = path.dirname(folder);
  } catch {
    folder = path.dirname(folder);
  }
  while (isInsideOrSame(projectDir, folder)) {
    const candidate = path.join(folder, "manifest", "mod.json");
    if (fs.existsSync(candidate)) return candidate;
    const next = path.dirname(folder);
    if (next === folder) break;
    folder = next;
  }
  return "";
}

function inferAssetConfidenceFromSummary(text) {
  const raw = String(text || "");
  if (/\bmod-proven\b/i.test(raw)) return "mod-proven";
  if (/\bruntime-confirmed\b|loaded as|target-found|found=\d+/i.test(raw)) return "runtime-confirmed";
  if (/\blinked\b|source asset|fmodel/i.test(raw)) return "linked";
  return "linked";
}

function inferSessionResultFromSummary(text) {
  const raw = String(text || "").toLowerCase();
  if (/\bcrash\/unsafe\b|\bcrash-unsafe\b/.test(raw)) return "crash-unsafe";
  if (/\bresult:\s*pass\b|\bpass\b/.test(raw) && !/\binconclusive\b|\bfail\b/.test(raw)) return "pass";
  if (/\bfail\b/.test(raw)) return "fail";
  if (/\binconclusive\b|partial pass\b/.test(raw)) return "inconclusive";
  return "pending";
}

function resolveAssetSessionSubject(settings, body = {}) {
  const rawPath = String(body.path || body.sessionPath || body.summaryPath || settings.CurrentSessionPath || "").trim();
  const evidence = resolveAssetEvidenceSession(settings, rawPath);
  if (!evidence.exists) throw new Error("Choose an existing gameplay session folder or summary path before asking for session suggestions.");
  const evidencePath = evidence.path;
  const stat = fs.statSync(evidencePath);
  const folder = stat.isDirectory() ? evidencePath : path.dirname(evidencePath);
  const summaryPath = stat.isDirectory() ? path.join(folder, "summary.md") : evidencePath;
  const sessionJsonPath = stat.isDirectory() ? path.join(evidencePath, "session.json") : path.join(path.dirname(evidencePath), "session.json");
  const session = readJsonIfExists(sessionJsonPath) || null;
  const manifestPath = String(body.manifestPath || session?.profile?.manifestPath || nearestManifestPathFrom(evidencePath) || "").trim();
  const manifest = manifestPath ? readJsonIfExists(manifestPath) || null : null;
  const summaryText = readTextIfExists(summaryPath);
  const targetConfidence = normalizeAssetConfidence(body.confidence || session?.review?.confidenceAfter || inferAssetConfidenceFromSummary(summaryText)) || "linked";
  return {
    evidencePath,
    evidenceRel: relFromProject(evidencePath),
    folder,
    summaryPath: fs.existsSync(summaryPath) ? summaryPath : "",
    summaryRel: fs.existsSync(summaryPath) ? relFromProject(summaryPath) : relFromProject(evidencePath),
    summaryText,
    session,
    result: session?.review?.result || inferSessionResultFromSummary(summaryText),
    manifestPath,
    manifest,
    topic: String(body.topic || manifest?.id || session?.manifest?.id || session?.profile?.id || "general").trim() || "general",
    targetConfidence,
    requestedAssetTargets: splitSessionLines(body.assetTargets || body.assetTarget || body.assetPath)
  };
}

function cleanAssetPathToken(value) {
  return String(value || "").trim().replace(/[).,;:'"`\]]+$/g, "");
}

function extractAssetPathMentions(text) {
  const mentions = new Map();
  let currentClass = "";
  for (const line of String(text || "").split(/\r?\n/)) {
    const loadedHeader = line.match(/loaded as [`']?([A-Za-z0-9_]+)[`']?/i);
    if (loadedHeader && !/^\s*[-*]\s*`?\//.test(line)) currentClass = loadedHeader[1];
    const lineClass = loadedHeader?.[1] || currentClass;
    const negative = /\bmiss(?:ed|es)?\b|did not find|no loaded|reported=0|errors=10/i.test(line);
    const positiveRuntime = !negative && (/loaded as|target-found|runtime-confirmed|exposed|reported count|found=\d+/i.test(line) || Boolean(currentClass && /^\s*[-*]\s*`?\//.test(line)));
    const regex = /\/(?:Game|R5BusinessRules|Script)[A-Za-z0-9_./-]*/g;
    for (const match of line.matchAll(regex)) {
      const assetPath = cleanAssetPathToken(match[0]);
      if (!assetPath || assetPath === "/Game" || assetPath === "/Script") continue;
      const key = assetPath.toLowerCase();
      const existing = mentions.get(key) || {
        assetPath,
        assetClass: "",
        positiveRuntime: false,
        lines: []
      };
      existing.assetClass = existing.assetClass || lineClass || "";
      existing.positiveRuntime = existing.positiveRuntime || positiveRuntime;
      if (line.trim()) existing.lines.push(line.trim().slice(0, 240));
      mentions.set(key, existing);
    }
  }
  return [...mentions.values()];
}

function assetMentionForPath(mentions, assetPath) {
  const aliases = new Set(assetPathAliases(assetPath));
  return mentions.find((mention) => assetPathAliases(mention.assetPath).some((alias) => aliases.has(alias))) || null;
}

function requestedAssetTargetMatches(subject, assetPath) {
  if (!subject.requestedAssetTargets.length) return false;
  const aliases = new Set(assetPathAliases(assetPath));
  return subject.requestedAssetTargets.some((target) => assetPathAliases(target).some((alias) => aliases.has(alias)));
}

function existingAssetRelationshipForPath(relationships, assetPath) {
  const byAssetPath = relationships?.byAssetPath || {};
  for (const alias of assetPathAliases(assetPath)) {
    if (byAssetPath[alias]) return byAssetPath[alias];
  }
  return null;
}

function sessionCanSupportModProven(subject) {
  if (subject.result === "pass") return true;
  return /\bresult:\s*pass\b|\bmod-proven\b/i.test(subject.summaryText || "");
}

function cappedAssetSuggestionConfidence(requestedConfidence, mention, subject, forcedTarget = false) {
  let confidence = requestedConfidence;
  if (assetConfidenceAtLeast(confidence, "runtime-confirmed") && !mention?.positiveRuntime && !forcedTarget) {
    confidence = "linked";
  }
  if (confidence === "mod-proven" && !sessionCanSupportModProven(subject)) {
    confidence = mention?.positiveRuntime || forcedTarget ? "runtime-confirmed" : "linked";
  }
  return confidence;
}

function addAssetSessionSuggestion(suggestionMap, suggestion) {
  if (!suggestion.assetPath) return;
  const key = `${String(suggestion.topic || "general").toLowerCase()}|${String(suggestion.assetPath).toLowerCase()}`;
  const existing = suggestionMap.get(key);
  if (!existing || assetConfidenceRank(suggestion.suggestedConfidence) > assetConfidenceRank(existing.suggestedConfidence)) {
    suggestionMap.set(key, suggestion);
  } else if (existing && suggestion.reason && !String(existing.reason || "").includes(suggestion.reason)) {
    existing.reason = `${existing.reason}; ${suggestion.reason}`;
  }
}

function assetSessionSuggestionReport(settings, body = {}) {
  const subject = resolveAssetSessionSubject(settings, body);
  const relationships = listAssetRelationships(settings);
  const mentions = extractAssetPathMentions(`${subject.summaryText}\n${subject.requestedAssetTargets.join("\n")}`);
  const sourceAssets = Array.isArray(subject.manifest?.sourceAssets) ? subject.manifest.sourceAssets : [];
  const suggestions = new Map();
  const summaryRel = subject.summaryRel;
  const requested = subject.targetConfidence;

  for (const mention of mentions) {
    const existing = existingAssetRelationshipForPath(relationships, mention.assetPath);
    const currentConfidence = normalizeAssetConfidence(existing?.confidence) || "candidate";
    const forcedTarget = requestedAssetTargetMatches(subject, mention.assetPath);
    const suggestedConfidence = cappedAssetSuggestionConfidence(requested, mention, subject, forcedTarget);
    const needsEvidenceLink = assetConfidenceAtLeast(suggestedConfidence, "runtime-confirmed") && !existing?.sessionPath;
    if (assetConfidenceRank(suggestedConfidence) <= assetConfidenceRank(currentConfidence) && !needsEvidenceLink) continue;
    const reason = mention.positiveRuntime
      ? "Session summary names this path as loaded or runtime-observed."
      : forcedTarget ? "Session review named this asset target for confidence tracking."
        : "Session summary names this asset path.";
    addAssetSessionSuggestion(suggestions, {
      topic: subject.topic,
      visibleName: visibleNameFromAssetPath(mention.assetPath),
      assetPath: mention.assetPath,
      assetClass: mention.assetClass,
      currentConfidence,
      suggestedConfidence,
      evidenceLabel: "local-confirmed",
      evidenceSource: summaryRel,
      sessionPath: summaryRel,
      reason,
      source: "session-summary",
      canApply: Boolean(subject.summaryPath || subject.evidencePath),
      blockedReason: "",
      line: mention.lines[0] || ""
    });
  }

  for (const asset of sourceAssets) {
    const assetPath = sourceAssetPath(asset);
    if (!assetPath) continue;
    const mention = assetMentionForPath(mentions, assetPath);
    const forcedTarget = requestedAssetTargetMatches(subject, assetPath);
    if (!mention && !forcedTarget) continue;
    const existing = existingAssetRelationshipForPath(relationships, assetPath);
    const currentConfidence = normalizeAssetConfidence(existing?.confidence || asset.confidence) || "candidate";
    const suggestedConfidence = cappedAssetSuggestionConfidence(requested, mention, subject, forcedTarget);
    const needsEvidenceLink = assetConfidenceAtLeast(suggestedConfidence, "runtime-confirmed") && !existing?.sessionPath;
    if (assetConfidenceRank(suggestedConfidence) <= assetConfidenceRank(currentConfidence) && !needsEvidenceLink) continue;
    addAssetSessionSuggestion(suggestions, {
      topic: subject.topic,
      visibleName: String(asset.visibleName || asset.displayName || asset.name || visibleNameFromAssetPath(assetPath)).trim(),
      assetPath,
      assetClass: sourceAssetClass(asset),
      currentConfidence,
      suggestedConfidence,
      evidenceLabel: "local-confirmed",
      evidenceSource: summaryRel,
      sessionPath: summaryRel,
      reason: mention?.positiveRuntime
        ? "Manifest sourceAsset matched a runtime-observed session path."
        : forcedTarget ? "Session review named this manifest sourceAsset for confidence tracking."
          : "Manifest sourceAsset matched a session path mention.",
      source: "manifest-sourceAssets",
      canApply: Boolean(subject.summaryPath || subject.evidencePath),
      blockedReason: "",
      line: mention?.lines?.[0] || ""
    });
  }

  const suggestionList = [...suggestions.values()].map((suggestion) => {
    let canApply = suggestion.canApply;
    let blockedReason = suggestion.blockedReason || "";
    if (suggestion.suggestedConfidence === "mod-proven" && !sessionCanSupportModProven(subject)) {
      canApply = false;
      blockedReason = "mod-proven requires a passing behavior-proof session.";
    }
    return {
      ...suggestion,
      canApply,
      blockedReason,
      workflow: {
        from: suggestion.currentConfidence,
        to: suggestion.suggestedConfidence,
        evidenceStatus: suggestion.sessionPath ? "ok" : "warning",
        nextAction: assetRelationshipWorkflow(settings, { ...suggestion, confidence: suggestion.suggestedConfidence }).nextAction
      }
    };
  }).sort((a, b) => assetConfidenceRank(b.suggestedConfidence) - assetConfidenceRank(a.suggestedConfidence)
    || String(a.assetPath).localeCompare(String(b.assetPath)));

  return {
    ok: true,
    checkedUtc: new Date().toISOString(),
    sessionPath: subject.summaryRel || subject.evidenceRel,
    manifestPath: subject.manifestPath ? relFromProject(subject.manifestPath) : "",
    manifestId: subject.manifest?.id || subject.session?.manifest?.id || "",
    topic: subject.topic,
    result: subject.result,
    targetConfidence: requested,
    counts: {
      sourceAssets: sourceAssets.length,
      mentions: mentions.length,
      suggestions: suggestionList.length,
      applyable: suggestionList.filter((item) => item.canApply).length,
      blocked: suggestionList.filter((item) => !item.canApply).length
    },
    suggestions: suggestionList
  };
}

function applyAssetSessionSuggestions(settings, body = {}) {
  const report = assetSessionSuggestionReport(settings, body);
  const now = new Date().toISOString();
  const store = readAssetRelationshipStore(settings);
  const records = [...(store.records || [])];
  const applied = [];
  const skipped = [];
  for (const suggestion of report.suggestions || []) {
    if (!suggestion.canApply) {
      skipped.push({ assetPath: suggestion.assetPath, reason: suggestion.blockedReason || "suggestion is not applyable" });
      continue;
    }
    const current = existingAssetRelationshipForPath(listAssetRelationships(settings), suggestion.assetPath);
    if (current && assetConfidenceRank(current.confidence) > assetConfidenceRank(suggestion.suggestedConfidence)) {
      skipped.push({ assetPath: suggestion.assetPath, reason: `existing confidence '${current.confidence}' is higher` });
      continue;
    }
    const nextRecord = {
      topic: suggestion.topic || report.topic || "general",
      visibleName: suggestion.visibleName || visibleNameFromAssetPath(suggestion.assetPath),
      assetPath: suggestion.assetPath,
      assetClass: suggestion.assetClass || "",
      runtimeClass: suggestion.runtimeClass || "",
      confidence: suggestion.suggestedConfidence,
      evidenceLabel: suggestion.evidenceLabel || "local-confirmed",
      evidenceSource: suggestion.evidenceSource || "",
      sessionPath: suggestion.sessionPath || report.sessionPath,
      notes: [String(body.notes || "").trim(), suggestion.reason].filter(Boolean).join(" ").slice(0, 800),
      created: now,
      updated: now
    };
    const key = assetRelationshipKey(nextRecord);
    const index = records.findIndex((record) => assetRelationshipKey(record) === key);
    if (index >= 0) {
      records[index] = { ...records[index], ...nextRecord, created: records[index].created || now, updated: now };
    } else {
      records.push(nextRecord);
    }
    applied.push({ assetPath: suggestion.assetPath, confidence: suggestion.suggestedConfidence, reason: suggestion.reason });
  }
  let target = assetRelationshipPath(settings);
  let relationships = listAssetRelationships(settings);
  if (applied.length) {
    target = writeAssetRelationshipStore(settings, { ...store, records });
    relationships = listAssetRelationships(settings);
  }
  const result = {
    ...report,
    ok: true,
    path: target,
    counts: {
      ...report.counts,
      applied: applied.length,
      skipped: skipped.length
    },
    applied,
    skipped,
    relationships
  };
  writeStatus(`${applied.length ? "Applied" : "Found"} ${applied.length} asset confidence suggestion(s) from ${report.sessionPath || "session evidence"}.`);
  return result;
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
    byTopFolder: summarizeFiles(files, (file) => file.topFolder || "(root)"),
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
      localOnlySweep: localOnlySweepReport({ mode: "pre-commit" }),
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
  const localOnlySweep = localOnlySweepReport({ mode: "pre-commit" });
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
    localOnlySweep,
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
  const preflightEditGuard = assertWorkbenchEditGuardClean();
  assertLocalOnlySweepClean({ mode: "pre-commit" });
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
  let editGuard = preflightEditGuard;
  try {
    editGuard = assertWorkbenchEditGuardClean();
  } catch (error) {
    unstageGitPaths(unique);
    throw error;
  }
  const safety = gitSafetyReport(stagedGitPaths());
  if (!safety.ok) {
    unstageGitPaths(safety.blocked.map((item) => item.path));
    const blocked = safety.blocked.map((item) => `${item.path} (${item.reason})`).join("; ");
    throw new Error(`Git safety blocked local-only files and unstaged them: ${blocked}`);
  }
  const localOnlySweep = assertLocalOnlySweepClean({ mode: "pre-commit" });
  writeStatus(`Staged Git snapshot paths: ${unique.join(", ")}`);
  return { ...gitStatus(), editGuard, localOnlySweep, stagedPaths: unique };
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
  const localOnlySweep = assertLocalOnlySweepClean({ mode: "pre-commit" });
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
  return { ...gitStatus(), editGuard, localOnlySweep, commitOutput: (result.stdout || result.stderr || "").trim() };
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

async function handleApi(req, res, pathname, url = null) {
  const settings = readSettings();
  if (req.method === "GET" && pathname === "/api/status") return json(res, 200, { ok: true, app: "Windrose Mod Workbench", projectDir, settings, permissions: permissionStatus(settings) });
  if (req.method === "GET" && pathname === "/api/settings") return json(res, 200, settings);
  if (req.method === "GET" && pathname === "/api/workspace/health") return json(res, 200, workspaceHealth());
  if (req.method === "GET" && pathname === "/api/workspace/local-only-sweep") {
    return json(res, 200, localOnlySweepReport({
      mode: url?.searchParams?.get("mode") || "pre-commit",
      path: url?.searchParams?.get("path") || "",
      maxDepth: url?.searchParams?.get("maxDepth") || ""
    }));
  }
  if (req.method === "POST" && pathname === "/api/workspace/local-only-sweep") {
    const body = await readBody(req);
    return json(res, 200, localOnlySweepReport({
      mode: body.mode || "pre-commit",
      path: body.path || "",
      maxDepth: body.maxDepth || ""
    }));
  }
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
  if (req.method === "GET" && pathname === "/api/mod/decision-index") return json(res, 200, decisionIndexReport());
  if (req.method === "GET" && pathname === "/api/mod/retired-cleanup") return json(res, 200, retiredCleanupReport(settings));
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
  if (req.method === "GET" && pathname === "/api/debug/artifacts") return json(res, 200, debugArtifacts(settings));
  if (req.method === "GET" && pathname === "/api/ue4ss/safety") return json(res, 200, runtimeSafetyReport(settings));
  if (req.method === "GET" && pathname === "/api/ue4ss/log-helper") return json(res, 200, { ok: true, text: ue4ssLogHelperSnippet() });
  if (req.method === "GET" && pathname === "/api/profiles/markers") return json(res, 200, profileOwnedMarkerReport(settings));
  if (req.method === "GET" && pathname === "/api/runtime/install-match") return json(res, 200, runtimeInstallMatchReport(settings));
  if (req.method === "POST" && pathname === "/api/gameplay/test-prep") {
    const body = await readBody(req);
    return json(res, 200, gameplayTestPrepReport(settings, body));
  }
  if (req.method === "POST" && pathname === "/api/gameplay/session") {
    const body = await readBody(req);
    return json(res, 200, createGameplayTestSession(settings, body));
  }
  if (req.method === "POST" && pathname === "/api/gameplay/session/finalize") {
    const body = await readBody(req);
    return json(res, 200, finalizeGameplayTestSession(settings, body));
  }
  if (req.method === "GET" && pathname === "/api/gameplay/session-history") {
    return json(res, 200, sessionHistoryRecords(settings, {
      modPath: url?.searchParams?.get("modPath") || settings.SelectedRuntimeModPath,
      scope: url?.searchParams?.get("scope") || "selected",
      kind: url?.searchParams?.get("kind") || "all",
      query: url?.searchParams?.get("query") || "",
      limit: url?.searchParams?.get("limit") || "80"
    }));
  }
  if (req.method === "POST" && pathname === "/api/gameplay/session-history/open") {
    const body = await readBody(req);
    return json(res, 200, openSessionHistoryRecord(settings, body));
  }
  if (req.method === "GET" && pathname === "/api/console/bridge") return json(res, 200, consoleBridgeStatus(settings));
  if (req.method === "POST" && pathname === "/api/console/bridge/smoke") {
    const body = await readBody(req);
    return json(res, 200, bridgeSmokeTest(settings, body));
  }
  if (req.method === "POST" && pathname === "/api/console/bridge/queue") {
    const body = await readBody(req);
    return json(res, 200, queueConsoleBridgeCommand(settings, body.command || body.consoleLine || "", {
      allowLabCommand: body.allowLabCommand === true,
      allowServerRisk: body.allowServerRisk === true
    }));
  }
  if (req.method === "POST" && pathname === "/api/console/bridge/clear") {
    const body = await readBody(req);
    return json(res, 200, clearConsoleBridgeCommand(settings, body.command || body.consoleLine || ""));
  }
  if (req.method === "GET" && pathname === "/api/status-log") {
    return json(res, 200, { path: statusLogPath, text: fs.existsSync(statusLogPath) ? fs.readFileSync(statusLogPath, "utf8") : "" });
  }
  if (req.method === "GET" && pathname === "/api/assets/status") return json(res, 200, assetLibraryStatus(settings));
  if (req.method === "GET" && pathname === "/api/character-editor/evidence") return json(res, 200, characterEditorEvidenceReport(settings));
  if (req.method === "GET" && pathname === "/api/assets/index") return json(res, 200, readAssetMetadataIndex(settings));
  if (req.method === "POST" && pathname === "/api/assets/index") return json(res, 200, buildAssetMetadataIndex(settings));
  if (req.method === "GET" && pathname === "/api/assets/relationships") {
    return json(res, 200, listAssetRelationships(settings, {
      topic: url?.searchParams?.get("topic") || "",
      query: url?.searchParams?.get("query") || "",
      confidence: url?.searchParams?.get("confidence") || "",
      evidence: url?.searchParams?.get("evidence") || "",
      limit: url?.searchParams?.get("limit") || ""
    }));
  }
  if (req.method === "POST" && pathname === "/api/assets/relationships") {
    const body = await readBody(req);
    return json(res, 200, saveAssetRelationship(settings, body));
  }
  if (req.method === "POST" && pathname === "/api/assets/relationships/session-suggestions") {
    const body = await readBody(req);
    return json(res, 200, assetSessionSuggestionReport(settings, body));
  }
  if (req.method === "POST" && pathname === "/api/assets/relationships/apply-session") {
    const body = await readBody(req);
    return json(res, 200, applyAssetSessionSuggestions(settings, body));
  }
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
  if (req.method === "GET" && pathname === "/api/runtime/installed") {
    const mods = runtimeMods(settings.UE4SSModsPath);
    return json(res, 200, { mods, summary: runtimeModsSummary(mods) });
  }
  if (req.method === "POST" && pathname === "/api/runtime/enable") {
    const body = await readBody(req);
    setRuntimeModEnabled(settings.UE4SSModsPath, body.name, true);
    writeStatus(`Dashboard enabled runtime mod '${body.name}'. Restart Windrose before relying on the changed UE4SS mod set.`);
    const mods = runtimeMods(settings.UE4SSModsPath);
    return json(res, 200, { ok: true, mods, summary: runtimeModsSummary(mods) });
  }
  if (req.method === "POST" && pathname === "/api/runtime/disable") {
    const body = await readBody(req);
    setRuntimeModEnabled(settings.UE4SSModsPath, body.name, false);
    writeStatus(`Dashboard disabled runtime mod '${body.name}'. Restart Windrose before relying on the changed UE4SS mod set.`);
    const mods = runtimeMods(settings.UE4SSModsPath);
    return json(res, 200, { ok: true, mods, summary: runtimeModsSummary(mods) });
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
  if (req.method === "POST" && pathname === "/api/mod/release-gate") {
    const body = await readBody(req);
    return json(res, 200, releaseGateReport(body.path || settings.SelectedRuntimeModPath, settings));
  }
  if (req.method === "POST" && pathname === "/api/mod/release-archive-helper") {
    const body = await readBody(req);
    return json(res, 200, releaseArchiveHelperReport(body.path || settings.SelectedRuntimeModPath, settings));
  }
  if (req.method === "POST" && pathname === "/api/mod/next-test") {
    const body = await readBody(req);
    return json(res, 200, nextTestReport(body.path || settings.SelectedRuntimeModPath, settings));
  }
  if (req.method === "POST" && pathname === "/api/mod/current-truth") {
    const body = await readBody(req);
    return json(res, 200, currentTruthReport(body.path || settings.SelectedRuntimeModPath, settings, { strict: body.strict === true }));
  }
  if (req.method === "POST" && pathname === "/api/mod/manifest-backfill") {
    const body = await readBody(req);
    return json(res, 200, manifestBackfillReport(body.path || settings.SelectedRuntimeModPath, settings));
  }
  if (req.method === "POST" && pathname === "/api/mod/manifest-backfill/apply") {
    const body = await readBody(req);
    return json(res, 200, applyManifestBackfill(body.path || settings.SelectedRuntimeModPath, settings));
  }
  if (req.method === "GET" && pathname === "/api/community-research") return json(res, 200, communityResearchReport());
  if (req.method === "POST" && pathname === "/api/mod/conflicts") {
    const body = await readBody(req);
    return json(res, 200, workspaceConflictReport(body.path || settings.SelectedRuntimeModPath, settings, { selectedOnly: body.selectedOnly !== false }));
  }
  if (req.method === "POST" && pathname === "/api/mod/install") {
    const body = await readBody(req);
    const preview = previewInstall(body.path, settings);
    const details = preview.details;
    if (!preview.canInstall) throw new Error("Install blocked by package health errors. Inspect the health check before installing.");
    const backup = body.backup === false ? null : createBackup(preview.backups, details.name);
    if (details.manifestSource === "package") {
      const installed = installManifestPackage(details, settings);
      const sessionPath = createInstallSession(settings, details, installed, { backup });
      writeStatus(`Dashboard installed manifest package '${details.manifest.id || details.name}'. Copied ${installed.copied.length} file(s). Enabled ${installed.enabledRuntimeMods.length} runtime mod(s).${backup ? ` Backup=${backup.path}` : ""}`);
      return json(res, 200, { ok: true, kind: details.kind, installed, copied: installed.copied, enabledRuntimeMods: installed.enabledRuntimeMods, backup, sessionPath, mods: runtimeMods(settings.UE4SSModsPath), paks: installedPaks(settings.PaksModsPath) });
    }
    if (details.kind === "UE4SS runtime mod" || details.kind === "ue4ss-lua" || details.kind === "ue4ss-cpp") {
      const installed = installRuntimeMod(details.root, settings.UE4SSModsPath);
      const sessionPath = createInstallSession(settings, details, { installed: [installed], copied: [{ role: "runtime-folder", to: installed.targetPath, sizeBytes: 0, sha256: "" }] }, { backup });
      writeStatus(`Dashboard installed runtime mod '${installed.name}'. Source=${installed.sourceVersion}; installed=${installed.installedVersion}; path=${installed.targetPath}${backup ? `; backup=${backup.path}` : ""}`);
      return json(res, 200, { ok: true, kind: details.kind, installed, backup, sessionPath, mods: runtimeMods(settings.UE4SSModsPath) });
    }
    if (details.kind === "Pak mod package" || details.kind === "pak-override" || details.kind === "pak-iostore") {
      const copied = installPakPackage(details.root, settings.PaksModsPath);
      const sessionPath = createInstallSession(settings, details, { copied: copied.map((item) => ({ role: "pak", to: item.path, sizeBytes: item.length, sha256: sha256File(item.path) })) }, { backup });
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
  if (!isInsideOrSame(root, candidate)) throw new Error(`Refusing path outside allowed root: ${candidate}`);
}

function isInsideOrSame(root, candidate) {
  const resolvedRoot = path.resolve(root);
  const resolvedCandidate = path.resolve(candidate);
  const normalize = (value) => process.platform === "win32" ? value.toLowerCase() : value;
  const rootForCompare = normalize(resolvedRoot);
  const candidateForCompare = normalize(resolvedCandidate);
  const rootWithSep = rootForCompare.endsWith(path.sep) ? rootForCompare : rootForCompare + path.sep;
  return candidateForCompare === rootForCompare || candidateForCompare.startsWith(rootWithSep);
}

function assertNotArchivedWorkspaceSource(candidate) {
  if (isInsideOrSame(archivedOneDriveWorkspaceDir, candidate) && !isInsideOrSame(projectDir, candidate)) {
    throw new Error(`Refusing archived OneDrive workspace mod source: ${candidate}. Use ${path.join(projectDir, "mods")} or copy reviewed files into the active C:\\Dev workspace first.`);
  }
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
      await handleApi(req, res, url.pathname, url);
    } else {
      serveStatic(res, url.pathname === "/mobile" ? "/mobile.html" : url.pathname);
    }
  } catch (error) {
    writeStatus(`Dashboard error: ${error.message}`);
    const statusCode = Number.isInteger(error.statusCode) ? error.statusCode : 500;
    json(res, statusCode, { ok: false, error: error.message });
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
