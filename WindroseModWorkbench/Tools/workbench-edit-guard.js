#!/usr/bin/env node
const fs = require("node:fs");
const path = require("node:path");
const childProcess = require("node:child_process");

const args = new Set(process.argv.slice(2));
const jsonMode = args.has("--json");
const workbenchDir = path.resolve(__dirname, "..");
const projectDir = path.resolve(workbenchDir, "..");
const settingsPath = path.join(workbenchDir, "settings.json");

const textExtensions = new Set([
  ".cmd", ".css", ".html", ".js", ".json", ".lua", ".md", ".ps1", ".txt"
]);

const corruptionPatterns = [
  { name: "bad F-to-9 token", regex: /LOG_PRE9IX|ENABLE_9ILE_LOG|CONSOLE_INTER9ACE|9indAllOf|Get9Name|9orEach|SA9E|9ILTER|O99SET|9ALLBACK|MOD_9ERSION|9ILE_LOG|9UNCTION|9ALSE/ },
  { name: "bad F-key enum", regex: /\bKey\.9(?:1|2|3|4|5|6|7|8|9|10|11|12)\b/ },
  { name: "bad f9 alias", regex: /\bfF\b/ },
  { name: "literal CRLF replacement", regex: /\$1\\\\r\\\\n/ }
];

