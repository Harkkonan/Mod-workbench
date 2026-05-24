#!/usr/bin/env node
const fs = require("node:fs");
const path = require("node:path");

const workbenchDir = path.resolve(__dirname, "..");
const defaultProjectDir = path.resolve(workbenchDir, "..");

function normalizePathText(value) {
  return String(value || "").replace(/\\/g, "/").replace(/\/+$/, "");
}

function relFromProject(projectDir, itemPath) {
  if (!itemPath) return "";
  const relative = path.relative(projectDir, itemPath).replace(/\\/g, "/");
  return relative.startsWith("..") ? itemPath : relative;
}

function isInsideOrSame(parent, child) {
  const relative = path.relative(parent, child);
  return relative === "" || (!!relative && !relative.startsWith("..") && !path.isAbsolute(relative));
}

function readText(filePath, maxBytes = 2 * 1024 * 1024) {
  try {
    if (!filePath || !fs.existsSync(filePath)) return "";
    const stat = fs.statSync(filePath);
    if (stat.size > maxBytes) return "";
    return fs.readFileSync(filePath, "utf8");
  } catch {
    return "";
  }
}

function readJson(filePath) {
  const text = readText(filePath);
  if (!text) return null;
  try {
    return JSON.parse(text);
  } catch {
    return null;
  }
}

function firstExisting(paths) {
  return paths.find((item) => item && fs.existsSync(item)) || "";
}

function walkFiles(root, predicate, maxDepth = 5, out = [], depth = 0) {
  if (!root || !fs.existsSync(root) || depth > maxDepth) return out;
  let stat;
  try {
    stat = fs.statSync(root);
  } catch {
    return out;
  }
  if (stat.isFile()) {
    if (!predicate || predicate(root)) out.push(root);
    return out;
  }
  if (!stat.isDirectory()) return out;
  for (const entry of fs.readdirSync(root, { withFileTypes: true })) {
    const child = path.join(root, entry.name);
    if (entry.isDirectory()) walkFiles(child, predicate, maxDepth, out, depth + 1);
    else if (entry.isFile() && (!predicate || predicate(child))) out.push(child);
  }
  return out;
}

function discoverModRoots(projectDir) {
  const modsRoot = path.join(projectDir, "mods");
  if (!fs.existsSync(modsRoot)) return [];
  return fs.readdirSync(modsRoot, { withFileTypes: true })
    .filter((entry) => entry.isDirectory() && !entry.name.startsWith("_"))
    .map((entry) => path.join(modsRoot, entry.name))
    .filter((root) => fs.existsSync(path.join(root, "manifest", "mod.json")) || fs.existsSync(path.join(root, "mod.json")) || fs.existsSync(path.join(root, "README.md")))
    .sort((a, b) => path.basename(a).localeCompare(path.basename(b)));
}

function findModRoot(projectDir, inputPath) {
  if (!inputPath) return "";
  const resolved = path.resolve(path.isAbsolute(inputPath) ? inputPath : path.join(projectDir, inputPath));
  let current = fs.existsSync(resolved) && fs.statSync(resolved).isFile() ? path.dirname(resolved) : resolved;
  const modsRoot = path.join(projectDir, "mods");
  while (current && isInsideOrSame(projectDir, current)) {
    if (fs.existsSync(path.join(current, "manifest", "mod.json")) || fs.existsSync(path.join(current, "mod.json"))) return current;
    if (path.dirname(current) === modsRoot) return current;
    const parent = path.dirname(current);
    if (parent === current) break;
    current = parent;
  }
  return resolved;
}

function selectedModRoots(projectDir, options = {}) {
  const roots = discoverModRoots(projectDir);
  if (options.path) return [findModRoot(projectDir, options.path)].filter(Boolean);
  if (options.mod) {
    const query = String(options.mod || "").toLowerCase();
    return roots.filter((root) => {
      const manifest = readJson(path.join(root, "manifest", "mod.json")) || readJson(path.join(root, "mod.json")) || {};
      return [
        path.basename(root),
        manifest.id,
        manifest.displayName,
        manifest.workbenchBuild,
        manifest.version
      ].filter(Boolean).some((value) => String(value).toLowerCase() === query);
    });
  }
  return roots;
}

