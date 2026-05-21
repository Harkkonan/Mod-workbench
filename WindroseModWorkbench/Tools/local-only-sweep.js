#!/usr/bin/env node
const fs = require("node:fs");
const path = require("node:path");
const childProcess = require("node:child_process");

const args = process.argv.slice(2);
const jsonMode = args.includes("--json");
const workbenchDir = path.resolve(__dirname, "..");
const projectDir = path.resolve(workbenchDir, "..");

function argValue(name, fallback = "") {
  const index = args.indexOf(name);
  if (index < 0) return fallback;
  return args[index + 1] || fallback;
}

function normalizeRelative(value) {
  return String(value || "").replace(/\\/g, "/").replace(/^\.\/+/, "");
}

function relFromProject(filePath) {
  const relative = path.relative(projectDir, filePath).replace(/\\/g, "/");
  return relative.startsWith("..") ? filePath : relative;
}

function runGit(gitArgs, options = {}) {
  const result = childProcess.spawnSync("git", ["-C", projectDir, ...gitArgs], {
    cwd: projectDir,
    encoding: "utf8",
    input: options.input || undefined,
    windowsHide: true,
    maxBuffer: 8 * 1024 * 1024
  });
  if (result.error) return { ok: false, stdout: "", stderr: result.error.message, status: 1 };
  return { ok: result.status === 0, stdout: result.stdout || "", stderr: result.stderr || "", status: result.status };
}

function gitLines(gitArgs) {
  const result = runGit(gitArgs);
  if (!result.ok) return [];
  return result.stdout.split(/\r?\n/).map((line) => normalizeRelative(line.trim())).filter(Boolean);
}

function parseStatusPath(line) {
  const raw = String(line || "").slice(3).trim();
  return normalizeRelative(raw.includes(" -> ") ? raw.split(" -> ").pop() : raw);
}

function gitIgnoredPaths(paths) {
  if (!paths.length) return new Set();
  const result = runGit(["check-ignore", "--stdin"], { input: `${paths.join("\n")}\n` });
  if (!result.stdout) return new Set();
  return new Set(result.stdout.split(/\r?\n/).map((line) => normalizeRelative(line.trim())).filter(Boolean));
}

function localOnlyDirectoryReason(projectRelative, rootRelative) {
  const project = normalizeRelative(projectRelative).toLowerCase();
  const rooted = normalizeRelative(rootRelative).toLowerCase();
  const combined = `${project}\n${rooted}`;
  if (/^(local|scratch)(\/|$)/i.test(project)) return "local scratch/evidence folder";
  if (/^tools\/windrose character editor(\/|$)/i.test(project)) return "local Character Editor tool copy";
  if (/^windrosemodworkbench\/dashboard\/logs(\/|$)/i.test(project)) return "dashboard runtime log folder";
  if (/(^|\/)(fmodel|fmod|output\/exports|_extracted)(\/|$)/i.test(combined)) return "raw FModel or extracted game asset folder";
  if (/(^|\/)(saveprofiles|savegames|steam\/userdata|userdata)(\/|$)/i.test(combined)) return "private save or Steam account data folder";
  if (/(^|\/)(agent edit|character-editor-agent|charactereditoragent|presets|raw)(\/|$)/i.test(combined)) return "private Character Editor Agent raw export or preset folder";
  if (/^_analysis\/(windroseassetlibrary|windrosecompanion|uploaded-mods)(\/|$)/i.test(project)) return "local-only research, companion, or uploaded package evidence";
  if (/^_analysis\/windrosemodworkbench\/sessions(\/|$)/i.test(project)) return "generated Workbench session evidence";
  if (/^windrosemodworkbench\/(backups|packagecache)(\/|$)/i.test(project)) return "Workbench generated backup/cache folder";
  if (/(^|\/)(_local_crash_dumps|crashdumps|crash-dumps)(\/|$)/i.test(combined)) return "crash dump evidence folder";
  return "";
}