const f12Pattern = /\bF12\b|Key\.F12|["']f12["']|=F12\b/;

const requiredDashboardFiles = [
  "Dashboard/server.js",
  "Dashboard/web/index.html",
  "Dashboard/web/app.js",
  "Dashboard/web/mobile.html",
  "Dashboard/web/mobile.js",
  "Dashboard/web/styles.css",
  "Dashboard/web/mobile.css",
  "settings.example.json"
];

const sentinelChecks = [
  ["Dashboard/server.js", ["workspaceHealth", "gitSafetyReport", "stageGitSnapshot", "handleApi", "server.listen"]],
  ["Dashboard/web/app.js", ["api", "loadWorkspaceHealth", "renderGitStatus", "boot"]],
  ["Dashboard/web/mobile.js", ["api", "renderProfiles", "loadStatus", "wireEvents"]]
];

function readSettings() {
  try {
    return JSON.parse(fs.readFileSync(settingsPath, "utf8"));
  } catch {
    return {};
  }
}

function rel(filePath) {
  const relative = path.relative(projectDir, filePath).replace(/\\/g, "/");
  return relative.startsWith("..") ? filePath : relative;
}

function isTextFile(filePath) {
  return textExtensions.has(path.extname(filePath).toLowerCase());
}

function gitTrackedFiles(relativeRoot) {
  const result = childProcess.spawnSync("git", ["ls-files", relativeRoot], {
    cwd: projectDir,
    encoding: "utf8",
    windowsHide: true,
    timeout: 15000
  });
  if (result.status !== 0) return [];
  return result.stdout.split(/\r?\n/).map((line) => line.trim()).filter(Boolean);
}

function isIgnoredDir(filePath) {
  const relative = rel(filePath).toLowerCase();
  const parts = relative.split("/");
  return parts.includes(".git")
    || parts.includes("backups")
    || parts.includes("dist")
    || parts.includes("logs")
    || parts.includes("node_modules")
    || parts.includes("packagecache")
    || parts.includes("sessions")
    || parts.includes("analysis");
}

function walkFiles(root, out = []) {
  if (!root || !fs.existsSync(root)) return out;
  const stat = fs.statSync(root);
  if (stat.isFile()) {
    if (isTextFile(root)) out.push(root);
    return out;
  }
  if (!stat.isDirectory() || isIgnoredDir(root)) return out;
  for (const entry of fs.readdirSync(root, { withFileTypes: true })) {
    const child = path.join(root, entry.name);
    if (entry.isDirectory()) {
      if (!isIgnoredDir(child)) walkFiles(child, out);
    } else if (entry.isFile() && isTextFile(child)) {
      out.push(child);
    }
  }
  return out;
}

function addModTargets(targets) {
  const modsRoot = path.join(projectDir, "mods");
  if (!fs.existsSync(modsRoot)) return;
  for (const entry of fs.readdirSync(modsRoot, { withFileTypes: true })) {
    if (!entry.isDirectory() || entry.name.startsWith("_")) continue;
    const modRoot = path.join(modsRoot, entry.name);
    for (const name of ["README.md", "CHANGELOG.md", "mod.json"]) {
      const filePath = path.join(modRoot, name);
      if (fs.existsSync(filePath)) targets.add(filePath);
    }
    for (const folder of ["files", "manifest", "source", "stage"]) {
      walkFiles(path.join(modRoot, folder)).forEach((file) => targets.add(file));
    }
  }
}

function isIgnoredRuntimeFolderName(name) {
  return /^shared$/i.test(name)
    || /(^|[._ -])backup($|[._ -])/i.test(name)
    || /\.backup-/i.test(name)
    || /^backup/i.test(name)
    || /^retired$/i.test(name);
}

function addInstalledRuntimeTargets(targets, settings) {
  const modsPath = settings.UE4SSModsPath;
  if (!modsPath || !fs.existsSync(modsPath)) return;
  for (const entry of fs.readdirSync(modsPath, { withFileTypes: true })) {
    if (!entry.isDirectory() || isIgnoredRuntimeFolderName(entry.name)) continue;
    walkFiles(path.join(modsPath, entry.name)).forEach((file) => targets.add(file));
  }
}

function addDashboardTargets(targets) {
  [
    "Dashboard/server.js",
    "Dashboard/web/app.js",
    "Dashboard/web/mobile.js",
    "Dashboard/web/index.html",
    "Dashboard/web/mobile.html",
    "Dashboard/web/styles.css",
    "README.txt",
    "settings.example.json"
  ].forEach((relative) => {
    const filePath = path.join(workbenchDir, relative);
    if (fs.existsSync(filePath)) targets.add(filePath);
  });
}

function addStandardsTargets(targets) {
  const trackedAnalysis = gitTrackedFiles("_analysis")
    .map((relative) => path.join(projectDir, relative))
    .filter((filePath) => fs.existsSync(filePath) && isTextFile(filePath));
  if (trackedAnalysis.length) {
    trackedAnalysis.forEach((filePath) => targets.add(filePath));
    return;
  }

  [
    "_analysis/windrose-chat-starter-guide.md",
    "_analysis/windrose-community-mod-standard.md",
    "_analysis/windrose-mod-release-workflow.md",
    "_analysis/windrose-release-gate-checklist.md",
    "_analysis/windrose-session-review-template.md"
  ].forEach((relative) => {
    const filePath = path.join(projectDir, relative);
    if (fs.existsSync(filePath)) targets.add(filePath);
  });
}

function collectTargets(settings) {
  const targets = new Set();
  addDashboardTargets(targets);
  addModTargets(targets);
  addStandardsTargets(targets);
  addInstalledRuntimeTargets(targets, settings);
  return [...targets].sort((a, b) => rel(a).localeCompare(rel(b)));
}

function isRuntimeControlFile(filePath) {
  const relative = rel(filePath).toLowerCase();
  const name = path.basename(filePath).toLowerCase();
  if (name === "changelog.md") return false;
  if (/^windrosemodworkbench\/dashboard\/server\.js$/.test(relative)) return true;
  if (/^windrosemodworkbench\/dashboard\/web\/(app|mobile)\.js$/.test(relative)) return true;
  if (/^mods\/[^/]+\/(files|source|stage|manifest)\//.test(relative)) return true;
  if (/^c:[/\\]program files \(x86\)[/\\]steam[/\\]steamapps[/\\]common[/\\]windrose/i.test(filePath)) return true;
  return false;
}

function isAllowedF12Reservation(lines, index) {
  const context = lines.slice(Math.max(0, index - 2), Math.min(lines.length, index + 3)).join(" ");
  return /reserved for Steam screenshots/i.test(context)
    || /reservedHotkeys/i.test(context)
    || /F12 (?:staying )?unbound/i.test(context)
    || /keeps F12 free/i.test(context)
    || /F12 free/i.test(context)
    || /F12 is intentionally unused/i.test(context)
    || /F12 reservation/i.test(context);
}

function scanTextFile(filePath, items) {
  let text = "";
  try {
    const stat = fs.statSync(filePath);
    if (stat.size > 2 * 1024 * 1024) return;
    text = fs.readFileSync(filePath, "utf8");
  } catch (error) {
    items.push({ level: "warning", path: rel(filePath), message: `Could not read file: ${error.message}` });
    return;
  }

  const lines = text.split(/\r?\n/);
  lines.forEach((line, index) => {
    for (const pattern of corruptionPatterns) {
      if (pattern.regex.test(line)) {
        items.push({
          level: "error",
          path: rel(filePath),
          line: index + 1,
          message: `Possible broad-edit corruption: ${pattern.name}`
        });
      }
    }
    if (isRuntimeControlFile(filePath) && f12Pattern.test(line) && !isAllowedF12Reservation(lines, index)) {
      items.push({
        level: "error",
        path: rel(filePath),
        line: index + 1,
        message: "F12 appears in active runtime/dashboard controls"
      });
    }
  });
}

function runNodeCheck(relativePath, items) {
  const filePath = path.join(workbenchDir, relativePath);
  if (!fs.existsSync(filePath)) return;
  const result = childProcess.spawnSync(process.execPath, ["--check", filePath], {
    cwd: projectDir,
    encoding: "utf8",
    windowsHide: true,
    timeout: 15000
  });
  if (result.error) {
    items.push({ level: "error", path: rel(filePath), message: `Node syntax check failed to run: ${result.error.message}` });
  } else if (result.status !== 0) {
    items.push({
      level: "error",
      path: rel(filePath),
      message: `Node syntax check failed: ${(result.stderr || result.stdout || "").trim()}`
    });
  }
}

function checkDashboardShape(items) {
  for (const relative of requiredDashboardFiles) {
    const filePath = path.join(workbenchDir, relative);
    if (!fs.existsSync(filePath)) {
      items.push({ level: "error", path: rel(filePath), message: "Required dashboard file is missing." });
    }
  }

  const indexPath = path.join(workbenchDir, "Dashboard/web/index.html");
  if (fs.existsSync(indexPath)) {
    const index = fs.readFileSync(indexPath, "utf8");
    if (!index.includes("/app.js")) items.push({ level: "error", path: rel(indexPath), message: "Dashboard page no longer references /app.js." });
    if (!index.includes("/styles.css")) items.push({ level: "error", path: rel(indexPath), message: "Dashboard page no longer references /styles.css." });
  }

  const mobilePath = path.join(workbenchDir, "Dashboard/web/mobile.html");
  if (fs.existsSync(mobilePath)) {
    const mobile = fs.readFileSync(mobilePath, "utf8");
    if (!mobile.includes("/mobile.js")) items.push({ level: "error", path: rel(mobilePath), message: "Mobile page no longer references /mobile.js." });
    if (!mobile.includes("/mobile.css")) items.push({ level: "error", path: rel(mobilePath), message: "Mobile page no longer references /mobile.css." });
  }

  for (const [relative, sentinels] of sentinelChecks) {
    const filePath = path.join(workbenchDir, relative);
    if (!fs.existsSync(filePath)) continue;
    const text = fs.readFileSync(filePath, "utf8");
    for (const sentinel of sentinels) {
      if (!text.includes(sentinel)) {
        items.push({ level: "error", path: rel(filePath), message: `Dashboard sentinel is missing: ${sentinel}` });
      }
    }
  }

  const examplePath = path.join(workbenchDir, "settings.example.json");
  if (fs.existsSync(examplePath)) {
    try {
      JSON.parse(fs.readFileSync(examplePath, "utf8"));
    } catch (error) {
      items.push({ level: "error", path: rel(examplePath), message: `settings.example.json is not valid JSON: ${error.message}` });
    }
  }
}

function readUe4ssModLines(filePath) {
  if (!fs.existsSync(filePath)) return [];
  const raw = fs.readFileSync(filePath, "utf8").replace(/([01])[ \t]*(?=[A-Za-z0-9_]+\s*:)/g, "$1\r\n");
  return raw.split(/\r?\n/).map((line) => line.trim()).filter(Boolean);
}

function checkRuntimeModLists(settings, items) {
  const modsPath = settings.UE4SSModsPath;
  if (!modsPath || !fs.existsSync(modsPath)) return;
  for (const fileName of ["mods.txt", "enabled.txt"]) {
    const target = path.join(modsPath, fileName);
    if (!fs.existsSync(target)) continue;
    const lines = readUe4ssModLines(target);
    const entries = lines.filter((line) => /^\s*[^:]+?\s*:\s*\S+\s*$/.test(line));
    if (lines.length && !entries.length) {
      items.push({ level: "error", path: rel(target), message: `${fileName} exists but no enabled entries parsed.` });
    }
  }
}

function runGuard() {
  const settings = readSettings();
  const items = [];
  for (const filePath of collectTargets(settings)) scanTextFile(filePath, items);
  checkDashboardShape(items);
  runNodeCheck("Dashboard/server.js", items);
  runNodeCheck("Dashboard/web/app.js", items);
  runNodeCheck("Dashboard/web/mobile.js", items);
  checkRuntimeModLists(settings, items);

  const errors = items.filter((item) => item.level === "error").length;
  const warnings = items.filter((item) => item.level === "warning").length;
  return {
    ok: errors === 0,
    checkedUtc: new Date().toISOString(),
    projectDir,
    counts: { errors, warnings, info: items.filter((item) => item.level === "info").length },
    items
  };
}

const result = runGuard();
if (jsonMode) {
  process.stdout.write(`${JSON.stringify(result, null, 2)}\n`);
} else {
  console.log(result.ok ? "Workbench edit guard passed." : "Workbench edit guard found problems.");
  for (const item of result.items) {
    const where = [item.path, item.line ? `line ${item.line}` : ""].filter(Boolean).join(":");
    console.log(`${item.level.toUpperCase()} ${where ? `${where} ` : ""}${item.message}`);
  }
}
process.exit(result.ok ? 0 : 1);