function fieldLine(text, label) {
  const escaped = label.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
  const match = new RegExp(`^\\s*(?:[-*]\\s*)?${escaped}:\\s*(.+)$`, "im").exec(text || "");
  return match ? match[1].trim().replace(/^`|`$/g, "") : "";
}

function parseCurrentState(text) {
  return {
    currentBuild: fieldLine(text, "Current build"),
    currentRoute: fieldLine(text, "Current route"),
    releaseState: fieldLine(text, "Release state"),
    evidenceConfidence: fieldLine(text, "Evidence confidence"),
    humanConfirmationRequired: fieldLine(text, "Human confirmation required"),
    humanProofType: fieldLine(text, "Human proof type")
  };
}

function buildTokens(manifest) {
  const tokens = new Set();
  const version = String(manifest?.version || "").trim();
  const build = String(manifest?.workbenchBuild || "").trim();
  if (build) {
    tokens.add(build);
    const simple = /^v?\d+(?:\.\d+)*/i.exec(build);
    if (simple) tokens.add(simple[0].startsWith("v") ? simple[0] : `v${simple[0]}`);
  }
  if (version) {
    tokens.add(version);
    tokens.add(version.startsWith("v") ? version : `v${version}`);
  }
  return [...tokens].filter(Boolean);
}

function containsToken(text, tokens) {
  const lower = String(text || "").toLowerCase();
  return tokens.some((token) => lower.includes(String(token || "").toLowerCase()));
}