function localOnlyFileReason(projectRelative, rootRelative, manifestFileSet, mode) {
  const project = normalizeRelative(projectRelative);
  const rooted = normalizeRelative(rootRelative);
  const lowerProject = project.toLowerCase();
  const lowerRoot = rooted.toLowerCase();
  const ext = path.extname(lowerProject);
  const listed = manifestFileSet.has(lowerRoot);

  if (/^_analysis\/(windroseassetlibrary|windrosecompanion|uploaded-mods)\//i.test(lowerProject)) return "local-only research, companion, or uploaded package evidence";
  if (/^_analysis\/windrosemodworkbench\/sessions\//i.test(lowerProject)) return "generated Workbench session evidence";
  if (/^windrosemodworkbench\/(backups|packagecache)\//i.test(lowerProject)) return "Workbench generated backup/cache";
  if (/(^|\/)(agent edit|character-editor-agent|charactereditoragent|presets|raw)\//i.test(`${lowerProject}\n${lowerRoot}`)) return "private Character Editor Agent raw export or preset data";
  if (/(^|\/)(fmodel|fmod|output\/exports|_extracted)\//i.test(`${lowerProject}\n${lowerRoot}`)) return "raw FModel or extracted game asset export";
  if (/(^|\/)(saveprofiles|savegames|steam\/userdata|userdata)\//i.test(`${lowerProject}\n${lowerRoot}`)) return "private save or Steam account data";
  if (/(^|\/)dist\/(?!\.gitkeep$)/i.test(lowerRoot) || /^mods\/[^/]+\/dist\/(?!\.gitkeep$)/i.test(lowerProject)) return "generated package output in dist";
  if (/(^|\/)settings\.json$/i.test(lowerProject) || /(^|\/)settings\.json$/i.test(lowerRoot)) return "machine-specific settings file";
  if (/(^|\/)ue4ss\.log$/i.test(lowerProject) || /(^|\/)ue4ss\.log$/i.test(lowerRoot)) return "copied UE4SS game log";
  if (ext === ".dmp") return "crash dump";
  if (ext === ".log") return "runtime or tool log";
  if ([".uasset", ".uexp", ".ubulk"].includes(ext)) return "raw cooked game asset file";
  if ([".sav", ".save", ".savegame", ".sqlite", ".db", ".rocksdb"].includes(ext)) return "private save or database file";
  if ([".zip", ".7z", ".rar"].includes(ext)) return "generated archive/package output";
  if ([".pak", ".ucas", ".utoc"].includes(ext)) {
    if (mode === "release" && listed) return "";
    return mode === "release" ? "package sidecar is not listed in mod.json files" : "generated pak/IoStore sidecar";
  }
  if ([".exe", ".dll", ".pdb"].includes(ext)) {
    if (mode === "release" && listed) return "";
    return "binary/tool artifact";
  }
  if (/\b[a-f0-9]{32}\b/i.test(rooted) && /(save|agent|character|profile|export|backup)/i.test(rooted)) return "private save UUID or raw export identifier";
  return "";
}

function loadManifestFileSet(root) {
  const candidates = [path.join(root, "mod.json"), path.join(root, "manifest", "mod.json")];
  for (const candidate of candidates) {
    if (!fs.existsSync(candidate)) continue;
    try {
      const manifest = JSON.parse(fs.readFileSync(candidate, "utf8"));
      const files = new Set();
      for (const entry of manifest.files || []) {
        const relativePath = normalizeRelative(entry?.relativePath || "").toLowerCase();
        if (relativePath) files.add(relativePath);
      }
      return files;
    } catch {
      return new Set();
    }
  }
  return new Set();
}

function shouldSkipDirectoryName(name) {
  return [".git", "node_modules", ".vs", ".idea", ".vscode"].includes(String(name || "").toLowerCase());
}

function collectCandidates(root, maxDepth) {
  const candidates = [];
  const resolvedRoot = path.resolve(root);
  function walk(current, depth) {
    if (!fs.existsSync(current) || depth > maxDepth) return;
    let stat;
    try {
      stat = fs.statSync(current);
    } catch {
      return;
    }
    const projectRelative = relFromProject(current);
    const rootRelative = path.relative(resolvedRoot, current).replace(/\\/g, "/") || ".";
    if (stat.isFile()) {
      candidates.push({ type: "file", path: current, projectRelative, rootRelative });
      return;
    }
    if (!stat.isDirectory()) return;
    if (depth > 0) {
      const dirReason = localOnlyDirectoryReason(projectRelative, rootRelative);
      if (dirReason) {
        candidates.push({ type: "directory", path: current, projectRelative, rootRelative, reason: dirReason });
        return;
      }
    }
    for (const entry of fs.readdirSync(current, { withFileTypes: true })) {
      if (entry.isDirectory() && shouldSkipDirectoryName(entry.name)) continue;
      walk(path.join(current, entry.name), depth + 1);
    }
  }
  walk(resolvedRoot, 0);
  return candidates;
}

function findingLevel(relativePath, reason, mode, sets) {
  if (mode === "release") return "error";
  if (sets.staged.has(relativePath)) return "error";
  if (sets.tracked.has(relativePath)) return "error";
  if (sets.changed.has(relativePath) && !sets.ignored.has(relativePath)) return "warning";
  if (!sets.ignored.has(relativePath)) return "warning";
  return "info";
}

function runSweep() {
  const mode = String(argValue("--mode", "") || "pre-commit").toLowerCase();
  const pathArg = argValue("--path", "");
  const scanRoot = pathArg ? path.resolve(path.isAbsolute(pathArg) ? pathArg : path.join(projectDir, pathArg)) : projectDir;
  const maxDepth = Number(argValue("--max-depth", mode === "release" ? "8" : "7")) || 7;
  const manifestFileSet = mode === "release" ? loadManifestFileSet(scanRoot) : new Set();
  const staged = new Set(gitLines(["diff", "--cached", "--name-only"]));
  const tracked = new Set(gitLines(["ls-files"]));
  const changed = new Set(runGit(["status", "--porcelain=v1", "-uall"]).stdout.split(/\r?\n/).map(parseStatusPath).filter(Boolean));
  const candidates = collectCandidates(scanRoot, maxDepth);
  const relativeCandidates = candidates.map((item) => normalizeRelative(item.projectRelative));
  const ignored = gitIgnoredPaths(relativeCandidates);
  const sets = { staged, tracked, changed, ignored };
  const items = [];
  const seen = new Set();

  for (const candidate of candidates) {
    const projectRelative = normalizeRelative(candidate.projectRelative);
    const rootRelative = normalizeRelative(candidate.rootRelative === "." ? "" : candidate.rootRelative);
    const reason = candidate.reason || localOnlyFileReason(projectRelative, rootRelative, manifestFileSet, mode);
    if (!reason) continue;
    const key = `${projectRelative}|${reason}`;
    if (seen.has(key)) continue;
    seen.add(key);
    const item = {
      level: findingLevel(projectRelative, reason, mode, sets),
      path: projectRelative,
      rootRelativePath: rootRelative,
      type: candidate.type,
      reason,
      git: {
        staged: staged.has(projectRelative),
        tracked: tracked.has(projectRelative),
        changed: changed.has(projectRelative),
        ignored: ignored.has(projectRelative)
      }
    };
    items.push(item);
  }

  items.sort((a, b) => {
    const weight = { error: 0, warning: 1, info: 2, ok: 3 };
    return (weight[a.level] ?? 9) - (weight[b.level] ?? 9) || a.path.localeCompare(b.path);
  });
  const counts = {
    errors: items.filter((item) => item.level === "error").length,
    warnings: items.filter((item) => item.level === "warning").length,
    info: items.filter((item) => item.level === "info").length,
    filesScanned: candidates.filter((item) => item.type === "file").length,
    directoriesFlagged: items.filter((item) => item.type === "directory").length
  };
  return {
    ok: counts.errors === 0,
    ready: counts.errors === 0 && counts.warnings === 0,
    checkedUtc: new Date().toISOString(),
    mode,
    projectDir,
    scanRoot,
    relativeScanRoot: relFromProject(scanRoot),
    maxDepth,
    counts,
    items
  };
}

const result = runSweep();
if (jsonMode) {
  process.stdout.write(`${JSON.stringify(result, null, 2)}\n`);
} else {
  const summary = result.ok
    ? (result.counts.warnings ? "Local-only sweep passed with cautions." : "Local-only sweep passed.")
    : "Local-only sweep found blockers.";
  console.log(summary);
  console.log(`Mode: ${result.mode}`);
  console.log(`Scanned: ${result.relativeScanRoot || "."}`);
  console.log(`Errors: ${result.counts.errors}  Warnings: ${result.counts.warnings}  Info: ${result.counts.info}`);
  for (const item of result.items.slice(0, 120)) {
    const git = item.git?.staged ? "staged" : item.git?.tracked ? "tracked" : item.git?.changed ? "changed" : item.git?.ignored ? "ignored" : "unignored";
    console.log(`${item.level.toUpperCase()} ${item.path} | ${item.reason} | ${git}`);
  }
  if (result.items.length > 120) console.log(`... ${result.items.length - 120} more finding(s) omitted.`);
}
process.exit(result.ok ? 0 : 1);