function latestSummary(root) {
  const summaries = walkFiles(path.join(root, "sessions"), (file) => /summary\.md$/i.test(file), 6)
    .map((file) => {
      const stat = fs.statSync(file);
      const text = readText(file, 512 * 1024);
      const title = (/^#\s+(.+)$/m.exec(text || "") || [])[1] || path.basename(path.dirname(file));
      return { path: file, relativePath: "", title, text, mtimeMs: stat.mtimeMs, updatedUtc: stat.mtime.toISOString() };
    })
    .sort((a, b) => b.mtimeMs - a.mtimeMs);
  return summaries[0] || null;
}

function tableRowFor(text, modFolder, manifest) {
  const candidates = [modFolder, manifest?.id, manifest?.displayName].filter(Boolean).map((value) => String(value).toLowerCase());
  return (text || "").split(/\r?\n/).find((line) => {
    const lower = line.toLowerCase();
    return line.startsWith("|") && candidates.some((candidate) => lower.includes(`\`${candidate}\``) || lower.includes(`| ${candidate} `));
  }) || "";
}

function currentGoalLines(text) {
  return (text || "").split(/\r?\n/).slice(0, 80).filter((line) => /current (goal|route|truth|state)|current-status|status banner/i.test(line));
}

function levelFor(options, level) {
  if (options.strict && level === "warning") return "error";
  return level;
}

function addFinding(findings, options, level, category, message, extra = {}) {
  findings.push({ level: levelFor(options, level), category, message, ...extra });
}

function inspectModCurrentTruth(projectDir, root, options = {}) {
  const manifestPath = firstExisting([path.join(root, "manifest", "mod.json"), path.join(root, "mod.json")]);
  const manifest = readJson(manifestPath) || {};
  const rootManifestPath = path.join(root, "mod.json");
  const rootManifest = rootManifestPath !== manifestPath ? readJson(rootManifestPath) : null;
  const folder = path.basename(root);
  const tokens = buildTokens(manifest);
  const findings = [];
  const currentStatePath = path.join(root, "CURRENT-STATE.md");
  const currentStateText = readText(currentStatePath);
  const currentState = parseCurrentState(currentStateText);
  const readmePath = firstExisting([path.join(root, "README.md"), path.join(root, "README.txt")]);
  const readmeText = readText(readmePath);
  const readmeBuild = (/Current workbench build:\s*`?([^`\r\n]+)/i.exec(readmeText || "") || [])[1]?.trim() || "";
  const latest = latestSummary(root);
  const auditPath = path.join(projectDir, "_analysis", "windrose-mod-release-readiness-audit.md");
  const decisionPath = path.join(projectDir, "_analysis", "windrose-mod-decision-index.md");
  const auditRow = tableRowFor(readText(auditPath), folder, manifest);
  const decisionRow = tableRowFor(readText(decisionPath), folder, manifest);
  const nextStepPath = folder === "PirateTreasureDelusion" ? path.join(projectDir, "_analysis", "pirate-treasure-delusion-next-step-plan.md") : "";
  const nextStepText = readText(nextStepPath);
  const nextStepCurrentLines = currentGoalLines(nextStepText);

  if (!manifestPath) addFinding(findings, options, "error", "manifest", "No manifest/mod.json or root mod.json was found.", { path: relFromProject(projectDir, root) });
  if (!fs.existsSync(currentStatePath)) {
    addFinding(
      findings,
      options,
      folder === "PirateTreasureDelusion" ? "warning" : "info",
      "current-state",
      folder === "PirateTreasureDelusion"
        ? "PTD pilot is missing CURRENT-STATE.md."
        : "No CURRENT-STATE.md exists yet; this mod has not opted into the current-truth card workflow.",
      { path: relFromProject(projectDir, currentStatePath) }
    );
  } else {
    if (!currentState.currentBuild) addFinding(findings, options, "warning", "current-state", "CURRENT-STATE.md is missing a parseable 'Current build:' line.", { path: relFromProject(projectDir, currentStatePath) });
    else if (manifest.workbenchBuild && currentState.currentBuild !== manifest.workbenchBuild) {
      addFinding(findings, options, "warning", "drift", `CURRENT-STATE.md build '${currentState.currentBuild}' does not match manifest workbenchBuild '${manifest.workbenchBuild}'.`, { path: relFromProject(projectDir, currentStatePath) });
    }
    if (/^yes\b/i.test(currentState.humanConfirmationRequired || "")) {
      addFinding(findings, options, "info", "human-confirmation", `Human confirmation required: ${currentState.humanProofType || "visual/player-feel proof"}.`, { path: relFromProject(projectDir, currentStatePath) });
    }
  }

  if (readmePath && manifest.workbenchBuild && readmeBuild && readmeBuild !== manifest.workbenchBuild) {
    addFinding(findings, options, "warning", "drift", `README current build '${readmeBuild}' does not match manifest workbenchBuild '${manifest.workbenchBuild}'.`, { path: relFromProject(projectDir, readmePath) });
  }
  if (rootManifest && (rootManifest.version !== manifest.version || rootManifest.workbenchBuild !== manifest.workbenchBuild)) {
    addFinding(findings, options, "warning", "drift", "Root mod.json mirror does not match manifest/mod.json version or workbenchBuild.", { path: relFromProject(projectDir, rootManifestPath) });
  }
  if (latest && tokens.length && !containsToken(`${latest.title}\n${latest.path}\n${latest.text.slice(0, 4000)}`, tokens)) {
    addFinding(findings, options, "warning", "drift", "Latest session summary does not mention the current manifest version/build token.", { path: relFromProject(projectDir, latest.path) });
  }
  if (auditRow && tokens.length && !containsToken(auditRow, tokens)) {
    addFinding(findings, options, "warning", "drift", "Release-readiness audit row does not mention the current manifest version/build token.", { path: relFromProject(projectDir, auditPath) });
  }
  if (decisionRow && tokens.length && !containsToken(decisionRow, tokens)) {
    addFinding(findings, options, "warning", "drift", "Decision index row does not mention the current manifest version/build token.", { path: relFromProject(projectDir, decisionPath) });
  }
  if (nextStepPath && fs.existsSync(nextStepPath) && tokens.length) {
    const currentLinesText = nextStepCurrentLines.join("\n");
    if (currentLinesText && !containsToken(currentLinesText, tokens)) {
      addFinding(findings, options, "warning", "drift", "Next-step plan current-goal/status lines do not mention the current manifest version/build token.", { path: relFromProject(projectDir, nextStepPath) });
    }
  }

  if (!findings.some((item) => ["error", "warning"].includes(item.level))) {
    addFinding(findings, options, "ok", "current-truth", "Current-truth sources are aligned for this mod.");
  }

  const counts = {
    errors: findings.filter((item) => item.level === "error").length,
    warnings: findings.filter((item) => item.level === "warning").length,
    info: findings.filter((item) => item.level === "info").length,
    ok: findings.filter((item) => item.level === "ok").length
  };
  return {
    folder,
    displayName: manifest.displayName || manifest.id || folder,
    id: manifest.id || folder,
    modRoot: relFromProject(projectDir, root),
    manifestPath: relFromProject(projectDir, manifestPath),
    version: manifest.version || "",
    workbenchBuild: manifest.workbenchBuild || "",
    releaseChannel: manifest.releaseChannel || "",
    confidence: manifest.confidence || "",
    currentState: {
      exists: fs.existsSync(currentStatePath),
      path: relFromProject(projectDir, currentStatePath),
      ...currentState
    },
    sources: {
      readme: readmePath ? { path: relFromProject(projectDir, readmePath), currentBuild: readmeBuild } : null,
      latestSession: latest ? { path: relFromProject(projectDir, latest.path), title: latest.title, updatedUtc: latest.updatedUtc } : null,
      audit: auditRow ? { path: relFromProject(projectDir, auditPath), row: auditRow } : null,
      decisionIndex: decisionRow ? { path: relFromProject(projectDir, decisionPath), row: decisionRow } : null,
      nextStepPlan: nextStepPath && fs.existsSync(nextStepPath) ? { path: relFromProject(projectDir, nextStepPath), currentLines: nextStepCurrentLines } : null
    },
    findings,
    counts,
    status: counts.errors ? "error" : counts.warnings ? "warning" : "ok"
  };
}

function runCurrentTruthDrift(options = {}) {
  const projectDir = path.resolve(options.projectDir || defaultProjectDir);
  const strict = options.strict === true;
  const roots = selectedModRoots(projectDir, options);
  const mods = roots.map((root) => inspectModCurrentTruth(projectDir, root, { ...options, strict }));
  const counts = {
    mods: mods.length,
    errors: mods.reduce((sum, mod) => sum + (mod.counts?.errors || 0), 0),
    warnings: mods.reduce((sum, mod) => sum + (mod.counts?.warnings || 0), 0),
    info: mods.reduce((sum, mod) => sum + (mod.counts?.info || 0), 0),
    ok: mods.reduce((sum, mod) => sum + (mod.counts?.ok || 0), 0),
    missingCurrentState: mods.filter((mod) => !mod.currentState.exists).length,
    humanConfirmationRequired: mods.filter((mod) => /^yes\b/i.test(mod.currentState.humanConfirmationRequired || "")).length
  };
  const ok = counts.errors === 0 && (!strict || counts.warnings === 0);
  return {
    ok,
    status: counts.errors ? "error" : counts.warnings ? "warning" : "ok",
    checkedUtc: new Date().toISOString(),
    projectDir,
    strict,
    selected: {
      path: options.path || "",
      mod: options.mod || ""
    },
    counts,
    mods
  };
}

function argValue(args, name) {
  const index = args.indexOf(name);
  return index >= 0 ? args[index + 1] || "" : "";
}

function printText(report) {
  const label = report.status === "ok" ? "Current-truth drift check passed."
    : report.status === "warning" ? "Current-truth drift check found cautions."
      : "Current-truth drift check found blockers.";
  console.log(label);
  console.log(`Mods: ${report.counts.mods}  Errors: ${report.counts.errors}  Warnings: ${report.counts.warnings}  Info: ${report.counts.info}`);
  for (const mod of report.mods) {
    console.log("");
    console.log(`${mod.displayName} (${mod.modRoot})`);
    console.log(`  Build: ${mod.version || "missing"} | ${mod.workbenchBuild || "missing"} | ${mod.releaseChannel || "missing"} / ${mod.confidence || "missing"}`);
    for (const item of mod.findings) {
      const where = item.path ? ` | ${item.path}` : "";
      console.log(`  ${item.level.toUpperCase()} ${item.category}: ${item.message}${where}`);
    }
  }
}

if (require.main === module) {
  const args = process.argv.slice(2);
  const report = runCurrentTruthDrift({
    path: argValue(args, "--path"),
    mod: argValue(args, "--mod"),
    json: args.includes("--json"),
    strict: args.includes("--strict")
  });
  if (args.includes("--json")) process.stdout.write(`${JSON.stringify(report, null, 2)}\n`);
  else printText(report);
  process.exit(report.ok ? 0 : 1);
}

module.exports = {
  runCurrentTruthDrift,
  inspectModCurrentTruth
};
