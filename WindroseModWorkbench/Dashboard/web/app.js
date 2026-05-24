const state = {
  settings: null,
  inspected: null,
  preview: null,
  releaseGate: null,
  releaseArchiveHelper: null,
  conflictReport: null,
  nextTest: null,
  currentTruth: null,
  decisionIndex: null,
  retiredCleanup: null,
  communityResearch: null,
  manifestBackfill: null,
  sources: [],
  projectLogText: "",
  assetResults: [],
  selectedAssetPath: "",
  assetIndex: null,
  savedSearches: [],
  currentAssetSearch: null,
  characterEditorEvidence: null,
  assetRelationships: null,
  assetRelationshipRows: [],
  assetSessionSuggestions: null,
  editingAssetRelationshipKey: "",
  workspaceHealth: null,
  assetRequest: null,
  assetBusy: false,
  consoleBridge: null,
  mobileInfo: null,
  debugArtifacts: null,
  ue4ssSafety: null,
  profileMarkers: null,
  gameplayTestPrep: null,
  gameplaySession: null,
  sessionHistory: null,
  openedSessionHistory: null,
  gitStatus: null,
  localOnlySweep: null,
  projectDir: ""
};

const workshopCharmCatalog = {
  "placeholder-compass": {
    mark: "Q",
    label: "Quest Charm",
    source: "placeholder"
  },
  "workbench-proof": {
    mark: "P",
    label: "Proof Charm",
    source: "workbench-original"
  },
  "workbench-risk": {
    mark: "R",
    label: "Risk Charm",
    source: "workbench-original"
  }
};

const assetResearchPresets = {
  drowned: {
    label: "Drowned first proof",
    topic: "drowned-attributes-first-proof",
    visibleName: "Drowned default attributes",
    request: "Find candidate Drowned attribute or effect assets for a tiny first proof edit. Prioritize Drowned Naked and Drowned Spitter default attributes, health, damage, movement, effect, projectile, or gameplay effect data.",
    terms: [
      "GE_Mob_Drowned_Naked_DefaultAttributes",
      "GE_Mob_Drowned_Spitter_DefaultAttributes",
      "GE_Mob_Drowned",
      "Mob_Drowned_Naked",
      "Mob_Drowned_Spitter",
      "Drowned_Naked",
      "Drowned_Spitter",
      "DefaultAttributes",
      "AttributeSet",
      "GameplayEffect",
      "Health",
      "MaxHealth",
      "Damage",
      "MovementSpeed",
      "Spitter",
      "Projectile"
    ],
    matchTerms: ["drowned", "ge_mob_drowned", "mob_drowned", "spitter", "defaultattributes"],
    nextStep: "Create a dossier, preview the best JSON match, attach only useful local paths, then save a candidate or linked Asset Confidence record. Do not treat Drowned behavior as proven until a test session confirms the cooked-data proof."
  },
  ptd: {
    label: "Pirate Treasure Delusion",
    topic: "ptd-tooltip-status-research",
    visibleName: "PTD tooltip/status target",
    request: "Find UI, tooltip, currency, inventory, rum, timed-buff, and status-effect leads that can support Pirate Treasure Delusion without inventory writes.",
    terms: [
      "WBP_Tooltip_Item",
      "WBP_Currency_Item",
      "txt_ItemName",
      "txt_Amount",
      "DA_DID_Misc_CoinPiastre_T02",
      "DA_DID_Misc_CoinGuinea_T03",
      "Rum",
      "LongEffect",
      "TimedBuff",
      "StatusEffect",
      "CurrencyLoreTooltip"
    ],
    matchTerms: ["piastre", "guinea", "tooltip", "currency", "rum", "timedbuff", "ptd"],
    nextStep: "Use the dossier to choose narrow UI/static leads, then prove behavior with PTD session summaries. Keep tooltip paint display-only and leave inventory/save changes out of this route."
  },
  tradenetwork: {
    label: "Trade Network",
    topic: "tradenetwork-clay-economy-research",
    visibleName: "Trade Network economy target",
    request: "Find Clay, trader, recipe, cost, result, inventory, and outpost BusinessRules leads for read-only Trade Network evidence.",
    terms: [
      "Clay",
      "RecipeCost",
      "RecipeResult",
      "LootData",
      "RecipesLists",
      "CraftInventoriesData",
      "OutputInventoryParams",
      "Trader",
      "Trade",
      "Outpost",
      "CoinPiastre",
      "CoinGuinea"
    ],
    matchTerms: ["clay", "recipe", "trader", "trade", "outpost", "piastre", "guinea"],
    nextStep: "Create the dossier, attach likely BusinessRules paths, and keep the next proof read-only. Do not promote economy behavior until a controlled session proves cost/result and authority."
  },
  whale: {
    label: "Every Ship Is A Whale",
    topic: "whale-boarding-reward-research",
    visibleName: "Whale boarding reward target",
    request: "Find boarding completion, reward, Piastre, loot, and UI evidence leads for the Whale reward/lore lane without broad live UI scans.",
    terms: [
      "Boarding",
      "BoardingComplete",
      "Reward",
      "Piastre",
      "Loot",
      "Currency",
      "WBP_Tooltip_Item",
      "InventorySlot",
      "RewardGrant",
      "Ship"
    ],
    matchTerms: ["boarding", "reward", "piastre", "loot", "whale", "ship"],
    nextStep: "Use static and session evidence first, then pair with Boarding Completion Scout. Keep Whale UI scans retired unless a narrow, crash-guarded route is proven."
  },
  alphagoat: {
    label: "AlphaGoat package proof",
    topic: "alphagoat-strength-package-proof",
    visibleName: "AlphaGoat strength target",
    request: "Find Goat health, strength, attributes, and package path leads for a future pak/IoStore package-load proof.",
    terms: [
      "GoatF_Health",
      "GoatF_MaxHealth",
      "Goat",
      "DefaultAttributes",
      "AttributeSet",
      "GameplayEffect",
      "Health",
      "MaxHealth",
      "Strength",
      "BusinessRules"
    ],
    matchTerms: ["goat", "goatf", "health", "maxhealth", "alphagoat"],
    nextStep: "Use the dossier to confirm package targets and provenance. Keep AlphaGoat lab-only until a package-load session proves the built files."
  },
  general: {
    label: "General asset research",
    topic: "general",
    visibleName: "Asset target",
    request: "Gather local asset paths, saved searches, notes, and recent log evidence for the selected mod idea.",
    terms: ["Piastre", "LootTable", "Reward", "Boarding"],
    matchTerms: [],
    nextStep: "Add specific terms, create a dossier, preview the most relevant JSON paths, attach useful references, and record confidence only for paths you understand."
  }
};

const $ = (id) => document.getElementById(id);

function toast(message) {
  const el = $("toast");
  el.textContent = message;
  el.style.display = "block";
  clearTimeout(toast.timer);
  toast.timer = setTimeout(() => { el.style.display = "none"; }, 4200);
}

function showProblem(message) {
  toast(message);
  alert(message);
}

function openModsDrawer(id) {
  const drawer = $(id);
  if (drawer) drawer.open = true;
}

function openAssetsDrawer(id) {
  const drawer = $(id);
  if (drawer) drawer.open = true;
}

function setAssetBusy(isBusy, title = "Working", detail = "Please wait...") {
  state.assetBusy = isBusy;
  const el = $("asset-work-status");
  if (el) {
    el.hidden = !isBusy;
    $("asset-work-title").textContent = title;
    $("asset-work-detail").textContent = detail;
  }
  const controls = [
    "asset-search",
    "asset-content-search",
    "search-assets",
    "build-asset-index",
    "load-asset-index",
    "refresh-assets",
    "saved-search-select",
    "save-asset-search",
    "load-saved-search",
    "refresh-saved-searches",
    "asset-request-topic",
    "asset-request-text",
    "asset-request-terms",
    "create-asset-request",
    "asset-topic",
    "read-asset",
    "attach-asset",
    "refresh-character-evidence",
    "asset-confidence-visible",
    "asset-confidence-level",
    "asset-confidence-session",
    "asset-confidence-notes",
    "asset-confidence-query",
    "asset-confidence-topic-filter",
    "asset-confidence-filter",
    "asset-confidence-evidence-filter",
    "apply-asset-confidence-filter",
    "clear-asset-confidence-filter",
    "clear-asset-confidence-form",
    "save-asset-confidence",
    "suggest-asset-confidence",
    "apply-asset-confidence",
    "refresh-asset-relationships"
  ];
  for (const id of controls) {
    const control = $(id);
    if (control) control.disabled = isBusy;
  }
}

async function withAssetBusy(title, detail, work) {
  if (state.assetBusy) {
    toast("Asset tool is already working.");
    return null;
  }
  setAssetBusy(true, title, detail);
  try {
    return await work();
  } finally {
    setAssetBusy(false);
  }
}

async function api(path, options = {}) {
  const res = await fetch(path, {
    headers: { "Content-Type": "application/json" },
    ...options
  });
  const data = await res.json();
  if (!res.ok || data.ok === false) {
    throw new Error(data.error || `Request failed: ${path}`);
  }
  return data;
}

function renderDetails(details) {
  state.inspected = details;
  renderHealth(details.health || []);
  renderManifest(details.manifest);
  const installButton = $("install-mod");
  if (installButton) {
    const isLua = details.kind === "ue4ss-lua" || details.kind === "UE4SS runtime mod";
    installButton.textContent = isLua ? (isLuaChecker(details) ? "Install Lua Checker" : "Install Lua Runtime Mod") : "Install Selected";
  }
  const dl = $("package-details");
  dl.innerHTML = "";
  const fields = [
    ["Name", details.name],
    ["Type", details.kind],
    ["Version", details.version],
    ["Root", details.root],
    ["Manifest", details.manifestPath || "generated preview only"],
    ["Manifest source", details.manifestSource || ""],
    ["Source trust", details.sourceTrust?.status || ""],
    ["Entry behavior", details.entryBehavior?.kind || ""],
    ["Files", details.fileCount]
  ];
  for (const [key, value] of fields) {
    const dt = document.createElement("dt");
    dt.textContent = key;
    const dd = document.createElement("dd");
    dd.textContent = value ?? "";
    dl.append(dt, dd);
  }

  const files = $("package-files");
  files.innerHTML = "";
  if (!details.pakFiles?.length && !details.readmes?.length) {
    files.innerHTML = `<div class="row"><div class="row-main">No pak files or README/install notes found.</div></div>`;
  }
  for (const file of details.pakFiles || []) {
    files.append(row(file.name, `${Math.round(file.length / 1024)} KB`, ""));
  }
  for (const file of details.readmes || []) {
    files.append(row(file.name, file.fullName, ""));
  }

  const readmeSelect = $("readme-select");
  readmeSelect.innerHTML = "";
  for (const file of details.readmes || []) {
    const opt = document.createElement("option");
    opt.value = file.fullName;
    opt.textContent = file.name;
    readmeSelect.append(opt);
  }
  const defaultReadme = (details.readmes || []).find((file) => /^readme/i.test(file.name)) || details.readmes?.[0];
  if (defaultReadme) {
    readmeSelect.value = defaultReadme.fullName;
    $("readme-text").textContent = defaultReadme.text || details.readmeText || "";
  } else {
    $("readme-text").textContent = "No README or install instruction file found in this package.";
  }
  renderWorkshop();
}

function isLuaChecker(details) {
  const manifest = details?.manifest || {};
  const markerText = JSON.stringify([manifest.releaseChannel, manifest.summary, manifest.variants || {}]).toLowerCase();
  return details?.kind === "ue4ss-lua" && /scout|checker|check|read-only|diagnostic/.test(markerText);
}

function renderHealth(items) {
  const list = $("health-list");
  list.innerHTML = "";
  if (!items.length) {
    list.innerHTML = `<div class="row"><div class="row-main">No health check has run yet.</div></div>`;
    return;
  }
  for (const item of items) {
    list.append(row(item.level.toUpperCase(), item.message, "", `health ${item.level}`));
  }
}

function renderManifest(manifest) {
  $("package-manifest").textContent = manifest ? JSON.stringify(manifest, null, 2) : "Inspect or preview a package to see its manifest.";
}

function renderPreview(preview) {
  state.preview = preview;
  renderDetails(preview.details);
  const plan = $("install-plan");
  plan.innerHTML = "";
  const items = [...(preview.plan || [])];
  if (preview.backups?.length) {
    items.push(...preview.backups.map((backup) => ({ action: "backup-existing", to: backup.path, type: backup.type })));
  }
  if (!items.length) {
    plan.innerHTML = `<div class="row"><div class="row-main">No install actions found.</div></div>`;
    return;
  }
  for (const item of items) {
    const title = item.action || "action";
    const meta = [item.from ? `from ${item.from}` : "", item.to ? `to ${item.to}` : "", item.file || "", item.entry || "", item.reason || ""].filter(Boolean).join(" | ");
    plan.append(row(title, meta, ""));
  }
}

function releaseGateLine(item) {
  const prefix = item.level === "error" ? "BLOCKED"
    : item.level === "warning" ? "CAUTION"
      : item.level === "ok" ? "OK"
        : "INFO";
  return `${prefix} ${item.message}`;
}

function renderReleaseGate(data) {
  state.releaseGate = data;
  if (data.conflictReport) renderConflictReport(data.conflictReport);
  if (data.currentTruth) renderCurrentTruth(data.currentTruth);
  const summary = $("release-gate-summary");
  const list = $("release-gate-list");
  const output = $("release-gate-output");
  const notes = $("release-notes-output");
  if (!summary || !list || !output) return;
  summary.innerHTML = "";
  list.innerHTML = "";
  const fields = [
    ["Verdict", data.verdict?.label || ""],
    ["Channel", data.releaseChannel || "missing"],
    ["Confidence", data.confidence || "missing"],
    ["Mod", data.name || ""],
    ["Root", data.relativeRoot || data.root || ""],
    ["Archive", data.releaseArchive?.archiveFileName || "not selected"],
    ["Evidence age", data.evidenceAging?.label || data.evidenceAging?.status || "not checked"],
    ["Current truth", data.currentTruth?.status || "not checked"],
    ["Pak families", (data.releaseArchive?.pakFamilies || []).length],
    ["Runtime scripts", data.runtimeSafety?.scriptsChecked ?? 0],
    ["Safety blocks", data.runtimeSafety?.explicitSafetyBlocks ?? 0],
    ["Before test", data.preTestTruth?.status || "not checked"],
    ["Test profiles", data.preTestTruth?.profilesChecked ?? 0],
    ["Local-only", data.localOnlySweep?.ok ? "clear" : "blocked"],
    ["Errors", data.counts?.errors ?? 0],
    ["Warnings", data.counts?.warnings ?? 0],
    ["Evidence", (data.evidence || []).filter((item) => item.exists).length]
  ];
  for (const [key, value] of fields) {
    const dt = document.createElement("dt");
    dt.textContent = key;
    const dd = document.createElement("dd");
    dd.textContent = value ?? "";
    summary.append(dt, dd);
  }
  for (const category of data.categories || []) {
    list.append(row(category.label, `${category.status} | ${category.message}`, "", `health ${category.status === "blocked" ? "error" : category.status === "caution" ? "warning" : "ok"}`));
    for (const item of (category.items || []).slice(0, 8)) {
      const meta = [item.path || "", item.profile || "", item.mod || ""].filter(Boolean).join(" | ");
      list.append(row(item.level.toUpperCase(), meta ? `${item.message} | ${meta}` : item.message, "", `health ${item.level}`));
    }
  }
  output.textContent = [
    `Release gate verdict: ${data.verdict?.label || ""}`,
    data.verdict?.summary || "",
    `Channel: ${data.releaseChannel || "missing"} | confidence: ${data.confidence || "missing"}`,
    `Package boundary: ${data.relativeRoot || data.root || ""}`,
    `Release archive: ${data.releaseArchive?.archiveFileName || "not selected"}`,
    `Evidence age: ${data.evidenceAging?.label || data.evidenceAging?.status || "not checked"}`,
    data.evidenceAging?.latestEvidence ? `Latest evidence: ${data.evidenceAging.latestEvidence.proofUtc || data.evidenceAging.latestEvidence.updatedUtc || ""} | ${data.evidenceAging.latestEvidence.relativePath || ""}` : "",
    data.evidenceAging?.newestSurface ? `Newest source/stage/manifest file: ${data.evidenceAging.newestSurface.updatedUtc || ""} | ${data.evidenceAging.newestSurface.relativePath || ""}` : "",
    data.evidenceAging?.runtimeHashes?.newestInstalled ? `Newest installed runtime file: ${data.evidenceAging.runtimeHashes.newestInstalled.updatedUtc || ""} | ${data.evidenceAging.runtimeHashes.newestInstalled.relativePath || ""}` : "",
    `Current truth: ${data.currentTruth?.status || "not checked"} (${data.currentTruth?.counts?.errors ?? 0} error(s), ${data.currentTruth?.counts?.warnings ?? 0} warning(s))`,
    `Runtime safety blocks: ${data.runtimeSafety?.explicitSafetyBlocks ?? 0}`,
    `Before-test truth: ${data.preTestTruth?.status || "not checked"} (${data.preTestTruth?.profilesChecked ?? 0} profile(s))`,
    `Local-only sweep: ${data.localOnlySweep?.ok ? "clear" : "blocked"} (${data.localOnlySweep?.counts?.errors ?? 0} error(s), ${data.localOnlySweep?.counts?.warnings ?? 0} warning(s))`,
    "",
    "Gate categories:",
    ...((data.categories || []).map((category) => `  ${category.status.toUpperCase()} ${category.label}: ${category.message}`)),
    data.runtimeSafety?.runtimeNames?.length ? `Runtime folders: ${data.runtimeSafety.runtimeNames.join(", ")}` : "",
    data.preTestTruth?.runtimeNames?.length ? `Before-test runtime folders: ${data.preTestTruth.runtimeNames.join(", ")}` : "",
    "",
    "Findings:",
    ...((data.items || []).filter((item) => item.level !== "ok").slice(0, 40).map((item) => `  ${releaseGateLine(item)}`)),
    "",
    "Evidence:",
    ...((data.evidence || []).slice(0, 20).map((item) => `  ${item.exists ? "found" : "missing"} ${item.sessionId || ""} ${item.result || ""} ${item.summaryPath || ""}`))
  ].join("\n").trim();
  if (notes) notes.textContent = data.releaseNotes || "Validate Release to generate a release notes draft.";
  renderWorkshop();
}

function archiveHelperLevelClass(level) {
  return level === "error" ? "error" : level === "warning" ? "warning" : level === "ok" ? "ok" : "info";
}

function renderReleaseArchiveHelper(data) {
  state.releaseArchiveHelper = data;
  const summary = $("release-archive-helper-summary");
  const list = $("release-archive-helper-list");
  const output = $("release-archive-helper-output");
  if (!summary || !list || !output) return;
  summary.innerHTML = "";
  list.innerHTML = "";
  if (!data) {
    output.textContent = "Shape Archive drafts the shareable zip layout, release-manifest preview, and pak/IoStore provenance checklist. It does not create, delete, or move files.";
    return;
  }
  const fields = [
    ["Readiness", data.ready ? "ready after review" : "review needed"],
    ["Archive", data.recommendedArchiveName || ""],
    ["Destination", data.recommendedArchiveDisplayPath || ""],
    ["Top folder", data.topLevelFolder || ""],
    ["Files", data.counts?.files ?? 0],
    ["Pak families", data.counts?.pakFamilies ?? 0],
    ["Blockers", data.counts?.errors ?? 0],
    ["Cautions", data.counts?.warnings ?? 0]
  ];
  for (const [key, value] of fields) {
    const dt = document.createElement("dt");
    dt.textContent = key;
    const dd = document.createElement("dd");
    dd.textContent = value ?? "";
    summary.append(dt, dd);
  }
  const findings = data.findings || [];
  if (findings.length) {
    for (const item of findings.slice(0, 60)) {
      list.append(row(item.level.toUpperCase(), `${item.category || "archive"} | ${item.message}`, "", `health ${archiveHelperLevelClass(item.level)}`));
    }
  } else {
    list.append(row("Clear", "No archive-shape blockers or cautions were found in this helper pass.", "", "health ok"));
  }
  for (const item of (data.fileRecords || []).slice(0, 25)) {
    const meta = [
      `${item.sourceDisplayPath} -> ${item.archivePath}`,
      item.installRole || "",
      item.confidence || "",
      item.exists ? "" : "missing"
    ].filter(Boolean).join(" | ");
    list.append(row("File", meta, "", `health ${item.exists ? "info" : "error"}`));
  }
  const manifestPreview = data.releaseManifestPreview
    ? JSON.stringify(data.releaseManifestPreview, null, 2)
    : "No release-manifest preview is available.";
  output.textContent = [
    data.planText || "No archive plan text was generated.",
    "",
    "Release manifest preview:",
    manifestPreview
  ].join("\n").trim();
}

async function planReleaseArchive() {
  openModsDrawer("mods-safety-release");
  const path = $("mod-path").value.trim();
  const data = await api("/api/mod/release-archive-helper", { method: "POST", body: JSON.stringify({ path }) });
  renderReleaseArchiveHelper(data);
  toast(data.ready ? "Archive helper is clear." : "Archive helper has review notes.");
  return data;
}

async function copyReleaseArchivePlan() {
  const data = state.releaseArchiveHelper || await planReleaseArchive();
  const text = [
    data.planText || "",
    "",
    "Release manifest preview:",
    data.releaseManifestPreview ? JSON.stringify(data.releaseManifestPreview, null, 2) : "none"
  ].join("\n").trim();
  await navigator.clipboard.writeText(text);
  toast("Archive plan copied.");
}

function renderManifestBackfill(data) {
  state.manifestBackfill = data;
  const summary = $("manifest-backfill-summary");
  const list = $("manifest-backfill-list");
  const output = $("manifest-backfill-output");
  if (!summary || !list || !output) return;
  summary.innerHTML = "";
  list.innerHTML = "";
  if (!data) {
    output.textContent = "Suggest backfills to see manifest fields the Workbench can safely fill or draft for review.";
    return;
  }
  const fields = [
    ["Mod", data.name || ""],
    ["Manifest", data.manifestRelativePath || data.manifestPath || ""],
    ["Safe", data.counts?.safe ?? 0],
    ["Review", data.counts?.review ?? 0],
    ["Total", data.counts?.total ?? 0],
    ["Can apply", data.canApply ? "yes" : "no"]
  ];
  for (const [key, value] of fields) {
    const dt = document.createElement("dt");
    dt.textContent = key;
    const dd = document.createElement("dd");
    dd.textContent = value ?? "";
    summary.append(dt, dd);
  }
  if (!(data.suggestions || []).length) {
    list.append(row("Clear", "No manifest backfill suggestions for this selection.", "", "health ok"));
  }
  for (const item of data.suggestions || []) {
    const level = item.safeToApply ? "ok" : item.level === "info" ? "info" : "warning";
    const title = item.safeToApply ? "Safe" : item.level === "info" ? "Info" : "Review";
    const meta = [
      item.label || item.fieldPath,
      item.fieldPath || "",
      item.reason || ""
    ].filter(Boolean).join(" | ");
    list.append(row(title, meta, "", `health ${level}`));
  }
  const safeItems = (data.suggestions || []).filter((item) => item.safeToApply);
  const reviewItems = (data.suggestions || []).filter((item) => !item.safeToApply);
  output.textContent = [
    `Manifest backfill: ${data.counts?.safe ?? 0} safe, ${data.counts?.review ?? 0} review-needed.`,
    data.applyBlockedReason ? `Apply note: ${data.applyBlockedReason}` : "",
    "",
    "Safe to apply:",
    ...(safeItems.length ? safeItems.map((item) => `  ${item.fieldPath}: ${item.reason}`) : ["  none"]),
    "",
    "Needs review before writing:",
    ...(reviewItems.length ? reviewItems.map((item) => `  ${item.fieldPath || item.label}: ${item.reason}`) : ["  none"]),
    "",
    "Suggested values:",
    JSON.stringify((data.suggestions || []).map((item) => ({
      fieldPath: item.fieldPath,
      safeToApply: item.safeToApply,
      value: item.value
    })), null, 2),
    "",
    "Safe draft manifest:",
    data.safeDraftManifest ? JSON.stringify(data.safeDraftManifest, null, 2) : "none"
  ].filter((line) => line !== "").join("\n");
}

function conflictLine(item) {
  const prefix = item.level === "error" ? "BLOCKED"
    : item.level === "warning" ? "CAUTION"
      : item.level === "ok" ? "OK"
        : "INFO";
  const ack = item.acknowledged ? ` | acknowledgement=${item.evidenceBacked ? "evidence-backed" : "needs linked evidence"}` : "";
  const notes = (item.acknowledgements || []).map((entry) => entry.notes || entry.evidence || "").filter(Boolean).slice(0, 2).join(" / ");
  return `${prefix} ${item.label || item.kind}: ${item.key} | ${item.message}${ack}${notes ? ` | ${notes}` : ""}`;
}

function renderConflictReport(data) {
  state.conflictReport = data;
  const summary = $("conflict-summary");
  const list = $("conflict-list");
  const output = $("conflict-output");
  if (!summary || !list || !output) return;
  summary.innerHTML = "";
  list.innerHTML = "";
  const fields = [
    ["Verdict", data.ready ? "no active blockers or cautions" : "review before sharing"],
    ["Selected", data.selectedMod?.displayName || data.selectedMod?.id || "workspace"],
    ["Scope", data.selectedOnly ? "selected mod" : "workspace"],
    ["Mods checked", data.modsChecked ?? 0],
    ["Blockers", data.counts?.errors ?? 0],
    ["Cautions", data.counts?.warnings ?? 0],
    ["Info", data.counts?.info ?? 0],
    ["Acknowledged", data.acknowledgements?.matched ?? 0],
    ["Evidence-backed", data.acknowledgements?.evidenceBacked ?? 0],
    ["Archive", data.archiveLayout?.checked ? data.archiveLayout.archiveFileName : "not checked"]
  ];
  for (const [key, value] of fields) {
    const dt = document.createElement("dt");
    dt.textContent = key;
    const dd = document.createElement("dd");
    dd.textContent = value ?? "";
    summary.append(dt, dd);
  }
  const conflicts = data.conflicts || [];
  if (!conflicts.length) {
    list.append(row("Clear", "No workspace conflicts were detected for this selection.", "", "health ok"));
  } else {
    for (const item of conflicts.slice(0, 80)) {
      const mods = (item.mods || []).map((mod) => mod.displayName || mod.id).join(", ");
      const title = item.level === "error" ? "Blocked"
        : item.level === "warning" ? "Caution"
          : "Info";
      const ack = item.acknowledged ? ` | acknowledged=${item.evidenceBacked ? "evidence-backed" : "needs evidence"}` : "";
      const archive = item.kind === "archive-layout" ? ` | archive=${data.archiveLayout?.archiveFileName || ""}` : "";
      const meta = `${item.label || item.kind}: ${item.key}${mods ? ` | ${mods}` : ""}${ack}${archive}`;
      list.append(row(title, meta, "", `health ${item.level}`));
    }
    if (conflicts.length > 80) list.append(row("More", `${conflicts.length - 80} more finding(s) omitted from this view.`, "", "health warning"));
  }
  output.textContent = [
    `Conflict check: ${data.ready ? "clear" : "review needed"}`,
    `Scope: ${data.selectedOnly ? "selected mod" : "workspace"} | checked ${data.modsChecked ?? 0} mod(s)`,
    `Findings: ${data.counts?.errors ?? 0} blocker(s), ${data.counts?.warnings ?? 0} caution(s), ${data.counts?.info ?? 0} info`,
    `Intentional compatibility: ${data.acknowledgements?.matched ?? 0} matched, ${data.acknowledgements?.evidenceBacked ?? 0} evidence-backed`,
    `Built archive layout: ${data.archiveLayout?.checked ? data.archiveLayout.archiveFileName : "not checked"}`,
    "",
    ...(conflicts.slice(0, 80).map((item) => `  ${conflictLine(item)}`))
  ].join("\n").trim();
  renderWorkshop();
}

function renderDecisionIndex(data) {
  state.decisionIndex = data;
  const summary = $("decision-index-summary");
  const list = $("decision-index-list");
  const output = $("decision-index-output");
  if (!summary || !list || !output) return;
  summary.innerHTML = "";
  list.innerHTML = "";
  const fields = [
    ["Mods", data.counts?.mods ?? 0],
    ["Active", data.counts?.active ?? 0],
    ["Retired", data.counts?.retired ?? 0],
    ["Labs", data.counts?.labs ?? 0],
    ["Scouts", data.counts?.scouts ?? 0],
    ["Package-ready", data.counts?.packageReady ?? 0],
    ["With retired lessons", data.counts?.withRetiredLessons ?? 0],
    ["Historical notes", data.counts?.historicalNotes ?? 0],
    ["Missing banners", data.counts?.missingBanners ?? 0]
  ];
  for (const [key, value] of fields) {
    const dt = document.createElement("dt");
    dt.textContent = key;
    const dd = document.createElement("dd");
    dd.textContent = value ?? "";
    summary.append(dt, dd);
  }
  for (const mod of data.mods || []) {
    const retired = mod.lifecycleStatus === "retired";
    const level = retired ? "info"
      : mod.releaseChannel === "lab" || mod.packageReady === false || mod.isInstallable === false
      ? "warning"
      : mod.retiredItems?.length ? "info" : "ok";
    const meta = [
      retired ? "retired/historical" : "",
      mod.supersededBy ? `use ${mod.supersededBy}` : "",
      `${mod.releaseChannel || "missing"} / ${mod.confidence || "missing"}`,
      mod.currentRoute,
      (mod.warnings || []).slice(0, 2).join("; ")
    ].filter(Boolean).join(" | ");
    list.append(row(mod.displayName || mod.id || mod.folder, meta, "", `health ${level}`));
  }
  const missing = (data.historicalNotes || []).filter((item) => !item.bannerPresent);
  output.textContent = [
    `Decision index: ${data.counts?.active ?? 0} active mod(s), ${data.counts?.retired ?? 0} retired/historical route(s), ${data.counts?.withRetiredLessons ?? 0} with retired/deferred lessons.`,
    `Historical notes needing banners: ${missing.length}`,
    "",
    "Current routes:",
    ...((data.mods || []).filter((mod) => mod.lifecycleStatus !== "retired").map((mod) => `  ${mod.folder}: ${mod.currentRoute}${mod.warnings?.length ? ` | ${mod.warnings.join("; ")}` : ""}`)),
    "",
    "Retired/historical routes:",
    ...((data.mods || []).filter((mod) => mod.lifecycleStatus === "retired").map((mod) => `  ${mod.folder}: ${mod.currentRoute}${mod.supersededBy ? ` | use ${mod.supersededBy}` : ""}`)),
    "",
    "Retired/deferred lessons:",
    ...((data.mods || []).flatMap((mod) => (mod.retiredItems || []).slice(0, 4).map((item) => `  ${mod.folder}: ${item.source} - ${item.text}`))).slice(0, 80),
    "",
    "Historical notes missing status banners:",
    ...(missing.slice(0, 50).map((item) => `  ${item.path}: ${item.sample || item.recommendation}`))
  ].join("\n").trim();
}

async function loadDecisionIndex() {
  const data = await api("/api/mod/decision-index");
  renderDecisionIndex(data);
  return data;
}

function cleanupLevelClass(level) {
  return level === "warning" ? "warning" : level === "error" ? "error" : "info";
}

function renderRetiredCleanup(data) {
  state.retiredCleanup = data;
  const summary = $("retired-cleanup-summary");
  const list = $("retired-cleanup-list");
  const output = $("retired-cleanup-output");
  if (!summary || !list || !output) return;
  summary.innerHTML = "";
  list.innerHTML = "";
  const fields = [
    ["Status", data.ready ? "review-light" : "review suggested"],
    ["Suggestions", data.counts?.total ?? 0],
    ["Warnings", data.counts?.warnings ?? 0],
    ["Live backups", data.counts?.liveRuntimeBackups ?? 0],
    ["Retired routes", data.counts?.retiredRoutes ?? 0],
    ["Generated/cache", data.counts?.generatedSnapshots ?? 0]
  ];
  for (const [key, value] of fields) {
    const dt = document.createElement("dt");
    dt.textContent = key;
    const dd = document.createElement("dd");
    dd.textContent = value ?? "";
    summary.append(dt, dd);
  }
  if (!data.suggestions?.length) {
    list.append(row("No cleanup suggestions", "No retired routes, live backups, or generated snapshots need attention right now.", "", "health ok"));
  } else {
    for (const item of data.suggestions.slice(0, 100)) {
      const meta = [
        item.category,
        item.displayPath || item.path,
        item.reason
      ].filter(Boolean).join(" | ");
      list.append(row(item.title, meta, "", `health ${cleanupLevelClass(item.level)}`));
    }
    if (data.suggestions.length > 100) list.append(row("More", `${data.suggestions.length - 100} more cleanup suggestion(s) omitted from this view.`, "", "health warning"));
  }
  output.textContent = [
    `Cleanup suggestions: ${data.counts?.total ?? 0}`,
    `Warnings: ${data.counts?.warnings ?? 0}`,
    "",
    "Rules:",
    ...(data.reviewNotes || []).map((note) => `  ${note}`),
    "",
    "Suggested review steps:",
    ...((data.suggestions || []).slice(0, 120).map((item) => [
      `${item.level.toUpperCase()}: ${item.title}`,
      `  Path: ${item.displayPath || item.path || "not recorded"}`,
      `  Why: ${item.reason || "not recorded"}`,
      `  Safe next step: ${item.suggestedAction || "review manually"}`
    ].join("\n")))
  ].join("\n").trim();
}

async function loadRetiredCleanup() {
  const data = await api("/api/mod/retired-cleanup");
  renderRetiredCleanup(data);
  return data;
}

async function copyRetiredCleanupNotes() {
  const data = state.retiredCleanup || await loadRetiredCleanup();
  const lines = [
    "Windrose Workbench cleanup suggestions",
    `Checked: ${data.checkedUtc || ""}`,
    `Warnings: ${data.counts?.warnings ?? 0}`,
    "",
    ...(data.suggestions || []).map((item) => [
      `- ${item.level.toUpperCase()} ${item.title}`,
      `  Path: ${item.displayPath || item.path || "not recorded"}`,
      `  Why: ${item.reason || "not recorded"}`,
      `  Safe next step: ${item.suggestedAction || "review manually"}`
    ].join("\n"))
  ];
  await navigator.clipboard.writeText(lines.join("\n"));
  toast("Cleanup notes copied.");
}

function renderCommunityResearch(data) {
  state.communityResearch = data;
  const summary = $("community-research-summary");
  const list = $("community-research-list");
  const output = $("community-research-output");
  if (!summary || !list || !output) return;
  summary.innerHTML = "";
  list.innerHTML = "";
  const fields = [
    ["Mods", data.counts?.mods ?? 0],
    ["Trusted/local", data.counts?.trusted ?? 0],
    ["Untrusted", data.counts?.untrusted ?? 0],
    ["Missing source trust", data.counts?.missingSourceTrust ?? 0],
    ["Entry behavior needed", data.counts?.entryBehaviorNeeded ?? 0],
    ["Missing entry behavior", data.counts?.missingEntryBehavior ?? 0],
    ["Target leads", data.counts?.targetLeads ?? 0],
    ["Warnings", data.counts?.warnings ?? 0]
  ];
  for (const [key, value] of fields) {
    const dt = document.createElement("dt");
    dt.textContent = key;
    const dd = document.createElement("dd");
    dd.textContent = value ?? "";
    summary.append(dt, dd);
  }
  for (const mod of data.mods || []) {
    const warningCount = (mod.warnings || []).filter((item) => item.level !== "info").length;
    const level = mod.sourceTrust?.status === "untrusted" || mod.sourceTrust?.status === "missing" || mod.entryBehavior?.kind === "missing"
      ? "warning"
      : "ok";
    const meta = [
      `source=${mod.sourceTrust?.status || "missing"}`,
      `entry=${mod.entryBehavior?.kind || "missing"}`,
      warningCount ? `${warningCount} warning(s)` : ""
    ].filter(Boolean).join(" | ");
    list.append(row(mod.displayName || mod.id || mod.folder, meta, "", `health ${level}`));
  }
  const targetLines = (data.targetLeads || []).flatMap((lead) => [
    `  ${lead.topic}: ${lead.names?.join(", ") || ""}`,
    `    ${lead.evidenceLabel || "unverified"} ${lead.checkedDate || ""} | ${lead.nextProof || ""}`
  ]);
  const warningLines = (data.mods || []).flatMap((mod) => (mod.warnings || []).map((item) => `  ${mod.folder}: ${item.level.toUpperCase()} ${item.message}`));
  output.textContent = [
    `Community research integration: ${data.counts?.mods ?? 0} mod(s), ${data.counts?.warnings ?? 0} warning(s).`,
    `Policy source: ${data.policySource || ""}`,
    `Discord research: ${data.discordResearch || ""}`,
    "",
    "Trusted source statuses:",
    `  ${(data.trustedSourceStatuses || []).join(", ")}`,
    "",
    "Entry behavior kinds:",
    `  ${(data.entryBehaviorKinds || []).join(", ")}`,
    "",
    "Candidate target leads:",
    ...targetLines,
    "",
    "Fatal-error support triage:",
    `  ${data.supportTriage?.fatalErrorPrompt || ""}`,
    `  ${data.supportTriage?.caution || ""}`,
    "",
    "Warnings:",
    ...(warningLines.length ? warningLines.slice(0, 80) : ["  none"])
  ].join("\n").trim();
}

async function loadCommunityResearch() {
  const data = await api("/api/community-research");
  renderCommunityResearch(data);
  return data;
}

async function validateReleaseGate() {
  openModsDrawer("mods-safety-release");
  const path = $("mod-path").value.trim();
  const data = await api("/api/mod/release-gate", { method: "POST", body: JSON.stringify({ path }) });
  renderReleaseGate(data);
  toast(data.verdict?.status === "shareable" ? "Release gate is clean." : data.verdict?.status === "caution" ? "Release gate needs review." : "Release gate blocks sharing.");
  return data;
}

async function suggestManifestBackfill() {
  openModsDrawer("mods-evidence-manifest");
  const path = $("mod-path").value.trim();
  const data = await api("/api/mod/manifest-backfill", { method: "POST", body: JSON.stringify({ path }) });
  renderManifestBackfill(data);
  toast(data.counts?.safe ? `Backfill suggestions ready: ${data.counts.safe} safe.` : "Backfill suggestions ready for review.");
  return data;
}

async function applyManifestBackfill() {
  openModsDrawer("mods-evidence-manifest");
  const path = $("mod-path").value.trim();
  const current = state.manifestBackfill || await suggestManifestBackfill();
  if (!current.canApply) {
    toast(current.applyBlockedReason || "No safe backfills are available.");
    return current;
  }
  if (!confirm(`Apply ${current.counts?.safe ?? 0} safe manifest backfill(s) to mod.json?`)) return current;
  const data = await api("/api/mod/manifest-backfill/apply", { method: "POST", body: JSON.stringify({ path }) });
  renderManifestBackfill(data.report);
  await inspectMod();
  toast(`Applied ${data.applied?.length ?? 0} safe manifest backfill(s).`);
  return data.report;
}

async function checkConflicts() {
  openModsDrawer("mods-safety-release");
  const path = $("mod-path").value.trim();
  const data = await api("/api/mod/conflicts", { method: "POST", body: JSON.stringify({ path }) });
  renderConflictReport(data);
  toast(data.ready ? "Conflict check is clear." : "Conflict check needs review.");
  return data;
}

function renderNextTestTarget(data, prefix) {
  const summary = $(`${prefix}-summary`);
  const list = $(`${prefix}-list`);
  const output = $(`${prefix}-output`);
  if (!summary || !list || !output) return;
  summary.innerHTML = "";
  list.innerHTML = "";
  if (!data) {
    output.textContent = "Inspect a mod, then refresh next-test instructions.";
    return;
  }
  const fields = [
    ["Mod", data.manifest?.displayName || data.name || ""],
    ["Version", [data.manifest?.version, data.manifest?.workbenchBuild].filter(Boolean).join(" | ")],
    ["Source", data.source?.label || ""],
    ["Freshness", data.freshness?.label || ""],
    ["Commands", data.commands?.length ?? 0],
    ["Suggested", data.suggestedCommand || "manual review"]
  ];
  for (const [key, value] of fields) {
    const dt = document.createElement("dt");
    dt.textContent = key;
    const dd = document.createElement("dd");
    dd.textContent = value;
    summary.append(dt, dd);
  }

  for (const warning of data.warnings || []) {
    list.append(row("WARNING", warning, "", "health warning"));
  }
  if (!(data.warnings || []).length) {
    list.append(row("CURRENT", "Next-test evidence is current against the selected mod surface.", "", "health ok"));
  }
  if (data.source?.path) list.append(row("Source", data.source.path, "", "health info"));
  if (data.legacyTracker?.status === "ignored") list.append(row("Legacy tracker", data.legacyTracker.note || "Ignored.", "", "health info"));

  const section = (label, values, empty = "none") => [
    `${label}:`,
    ...((values || []).length ? values.map((item) => `  ${item}`) : [`  ${empty}`])
  ];
  output.textContent = [
    data.title || "Next Test",
    data.summary || "",
    "",
    ...section("Setup", data.setup),
    "",
    ...section("Commands", data.commands),
    "",
    ...section("Expected", data.expected),
    "",
    ...section("Stop conditions", data.stopConditions),
    "",
    ...section("Notes", data.notes),
    "",
    data.freshness?.newestSurface?.path ? `Newest mod surface: ${data.freshness.newestSurface.path}` : "",
    data.source?.path ? `Instruction source: ${data.source.path}` : ""
  ].filter((line) => line !== "").join("\n");
}

function renderNextTest(data) {
  state.nextTest = data;
  renderNextTestTarget(data, "next-test");
  renderNextTestTarget(data, "debug-next-test");
  renderWorkshop();
}

async function loadNextTest() {
  const path = $("mod-path").value.trim();
  const data = await api("/api/mod/next-test", { method: "POST", body: JSON.stringify({ path }) });
  renderNextTest(data);
  return data;
}

function currentTruthLine(item) {
  const prefix = item.level === "error" ? "BLOCKED"
    : item.level === "warning" ? "CAUTION"
      : item.level === "ok" ? "OK"
        : "INFO";
  return `${prefix} ${item.category || "current-truth"}: ${item.message}${item.path ? ` (${item.path})` : ""}`;
}

function renderCurrentTruth(data) {
  state.currentTruth = data;
  const summary = $("current-truth-summary");
  const list = $("current-truth-list");
  const output = $("current-truth-output");
  if (!summary || !list || !output) return;
  summary.innerHTML = "";
  list.innerHTML = "";
  const fields = [
    ["Status", data.status || "not checked"],
    ["Mods", data.counts?.mods ?? 0],
    ["Errors", data.counts?.errors ?? 0],
    ["Warnings", data.counts?.warnings ?? 0],
    ["Missing cards", data.counts?.missingCurrentState ?? 0],
    ["Human confirm", data.counts?.humanConfirmationRequired ?? 0]
  ];
  for (const [key, value] of fields) {
    const dt = document.createElement("dt");
    dt.textContent = key;
    const dd = document.createElement("dd");
    dd.textContent = value ?? "";
    summary.append(dt, dd);
  }
  for (const mod of data.mods || []) {
    const level = mod.status === "error" ? "error" : mod.status === "warning" ? "warning" : "ok";
    const meta = [
      `${mod.version || "missing"} | ${mod.workbenchBuild || "missing"}`,
      mod.currentState?.exists ? mod.currentState.path : "no current-state card",
      `${mod.counts?.errors ?? 0} error(s), ${mod.counts?.warnings ?? 0} warning(s)`
    ].filter(Boolean).join(" | ");
    list.append(row(mod.displayName || mod.folder, meta, "", `health ${level}`));
    for (const finding of (mod.findings || []).filter((item) => item.level !== "ok").slice(0, 8)) {
      list.append(row(finding.level.toUpperCase(), `${finding.category}: ${finding.message}`, "", `health ${finding.level}`));
    }
  }
  output.textContent = [
    `Current truth: ${data.status || "not checked"}`,
    `Checked: ${data.checkedUtc || ""}`,
    `Errors: ${data.counts?.errors ?? 0} | Warnings: ${data.counts?.warnings ?? 0} | Info: ${data.counts?.info ?? 0}`,
    "",
    ...((data.mods || []).flatMap((mod) => [
      `${mod.displayName || mod.folder}: ${mod.status}`,
      `  Build: ${mod.version || "missing"} | ${mod.workbenchBuild || "missing"}`,
      mod.currentState?.exists ? `  Current-state: ${mod.currentState.path}` : "  Current-state: missing",
      mod.sources?.latestSession?.path ? `  Latest session: ${mod.sources.latestSession.path}` : "",
      ...((mod.findings || []).map((finding) => `  ${currentTruthLine(finding)}`))
    ]).filter(Boolean))
  ].join("\n").trim();
  renderWorkshop();
}

async function loadCurrentTruth() {
  const path = $("mod-path").value.trim();
  const data = await api("/api/mod/current-truth", { method: "POST", body: JSON.stringify({ path }) });
  renderCurrentTruth(data);
  return data;
}

function activateTab(tabId) {
  document.querySelectorAll(".tab").forEach((btn) => btn.classList.toggle("active", btn.dataset.tab === tabId));
  document.querySelectorAll(".tab-panel").forEach((panel) => panel.classList.toggle("active", panel.id === tabId));
  if (tabId === "workshop") renderWorkshop();
}

function workshopSelectedPath() {
  return $("mod-path")?.value.trim() || "";
}

function workshopRelativePath(value) {
  return sourceLocationLabel(value || "");
}

function workshopNormalizePath(value) {
  return String(value || "").replace(/\\/g, "/").replace(/\/+$/, "");
}

function workshopModRootInfo(sourceOrPath) {
  const rawPath = typeof sourceOrPath === "string" ? sourceOrPath : sourceOrPath?.path;
  const normalized = workshopNormalizePath(rawPath);
  const lower = normalized.toLowerCase();
  const relative = workshopNormalizePath(workshopRelativePath(rawPath));
  const marker = "/mods/";
  const markerIndex = lower.indexOf(marker);
  const rootStart = markerIndex >= 0 ? markerIndex + 1 : lower.startsWith("mods/") ? 0 : -1;
  if (rootStart < 0) {
    return {
      folder: typeof sourceOrPath === "object" ? sourceOrPath?.name || normalized : normalized,
      rootPath: rawPath || "",
      rootRel: relative || normalized
    };
  }
  const folderStart = rootStart + "mods/".length;
  const folder = normalized.slice(folderStart).split("/")[0] || "";
  const rootPath = normalized.slice(0, folderStart + folder.length);
  return {
    folder,
    rootPath,
    rootRel: workshopNormalizePath(workshopRelativePath(rootPath))
  };
}

function workshopSourceIsArchive(source) {
  const path = workshopNormalizePath(source?.path);
  return /archive/i.test(source?.kind || "") || /\.(zip|7z|rar)$/i.test(path);
}

function workshopSourceIsTechnicalDuplicate(source, info = workshopModRootInfo(source)) {
  const path = workshopNormalizePath(source?.path).toLowerCase();
  const root = workshopNormalizePath(info.rootPath).toLowerCase();
  if (!path) return true;
  if (workshopSourceIsArchive(source)) return true;
  if (path !== root && /\/(source|dist|build|local)\//i.test(path)) return true;
  return false;
}

function workshopDecisionForInfo(info) {
  const mods = state.decisionIndex?.mods || [];
  const folder = String(info?.folder || "").toLowerCase();
  const rootRel = workshopNormalizePath(info?.rootRel).toLowerCase();
  return mods.find((mod) => {
    const candidates = [mod.folder, mod.id, mod.modRoot, mod.displayName].map((value) => workshopNormalizePath(value).toLowerCase());
    return candidates.includes(folder) || candidates.includes(rootRel);
  }) || null;
}

function workshopCuratedShelf() {
  const groups = new Map();
  let retiredCount = 0;
  for (const source of state.sources || []) {
    if (sourceIsRetired(source)) {
      retiredCount += 1;
      continue;
    }
    const info = workshopModRootInfo(source);
    const key = String(info.folder || source?.name || info.rootPath || "").toLowerCase();
    if (!key) continue;
    if (!groups.has(key)) {
      groups.set(key, { info, sources: [], rootSource: null, visibleSource: null });
    }
    const group = groups.get(key);
    group.sources.push(source);
    const technical = workshopSourceIsTechnicalDuplicate(source, info);
    const path = workshopNormalizePath(source.path).toLowerCase();
    const root = workshopNormalizePath(info.rootPath).toLowerCase();
    if (!technical && path === root) group.rootSource = source;
    if (!technical && !group.visibleSource) group.visibleSource = source;
  }

  const entries = [];
  let hiddenCount = 0;
  for (const group of groups.values()) {
    const decision = workshopDecisionForInfo(group.info);
    const source = group.rootSource || group.visibleSource || group.sources.find((item) => !workshopSourceIsArchive(item));
    if (!source || workshopSourceIsArchive(source)) {
      hiddenCount += group.sources.length;
      continue;
    }
    const curatedSource = {
      ...source,
      name: decision?.displayName || source.name || group.info.folder,
      path: (group.rootSource || source).path || group.info.rootPath
    };
    entries.push({
      source: curatedSource,
      decision,
      info: group.info,
      hiddenCount: Math.max(0, group.sources.length - 1)
    });
    hiddenCount += Math.max(0, group.sources.length - 1);
  }
  entries.sort((a, b) => String(a.source.name || "").localeCompare(String(b.source.name || "")));
  return { entries, hiddenCount, retiredCount, rawCount: (state.sources || []).length };
}

function workshopSelectedInfo() {
  return workshopModRootInfo(workshopSelectedPath());
}

function workshopSelectedDecision() {
  return workshopDecisionForInfo(workshopSelectedInfo());
}

function workshopSourceForPath(pathValue) {
  const normalized = workshopNormalizePath(pathValue).toLowerCase();
  return (state.sources || []).find((source) => workshopNormalizePath(source.path).toLowerCase() === normalized) || null;
}

function workshopSelectedIsRetired() {
  const selectedPath = workshopSelectedPath();
  if (!selectedPath) return false;
  const selectedSource = workshopSourceForPath(selectedPath);
  return sourceIsRetired(selectedSource) || workshopSelectedDecision()?.lifecycleStatus === "retired";
}

function workshopActiveSelectedPath() {
  return workshopSelectedIsRetired() ? "" : workshopSelectedPath();
}

function workshopManifest() {
  return state.inspected?.manifest || state.nextTest?.manifest || {};
}

function workshopDisplayName() {
  const manifest = workshopManifest();
  const decision = workshopSelectedDecision();
  return manifest.displayName || decision?.displayName || state.inspected?.name || state.nextTest?.name || "No mod selected";
}

function workshopLimitText(value, limit = 170) {
  const text = String(value || "").replace(/\s+/g, " ").trim();
  if (text.length <= limit) return text;
  const sliced = text.slice(0, limit - 1).replace(/\s+\S*$/, "");
  return `${sliced || text.slice(0, limit - 1)}...`;
}

function workshopPlainifyText(value) {
  return String(value || "")
    .replace(/`/g, "")
    .replace(/\bptd\s+drunk\b/g, "the drunk-status scout")
    .replace(/\bptd\s+alcohol\b/g, "the alcohol scout")
    .replace(/\bptd\s+drink\b/g, "the drink scout")
    .replace(/\bptd\s+triggers\b/g, "the trigger check")
    .replace(/\bptd\s+handoff\b/g, "the proof handoff")
    .replace(/\bptd\s+ping\b/g, "the ping check")
    .replace(/\bptd\s+cockpit\b/g, "the cockpit check")
    .replace(/\bptd\s+session\b[^\s.,;)]*/g, "the session marker")
    .replace(/\bptd\s+mark\b[^\s.,;)]*/g, "the result marker")
    .replace(/\bptd\s+[a-z0-9_-]+\b/g, "the selected scout")
    .replace(/\s+/g, " ")
    .trim();
}

function workshopPlainLimit(value, limit = 170) {
  return workshopLimitText(workshopPlainifyText(value), limit);
}

function workshopProofLine(value) {
  const plain = workshopPlainifyText(value);
  if (/loads as/i.test(plain)) return "The selected route loads cleanly and records the expected evidence.";
  return plain;
}

function workshopFirstUsefulLine(values) {
  return (values || []).map((item) => String(item || "").trim()).find(Boolean) || "";
}

function workshopPlainTitle(title, limit = 58) {
  let text = String(title || "Next test route")
    .replace(/\bv?\d+(?:\.\d+)+(?:[-_][\w-]+)?/gi, "")
    .replace(/\s{2,}/g, " ")
    .replace(/\s+-\s+/g, " ")
    .trim();
  for (const name of [workshopDisplayName(), state.nextTest?.name, state.inspected?.name].filter(Boolean)) {
    if (text.toLowerCase().startsWith(String(name).toLowerCase())) {
      text = text.slice(String(name).length).replace(/^[-:\s]+/, "").trim();
    }
  }
  return workshopLimitText(text || "Next test route", limit);
}

function workshopPlainNextGoal(data = state.nextTest) {
  if (!data) return "Needs a chart";
  if (data.title) return workshopPlainTitle(data.title, 36);
  if (data.summary) return workshopPlainLimit(data.summary, 36);
  return workshopPlainTitle(data.suggestedCommand || "Next test route", 36);
}

function workshopBookRouteLabel(decision) {
  const channel = String(decision?.releaseChannel || "").toLowerCase();
  const route = String(decision?.currentRoute || "").toLowerCase();
  if (channel === "stable") return "stable harbor";
  if (channel === "scout") return "scout voyage";
  if (route.includes("planning")) return "charted plan";
  if (channel === "lab") return "lab waters";
  return "unmapped route";
}

function workshopBookDescription(manifest, decision) {
  const summary = state.nextTest?.summary || manifest?.summary || decision?.currentRoute || "";
  if (summary) return workshopPlainLimit(summary, 210);
  return "This book has not been inspected yet. Open proof when you want the Workbench to chart the next safe test.";
}

function workshopNavigatorLines(data) {
  if (!data) return ["Inspect or refresh this book to load the current route before launching Windrose."];
  const lines = [];
  lines.push(`Next voyage: ${workshopPlainTitle(data.title || data.suggestedCommand || "Current test route")}`);
  if (data.summary) lines.push(`Navigator's note: ${workshopPlainLimit(data.summary, 190)}`);
  const setup = workshopFirstUsefulLine(data.setup);
  if (setup) lines.push(`Make ready: ${workshopPlainLimit(setup, 120)}`);
  const expected = workshopFirstUsefulLine(data.expected);
  if (expected) lines.push(`Proof to bring back: ${workshopLimitText(workshopProofLine(expected), 150)}`);
  const stop = workshopFirstUsefulLine(data.stopConditions);
  if (stop) lines.push(`Turn back if: ${workshopPlainLimit(stop, 145)}`);
  const commandCount = (data.commands || []).length;
  lines.push(commandCount ? `Exact console commands are in the goggles dashboard: ${commandCount} step(s).` : "No console command list is recorded yet; use manual review.");
  if (data.warnings?.length) lines.push(`Freshness warning: ${workshopPlainLimit(data.warnings[0], 170)}`);
  return lines;
}

function workshopStatusSeverity(errorCount, warningCount, cautionWhenMissing = false) {
  if ((errorCount || 0) > 0) return "blocked";
  if ((warningCount || 0) > 0) return "caution";
  return cautionWhenMissing ? "caution" : "neutral";
}

function workshopHigherSeverity(current, next) {
  const order = { neutral: 0, caution: 1, critical: 2, blocked: 3 };
  return (order[next] || 0) > (order[current] || 0) ? next : current;
}

function workshopAttentionState() {
  const notes = [];
  let severity = "neutral";
  const add = (nextSeverity, text) => {
    if (!text) return;
    severity = workshopHigherSeverity(severity, nextSeverity);
    notes.push({ severity: nextSeverity, text });
  };

  const retiredSelected = workshopSelectedIsRetired();
  if (retiredSelected) add("caution", "Selected source is retired/historical; choose the current merged route for testing.");

  const releaseErrors = state.releaseGate?.counts?.errors || 0;
  const releaseWarnings = state.releaseGate?.counts?.warnings || 0;
  if (releaseErrors) add("blocked", `Release Gate has ${releaseErrors} blocker(s).`);
  else if (releaseWarnings) add("caution", `Release Gate has ${releaseWarnings} caution(s).`);

  const conflictErrors = state.conflictReport?.counts?.errors || 0;
  const conflictWarnings = state.conflictReport?.counts?.warnings || 0;
  if (conflictErrors) add("blocked", `Conflict Detection has ${conflictErrors} blocker(s).`);
  else if (conflictWarnings) add("caution", `Conflict Detection has ${conflictWarnings} caution(s).`);

  const runtimeStale = state.runtimeInstallMatch?.counts?.stale || 0;
  const runtimeWarnings = state.runtimeInstallMatch?.counts?.warnings || 0;
  if (runtimeStale) add("critical", `${runtimeStale} installed runtime file comparison(s) are stale.`);
  else if (runtimeWarnings || state.runtimeInstallMatch?.ready === false) add("caution", "Runtime install match needs review.");

  const profileErrors = state.profileMarkers?.counts?.errors || 0;
  const profileWarnings = state.profileMarkers?.counts?.warnings || 0;
  if (profileErrors) add("blocked", `Profile marker check has ${profileErrors} blocker(s).`);
  else if (profileWarnings || state.profileMarkers?.ready === false) add("caution", "Profile markers need review.");

  const safetyErrors = state.ue4ssSafety?.counts?.errors || 0;
  const safetyWarnings = state.ue4ssSafety?.counts?.warnings || 0;
  if (safetyErrors) add("blocked", `Runtime safety check has ${safetyErrors} blocker(s).`);
  else if (safetyWarnings || state.ue4ssSafety?.healthy === false) add("critical", "Runtime safety check needs attention.");

  const prepErrors = state.gameplayTestPrep?.counts?.errors || 0;
  const prepWarnings = state.gameplayTestPrep?.counts?.warnings || 0;
  if (prepErrors) add("blocked", `Before Test has ${prepErrors} blocker(s).`);
  else if (prepWarnings) add("critical", `Before Test has ${prepWarnings} warning(s).`);

  const localErrors = state.localOnlySweep?.counts?.errors || 0;
  const localWarnings = state.localOnlySweep?.counts?.warnings || 0;
  if (localErrors || state.localOnlySweep?.ok === false) add("blocked", "Local-only sweep is blocked.");
  else if (localWarnings) add("caution", `Local-only sweep has ${localWarnings} caution(s).`);

  const nextWarnings = retiredSelected ? 0 : state.nextTest?.warnings?.length || 0;
  if (nextWarnings) add("caution", `Next Test has ${nextWarnings} freshness warning(s).`);

  const truthErrors = state.currentTruth?.counts?.errors || 0;
  const truthWarnings = state.currentTruth?.counts?.warnings || 0;
  if (truthErrors) add("blocked", `Current Truth has ${truthErrors} blocker(s).`);
  else if (truthWarnings) add("caution", `Current Truth has ${truthWarnings} drift warning(s).`);

  return { severity, notes };
}

function workshopQuestCharm(manifest) {
  const ui = manifest?.workbenchUi || {};
  const id = ui.questCharmId || "placeholder-compass";
  const catalog = workshopCharmCatalog[id] || workshopCharmCatalog["placeholder-compass"];
  return {
    id,
    mark: catalog.mark,
    label: ui.questCharmLabel || catalog.label,
    source: ui.questCharmSource || catalog.source,
    detail: ui.notes || manifest?.summary || "No custom quest charm selected yet."
  };
}

function workshopCharmToken({ title, label, detail, severity = "neutral", mark = "C" }) {
  const el = document.createElement("div");
  el.className = `workshop-charm ${severity}`.trim();
  el.title = [label, detail].filter(Boolean).join(" - ");
  el.innerHTML = `
    <span class="charm-mark">${escapeHtml(mark)}</span>
    <span class="charm-text">
      <span>${escapeHtml(title)}</span>
      <small>${escapeHtml(label || detail || "not checked")}</small>
    </span>
  `;
  return el;
}

function workshopReleaseLabel() {
  if (!state.releaseGate) return { severity: "neutral", label: "Uncharted", detail: "Validate Release to check shareability." };
  const errors = state.releaseGate.counts?.errors || 0;
  const warnings = state.releaseGate.counts?.warnings || 0;
  return {
    severity: workshopStatusSeverity(errors, warnings),
    label: errors ? "Do not share" : warnings ? "Needs review" : "Share review",
    detail: `${errors} blocker(s), ${warnings} caution(s)`
  };
}

function workshopConflictLabel() {
  if (!state.conflictReport) return { severity: "neutral", label: "Uncharted", detail: "Check Conflicts to compare overlap." };
  const errors = state.conflictReport.counts?.errors || 0;
  const warnings = state.conflictReport.counts?.warnings || 0;
  return {
    severity: workshopStatusSeverity(errors, warnings),
    label: errors ? "Collision risk" : warnings ? "Shared waters" : "Clear waters",
    detail: `${errors} blocker(s), ${warnings} caution(s)`
  };
}

function workshopInstallLabel() {
  if (!state.runtimeInstallMatch) return { severity: "neutral", label: "Uncharted", detail: "Refresh Proof checks runtime install match." };
  const stale = state.runtimeInstallMatch.counts?.stale || 0;
  const warnings = state.runtimeInstallMatch.counts?.warnings || 0;
  return {
    severity: stale ? "critical" : warnings || state.runtimeInstallMatch.ready === false ? "caution" : "neutral",
    label: stale ? "Stale rigging" : warnings || state.runtimeInstallMatch.ready === false ? "Check rigging" : "Matched rigging",
    detail: `${stale} stale, ${warnings} warning(s)`
  };
}

function workshopCurrentTruthLabel() {
  if (!state.currentTruth) return { severity: "neutral", label: "Uncharted", detail: "Refresh Current Truth to compare durable route docs." };
  const errors = state.currentTruth.counts?.errors || 0;
  const warnings = state.currentTruth.counts?.warnings || 0;
  const human = state.currentTruth.counts?.humanConfirmationRequired || 0;
  return {
    severity: workshopStatusSeverity(errors, warnings),
    label: errors ? "Truth blocked" : warnings ? "Truth drift" : human ? "Watch and confirm" : "Truth aligned",
    detail: `${errors} blocker(s), ${warnings} caution(s), ${human} human confirmation note(s)`
  };
}

function renderWorkshopBooks() {
  const shelf = $("workshop-book-shelf");
  if (!shelf) return;
  shelf.innerHTML = "";
  const shelfNote = $("workshop-shelf-note");
  const curated = workshopCuratedShelf();
  const selectedInfo = workshopSelectedIsRetired() ? { folder: "" } : workshopSelectedInfo();
  const selectedFolder = String(selectedInfo.folder || "").toLowerCase();
  if (shelfNote) {
    const hiddenParts = [
      curated.hiddenCount ? `${curated.hiddenCount} source/archive duplicate(s)` : "",
      curated.retiredCount ? `${curated.retiredCount} retired/historical source(s)` : ""
    ].filter(Boolean).join(" and ");
    shelfNote.textContent = curated.rawCount
      ? `${curated.entries.length} active book(s). ${hiddenParts || "No hidden sources"} live in the goggles dashboard.`
      : "Scan sources from the goggles dashboard to fill the shelf.";
  }
  if (!curated.entries.length) {
    shelf.innerHTML = `<div class="row health info"><div class="row-main">No mod sources found yet. Scan Sources from the Mods tab.</div></div>`;
    return;
  }
  for (const entry of curated.entries) {
    const source = entry.source;
    const sourcePath = String(source.path || "");
    const active = selectedFolder && String(entry.info.folder || "").toLowerCase() === selectedFolder;
    const routeLabel = workshopBookRouteLabel(entry.decision);
    const warningCount = entry.decision?.warnings?.length || 0;
    const button = document.createElement("button");
    button.type = "button";
    button.className = `mod-book${active ? " active" : ""}`;
    button.dataset.workshopSource = sourcePath;
    button.title = sourcePath;
    button.innerHTML = `
      <span class="book-spine" aria-hidden="true">${escapeHtml((source.name || "?").slice(0, 1).toUpperCase())}</span>
      <span class="book-title">${escapeHtml(source.name || "Unnamed mod")}</span>
      <span class="book-meta">${escapeHtml(routeLabel)}${warningCount ? ` | ${warningCount} caution(s)` : ""}</span>
    `;
    shelf.append(button);
  }
}

function renderWorkshop() {
  const panel = $("workshop");
  if (!panel) return;
  renderWorkshopBooks();

  const manifest = workshopManifest();
  const summary = $("workshop-selected-summary");
  const charms = $("workshop-charm-strip");
  const output = $("workshop-next-test");
  const attentionList = $("workshop-attention-list");
  const goggles = $("workshop-goggles");
  const gogglesLabel = $("workshop-goggles-label");
  const rawSelectedPath = workshopSelectedPath();
  const selectedPath = workshopActiveSelectedPath();
  const retiredSelected = Boolean(rawSelectedPath && !selectedPath);
  const selectedDecision = workshopSelectedDecision();
  const attention = workshopAttentionState();

  if (goggles) {
    goggles.className = `workshop-goggles ${attention.severity}`;
    goggles.setAttribute("aria-label", `Safety goggles ${attention.severity}. ${attention.notes.length} attention note(s).`);
  }
  if (gogglesLabel) {
    gogglesLabel.textContent = attention.severity === "neutral" ? "Goggles: clear" : `Goggles: ${attention.severity} (${attention.notes.length})`;
  }

  if (summary) {
    summary.innerHTML = "";
    const routeLabel = workshopBookRouteLabel(selectedDecision);
    const version = manifest.version || state.inspected?.version || "";
    summary.innerHTML = retiredSelected ? `
      <h3 class="workshop-book-name">Retired Route</h3>
      <p class="captain-note">The previously selected source is historical evidence, not a current test book. Use the active Follow the Ball route for the merged pickup-radius work.</p>
      <div class="workshop-plain-lines"><span>retired/historical</span><span>${escapeHtml(selectedDecision?.supersededBy || "use current route")}</span></div>
    ` : selectedPath ? `
      <h3 class="workshop-book-name">${escapeHtml(workshopDisplayName())}</h3>
      <p class="captain-note">${escapeHtml(workshopBookDescription(manifest, selectedDecision))}</p>
      <div class="workshop-plain-lines">
        <span>${escapeHtml(routeLabel)}</span>
        ${version ? `<span>${escapeHtml(version)}</span>` : ""}
        <span>${escapeHtml(workshopQuestCharm(manifest).label)}</span>
      </div>
    ` : `
      <p class="captain-note">Choose a book from the shelf. The goggles dashboard keeps the exact paths, commands, and release checks.</p>
      <div class="workshop-plain-lines"><span>No book open</span></div>
    `;
  }

  if (charms) {
    charms.innerHTML = "";
    if (retiredSelected) {
      charms.append(
        workshopCharmToken({ title: "Route", label: "Retired", detail: "Historical evidence only.", severity: "caution", mark: "H" }),
        workshopCharmToken({ title: "Use", label: selectedDecision?.supersededBy || "Current route", detail: "Open the current merged route for testing.", severity: "neutral", mark: "U" })
      );
    } else {
      const quest = workshopQuestCharm(manifest);
      const release = workshopReleaseLabel();
      const conflict = workshopConflictLabel();
      const install = workshopInstallLabel();
      const truth = workshopCurrentTruthLabel();
      const nextWarnings = state.nextTest?.warnings?.length || 0;
      charms.append(
        workshopCharmToken({ title: "Quest", label: quest.label, detail: quest.detail, severity: "neutral", mark: quest.mark }),
        workshopCharmToken({ title: "Voyage", label: workshopPlainNextGoal(), detail: state.nextTest?.title || "", severity: nextWarnings ? "caution" : state.nextTest ? "neutral" : "caution", mark: "T" }),
        workshopCharmToken({ title: "Truth", label: truth.label, detail: truth.detail, severity: truth.severity, mark: "U" }),
        workshopCharmToken({ title: "Release", label: release.label, detail: release.detail, severity: release.severity, mark: "R" }),
        workshopCharmToken({ title: "Conflict", label: conflict.label, detail: conflict.detail, severity: conflict.severity, mark: "C" }),
        workshopCharmToken({ title: "Install", label: install.label, detail: install.detail, severity: install.severity, mark: "I" })
      );
    }
  }

  if (output) {
    if (retiredSelected) {
      output.textContent = "This selected source is retired. Open Follow the Ball for the current merged magnet test route, or use the Retired / historical filter in the goggles dashboard for old evidence.";
    } else if (!selectedPath) {
      output.textContent = "Choose a mod book to see the current next-test route.";
    } else if (!state.nextTest) {
      output.textContent = "Inspect or refresh the selected book to load next-test evidence.";
    } else {
      output.textContent = workshopNavigatorLines(state.nextTest).join("\n\n");
    }
  }

  if (attentionList) {
    attentionList.innerHTML = "";
    if (!attention.notes.length) {
      attentionList.append(row("Clear", retiredSelected ? "The selected source is retired; choose a current book for a Workshop review." : selectedPath ? "No critical Workshop attention notes are active." : "Choose a mod book to start a Workshop review.", "", "health ok"));
    } else {
      for (const item of attention.notes.slice(0, 10)) {
        const level = item.severity === "blocked" || item.severity === "critical" ? "error" : "warning";
        attentionList.append(row(item.severity.toUpperCase(), item.text, "", `health ${level}`));
      }
    }
  }
}

async function workshopSelectSource(path) {
  if (!path) return;
  $("mod-path").value = path;
  if ($("source-select")) $("source-select").value = path;
  state.inspected = null;
  state.releaseGate = null;
  state.conflictReport = null;
  state.nextTest = null;
  state.currentTruth = null;
  renderWorkshop();
  await inspectMod();
}

async function workshopRefreshProof() {
  if (!workshopSelectedPath()) {
    toast("Choose a mod book first.");
    return;
  }
  await inspectMod();
  const results = await Promise.allSettled([
    validateReleaseGate(),
    checkConflicts(),
    loadRuntimeInstallMatch(),
    loadUe4ssSafety(),
    loadProfileMarkerCheck(),
    loadLocalOnlySweep(),
    loadCurrentTruth()
  ]);
  const rejected = results.filter((item) => item.status === "rejected");
  renderWorkshop();
  toast(rejected.length ? `Workshop proof refreshed with ${rejected.length} issue(s).` : "Workshop proof refreshed.");
}

async function useNextTestInDebug() {
  const data = state.nextTest || await loadNextTest();
  activateTab("debug");
  if ($("debug-test-command")) $("debug-test-command").value = data.suggestedCommand || "";
  if ($("session-goal")) $("session-goal").value = data.title || "";
  if ($("session-expected")) {
    $("session-expected").value = [data.summary || "", ...(data.expected || [])].filter(Boolean).join("\n");
  }
  if ($("session-markers")) $("session-markers").value = (data.commands || []).join("\n");
  if ($("session-limits")) $("session-limits").value = ((data.stopConditions || []).length ? data.stopConditions : (data.warnings || [])).join("\n");
  if ($("session-next-action")) {
    $("session-next-action").value = [
      data.suggestedCommand ? `Prepare and run ${data.suggestedCommand}.` : "Prepare and run the listed next-test route.",
      "Copy logs and finalize the session summary after the in-game pass."
    ].join("\n");
  }
  toast(data.suggestedCommand ? `Debug prep filled for ${data.suggestedCommand}.` : "Debug prep filled for manual next-test review.");
}

function row(title, meta, actionsHtml, extraClass = "") {
  const el = document.createElement("div");
  el.className = `row ${extraClass}`.trim();
  el.innerHTML = `
    <div class="row-main">
      <div>${escapeHtml(title)}</div>
      ${meta ? `<div class="row-meta">${escapeHtml(meta)}</div>` : ""}
    </div>
    ${actionsHtml ? `<div class="row-actions">${actionsHtml}</div>` : ""}
  `;
  return el;
}

function renderRuntimeModRow(mod) {
  const status = mod.status || ((mod.modsTxt === "1" || mod.enabledTxt === "1") ? "enabled"
    : (mod.modsTxt === "0" || mod.enabledTxt === "0") ? "disabled" : "unlisted");
  const enabled = Boolean(mod.enabled ?? status.startsWith("enabled"));
  const mixed = Boolean(mod.mixed || status.includes("mixed"));
  const stateClass = enabled ? "enabled" : status === "unlisted" ? "unlisted" : "disabled";
  const rowClass = enabled ? "health ok" : status === "unlisted" ? "health info" : "health warning";
  const statusLabel = mixed ? `${enabled ? "ENABLED" : "DISABLED"} / MIXED LISTS`
    : enabled ? "ENABLED"
      : status === "unlisted" ? "UNLISTED"
        : "DISABLED";
  const modsTxt = mod.listFlags?.modsTxt || mod.modsTxt || "missing";
  const enabledTxt = mod.listFlags?.enabledTxt || mod.enabledTxt || "missing";
  const actions = `
    ${enabled ? `<button data-disable="${escapeHtml(mod.name)}">Disable</button>` : `<button data-enable="${escapeHtml(mod.name)}">Enable</button>`}
    <button class="danger" data-uninstall="${escapeHtml(mod.name)}">Uninstall</button>
  `;
  const el = document.createElement("div");
  el.className = `row runtime-mod-row ${rowClass}`.trim();
  el.innerHTML = `
    <div class="row-main">
      <div class="runtime-title-line">
        <span class="runtime-status ${stateClass}">${escapeHtml(statusLabel)}</span>
        <span>${escapeHtml(mod.name)}</span>
      </div>
      <div class="row-meta">
        version ${escapeHtml(mod.version || "unknown")} | folder ${mod.folderExists ? "installed" : "missing"}
      </div>
      <div class="runtime-flags">
        mods.txt=${escapeHtml(modsTxt)} | enabled.txt=${escapeHtml(enabledTxt)}
      </div>
    </div>
    <div class="row-actions">${actions}</div>
  `;
  return el;
}

function escapeHtml(value) {
  return String(value ?? "").replace(/[&<>"']/g, (ch) => ({
    "&": "&amp;",
    "<": "&lt;",
    ">": "&gt;",
    '"': "&quot;",
    "'": "&#39;"
  }[ch]));
}

async function loadStatus() {
  const data = await api("/api/status");
  state.settings = data.settings;
  state.projectDir = data.projectDir || "";
  $("project-path").textContent = data.projectDir;
  renderPermissionWarning(data.permissions);
  $("mod-path").value = state.settings.SelectedRuntimeModPath || "";
  if ($("git-mod-path")) $("git-mod-path").value = state.settings.SelectedRuntimeModPath || "";
  for (const [key, value] of Object.entries(state.settings)) {
    const input = $(`setting-${key}`);
    if (input) input.value = value ?? "";
  }
}

function renderPermissionWarning(permissions) {
  const banner = $("permission-warning");
  const problems = [];
  if (permissions?.ue4ssMods && !permissions.ue4ssMods.ok) problems.push(`UE4SS Mods is not writable: ${permissions.ue4ssMods.error}`);
  if (permissions?.paksMods && !permissions.paksMods.ok) problems.push(`Pak ~mods is not writable: ${permissions.paksMods.error}`);
  if (!problems.length) {
    banner.hidden = true;
    banner.textContent = "";
    return;
  }
  banner.hidden = false;
  banner.textContent = `${problems.join(" ")} Launch the dashboard as administrator to install or uninstall mods in the Windrose game folder.`;
}

async function loadSources() {
  const data = await api("/api/mod/sources");
  state.sources = data.sources || [];
  renderSourceChoices();
}

function sourceIsRetired(source) {
  return Boolean(source?.retired) || source?.lifecycleStatus === "retired";
}

function filteredSources() {
  const filter = $("source-filter")?.value || "all";
  if (filter === "retired") return state.sources.filter(sourceIsRetired);
  const activeSources = state.sources.filter((source) => !sourceIsRetired(source));
  if (filter === "lua") return activeSources.filter((source) => /lua|runtime/i.test(source.kind));
  if (filter === "pak") return activeSources.filter((source) => /pak/i.test(source.kind));
  return activeSources;
}

function sourceLocationLabel(sourcePath) {
  const normalizedRoot = String(state.projectDir || "").replace(/\\/g, "/").replace(/\/+$/, "");
  const normalizedPath = String(sourcePath || "").replace(/\\/g, "/");
  if (!normalizedRoot) return normalizedPath || sourcePath;
  if (normalizedPath.toLowerCase() === normalizedRoot.toLowerCase()) return ".";
  if (normalizedPath.toLowerCase().startsWith(`${normalizedRoot.toLowerCase()}/`)) {
    return normalizedPath.slice(normalizedRoot.length + 1);
  }
  return normalizedPath;
}

function sourceChoiceText(source) {
  const lifecycle = sourceIsRetired(source)
    ? `, retired${source.supersededBy ? ` -> ${source.supersededBy}` : ""}`
    : "";
  return `${source.name} (${source.kind}${lifecycle}) - ${sourceLocationLabel(source.path)}`;
}

function renderSourceChoices() {
  const sources = filteredSources();
  const select = $("source-select");
  const datalist = $("known-sources");
  select.innerHTML = "";
  datalist.innerHTML = "";
  for (const source of sources) {
    const label = sourceChoiceText(source);
    const option = document.createElement("option");
    option.value = source.path;
    option.textContent = label;
    option.title = source.path;
    select.append(option);

    const dataOption = document.createElement("option");
    dataOption.value = source.path;
    dataOption.label = label;
    datalist.append(dataOption);
  }
  if (!sources.length) {
    const option = document.createElement("option");
    option.value = "";
    option.textContent = "No matching sources";
    select.append(option);
  }
  renderWorkshop();
}

async function saveSettings() {
  const next = { ...state.settings };
  for (const key of ["WindroseInstallPath", "UE4SSPath", "UE4SSModsPath", "PaksModsPath", "UnrealPakPath", "IoStoreUtilitiesModulePath", "LastLogCopyPath", "CompanionEndpoint", "FModelExportsPath", "AssetResearchRoot", "CharacterEditorAgentRoot"]) {
    next[key] = $(`setting-${key}`).value;
  }
  const data = await api("/api/settings", { method: "POST", body: JSON.stringify(next) });
  state.settings = data.settings;
  toast("Settings saved.");
  await refreshAll();
}

async function inspectMod() {
  const path = $("mod-path").value.trim();
  const details = await api("/api/mod/inspect", { method: "POST", body: JSON.stringify({ path }) });
  renderDetails(details);
  renderManifestBackfill(null);
  renderReleaseArchiveHelper(null);
  await loadNextTest().catch((error) => toast(error.message));
  await loadCurrentTruth().catch((error) => toast(error.message));
  toast(`Inspected ${details.name}.`);
}

async function previewMod() {
  openModsDrawer("mods-evidence-manifest");
  const path = $("mod-path").value.trim();
  const preview = await api("/api/mod/preview", { method: "POST", body: JSON.stringify({ path }) });
  renderPreview(preview);
  toast(preview.canInstall ? `Preview ready for ${preview.details.name}.` : `Preview found issues for ${preview.details.name}.`);
}

async function installMod() {
  const path = $("mod-path").value.trim();
  if (!state.preview || state.preview.details?.root !== state.inspected?.root) {
    await previewMod();
  }
  const backup = $("backup-before-install").checked;
  const data = await api("/api/mod/install", { method: "POST", body: JSON.stringify({ path, backup }) });
  const backupText = data.backup?.path ? ` Backup: ${data.backup.path}` : "";
  const sessionText = data.sessionPath ? ` Session: ${data.sessionPath}` : "";
  const isPak = data.kind === "Pak mod package" || data.kind === "pak-override" || data.kind === "pak-iostore";
  const isLua = data.kind === "ue4ss-lua" || data.kind === "UE4SS runtime mod";
  toast((isPak ? "Pak package installed." : isLua ? "Lua checker installed." : "Runtime mod installed.") + backupText + sessionText);
  await refreshAll();
}

async function refreshRuntime() {
  const data = await api("/api/runtime/installed");
  const list = $("runtime-list");
  const summary = $("runtime-summary");
  list.innerHTML = "";
  if (summary) {
    const counts = data.summary || {};
    summary.textContent = `Runtime mod flags: ${counts.enabled ?? 0} enabled, ${counts.disabled ?? 0} disabled, ${counts.unlisted ?? 0} unlisted${counts.mixed ? `, ${counts.mixed} mixed` : ""}. ${counts.restartNote || "Restart Windrose after changing runtime mod flags."}`;
  }
  if (!data.mods.length) {
    list.innerHTML = `<div class="row"><div class="row-main">No runtime mods found.</div></div>`;
    return;
  }
  for (const mod of data.mods) {
    list.append(renderRuntimeModRow(mod));
  }
}

async function refreshPaks() {
  const data = await api("/api/paks");
  const list = $("pak-list");
  list.innerHTML = "";
  if (!data.paks.length) {
    list.innerHTML = `<div class="row"><div class="row-main">No pak files found.</div></div>`;
    return;
  }
  const families = new Map();
  for (const pak of data.paks) {
    const family = pak.family || pak.name.replace(/\.(pak|ucas|utoc)$/i, "");
    if (!families.has(family)) families.set(family, []);
    families.get(family).push(pak);
  }
  for (const [family, files] of families.entries()) {
    const totalBytes = files.reduce((sum, file) => sum + (Number(file.length) || 0), 0);
    const extensions = files.map((file) => file.extension || file.name.split(".").pop()).join(", ");
    const details = `${files.length} file(s) | ${Math.round(totalBytes / 1024)} KB | ${extensions}`;
    const actions = `<button class="danger" data-uninstall-pak="${escapeHtml(family)}">Uninstall</button>`;
    list.append(row(family, details, actions));
  }
}

async function copyLog() {
  const data = await api("/api/log/copy", { method: "POST", body: "{}" });
  toast(`Copied log to ${data.path}`);
  await loadProjectLog();
}

async function copyLogAndPrepareAnalysis() {
  await copyLog();
  const handoff = await api("/api/log/handoff", { method: "POST", body: "{}" });
  $("log-handoff").textContent = [
    `Handoff file: ${handoff.path}`,
    `Interesting lines found: ${handoff.interestingLineCount}`,
    handoff.profileMarkerCounts ? `Profile marker warnings: ${handoff.profileMarkerCounts.warnings ?? 0}` : "",
    handoff.profileMarkerCounts ? `Profile marker errors: ${handoff.profileMarkerCounts.errors ?? 0}` : "",
    "",
    ...((handoff.profileMarkerItems || []).slice(0, 10).map((item) => `${item.level.toUpperCase()} ${item.mod || item.profile}: ${item.message}`)),
    handoff.profileMarkerItems?.length ? "" : "",
    ...(handoff.recentInterestingLines || [])
  ].filter((line) => line !== "").join("\n");
  toast("Prepared log analysis handoff.");
}

function renderConsoleBridgeCommandOptions(data) {
  const select = $("console-bridge-command");
  if (!select || !data) return;
  const selected = select.value;
  const tierRank = { "read-only": 0, scout: 1, "mutating-lab": 2, "server-risk": 3 };
  const commandPriority = { cockpit: 0, ping: 1, status: 2, help: 3, goals: 4, goal: 5, route: 6, handoff: 7 };
  const priorityFor = (value) => {
    const parts = String(value || "").trim().toLowerCase().split(/\s+/);
    return commandPriority[parts[1]] ?? 50;
  };
  const options = data.commandOptions || [];
  const commands = options.length
    ? options.map((item) => ({ ...item, value: item.consoleLine || `${data.prefix || ""} ${item.command || ""}`.trim() }))
    : (data.allowedCommands || []).map((command) => ({ value: command, accessTier: "scout" }));
  const unique = commands
    .filter((item, index, list) => list.findIndex((other) => other.value === item.value) === index)
    .sort((a, b) => {
      const rank = (tierRank[a.accessTier] ?? 1) - (tierRank[b.accessTier] ?? 1);
      return rank || priorityFor(a.value) - priorityFor(b.value) || a.value.localeCompare(b.value);
    });
  select.innerHTML = "";
  for (const item of unique) {
    const option = document.createElement("option");
    option.value = item.value;
    option.textContent = item.accessTier ? `${item.value} [${item.accessTier}]` : item.value;
    select.append(option);
  }
  if (unique.some((item) => item.value === selected)) select.value = selected;
}

function bridgeCommandKey(value) {
  const parts = String(value || "").trim().toLowerCase().split(/\s+/).filter(Boolean);
  if (parts.length >= 2) return `${parts[0]} ${parts[1]}`;
  return parts[0] || "";
}

function bridgeCommandPolicyForInput(data, command) {
  const key = bridgeCommandKey(command);
  const profileOptions = (data?.profiles || []).flatMap((profile) => {
    return (profile.commandOptions || []).map((item) => ({
      ...item,
      consoleLine: item.consoleLine || `${profile.prefix || ""} ${item.command || ""}`.trim()
    }));
  });
  const options = [...(data?.commandOptions || []), ...profileOptions];
  return options.find((item) => bridgeCommandKey(item.consoleLine || `${data.prefix || ""} ${item.command || ""}`) === key) || null;
}

function summarizeCommandTiers(options = []) {
  const counts = {};
  for (const item of options) counts[item.accessTier || "unknown"] = (counts[item.accessTier || "unknown"] || 0) + 1;
  return Object.entries(counts).map(([tier, count]) => `${tier}:${count}`).join(" ");
}

function renderConsoleBridge(data) {
  state.consoleBridge = data;
  renderConsoleBridgeCommandOptions(data);
  const status = $("console-bridge-status");
  const output = $("console-bridge-output");
  if (!status || !output) return;
  status.innerHTML = "";
  const pending = data.pending;
  const ack = data.ack;
  const sendButton = $("send-console-bridge");
  if (sendButton) sendButton.disabled = Boolean(pending) || data.dashboardBridgeEnabled === false;
  const fields = [
    ["Bridge", data.displayName || data.profile || ""],
    ["Mode", data.dashboardBridgeEnabled === false ? "console-only" : "dashboard file bridge"],
    ["Profile source", data.source || ""],
    ["Manifest", data.manifestPath || ""],
    ["Runtime", data.installed ? `${data.installed.name} ${data.installed.version}` : "not installed"],
    ["Command tiers", summarizeCommandTiers(data.commandOptions || [])],
    ["Scripts", data.scriptsFolderExists ? "ready" : "missing"],
    ["Pending", pending ? `${pending.command || ""} ${pending.args || ""}`.trim() || pending.id || "present" : "none"],
    ["Ack", ack ? `${ack.status || "unknown"} ${ack.command || ""}`.trim() : "none"],
    ["Ack id", ack?.id || ""],
    ["Command file", data.commandPath || ""],
    ["Ack file", data.ackPath || ""]
  ];
  for (const [key, value] of fields) {
    const dt = document.createElement("dt");
    dt.textContent = key;
    const dd = document.createElement("dd");
    dd.textContent = value ?? "";
    status.append(dt, dd);
  }
  const lines = [];
  if (data.dashboardBridgeEnabled === false) {
    lines.push("Console-only runtime profile:");
    lines.push("  Run commands directly in the UE4SS console; this profile intentionally has no dashboard command/ack file.");
    lines.push("");
  }
  if (data.queued) {
    lines.push(`Queued: ${data.queued.consoleLine}`);
    lines.push(`Id: ${data.queued.id}`);
    lines.push("");
  }
  if (pending) {
    lines.push("Pending command:");
    lines.push(`  ${pending.console_line || `${pending.command || ""} ${pending.args || ""}`.trim()}`);
    lines.push(`  id=${pending.id || ""}`);
    lines.push("  Wait for the game ack, or clear this pending command before sending another.");
    lines.push("");
  }
  if (ack) {
    lines.push("Last acknowledgement:");
    lines.push(`  status=${ack.status || ""}`);
    lines.push(`  command=${ack.command || ""}`);
    lines.push(`  message=${ack.message || ""}`);
    lines.push(`  last_result=${ack.last_result || ""}`);
    if (ack.outputs?.length) {
      lines.push("");
      lines.push("Output:");
      for (const line of ack.outputs) lines.push(`  ${line}`);
    }
  } else {
    lines.push("No acknowledgement yet.");
  }
  output.textContent = lines.join("\n");
}

async function loadConsoleBridge() {
  const data = await api("/api/console/bridge");
  renderConsoleBridge(data);
  return data;
}

async function sendConsoleBridgeCommand() {
  const command = $("console-bridge-custom").value.trim() || $("console-bridge-command").value;
  const policy = bridgeCommandPolicyForInput(state.consoleBridge, command);
  const body = { command };
  if (policy?.requiresConfirmation) {
    const message = policy.accessTier === "server-risk"
      ? `${command} is server-risk. Only queue this in a private lab session.`
      : `${command} is a ${policy.accessTier} command. Confirm this is a private/local lab action.`;
    if (!window.confirm(message)) return;
    body.allowLabCommand = true;
    if (policy.accessTier === "server-risk") body.allowServerRisk = true;
  }
  const data = await api("/api/console/bridge/queue", { method: "POST", body: JSON.stringify(body) });
  $("console-bridge-custom").value = "";
  renderConsoleBridge(data);
  toast(`Queued ${data.queued?.consoleLine || command}.`);
}

async function clearConsoleBridgeCommand() {
  const command = $("console-bridge-custom").value.trim() || $("console-bridge-command").value;
  const data = await api("/api/console/bridge/clear", { method: "POST", body: JSON.stringify({ command }) });
  renderConsoleBridge(data);
  toast("Cleared pending bridge command.");
}

function renderMobileInfo(data) {
  state.mobileInfo = data;
  const status = $("mobile-info-status");
  const output = $("mobile-info-output");
  if (!status || !output) return;
  status.innerHTML = "";
  const fields = [
    ["Mode", data.mode === "lan-mobile" ? "LAN/mobile" : "desktop only"],
    ["Desktop", data.desktopUrl || ""],
    ["Phone URL", data.mobileUrls?.[0] || "not exposed"],
    ["Pairing PIN", data.pin || (data.pinRequired ? "available from the desktop dashboard" : "not required")]
  ];
  for (const [key, value] of fields) {
    const dt = document.createElement("dt");
    dt.textContent = key;
    const dd = document.createElement("dd");
    dd.textContent = value ?? "";
    status.append(dt, dd);
  }
  const lines = [];
  if (data.mobileUrls?.length) {
    lines.push("Open on your phone:");
    for (const url of data.mobileUrls) lines.push(`  ${url}`);
    lines.push("");
    lines.push(`Pairing PIN: ${data.pin || "refresh from the desktop dashboard"}`);
  } else {
    lines.push("The dashboard is only listening on this PC.");
    lines.push("Use the LAN mobile launcher when you want phone access.");
  }
  lines.push("");
  lines.push(data.allowedSurface || "");
  output.textContent = lines.join("\n").trim();
}

async function loadMobileInfo() {
  const data = await api("/api/mobile/info");
  renderMobileInfo(data);
  return data;
}

async function loadProjectLog() {
  const data = await api("/api/log/project");
  state.projectLogText = data.text || "";
  $("log-path").textContent = data.path || "";
  renderProjectLog();
}

async function loadAssetStatus() {
  const data = await api("/api/assets/status");
  const dl = $("asset-status");
  if (!dl) return;
  dl.innerHTML = "";
  const fields = [
    ["Exports", data.root],
    ["Found", data.exists ? "yes" : "no"],
    ["JSON", data.counts?.json ?? 0],
    ["UAsset", data.counts?.uasset ?? 0],
    ["Notes", data.researchRoot],
    ["Policy", data.policy]
  ];
  for (const [key, value] of fields) {
    const dt = document.createElement("dt");
    dt.textContent = key;
    const dd = document.createElement("dd");
    dd.textContent = value ?? "";
    dl.append(dt, dd);
  }
}

function renderCharacterEditorEvidence(data) {
  state.characterEditorEvidence = data;
  const summary = $("character-evidence-summary");
  const list = $("character-evidence-list");
  const output = $("character-evidence-output");
  if (!summary || !list || !output) return;
  summary.innerHTML = "";
  list.innerHTML = "";
  const foundCommands = (data.commands || []).filter((command) => command.exists);
  const fields = [
    ["Root", data.root || ""],
    ["Exports", data.exportsRoot || ""],
    ["Found", data.exists ? "yes" : "no"],
    ["Latest folders", `${foundCommands.length}/5`],
    ["Warnings", data.warnings?.length ?? 0],
    ["Checked", data.checkedUtc || ""]
  ];
  for (const [key, value] of fields) {
    const dt = document.createElement("dt");
    dt.textContent = key;
    const dd = document.createElement("dd");
    dd.textContent = value ?? "";
    summary.append(dt, dd);
  }
  if (!foundCommands.length) {
    list.append(row("No Agent exports", "Run Agent report, health, fleet, worlds, or diff to create read-only evidence.", "", "health warning"));
  } else {
    for (const command of data.commands || []) {
      const level = command.exists ? (command.excludedLocalOnlyFiles ? "warning" : "ok") : "warning";
      const fileCount = (command.files || []).length;
      const meta = command.exists
        ? `${command.folderName} | ${fileCount} distilled file(s) | ${command.excludedLocalOnlyFiles || 0} local-only excluded`
        : "missing";
      list.append(row(command.command, meta, "", `health ${level}`));
    }
  }
  const lines = [
    data.policy || "",
    "",
    "Latest Agent folders:",
    ...((data.commands || [])
      .filter((command) => command.exists)
      .map((command) => `  ${command.command}: ${command.folderName}`)),
    "",
    "Distilled facts:",
    ...((data.facts || []).slice(0, 60).map((fact) => `  ${fact}`)),
    "",
    "Cautions:",
    ...((data.warnings || []).map((warning) => `  ${warning}`))
  ].filter((line, index, listLines) => line || listLines[index - 1]);
  output.textContent = lines.join("\n").trim() || "No Character Editor Agent evidence was found.";
}

async function loadCharacterEditorEvidence() {
  const data = await api("/api/character-editor/evidence");
  renderCharacterEditorEvidence(data);
  return data;
}

async function buildAssetIndex() {
  openAssetsDrawer("assets-metadata");
  await withAssetBusy("Building asset index", "Scanning export metadata. This can take a bit for large FModel exports.", async () => {
    toast("Building metadata-only asset index...");
    const data = await api("/api/assets/index", { method: "POST", body: "{}" });
    state.assetIndex = data;
    renderAssetIndex(data);
    toast(`Indexed ${data.summary?.totalFiles ?? 0} local asset file(s).`);
  });
}

async function loadAssetIndex() {
  openAssetsDrawer("assets-metadata");
  await withAssetBusy("Loading asset index", "Reading the saved metadata index.", async () => {
    const data = await api("/api/assets/index");
    state.assetIndex = data;
    renderAssetIndex(data);
    toast(data.exists ? "Loaded asset index." : "No asset index found yet.");
  });
}

function renderAssetIndex(data) {
  const status = $("asset-index-status");
  const folders = $("asset-folder-summary");
  const recent = $("asset-recent-files");
  if (!status || !folders || !recent) return;
  status.innerHTML = "";
  folders.innerHTML = "";
  recent.innerHTML = "";
  if (!data?.exists && !data?.summary) {
    status.innerHTML = `<dt>Index</dt><dd>Not built yet</dd><dt>Path</dt><dd>${escapeHtml(data?.path || "")}</dd>`;
    folders.innerHTML = `<div class="row"><div class="row-main">Build an index after FModel exports finish.</div></div>`;
    recent.innerHTML = `<div class="row"><div class="row-main">No indexed files yet.</div></div>`;
    return;
  }
  const summary = data.summary || {};
  const fields = [
    ["Generated", summary.generated],
    ["Files", summary.totalFiles],
    ["Size", formatBytes(summary.totalBytes || 0)],
    ["Index", data.path || ""]
  ];
  for (const [key, value] of fields) {
    const dt = document.createElement("dt");
    dt.textContent = key;
    const dd = document.createElement("dd");
    dd.textContent = value ?? "";
    status.append(dt, dd);
  }
  const folderItems = summary.folders || [];
  if (!folderItems.length) {
    folders.innerHTML = `<div class="row"><div class="row-main">No folder summary available.</div></div>`;
  } else {
    for (const item of folderItems.slice(0, 30)) {
      folders.append(row(item.folder, `${item.files} files | ${item.json} JSON | ${formatBytes(item.bytes)}`, ""));
    }
  }
  const recentFiles = data.recentFiles || [];
  if (!recentFiles.length) {
    recent.innerHTML = `<div class="row"><div class="row-main">Recent file list appears after loading a saved index.</div></div>`;
  } else {
    for (const file of recentFiles.slice(0, 40)) {
      recent.append(row(file.relativePath, `${file.extension} | ${formatBytes(file.length)} | ${file.lastWriteTime}`, ""));
    }
  }
}

function formatBytes(value) {
  const bytes = Number(value) || 0;
  if (bytes >= 1024 * 1024 * 1024) return `${(bytes / (1024 * 1024 * 1024)).toFixed(2)} GB`;
  if (bytes >= 1024 * 1024) return `${(bytes / (1024 * 1024)).toFixed(2)} MB`;
  if (bytes >= 1024) return `${(bytes / 1024).toFixed(1)} KB`;
  return `${bytes} B`;
}

function activeAssetResearchPreset() {
  const key = $("asset-research-focus")?.value || "drowned";
  return assetResearchPresets[key] || assetResearchPresets.general;
}

function setAssetResearchInputsFromPreset() {
  const preset = activeAssetResearchPreset();
  if ($("asset-request-topic")) $("asset-request-topic").value = preset.topic;
  if ($("asset-topic")) $("asset-topic").value = preset.topic;
  if ($("asset-request-text")) $("asset-request-text").value = preset.request;
  if ($("asset-request-terms")) $("asset-request-terms").value = preset.terms.join(", ");
  if ($("asset-search")) $("asset-search").value = preset.terms.slice(0, 4).join(", ");
  renderAssetResearchGuide();
}

function appendAssetResearchTerm(term) {
  const input = $("asset-request-terms");
  if (!input) return;
  const current = input.value.split(/[\r\n,]+/).map((item) => item.trim()).filter(Boolean);
  if (!current.some((item) => item.toLowerCase() === term.toLowerCase())) current.push(term);
  input.value = current.join(", ");
}

function matchesAssetResearchPreset(record, preset) {
  const terms = preset.matchTerms || [];
  if (!terms.length) return true;
  const haystack = [
    record.visibleName,
    record.topic,
    record.assetPath,
    record.sessionPath,
    record.notes
  ].filter(Boolean).join(" ").toLowerCase();
  return terms.some((term) => haystack.includes(term.toLowerCase()));
}

function assetResearchRelationshipSummary(preset) {
  const records = state.assetRelationshipRows || state.assetRelationships?.records || [];
  const related = records.filter((record) => matchesAssetResearchPreset(record, preset));
  const counts = related.reduce((acc, record) => {
    const key = record.confidence || "candidate";
    acc[key] = (acc[key] || 0) + 1;
    return acc;
  }, {});
  return { related, counts };
}

function renderAssetResearchStatus(preset) {
  const status = $("asset-research-status");
  if (!status) return;
  const { related, counts } = assetResearchRelationshipSummary(preset);
  status.innerHTML = "";
  const latestDossier = state.assetRequest?.path || "none yet";
  const fields = [
    ["Focus", preset.label],
    ["Dossier", latestDossier],
    ["Records", related.length],
    ["candidate", counts.candidate || 0],
    ["linked", counts.linked || 0],
    ["runtime-confirmed", counts["runtime-confirmed"] || 0],
    ["mod-proven", counts["mod-proven"] || 0]
  ];
  for (const [key, value] of fields) {
    const dt = document.createElement("dt");
    dt.textContent = key;
    const dd = document.createElement("dd");
    dd.textContent = value ?? "";
    status.append(dt, dd);
  }
}

function renderEmptyAssetRequestSummary(preset) {
  const summary = $("asset-request-summary");
  if (!summary || state.assetRequest) return;
  summary.innerHTML = "";
  const fields = [
    ["Dossier", "none yet"],
    ["Focus", preset.label],
    ["Terms", preset.terms.length],
    ["Assets", "not searched"],
    ["Notes", "not searched"],
    ["Log lines", "not searched"]
  ];
  for (const [key, value] of fields) {
    const dt = document.createElement("dt");
    dt.textContent = key;
    const dd = document.createElement("dd");
    dd.textContent = value;
    summary.append(dt, dd);
  }
}

function assetResearchLeadScore(asset, preset) {
  const haystack = [
    asset.relativePath,
    asset.name,
    asset.fullName,
    asset.snippet,
    ...(asset.matchedTerms || [])
  ].filter(Boolean).join(" ").toLowerCase();
  let score = 0;
  for (const term of preset.matchTerms || []) {
    if (haystack.includes(term.toLowerCase())) score += 500;
  }
  for (const term of preset.terms || []) {
    const lower = term.toLowerCase();
    if (String(asset.relativePath || "").toLowerCase().includes(lower)) score += 1000;
    else if ((asset.matchedTerms || []).some((item) => item.toLowerCase() === lower)) score += 240;
  }
  if (asset.matchedIn === "path+content") score += 140;
  else if (asset.matchedIn === "path") score += 100;
  score += (asset.matchedTerms || []).length * 8;
  return score;
}

function renderAssetResearchLeads(data = state.assetRequest) {
  const list = $("asset-research-leads");
  const preset = activeAssetResearchPreset();
  if (!list) return;
  list.innerHTML = "";
  if (!data) {
    list.append(row("No dossier yet", "Use Suggested Terms, then Create Dossier to gather local asset leads.", "", "health info"));
    return;
  }
  const results = data.assetResults || [];
  if (!results.length) {
    list.append(row("No asset matches", "Try adding one or two broader terms, but avoid broad words that flood the dossier.", "", "health warning"));
    return;
  }
  const ranked = results
    .map((asset, index) => ({ asset, index, score: assetResearchLeadScore(asset, preset) }))
    .sort((a, b) => b.score - a.score || a.index - b.index)
    .slice(0, 8);
  for (const item of ranked) {
    const { asset, index } = item;
    const meta = [asset.matchedIn, asset.extension, asset.matchedTerms?.join(", "), asset.snippet].filter(Boolean).join(" | ");
    const actions = `<button data-research-lead="${index}">Use As Candidate</button>`;
    list.append(row(asset.relativePath || asset.name || "asset", meta, actions, "health info"));
  }
}

function renderAssetResearchGuide() {
  const preset = activeAssetResearchPreset();
  const terms = $("asset-suggested-terms");
  if (terms) {
    terms.innerHTML = "";
    for (const term of preset.terms) {
      const button = document.createElement("button");
      button.type = "button";
      button.className = "term-chip";
      button.textContent = term;
      button.setAttribute("data-asset-term", term);
      terms.append(button);
    }
  }
  const next = $("asset-research-next-step");
  if (next) {
    const request = state.assetRequest;
    const resultText = request
      ? `Latest dossier found ${request.resultCount || 0} asset match(es), ${(request.relationshipSeeds || []).length} relationship seed(s), ${(request.researchNotes || []).length} note match(es), and ${request.logEvidence?.lines?.length || 0} recent log line(s). `
      : "";
    next.textContent = `${resultText}${preset.nextStep}`;
  }
  renderAssetResearchStatus(preset);
  renderEmptyAssetRequestSummary(preset);
  renderAssetResearchLeads();
}

function selectedAssetResearchResult(index = null) {
  if (index !== null && state.assetRequest?.assetResults?.[index]) return state.assetRequest.assetResults[index];
  return state.assetResults.find((item) => item.fullName === state.selectedAssetPath || item.relativePath === state.selectedAssetPath) || null;
}

function useAssetAsConfidenceCandidate(asset = selectedAssetResearchResult()) {
  if (!asset) throw new Error("Select an asset result or use a dossier lead first.");
  const preset = activeAssetResearchPreset();
  const topic = $("asset-request-topic")?.value.trim() || preset.topic;
  state.selectedAssetPath = asset.fullName || asset.relativePath || "";
  state.editingAssetRelationshipKey = "";
  if ($("asset-topic")) $("asset-topic").value = topic;
  if ($("asset-confidence-visible")) $("asset-confidence-visible").value = preset.visibleName || asset.name || "";
  if ($("asset-confidence-level")) $("asset-confidence-level").value = "candidate";
  if ($("asset-confidence-session")) $("asset-confidence-session").value = "";
  if ($("asset-confidence-notes")) {
    const source = state.assetRequest?.path ? `Dossier: ${state.assetRequest.path}. ` : "";
    $("asset-confidence-notes").value = `${source}Candidate lead from Research This Mod. Matched ${asset.matchedIn || "unknown"}${asset.matchedTerms?.length ? ` for ${asset.matchedTerms.join(", ")}` : ""}. Review the JSON before promoting.`;
  }
  openAssetsDrawer("assets-confidence");
  renderAssetConfidenceSelection();
}

async function searchAssets() {
  openAssetsDrawer("assets-search-dossiers");
  await withAssetBusy("Searching assets", "Scanning the FModel asset library. Saved searches load faster next time.", async () => {
    const query = $("asset-search").value.trim();
    const includeContent = $("asset-content-search").checked;
    const data = await api("/api/assets/search", { method: "POST", body: JSON.stringify({ query, includeContent, limit: 200 }) });
    renderAssetSearchResults(data);
    toast(`Found ${data.count} local asset match(es).`);
  });
}

function assetConfidenceForPath(relativePath) {
  const key = String(relativePath || "").replace(/\\/g, "/").toLowerCase();
  return state.assetRelationships?.byAssetPath?.[key] || null;
}

function renderAssetConfidenceSelection() {
  const el = $("asset-confidence-selected");
  if (!el) return;
  const label = state.editingAssetRelationshipKey ? "Editing" : state.selectedAssetPath ? "Selected" : "No asset selected";
  const value = state.selectedAssetPath || "Pick an asset result or edit an existing relationship record.";
  el.textContent = `${label}: ${value}`;
}

function clearAssetConfidenceForm() {
  state.selectedAssetPath = "";
  state.editingAssetRelationshipKey = "";
  if ($("asset-confidence-visible")) $("asset-confidence-visible").value = "";
  if ($("asset-confidence-level")) $("asset-confidence-level").value = "candidate";
  if ($("asset-confidence-session")) $("asset-confidence-session").value = "";
  if ($("asset-confidence-notes")) $("asset-confidence-notes").value = "";
  document.querySelectorAll("#asset-results .row").forEach((item) => item.classList.remove("selected"));
  renderAssetConfidenceSelection();
}

function fillAssetConfidenceForm(record, { editing = false } = {}) {
  state.selectedAssetPath = record.assetPath || "";
  state.editingAssetRelationshipKey = editing ? record.recordKey || "" : "";
  if ($("asset-topic")) $("asset-topic").value = record.topic || "general";
  if ($("asset-confidence-visible")) $("asset-confidence-visible").value = record.visibleName || "";
  if ($("asset-confidence-level")) $("asset-confidence-level").value = record.confidence || "candidate";
  if ($("asset-confidence-session")) $("asset-confidence-session").value = record.sessionPath || "";
  if ($("asset-confidence-notes")) $("asset-confidence-notes").value = record.notes || "";
  renderAssetConfidenceSelection();
}

function renderAssetSearchResults(data) {
  state.currentAssetSearch = {
    query: data.query || $("asset-search").value.trim(),
    includeContent: $("asset-content-search").checked,
    count: data.count ?? (data.results || []).length,
    results: data.results || []
  };
  state.assetResults = state.currentAssetSearch.results;
  state.selectedAssetPath = "";
  state.editingAssetRelationshipKey = "";
  renderAssetConfidenceSelection();
  const list = $("asset-results");
  list.innerHTML = "";
  if (!state.assetResults.length) {
    list.innerHTML = `<div class="row"><div class="row-main">No local asset matches found.</div></div>`;
    renderAssetResearchGuide();
    return;
  }
  for (const asset of state.assetResults) {
    const actions = `<button data-asset-path="${escapeHtml(asset.fullName)}">Select</button>`;
    const confidence = assetConfidenceForPath(asset.relativePath);
    const confidenceText = confidence ? ` | confidence=${confidence.confidence}${confidence.sessionPath ? ` | evidence=${confidence.sessionPath}` : ""}` : " | confidence=candidate";
    const meta = `${asset.matchedIn} | ${formatBytes(asset.length)}${confidenceText}${asset.snippet ? ` | ${asset.snippet}` : ""}`;
    list.append(row(asset.relativePath, meta, actions));
  }
  renderAssetResearchGuide();
}

function renderAssetRelationships(data) {
  state.assetRelationships = data;
  state.assetRelationshipRows = data.records || [];
  const summary = $("asset-confidence-summary");
  const list = $("asset-confidence-list");
  if (!summary || !list) return;
  summary.innerHTML = "";
  list.innerHTML = "";
  const counts = data.counts?.confidence || {};
  const shownCounts = data.shownCounts?.confidence || {};
  const ageCounts = data.counts?.evidence || {};
  const fields = [
    ["Shown", `${data.count ?? 0} of ${data.filtered ?? data.count ?? 0}`],
    ["Total", data.total ?? data.count ?? 0],
    ["candidate", counts.candidate || 0],
    ["linked", counts.linked || 0],
    ["runtime-confirmed", counts["runtime-confirmed"] || 0],
    ["mod-proven", counts["mod-proven"] || 0],
    ["age current", ageCounts.current || 0],
    ["age stale", ageCounts.stale || 0],
    ["shown candidates", shownCounts.candidate || 0],
    ["Store", data.path || ""]
  ];
  for (const [key, value] of fields) {
    const dt = document.createElement("dt");
    dt.textContent = key;
    const dd = document.createElement("dd");
    dd.textContent = value ?? "";
    summary.append(dt, dd);
  }
  const records = data.records || [];
  if (!records.length) {
    list.append(row("No relationship records", "Adjust filters or select an asset result, choose confidence, and save a local evidence record.", "", "health warning"));
    renderAssetResearchGuide();
    return;
  }
  for (const [index, record] of records.entries()) {
    const title = record.visibleName || record.assetPath || "asset target";
    const next = record.workflow?.nextConfidence && record.workflow?.nextConfidence !== record.confidence ? ` | next=${record.workflow.nextConfidence}` : "";
    const evidence = record.workflow?.evidenceStatus && record.workflow.evidenceStatus !== "ok" ? ` | evidence=${record.workflow.evidenceStatus}` : "";
    const age = record.workflow?.evidenceAgeStatus && record.workflow.evidenceAgeStatus !== "unknown" ? ` | age=${record.workflow.evidenceAgeStatus}` : "";
    const meta = `${record.confidence || "candidate"}${next}${evidence}${age} | ${record.topic || "general"}${record.assetPath ? ` | ${record.assetPath}` : ""}${record.sessionPath ? ` | ${record.sessionPath}` : ""}${record.notes ? ` | ${record.notes}` : ""}`;
    const rowState = record.workflow?.evidenceStatus === "error" ? "error"
      : record.workflow?.evidenceAgeStatus === "stale" || record.workflow?.evidenceStatus === "warning" ? "warning"
        : record.confidence === "mod-proven" || record.confidence === "runtime-confirmed" ? "ok"
          : "warning";
    const actions = `<button data-asset-confidence-edit="${index}">Edit</button>`;
    list.append(row(title, meta, actions, `health ${rowState}`));
  }
  renderAssetResearchGuide();
}

async function loadAssetRelationships() {
  const params = new URLSearchParams();
  const query = $("asset-confidence-query")?.value.trim() || "";
  const topic = $("asset-confidence-topic-filter")?.value.trim() || "";
  const confidence = $("asset-confidence-filter")?.value || "";
  const evidence = $("asset-confidence-evidence-filter")?.value || "";
  if (query) params.set("query", query);
  if (topic) params.set("topic", topic);
  if (confidence) params.set("confidence", confidence);
  if (evidence) params.set("evidence", evidence);
  params.set("limit", "200");
  const suffix = params.toString() ? `?${params.toString()}` : "";
  const data = await api(`/api/assets/relationships${suffix}`);
  renderAssetRelationships(data);
  return data;
}

async function saveAssetConfidence() {
  await withAssetBusy("Saving asset confidence", "Recording a local relationship evidence note.", async () => {
    const body = {
      topic: $("asset-topic").value.trim() || $("asset-request-topic").value.trim() || "general",
      assetPath: state.selectedAssetPath,
      visibleName: $("asset-confidence-visible").value.trim(),
      confidence: $("asset-confidence-level").value,
      sessionPath: $("asset-confidence-session").value.trim(),
      notes: $("asset-confidence-notes").value.trim(),
      recordKey: state.editingAssetRelationshipKey
    };
    const data = await api("/api/assets/relationships", { method: "POST", body: JSON.stringify(body) });
    renderAssetRelationships(data);
    if (state.currentAssetSearch) renderAssetSearchResults(state.currentAssetSearch);
    state.editingAssetRelationshipKey = data.record?.recordKey || "";
    state.selectedAssetPath = data.record?.assetPath || state.selectedAssetPath;
    renderAssetConfidenceSelection();
    toast(`Saved ${data.record?.confidence || body.confidence} confidence.`);
  });
}

function assetSessionSuggestionBody() {
  const selectedAsset = state.assetResults.find((item) => item.fullName === state.selectedAssetPath);
  return {
    topic: $("asset-topic").value.trim() || $("asset-request-topic").value.trim() || "general",
    path: $("asset-confidence-session").value.trim(),
    confidence: $("asset-confidence-level").value,
    assetPath: selectedAsset?.relativePath || state.selectedAssetPath || "",
    visibleName: $("asset-confidence-visible").value.trim(),
    notes: $("asset-confidence-notes").value.trim()
  };
}

function renderAssetSessionSuggestions(data) {
  state.assetSessionSuggestions = data;
  const list = $("asset-session-suggestions");
  if (!list) return;
  list.innerHTML = "";
  if (!data) return;
  const suggestions = data.suggestions || [];
  if (!suggestions.length) {
    list.append(row("No session suggestions", "The chosen summary did not name promotable asset paths, or records are already current.", "", "health info"));
    return;
  }
  for (const suggestion of suggestions.slice(0, 30)) {
    const flow = `${suggestion.currentConfidence || "candidate"} -> ${suggestion.suggestedConfidence || ""}`;
    const meta = `${flow} | ${suggestion.reason || ""}${suggestion.sessionPath ? ` | ${suggestion.sessionPath}` : ""}${suggestion.blockedReason ? ` | blocked=${suggestion.blockedReason}` : ""}`;
    list.append(row(suggestion.visibleName || suggestion.assetPath, meta, "", `health ${suggestion.canApply ? "ok" : "warning"}`));
  }
  if (suggestions.length > 30) list.append(row("More suggestions", `${suggestions.length - 30} more suggestion(s) hidden.`, "", "health info"));
}

async function suggestAssetConfidenceFromSession() {
  await withAssetBusy("Reading session evidence", "Looking for asset paths that can update local confidence records.", async () => {
    const data = await api("/api/assets/relationships/session-suggestions", { method: "POST", body: JSON.stringify(assetSessionSuggestionBody()) });
    renderAssetSessionSuggestions(data);
    toast(`Found ${data.counts?.suggestions ?? 0} asset confidence suggestion(s).`);
  });
}

async function applyAssetConfidenceSuggestions() {
  await withAssetBusy("Applying asset confidence", "Writing distilled local relationship records from session evidence.", async () => {
    const data = await api("/api/assets/relationships/apply-session", { method: "POST", body: JSON.stringify(assetSessionSuggestionBody()) });
    renderAssetSessionSuggestions(data);
    if (data.relationships) renderAssetRelationships(data.relationships);
    if (state.currentAssetSearch) renderAssetSearchResults(state.currentAssetSearch);
    toast(`Applied ${data.counts?.applied ?? 0} asset confidence suggestion(s).`);
  });
}

async function loadSavedSearches() {
  const data = await api("/api/assets/searches");
  renderSavedSearches(data.searches || []);
}

function renderSavedSearches(searches) {
  state.savedSearches = searches;
  const select = $("saved-search-select");
  select.innerHTML = "";
  if (!state.savedSearches.length) {
    const option = document.createElement("option");
    option.value = "";
    option.textContent = "No saved searches yet";
    select.append(option);
    return;
  }
  for (const saved of state.savedSearches) {
    const option = document.createElement("option");
    option.value = saved.id;
    const mode = saved.includeContent ? "content" : "path";
    option.textContent = `${saved.query} (${mode}, ${saved.count})`;
    select.append(option);
  }
}

async function saveAssetSearch() {
  await withAssetBusy("Saving search results", "Writing this result snapshot for quick reload.", async () => {
    if (!state.currentAssetSearch || !state.currentAssetSearch.query) throw new Error("Run a search before saving results.");
    const data = await api("/api/assets/searches/save", { method: "POST", body: JSON.stringify(state.currentAssetSearch) });
    toast(`Saved search: ${data.search.query}`);
    await loadSavedSearches();
    $("saved-search-select").value = data.id;
  });
}

async function loadSavedSearch() {
  openAssetsDrawer("assets-search-dossiers");
  await withAssetBusy("Loading saved search", "Restoring cached results without rescanning the asset library.", async () => {
    const id = $("saved-search-select").value;
    if (!id) throw new Error("Select a saved search first.");
    const data = await api("/api/assets/searches/load", { method: "POST", body: JSON.stringify({ id }) });
    $("asset-search").value = data.query || "";
    $("asset-content-search").checked = !!data.includeContent;
    renderAssetSearchResults(data);
    toast(`Loaded saved search: ${data.query}`);
  });
}

async function createAssetRequest() {
  openAssetsDrawer("assets-search-dossiers");
  await withAssetBusy("Creating research request", "Gathering asset paths, saved searches, notes, and recent log evidence.", async () => {
    const topic = $("asset-request-topic").value.trim() || $("asset-topic").value.trim() || "general";
    const request = $("asset-request-text").value.trim();
    const terms = $("asset-request-terms").value.trim();
    if (!request && !terms && !topic) throw new Error("Enter a request or search terms first.");
    const data = await api("/api/assets/request", {
      method: "POST",
      body: JSON.stringify({
        topic,
        request,
        terms,
        includeContent: $("asset-content-search").checked,
        perTermLimit: 40,
        maxResults: 220
      })
    });
    state.assetRequest = data;
    renderAssetRequest(data);
    if (data.assetResults?.length) {
      renderAssetSearchResults({
        query: data.terms.join(", "),
        includeContent: data.includeContent,
        count: data.assetResults.length,
        results: data.assetResults
      });
    }
    toast(`Research request created with ${data.resultCount || 0} asset match(es).`);
    await loadStatusLog();
  });
}

function renderAssetRequest(data) {
  const summary = $("asset-request-summary");
  const preview = $("asset-request-preview");
  if (!summary || !preview) return;
  summary.innerHTML = "";
  const fields = [
    ["Dossier", data.path || ""],
    ["JSON", data.jsonPath || ""],
    ["Terms", (data.terms || []).join(", ")],
    ["Assets", data.resultCount ?? 0],
    ["Notes", data.researchNotes?.length ?? 0],
    ["Log lines", data.logEvidence?.lines?.length ?? 0]
  ];
  for (const [key, value] of fields) {
    const dt = document.createElement("dt");
    dt.textContent = key;
    const dd = document.createElement("dd");
    dd.textContent = value;
    summary.append(dt, dd);
  }
  preview.textContent = data.markdown || "Create a request to build a local dossier.";
  renderAssetResearchGuide();
}

async function readSelectedAsset() {
  await withAssetBusy("Opening asset preview", "Reading the selected JSON preview.", async () => {
    if (!state.selectedAssetPath) throw new Error("Select an asset first.");
    const data = await api("/api/assets/read", { method: "POST", body: JSON.stringify({ path: state.selectedAssetPath }) });
    $("asset-preview").textContent = [
      data.relativePath,
      `${data.bytes} bytes${data.truncated ? " | preview truncated" : ""}`,
      "",
      data.text
    ].join("\n");
  });
}

async function attachSelectedAsset() {
  await withAssetBusy("Attaching asset reference", "Saving a local reference note for the selected asset.", async () => {
    if (!state.selectedAssetPath) throw new Error("Select an asset first.");
    const topic = $("asset-topic").value.trim() || "general";
    const data = await api("/api/assets/attach", { method: "POST", body: JSON.stringify({ path: state.selectedAssetPath, topic }) });
    toast(`Attached reference to ${data.path}`);
    await loadStatusLog();
  });
}

function renderProjectLog() {
  const term = $("log-search").value.trim();
  let text = state.projectLogText || "";
  if (term) {
    const escaped = term.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
    text = escapeHtml(text).replace(new RegExp(escaped, "gi"), (m) => `<mark>${m}</mark>`);
    $("project-log").innerHTML = text;
  } else {
    $("project-log").textContent = text || "Project log is empty or has not been copied yet.";
  }
}

async function loadStatusLog() {
  const data = await api("/api/status-log");
  $("status-log").textContent = data.text || "";
}

async function loadWorkspaceHealth() {
  const data = await api("/api/workspace/health");
  state.workspaceHealth = data;
  renderWorkspaceHealth(data);
}

function renderWorkspaceHealth(data) {
  const summary = $("workspace-health-summary");
  const list = $("workspace-health-list");
  if (!summary || !list) return;
  summary.innerHTML = "";
  list.innerHTML = "";
  const fields = [
    ["Status", data.healthy ? "ready" : "needs attention"],
    ["Checked", data.checkedUtc || ""],
    ["Errors", data.counts?.errors ?? 0],
    ["Warnings", data.counts?.warnings ?? 0],
    ["Info", data.counts?.info ?? 0]
  ];
  for (const [key, value] of fields) {
    const dt = document.createElement("dt");
    dt.textContent = key;
    const dd = document.createElement("dd");
    dd.textContent = value;
    summary.append(dt, dd);
  }
  const items = data.items || [];
  if (!items.length) {
    list.innerHTML = `<div class="row health ok"><div class="row-main">Workspace health check passed.</div></div>`;
    return;
  }
  for (const item of items) {
    const meta = [item.mod || "", item.path || ""].filter(Boolean).join(" | ");
    list.append(row(item.level.toUpperCase(), meta ? `${item.message} | ${meta}` : item.message, "", `health ${item.level}`));
  }
}

function renderDebugArtifacts(data) {
  state.debugArtifacts = data;
  const summary = $("debug-artifact-summary");
  const list = $("debug-artifact-list");
  if (!summary || !list) return;
  summary.innerHTML = "";
  list.innerHTML = "";
  const fields = [
    ["Checked", data.checkedUtc || ""],
    ["UE4SS", data.ue4ssPath || ""],
    ["Items", data.counts?.items ?? 0],
    ["Size", formatBytes(data.counts?.bytes || 0)]
  ];
  for (const [key, value] of fields) {
    const dt = document.createElement("dt");
    dt.textContent = key;
    const dd = document.createElement("dd");
    dd.textContent = value;
    summary.append(dt, dd);
  }
  const categories = data.categories || [];
  if (!categories.length) {
    list.innerHTML = `<div class="row"><div class="row-main">No debug artifacts found.</div></div>`;
    return;
  }
  for (const category of categories) {
    list.append(row(category.name, `${category.items?.length || 0} item(s) | ${category.note || ""}`, ""));
    for (const item of (category.items || []).slice(0, 30)) {
      const size = item.fileCount !== undefined ? `${item.fileCount} files | ${formatBytes(item.sizeBytes || 0)}` : formatBytes(item.sizeBytes || 0);
      const meta = [item.kind || "", size, item.updatedUtc || "", item.relativePath || item.path || ""].filter(Boolean).join(" | ");
      list.append(row(item.name || item.relativePath || item.path, meta, ""));
    }
  }
}

async function loadDebugArtifacts() {
  const data = await api("/api/debug/artifacts");
  renderDebugArtifacts(data);
  return data;
}

function renderUe4ssSafety(data) {
  state.ue4ssSafety = data;
  const summary = $("ue4ss-safety-summary");
  const list = $("ue4ss-safety-list");
  if (!summary || !list) {
    renderWorkshop();
    return;
  }
  summary.innerHTML = "";
  list.innerHTML = "";
  const fields = [
    ["Status", data.healthy ? "ready" : "needs attention"],
    ["Scripts", data.scriptsChecked ?? 0],
    ["Errors", data.counts?.errors ?? 0],
    ["Warnings", data.counts?.warnings ?? 0],
    ["Info", data.counts?.info ?? 0]
  ];
  for (const [key, value] of fields) {
    const dt = document.createElement("dt");
    dt.textContent = key;
    const dd = document.createElement("dd");
    dd.textContent = value;
    summary.append(dt, dd);
  }
  const items = data.items || [];
  if (!items.length) {
    list.innerHTML = `<div class="row health ok"><div class="row-main">Runtime safety check passed.</div></div>`;
    renderWorkshop();
    return;
  }
  for (const item of items) {
    const meta = [item.mod || "", item.origin || "", item.path || ""].filter(Boolean).join(" | ");
    list.append(row(item.level.toUpperCase(), meta ? `${item.message} | ${meta}` : item.message, "", `health ${item.level}`));
  }
  renderWorkshop();
}

function renderRuntimeInstallMatch(data) {
  state.runtimeInstallMatch = data;
  const summary = $("runtime-match-summary");
  const list = $("runtime-match-list");
  if (!summary || !list) {
    renderWorkshop();
    return;
  }
  summary.innerHTML = "";
  list.innerHTML = "";
  const fields = [
    ["Status", data.ready ? "ready" : "needs attention"],
    ["Mods", data.modsChecked ?? 0],
    ["Compared", data.counts?.compared ?? 0],
    ["Matched", data.counts?.matched ?? 0],
    ["Stale", data.counts?.stale ?? 0],
    ["Warnings", data.counts?.warnings ?? 0]
  ];
  for (const [key, value] of fields) {
    const dt = document.createElement("dt");
    dt.textContent = key;
    const dd = document.createElement("dd");
    dd.textContent = value;
    summary.append(dt, dd);
  }
  const items = data.items || [];
  if (!items.length) {
    list.innerHTML = `<div class="row health ok"><div class="row-main">Runtime source, stage, and installed files match.</div></div>`;
    renderWorkshop();
    return;
  }
  for (const item of items) {
    const meta = [item.mod || "", item.path || ""].filter(Boolean).join(" | ");
    list.append(row(item.level.toUpperCase(), meta ? `${item.message} | ${meta}` : item.message, "", `health ${item.level}`));
  }
  renderWorkshop();
}

async function loadUe4ssSafety() {
  const data = await api("/api/ue4ss/safety");
  renderUe4ssSafety(data);
  return data;
}

async function loadRuntimeInstallMatch() {
  const data = await api("/api/runtime/install-match");
  renderRuntimeInstallMatch(data);
  return data;
}

function renderProfileMarkerCheck(data) {
  state.profileMarkers = data;
  const summary = $("profile-marker-summary");
  const list = $("profile-marker-list");
  if (!summary || !list) {
    renderWorkshop();
    return;
  }
  summary.innerHTML = "";
  list.innerHTML = "";
  const fields = [
    ["Status", data.ready ? "clean" : (data.healthy ? "needs warning review" : "blocked")],
    ["Profiles", data.profilesChecked ?? 0],
    ["Errors", data.counts?.errors ?? 0],
    ["Warnings", data.counts?.warnings ?? 0],
    ["Info", data.counts?.info ?? 0]
  ];
  for (const [key, value] of fields) {
    const dt = document.createElement("dt");
    dt.textContent = key;
    const dd = document.createElement("dd");
    dd.textContent = value;
    summary.append(dt, dd);
  }
  const items = data.items || [];
  if (!items.length) {
    list.innerHTML = `<div class="row health ok"><div class="row-main">Profile IDs, command files, README markers, handoff patterns, and mobile-safe command sets agree.</div></div>`;
    renderWorkshop();
    return;
  }
  for (const item of items.slice(0, 120)) {
    const meta = [item.mod || item.profile || "", item.path || ""].filter(Boolean).join(" | ");
    list.append(row(item.level.toUpperCase(), meta ? `${item.message} | ${meta}` : item.message, "", `health ${item.level}`));
  }
  renderWorkshop();
}

async function loadProfileMarkerCheck() {
  const data = await api("/api/profiles/markers");
  renderProfileMarkerCheck(data);
  return data;
}

function renderGameplayTestPrep(data) {
  state.gameplayTestPrep = data;
  const summary = $("test-prep-summary");
  const list = $("test-prep-list");
  const output = $("test-prep-output");
  if (!summary || !list || !output) {
    renderWorkshop();
    return;
  }
  summary.innerHTML = "";
  list.innerHTML = "";
  const fields = [
    ["Before Test", data.truthGate?.label || data.status || ""],
    ["Profile", data.profile ? `${data.profile.displayName} (${data.profile.prefix})` : ""],
    ["Runtime", data.profile?.runtimeModName || ""],
    ["Command mode", data.profile?.dashboardBridgeEnabled === false ? "console-only" : "dashboard bridge"],
    ["Installed", data.selectedRuntime?.installed?.enabled ? "enabled" : data.selectedRuntime?.installed ? "installed but disabled" : "missing"],
    ["Restart", data.restart?.required ? "needed/check" : "fresh launch"],
    ["Errors", data.counts?.errors ?? 0],
    ["Warnings", data.counts?.warnings ?? 0],
    ["Log markers", data.logEvidence?.markerLines ?? 0]
  ];
  for (const [key, value] of fields) {
    const dt = document.createElement("dt");
    dt.textContent = key;
    const dd = document.createElement("dd");
    dd.textContent = value;
    summary.append(dt, dd);
  }
  const items = data.items || [];
  if (!items.length) {
    list.innerHTML = `<div class="row health ok"><div class="row-main">Gameplay test prep is clean.</div></div>`;
  } else {
    for (const item of items.slice(0, 80)) {
      const meta = [item.mod || "", item.path || ""].filter(Boolean).join(" | ");
      list.append(row(item.level.toUpperCase(), meta ? `${item.message} | ${meta}` : item.message, "", `health ${item.level}`));
    }
  }
  const commandLines = (data.commandDescriptors || []).map((item) => {
    const policy = [item.accessTier, item.requiresConfirmation ? "desktop confirmation" : "", item.serverRiskBlocked ? "blocked" : ""].filter(Boolean).join(", ");
    return `  ${item.consoleLine}${policy ? ` [${policy}]` : ""}`;
  });
  const gateLines = (data.truthGate?.categories || []).flatMap((item) => {
    const head = `  ${item.status.toUpperCase()} ${item.label}: ${item.message}`;
    return [head, ...((item.details || []).slice(0, 3).map((detail) => `    - ${detail}`))];
  });
  output.textContent = [
    `Before-test truth gate: ${data.truthGate?.label || data.status || ""}`,
    data.truthGate?.summary || "",
    ...gateLines,
    "",
    `Restart note: ${data.restart?.action || ""}`,
    `Process: ${data.process?.note || "not checked"}`,
    `Log proof: ${data.logEvidence?.note || ""}`,
    "",
    data.profile?.dashboardBridgeEnabled === false ? "Console command ladder:" : "Bridge command ladder:",
    ...commandLines,
    "",
    "Expected log proof:",
    ...(data.expectedLogMarkers || []).map((marker) => `  ${marker}`),
    "",
    "Enabled runtime mods:",
    ...((data.enabledRuntimeMods || []).map((mod) => `  ${mod.name} (${mod.version || "unknown"})`)),
    "",
    "Current log matches:",
    ...((data.logEvidence?.recentMatches || []).slice(-10).map((line) => `  ${line}`))
  ].filter((line) => line !== "").join("\n");
  renderWorkshop();
}

async function prepareGameplayTest() {
  const command = $("debug-test-command")?.value.trim() || "";
  const data = await api("/api/gameplay/test-prep", { method: "POST", body: JSON.stringify({ command }) });
  renderGameplayTestPrep(data);
  await Promise.allSettled([loadConsoleBridge(), loadRuntimeInstallMatch(), loadUe4ssSafety(), loadProfileMarkerCheck()]);
  toast(data.ready ? (data.status === "ready" ? "Gameplay test prep is clean." : "Gameplay test prep has cautions.") : "Gameplay test prep is blocked.");
  return data;
}

function sessionReviewBody({ finalize = false } = {}) {
  return {
    tester: "Brian",
    goal: $("session-goal")?.value.trim() || "",
    world: $("session-world")?.value.trim() || "",
    result: $("session-result")?.value || "pending",
    confidenceAfter: $("session-confidence-after")?.value || "candidate",
    decision: $("session-decision")?.value || "continue",
    expectedBehavior: $("session-expected")?.value.trim() || "",
    expectedEvidence: $("session-markers")?.value.trim() || "",
    observedBehavior: $("session-observed")?.value.trim() || "",
    proofClaim: $("session-proof")?.value.trim() || "",
    proofLimitations: $("session-limits")?.value.trim() || "",
    importantMarkers: $("session-markers")?.value.trim() || "",
    nextAction: $("session-next-action")?.value.trim() || "",
    mirrorToModSessions: finalize && Boolean($("session-mirror-summary")?.checked),
    promoteAssetConfidence: finalize && Boolean($("session-promote-assets")?.checked),
    assetTargets: $("session-asset-targets")?.value.trim() || ""
  };
}

function renderGameplaySession(data) {
  state.gameplaySession = data;
  if (data.testPrep) renderGameplayTestPrep(data.testPrep);
  const summary = $("gameplay-session-summary");
  const output = $("gameplay-session-output");
  if (!summary || !output) return;
  summary.innerHTML = "";
  const fields = [
    ["Session", data.sessionId || ""],
    ["Result", data.review?.result || ""],
    ["Confidence", data.review?.confidenceAfter || ""],
    ["Profile", data.profile ? `${data.profile.displayName} (${data.profile.prefix})` : ""],
    ["Access", data.profile?.dashboardBridgeEnabled === false ? "console-only local lab"
      : data.accessMode?.mode === "lan-mobile" ? "desktop dashboard plus paired mobile subset"
        : "desktop-only dashboard"],
    ["Queued", data.queued?.consoleLine || (data.queueError ? "blocked" : "no")],
    ["Artifacts", data.copied?.length ?? 0],
    ["Log lines", data.logSummary?.totalLines ?? 0],
    ["Stale runtime files", data.runtimeInstallMatchCounts?.stale ?? 0],
    ["Runtime warnings", data.runtimeInstallMatchCounts?.warnings ?? 0],
    ["Asset promotions", data.assetConfidencePromotions?.counts?.applied ?? 0],
    ["Summary", data.summaryPath || ""],
    ["Mod summary", data.mirroredSummaryPath || ""],
    ["Folder", data.path || ""]
  ];
  for (const [key, value] of fields) {
    const dt = document.createElement("dt");
    dt.textContent = key;
    const dd = document.createElement("dd");
    dd.textContent = value;
    summary.append(dt, dd);
  }
  output.textContent = [
    data.queueError ? `Queue issue: ${data.queueError}` : "",
    data.commandError ? `Command note: ${data.commandError}` : "",
    data.review?.proofClaim ? `What this proves: ${data.review.proofClaim}` : "",
    data.review?.observedBehavior ? `Observed: ${data.review.observedBehavior}` : "",
    data.assetConfidencePromotions ? `Asset confidence promotions: ${data.assetConfidencePromotions.counts?.applied ?? 0} applied, ${data.assetConfidencePromotions.counts?.skipped ?? 0} skipped` : "",
    data.summaryPath ? `Summary: ${data.summaryPath}` : "",
    data.mirroredSummaryPath ? `Mod evidence summary: ${data.mirroredSummaryPath}` : "",
    "",
    data.profile?.dashboardBridgeEnabled === false ? "Console command ladder:" : "Bridge command ladder:",
    ...(data.commandPlan || []).map((command) => `  ${command}`),
    "",
    `Errors/warnings/crashes: ${data.logSummary?.errorsWarningsCrashes ?? 0}`,
    `Bridge lines: ${data.logSummary?.bridgeLines ?? 0}`,
    `Crash dump metadata records: ${data.crashDumps?.length ?? 0}`,
    `Runtime stale comparisons: ${data.runtimeInstallMatchCounts?.stale ?? 0}`,
    `Runtime install warnings: ${data.runtimeInstallMatchCounts?.warnings ?? 0}`,
    `Access mode: ${data.accessMode?.mode || "unknown"} (${data.accessMode?.allowedSurface || ""})`,
    "",
    "Session evidence folder:",
    data.path || ""
  ].filter((line) => line !== "").join("\n");
}

async function startGameplaySession() {
  const command = $("debug-test-command")?.value.trim() || "";
  const data = await api("/api/gameplay/session", { method: "POST", body: JSON.stringify({ command, ...sessionReviewBody({ finalize: false }) }) });
  renderGameplaySession(data);
  await Promise.allSettled([loadConsoleBridge(), loadDebugArtifacts(), loadRuntimeInstallMatch(), loadUe4ssSafety(), loadProfileMarkerCheck()]);
  toast("Gameplay test session created.");
}

async function finalizeGameplaySession() {
  const path = state.gameplaySession?.path || "";
  const data = await api("/api/gameplay/session/finalize", { method: "POST", body: JSON.stringify({ path, ...sessionReviewBody({ finalize: true }) }) });
  renderGameplaySession(data);
  await Promise.allSettled([loadDebugArtifacts(), loadSessionHistory(), data.assetConfidencePromotions ? loadAssetRelationships() : Promise.resolve()]);
  toast(data.mirroredSummaryPath ? "Session summary finalized and mirrored." : "Session summary finalized.");
  return data;
}

function sessionHistoryQuery() {
  const params = new URLSearchParams();
  params.set("modPath", $("mod-path")?.value.trim() || state.settings?.SelectedRuntimeModPath || "");
  params.set("scope", $("session-history-scope")?.value || "selected");
  params.set("kind", $("session-history-kind")?.value || "all");
  params.set("query", $("session-history-query")?.value.trim() || "");
  params.set("limit", "80");
  return params.toString();
}

function sessionHistoryLevel(record) {
  const result = String(record?.result || "").toLowerCase();
  if (/crash|unsafe|fail/.test(result)) return "error";
  if (/pending|inconclusive/.test(result)) return "warning";
  if (/pass/.test(result)) return "ok";
  return "info";
}

function sessionHistoryTitle(record) {
  const mod = record.modDisplayName || record.modId || "Unknown mod";
  const result = record.result || record.action || "summary";
  return `${mod} - ${result}`;
}

function sessionHistoryMeta(record) {
  return [
    record.sessionId,
    record.version ? `v${record.version}` : "",
    record.modifiedUtc ? `updated ${record.modifiedUtc.slice(0, 10)}` : "",
    record.canReopen ? "reopenable" : "summary only",
    (record.sources || []).join("+")
  ].filter(Boolean).join(" | ");
}

function renderSessionHistory(data) {
  state.sessionHistory = data;
  const summary = $("session-history-summary");
  const list = $("session-history-list");
  const output = $("session-history-output");
  if (!summary || !list || !output) return;
  summary.innerHTML = "";
  list.innerHTML = "";
  const fields = [
    ["Scope", data.scope === "all" ? "all sessions" : data.selectedMod?.displayName || data.selectedMod?.id || "selected mod"],
    ["Matching", data.counts?.matching ?? 0],
    ["Shown", data.counts?.shown ?? 0],
    ["Reopenable", data.counts?.reopenable ?? 0],
    ["Local", data.counts?.local ?? 0],
    ["Mod summaries", data.counts?.modSummaries ?? 0]
  ];
  for (const [key, value] of fields) {
    const dt = document.createElement("dt");
    dt.textContent = key;
    const dd = document.createElement("dd");
    dd.textContent = value ?? "";
    summary.append(dt, dd);
  }
  if (!data.records?.length) {
    list.append(row("No session summaries", "Try All sessions or clear the search field.", "", "health info"));
    output.textContent = "No matching session summaries were found.";
    return;
  }
  for (const record of data.records) {
    const actions = [
      `<button data-session-preview="${escapeHtml(record.summaryPath)}">Preview</button>`,
      `<button data-session-open="${escapeHtml(record.summaryPath)}"${record.canReopen ? "" : " disabled"}>Reopen</button>`
    ].join("");
    const item = row(sessionHistoryTitle(record), sessionHistoryMeta(record), actions, `health ${sessionHistoryLevel(record)}`);
    if (state.openedSessionHistory?.record?.sessionId === record.sessionId) item.classList.add("selected");
    list.append(item);
  }
  output.textContent = [
    `Session History: ${data.counts?.shown ?? 0} shown of ${data.counts?.matching ?? 0} matching.`,
    "Preview reads the summary only. Reopen loads a local gameplay session back into the Debug proof form when session.json is still available.",
    "",
    ...(data.records || []).slice(0, 8).map((record) => `${record.result || record.action}: ${record.modDisplayName || record.modId || "unknown"} - ${record.proofClaim || record.goal || record.sessionId}`)
  ].join("\n");
}

async function loadSessionHistory() {
  const data = await api(`/api/gameplay/session-history?${sessionHistoryQuery()}`);
  renderSessionHistory(data);
  return data;
}

function fillSessionProofForm(review = {}) {
  if ($("session-goal")) $("session-goal").value = review.goal || "";
  if ($("session-world")) $("session-world").value = review.world || "";
  if ($("session-result")) $("session-result").value = review.result || "pending";
  if ($("session-confidence-after")) $("session-confidence-after").value = review.confidenceAfter || "candidate";
  if ($("session-decision")) $("session-decision").value = review.decision || "continue";
  if ($("session-expected")) $("session-expected").value = review.expectedBehavior || "";
  if ($("session-observed")) $("session-observed").value = review.observedBehavior || "";
  if ($("session-proof")) $("session-proof").value = review.proofClaim || "";
  if ($("session-limits")) $("session-limits").value = (review.proofLimitations || []).join ? review.proofLimitations.join("\n") : (review.proofLimitations || "");
  if ($("session-markers")) $("session-markers").value = (review.importantMarkers || review.expectedEvidence || []).join ? (review.importantMarkers || review.expectedEvidence || []).join("\n") : (review.importantMarkers || review.expectedEvidence || "");
  if ($("session-asset-targets")) $("session-asset-targets").value = (review.assetTargets || []).join ? review.assetTargets.join("\n") : (review.assetTargets || "");
  if ($("session-next-action")) $("session-next-action").value = review.nextAction || "";
}

function renderOpenedSessionHistory(data) {
  state.openedSessionHistory = data;
  if (state.sessionHistory) renderSessionHistory(state.sessionHistory);
  const output = $("session-history-output");
  if (!output) return;
  const record = data.record || {};
  output.textContent = [
    data.opened ? "Reopened local gameplay session." : "Previewing session summary.",
    `Session: ${record.sessionId || ""}`,
    `Mod: ${record.modDisplayName || record.modId || ""}`,
    `Result: ${record.result || ""}`,
    `Confidence: ${record.confidenceAfter || ""}`,
    `Decision: ${record.decision || ""}`,
    "",
    "What this proves:",
    record.proofClaim || "not recorded",
    "",
    record.observedBehavior ? `Observed:\n${record.observedBehavior}\n` : "",
    record.nextAction ? `Next action:\n${record.nextAction}\n` : "",
    `Summary: ${data.summaryPath || record.summaryPath || ""}`,
    data.canReopen ? "Local session.json is available for finalizing or revising this session." : "Summary-only evidence; raw/local session state was not reopened.",
    "",
    "Summary text:",
    data.summaryText || ""
  ].filter((line) => line !== "").join("\n");
}

async function previewSessionHistory(path) {
  const data = await api("/api/gameplay/session-history/open", { method: "POST", body: JSON.stringify({ path, reopen: false }) });
  renderOpenedSessionHistory(data);
  toast(data.canReopen ? "Session preview loaded; Reopen can restore the proof form." : "Summary preview loaded.");
  return data;
}

async function reopenSessionHistory(path) {
  const data = await api("/api/gameplay/session-history/open", { method: "POST", body: JSON.stringify({ path, reopen: true }) });
  renderOpenedSessionHistory(data);
  if (data.session?.review) fillSessionProofForm(data.session.review);
  if (data.session?.action === "gameplay-test") {
    state.gameplaySession = data.session;
    renderGameplaySession(data.session);
  }
  if (data.session?.commandPlan?.length && $("debug-test-command")) $("debug-test-command").value = data.session.commandPlan[data.session.commandPlan.length - 1] || "";
  toast(data.opened ? "Session reopened into Debug proof form." : "This evidence is summary-only; preview loaded.");
  return data;
}

async function queueBridgeSmoke() {
  const command = $("debug-test-command")?.value.trim() || "";
  const data = await api("/api/console/bridge/smoke", { method: "POST", body: JSON.stringify({ command }) });
  renderConsoleBridge(data.bridge);
  const output = $("gameplay-session-output");
  if (output) {
    output.textContent = [
      `Smoke test: ${data.displayName}`,
      `Result: ${data.passed ? "passed" : "needs attention"}`,
      data.queued ? `Queued: ${data.queued.consoleLine}` : "No command queued.",
      data.queueError ? `Queue issue: ${data.queueError}` : "",
      "",
      ...(data.checks || []).map((item) => `${item.level.toUpperCase()}: ${item.message}`)
    ].filter((line) => line !== "").join("\n");
  }
  toast(data.queued ? "Bridge smoke ping queued." : "Bridge smoke check finished.");
}

async function loadLogHelper() {
  const data = await api("/api/ue4ss/log-helper");
  $("ue4ss-helper").textContent = data.text || "";
  toast("Loaded UE4SS helper scaffold.");
}

function renderLocalOnlySweep(data) {
  state.localOnlySweep = data;
  const summary = $("local-only-sweep-summary");
  const list = $("local-only-sweep-list");
  if (!summary || !list || !data) {
    renderWorkshop();
    return;
  }
  summary.innerHTML = "";
  list.innerHTML = "";
  const fields = [
    ["Status", data.ok ? (data.counts?.warnings ? "cautions" : "clear") : "blocked"],
    ["Mode", data.mode || ""],
    ["Scan root", data.relativeScanRoot || data.scanRoot || ""],
    ["Errors", data.counts?.errors ?? 0],
    ["Warnings", data.counts?.warnings ?? 0],
    ["Info", data.counts?.info ?? 0],
    ["Files scanned", data.counts?.filesScanned ?? 0]
  ];
  for (const [key, value] of fields) {
    const dt = document.createElement("dt");
    dt.textContent = key;
    const dd = document.createElement("dd");
    dd.textContent = value ?? "";
    summary.append(dt, dd);
  }
  const items = data.items || [];
  if (!items.length) {
    list.append(row("Clear", "No local-only files or private evidence were found in this sweep.", "", "health ok"));
    renderWorkshop();
    return;
  }
  for (const item of items.slice(0, 80)) {
    const gitState = item.git?.staged ? "staged" : item.git?.tracked ? "tracked" : item.git?.changed ? "changed" : item.git?.ignored ? "ignored" : "unignored";
    const meta = [item.path || "", item.reason || "", gitState].filter(Boolean).join(" | ");
    list.append(row(item.level.toUpperCase(), meta, "", `health ${item.level}`));
  }
  if (items.length > 80) list.append(row("More", `${items.length - 80} more local-only finding(s) omitted.`, "", "health warning"));
  renderWorkshop();
}

function renderGitStatus(data) {
  state.gitStatus = data;
  if (data.localOnlySweep) renderLocalOnlySweep(data.localOnlySweep);
  const summary = $("git-status-summary");
  const safety = $("git-safety-list");
  const files = $("git-file-list");
  const output = $("git-output");
  if (!summary || !safety || !files || !output) return;
  summary.innerHTML = "";
  safety.innerHTML = "";
  files.innerHTML = "";
  const origin = data.origin?.pushUrl || data.origin?.fetchUrl || "";
  const fields = [
    ["Git", data.git?.version || (data.git?.available ? "available" : "missing")],
    ["Repository", data.isRepo ? "ready" : "not initialized"],
    ["Root", data.repoRoot || data.projectDir || ""],
    ["Branch", data.branch || ""],
    ["Head", data.head || ""],
    ["Origin", origin || "not set"],
    ["User", data.user?.configured ? `${data.user.name} <${data.user.email}>` : "not configured"],
    ["Staged", data.counts?.staged ?? 0],
    ["Changed", data.counts?.total ?? 0]
  ];
  for (const [key, value] of fields) {
    const dt = document.createElement("dt");
    dt.textContent = key;
    const dd = document.createElement("dd");
    dd.textContent = value ?? "";
    summary.append(dt, dd);
  }
  if ($("git-remote-url") && origin && !$("git-remote-url").value.trim()) $("git-remote-url").value = origin;

  const editGuardOk = data.editGuard?.ok !== false;
  const localOnlyOk = data.localOnlySweep?.ok !== false;
  const canCommit = Boolean(data.isRepo && (data.counts?.staged ?? 0) > 0 && data.safety?.ok && editGuardOk && localOnlyOk);
  const canPush = Boolean(data.isRepo && origin);
  for (const id of ["git-stage-mod", "git-stage-mod-workbench", "git-commit", "git-push", "git-save-remote", "git-run-guard", "git-run-local-sweep"]) {
    const button = $(id);
    if (!button) continue;
    if (id === "git-run-guard" || id === "git-run-local-sweep") button.disabled = false;
    else if (id === "git-commit") button.disabled = !canCommit;
    else if (id === "git-push") button.disabled = !canPush;
    else button.disabled = !data.isRepo;
  }
  const initButton = $("init-git");
  if (initButton) initButton.disabled = Boolean(data.isRepo);

  const blocked = data.safety?.blocked || [];
  const warnings = data.safety?.warnings || [];
  const guardItems = data.editGuard?.items || [];
  if (!blocked.length && !warnings.length && editGuardOk && !guardItems.length) {
    safety.append(row("Ready", "No local-only staged files found.", "", "health ok"));
  } else {
    for (const item of blocked) safety.append(row("Blocked", `${item.path} | ${item.reason}`, "", "health error"));
    for (const warning of warnings) safety.append(row("Info", warning, "", "health info"));
    for (const item of guardItems) {
      const where = [item.path || "", item.line ? `line ${item.line}` : ""].filter(Boolean).join(":");
      safety.append(row(item.level === "error" ? "Guard Blocked" : "Guard", where ? `${item.message} | ${where}` : item.message, "", `health ${item.level}`));
    }
    if (editGuardOk && !guardItems.length) safety.append(row("Edit Guard", "No broad-edit damage patterns found.", "", "health ok"));
  }

  const entries = data.entries || [];
  if (!entries.length) {
    files.innerHTML = `<div class="row health ok"><div class="row-main">No changes.</div></div>`;
  } else {
    for (const entry of entries.slice(0, 240)) {
      const actions = entry.staged ? `<button data-git-unstage="${escapeHtml(entry.path)}">Unstage</button>` : "";
      const klass = entry.staged ? "health ok" : entry.untracked ? "health info" : "health warning";
      files.append(row(entry.path, entry.code, actions, klass));
    }
  }

  const lines = [];
  if (!data.isRepo) {
    lines.push("This workspace has no .git folder yet.");
  } else {
    lines.push(`Branch: ${data.branch || ""}`);
    lines.push(`Staged files: ${data.counts?.staged ?? 0}`);
    lines.push(`Changed files: ${data.counts?.total ?? 0}`);
    if (data.editGuard) {
      lines.push(`Edit guard: ${data.editGuard.ok ? "passed" : "blocked"} (${data.editGuard.counts?.errors ?? 0} errors, ${data.editGuard.counts?.warnings ?? 0} warnings)`);
    }
    if (data.localOnlySweep) {
      lines.push(`Local-only sweep: ${data.localOnlySweep.ok ? "passed" : "blocked"} (${data.localOnlySweep.counts?.errors ?? 0} errors, ${data.localOnlySweep.counts?.warnings ?? 0} warnings, ${data.localOnlySweep.counts?.info ?? 0} info)`);
    }
    if (data.stagedPaths?.length) {
      lines.push("");
      lines.push("Last staged paths:");
      for (const item of data.stagedPaths) lines.push(`  ${item}`);
    }
    if (data.commitOutput) {
      lines.push("");
      lines.push(data.commitOutput);
    }
    if (data.pushOutput) {
      lines.push("");
      lines.push(data.pushOutput);
    }
  }
  output.textContent = lines.join("\n");
}

async function loadGitStatus() {
  const data = await api("/api/git/status");
  renderGitStatus(data);
  return data;
}

async function loadLocalOnlySweep() {
  const data = await api("/api/workspace/local-only-sweep?mode=pre-commit");
  renderLocalOnlySweep(data);
  return data;
}

function gitRequestBody(includeWorkbench = false) {
  return {
    modPath: $("git-mod-path")?.value.trim() || $("mod-path")?.value.trim() || "",
    includeRoot: true,
    includeWorkbench,
    includeStandards: includeWorkbench
  };
}

async function initGit() {
  const remoteUrl = $("git-remote-url")?.value.trim() || "";
  const data = await api("/api/git/init", { method: "POST", body: JSON.stringify({ remoteUrl }) });
  renderGitStatus(data);
  toast("Git repository ready.");
}

async function stageGit(includeWorkbench = false) {
  const data = await api("/api/git/stage", { method: "POST", body: JSON.stringify(gitRequestBody(includeWorkbench)) });
  renderGitStatus(data);
  toast(includeWorkbench ? "Staged mod, Workbench, and standards." : "Staged selected mod.");
}

async function commitGit() {
  const message = $("git-commit-message").value.trim();
  const data = await api("/api/git/commit", { method: "POST", body: JSON.stringify({ message }) });
  renderGitStatus(data);
  $("git-commit-message").value = "";
  toast("Git commit created.");
}

async function saveGitRemote() {
  const remoteUrl = $("git-remote-url").value.trim();
  const data = await api("/api/git/remote", { method: "POST", body: JSON.stringify({ remoteUrl }) });
  renderGitStatus(data);
  toast("Git origin saved.");
}

async function pushGit() {
  if (!confirm("Push the current branch to origin?")) return;
  const data = await api("/api/git/push", { method: "POST", body: "{}" });
  renderGitStatus(data);
  toast("Git push finished.");
}

async function unstageGitPath(path) {
  const data = await api("/api/git/unstage", { method: "POST", body: JSON.stringify({ path }) });
  renderGitStatus(data);
  toast(`Unstaged ${path}.`);
}

async function copyGitSummary() {
  const data = state.gitStatus || await loadGitStatus();
  const lines = [
    `Repo: ${data.isRepo ? data.repoRoot : "not initialized"}`,
    `Branch: ${data.branch || ""}`,
    `Origin: ${data.origin?.pushUrl || data.origin?.fetchUrl || ""}`,
    `Staged: ${data.counts?.staged ?? 0}`,
    `Changed: ${data.counts?.total ?? 0}`,
    "",
    ...(data.entries || []).slice(0, 120).map((entry) => `${entry.code} ${entry.path}`)
  ];
  await navigator.clipboard.writeText(lines.join("\n"));
  toast("Git summary copied.");
}

async function refreshAll() {
  await Promise.all([refreshRuntime(), refreshPaks(), loadStatusLog(), loadSources(), loadDecisionIndex(), loadCommunityResearch(), loadAssetStatus(), loadCharacterEditorEvidence(), loadAssetRelationships(), loadSavedSearches(), loadWorkspaceHealth(), loadConsoleBridge(), loadMobileInfo(), loadGitStatus()]);
}

function wireEvents() {
  document.querySelectorAll(".tab").forEach((btn) => {
    btn.addEventListener("click", () => {
      activateTab(btn.dataset.tab);
      if (btn.dataset.tab === "debug" && (!state.debugArtifacts || !state.ue4ssSafety || !state.runtimeInstallMatch || !state.profileMarkers || !state.sessionHistory)) {
        Promise.allSettled([loadDebugArtifacts(), loadRuntimeInstallMatch(), loadUe4ssSafety(), loadProfileMarkerCheck(), loadNextTest(), loadSessionHistory()]).catch((e) => toast(e.message));
      }
      if (btn.dataset.tab === "mods" && !state.retiredCleanup) {
        loadRetiredCleanup().catch((e) => toast(e.message));
      }
    });
  });

  $("workshop-book-shelf").addEventListener("click", (event) => {
    const book = event.target.closest("[data-workshop-source]");
    if (!book) return;
    workshopSelectSource(book.dataset.workshopSource).catch((e) => toast(e.message));
  });
  $("workshop-refresh").addEventListener("click", () => loadSources().then(() => toast("Workshop shelf refreshed.")).catch((e) => toast(e.message)));
  $("workshop-open-mods").addEventListener("click", () => activateTab("mods"));
  $("workshop-goggles").addEventListener("click", () => {
    const attention = workshopAttentionState();
    if (attention.severity === "neutral") activateTab("mods");
    else if (state.releaseGate?.counts?.errors || state.releaseGate?.counts?.warnings || state.currentTruth?.counts?.errors || state.currentTruth?.counts?.warnings) activateTab("mods");
    else if (state.gameplayTestPrep || state.runtimeInstallMatch || state.profileMarkers || state.ue4ssSafety) activateTab("debug");
    else activateTab("git");
  });
  $("workshop-refresh-proof").addEventListener("click", () => workshopRefreshProof().catch((e) => toast(e.message)));
  $("workshop-use-debug").addEventListener("click", () => useNextTestInDebug().catch((e) => toast(e.message)));
  $("workshop-validate-release").addEventListener("click", () => validateReleaseGate().catch((e) => toast(e.message)));
  $("workshop-check-conflicts").addEventListener("click", () => checkConflicts().catch((e) => toast(e.message)));

  $("refresh-sources").addEventListener("click", () => loadSources().then(() => toast("Source list refreshed.")).catch((e) => toast(e.message)));
  $("source-filter").addEventListener("change", renderSourceChoices);
  $("use-source").addEventListener("click", () => {
    $("mod-path").value = $("source-select").value;
    if ($("mod-path").value) inspectMod().catch((e) => toast(e.message));
  });
  $("use-first-lua").addEventListener("click", () => {
    const source = state.sources.find((item) => /lua|runtime/i.test(item.kind));
    if (!source) {
      toast("No Lua checker source found.");
      return;
    }
    $("source-filter").value = "lua";
    renderSourceChoices();
    $("source-select").value = source.path;
    $("mod-path").value = source.path;
    inspectMod().catch((e) => toast(e.message));
  });
  $("inspect-mod").addEventListener("click", () => inspectMod().catch((e) => toast(e.message)));
  $("preview-mod").addEventListener("click", () => previewMod().catch((e) => toast(e.message)));
  $("validate-release").addEventListener("click", () => validateReleaseGate().catch((e) => toast(e.message)));
  $("suggest-manifest-backfill").addEventListener("click", () => suggestManifestBackfill().catch((e) => toast(e.message)));
  $("apply-manifest-backfill").addEventListener("click", () => applyManifestBackfill().catch((e) => toast(e.message)));
  $("check-conflicts").addEventListener("click", () => checkConflicts().catch((e) => toast(e.message)));
  $("refresh-next-test").addEventListener("click", () => loadNextTest().then((data) => toast(data.freshness?.status === "current" ? "Next test is current." : "Next test needs review.")).catch((e) => toast(e.message)));
  $("refresh-current-truth").addEventListener("click", () => loadCurrentTruth().then((data) => toast(data.status === "ok" ? "Current truth is aligned." : "Current truth needs review.")).catch((e) => toast(e.message)));
  $("use-next-test-debug").addEventListener("click", () => useNextTestInDebug().catch((e) => toast(e.message)));
  $("refresh-decision-index").addEventListener("click", () => loadDecisionIndex().then((data) => toast(`Decision index refreshed: ${data.counts?.mods ?? 0} mod(s).`)).catch((e) => toast(e.message)));
  $("refresh-retired-cleanup").addEventListener("click", () => loadRetiredCleanup().then((data) => toast(`Cleanup suggestions refreshed: ${data.counts?.total ?? 0}.`)).catch((e) => toast(e.message)));
  $("copy-retired-cleanup").addEventListener("click", () => copyRetiredCleanupNotes().catch((e) => toast(e.message)));
  $("refresh-community-research").addEventListener("click", () => loadCommunityResearch().then((data) => toast(`Community research refreshed: ${data.counts?.warnings ?? 0} warning(s).`)).catch((e) => toast(e.message)));
  $("plan-release-archive").addEventListener("click", () => planReleaseArchive().catch((e) => toast(e.message)));
  $("refresh-release-archive-helper").addEventListener("click", () => planReleaseArchive().catch((e) => toast(e.message)));
  $("copy-release-archive-plan").addEventListener("click", () => copyReleaseArchivePlan().catch((e) => toast(e.message)));
  $("install-mod").addEventListener("click", () => installMod().catch((e) => toast(e.message)));
  $("refresh-runtime").addEventListener("click", () => refreshRuntime().catch((e) => toast(e.message)));
  $("refresh-paks").addEventListener("click", () => refreshPaks().catch((e) => toast(e.message)));
  $("copy-log").addEventListener("click", () => copyLog().catch((e) => toast(e.message)));
  $("copy-log-analyze").addEventListener("click", () => copyLogAndPrepareAnalysis().catch((e) => toast(e.message)));
  $("load-project-log").addEventListener("click", () => loadProjectLog().catch((e) => toast(e.message)));
  $("refresh-console-bridge").addEventListener("click", () => loadConsoleBridge().then(() => toast("Console bridge refreshed.")).catch((e) => toast(e.message)));
  $("send-console-bridge").addEventListener("click", () => sendConsoleBridgeCommand().catch((e) => toast(e.message)));
  $("clear-console-bridge").addEventListener("click", () => clearConsoleBridgeCommand().catch((e) => toast(e.message)));
  $("refresh-mobile-info").addEventListener("click", () => loadMobileInfo().then(() => toast("Mobile companion refreshed.")).catch((e) => toast(e.message)));
  $("refresh-debug-artifacts").addEventListener("click", () => loadDebugArtifacts().then(() => toast("Debug artifacts refreshed.")).catch((e) => toast(e.message)));
  $("refresh-debug-next-test").addEventListener("click", () => loadNextTest().then((data) => toast(data.freshness?.status === "current" ? "Next test is current." : "Next test needs review.")).catch((e) => toast(e.message)));
  $("use-debug-next-test").addEventListener("click", () => useNextTestInDebug().catch((e) => toast(e.message)));
  $("refresh-session-history").addEventListener("click", () => loadSessionHistory().then((data) => toast(`Session history refreshed: ${data.counts?.shown ?? 0} shown.`)).catch((e) => toast(e.message)));
  $("prepare-gameplay-test").addEventListener("click", () => prepareGameplayTest().catch((e) => toast(e.message)));
  $("check-runtime-match").addEventListener("click", () => loadRuntimeInstallMatch().then((data) => toast(data.ready ? "Runtime install files match." : "Runtime install match needs attention.")).catch((e) => toast(e.message)));
  $("check-profile-markers").addEventListener("click", () => loadProfileMarkerCheck().then((data) => toast(data.ready ? "Profile marker check is clean." : "Profile marker check needs attention.")).catch((e) => toast(e.message)));
  $("run-ue4ss-safety").addEventListener("click", () => loadUe4ssSafety().then((data) => toast(data.healthy ? "Runtime safety check passed." : "Runtime safety check needs attention.")).catch((e) => toast(e.message)));
  $("start-gameplay-session").addEventListener("click", () => startGameplaySession().catch((e) => toast(e.message)));
  $("finalize-gameplay-session").addEventListener("click", () => finalizeGameplaySession().catch((e) => toast(e.message)));
  $("queue-bridge-smoke").addEventListener("click", () => queueBridgeSmoke().catch((e) => toast(e.message)));
  $("load-log-helper").addEventListener("click", () => loadLogHelper().catch((e) => toast(e.message)));
  $("console-bridge-custom").addEventListener("keydown", (event) => {
    if (event.key === "Enter") sendConsoleBridgeCommand().catch((e) => toast(e.message));
  });
  $("debug-test-command").addEventListener("keydown", (event) => {
    if (event.key === "Enter") startGameplaySession().catch((e) => toast(e.message));
  });
  $("session-history-query").addEventListener("keydown", (event) => {
    if (event.key === "Enter") loadSessionHistory().catch((e) => toast(e.message));
  });
  $("session-history-list").addEventListener("click", (event) => {
    const preview = event.target.closest("button")?.getAttribute("data-session-preview");
    const open = event.target.closest("button")?.getAttribute("data-session-open");
    if (preview) previewSessionHistory(preview).catch((e) => toast(e.message));
    if (open) reopenSessionHistory(open).catch((e) => toast(e.message));
  });
  $("refresh-assets").addEventListener("click", () => {
    withAssetBusy("Refreshing asset status", "Checking the local asset library folders.", async () => {
      await loadAssetStatus();
      toast("Asset status refreshed.");
    }).catch((e) => toast(e.message));
  });
  $("refresh-character-evidence").addEventListener("click", () => {
    openAssetsDrawer("assets-private-evidence");
    withAssetBusy("Refreshing Agent evidence", "Reading distilled Character Editor Agent CSV/TXT facts only.", async () => {
      await loadCharacterEditorEvidence();
      toast("Character Editor Agent evidence refreshed.");
    }).catch((e) => toast(e.message));
  });
  $("refresh-asset-relationships").addEventListener("click", () => {
    withAssetBusy("Refreshing confidence records", "Reading local asset relationship confidence records.", async () => {
      await loadAssetRelationships();
      if (state.currentAssetSearch) renderAssetSearchResults(state.currentAssetSearch);
      toast("Asset confidence records refreshed.");
    }).catch((e) => toast(e.message));
  });
  $("apply-asset-confidence-filter").addEventListener("click", () => {
    withAssetBusy("Filtering confidence records", "Applying relationship search and evidence filters.", async () => {
      await loadAssetRelationships();
      toast("Asset confidence filters applied.");
    }).catch((e) => toast(e.message));
  });
  $("clear-asset-confidence-filter").addEventListener("click", () => {
    $("asset-confidence-query").value = "";
    $("asset-confidence-topic-filter").value = "";
    $("asset-confidence-filter").value = "";
    $("asset-confidence-evidence-filter").value = "";
    withAssetBusy("Clearing confidence filters", "Reloading all local relationship records.", async () => {
      await loadAssetRelationships();
      toast("Asset confidence filters cleared.");
    }).catch((e) => toast(e.message));
  });
  for (const id of ["asset-confidence-query", "asset-confidence-topic-filter"]) {
    $(id).addEventListener("keydown", (event) => {
      if (event.key !== "Enter") return;
      event.preventDefault();
      loadAssetRelationships().then(() => toast("Asset confidence filters applied.")).catch((e) => toast(e.message));
    });
  }
  $("clear-asset-confidence-form").addEventListener("click", () => {
    clearAssetConfidenceForm();
    toast("Asset confidence form cleared.");
  });
  $("save-asset-confidence").addEventListener("click", () => saveAssetConfidence().catch((e) => toast(e.message)));
  $("suggest-asset-confidence").addEventListener("click", () => suggestAssetConfidenceFromSession().catch((e) => toast(e.message)));
  $("apply-asset-confidence").addEventListener("click", () => applyAssetConfidenceSuggestions().catch((e) => toast(e.message)));
  $("asset-confidence-list").addEventListener("click", (event) => {
    const index = event.target.getAttribute("data-asset-confidence-edit");
    if (index === null) return;
    const record = state.assetRelationshipRows[Number(index)];
    if (!record) return;
    fillAssetConfidenceForm(record, { editing: true });
    toast(`Editing ${record.visibleName || record.assetPath || "asset relationship"}.`);
  });
  $("asset-research-focus").addEventListener("change", () => {
    setAssetResearchInputsFromPreset();
    toast(`Research focus set to ${activeAssetResearchPreset().label}.`);
  });
  $("use-asset-suggested-terms").addEventListener("click", () => {
    setAssetResearchInputsFromPreset();
    toast("Suggested terms loaded.");
  });
  $("asset-suggested-terms").addEventListener("click", (event) => {
    const term = event.target.getAttribute("data-asset-term");
    if (!term) return;
    appendAssetResearchTerm(term);
    toast(`Added term: ${term}`);
  });
  $("use-selected-asset-confidence").addEventListener("click", () => {
    try {
      useAssetAsConfidenceCandidate();
      toast("Candidate loaded into Asset Confidence. Review, then Save Confidence.");
    } catch (error) {
      toast(error.message);
    }
  });
  $("asset-research-leads").addEventListener("click", (event) => {
    const rawIndex = event.target.getAttribute("data-research-lead");
    if (rawIndex === null) return;
    try {
      const asset = selectedAssetResearchResult(Number(rawIndex));
      useAssetAsConfidenceCandidate(asset);
      toast("Dossier lead loaded into Asset Confidence. Review, then Save Confidence.");
    } catch (error) {
      toast(error.message);
    }
  });
  $("build-asset-index").addEventListener("click", () => buildAssetIndex().catch((e) => toast(e.message)));
  $("load-asset-index").addEventListener("click", () => loadAssetIndex().catch((e) => toast(e.message)));
  $("search-assets").addEventListener("click", () => searchAssets().catch((e) => toast(e.message)));
  $("save-asset-search").addEventListener("click", () => saveAssetSearch().catch((e) => toast(e.message)));
  $("load-saved-search").addEventListener("click", () => loadSavedSearch().catch((e) => toast(e.message)));
  $("create-asset-request").addEventListener("click", () => createAssetRequest().catch((e) => toast(e.message)));
  $("refresh-saved-searches").addEventListener("click", () => {
    withAssetBusy("Refreshing saved searches", "Reading saved result snapshots.", async () => {
      await loadSavedSearches();
      toast("Saved searches refreshed.");
    }).catch((e) => toast(e.message));
  });
  $("asset-search").addEventListener("keydown", (event) => {
    if (event.key === "Enter") searchAssets().catch((e) => toast(e.message));
  });
  $("read-asset").addEventListener("click", () => readSelectedAsset().catch((e) => toast(e.message)));
  $("attach-asset").addEventListener("click", () => attachSelectedAsset().catch((e) => toast(e.message)));
  $("save-settings").addEventListener("click", () => saveSettings().catch((e) => toast(e.message)));
  $("validate-workspace").addEventListener("click", () => loadWorkspaceHealth().then((data) => toast(data.healthy ? "Workspace health passed." : "Workspace health needs attention.")).catch((e) => toast(e.message)));
  $("refresh-git").addEventListener("click", () => loadGitStatus().then(() => toast("Git status refreshed.")).catch((e) => toast(e.message)));
  $("git-run-guard").addEventListener("click", () => loadGitStatus().then((data) => toast(data.editGuard?.ok ? "Edit guard passed." : "Edit guard found problems.")).catch((e) => toast(e.message)));
  $("git-run-local-sweep").addEventListener("click", () => loadLocalOnlySweep().then((data) => toast(data.ok ? "Local-only sweep passed." : "Local-only sweep found blockers.")).catch((e) => toast(e.message)));
  $("init-git").addEventListener("click", () => initGit().catch((e) => showProblem(e.message)));
  $("git-use-selected-mod").addEventListener("click", () => {
    $("git-mod-path").value = $("mod-path").value.trim() || state.settings?.SelectedRuntimeModPath || "";
    toast("Git mod path set.");
  });
  $("git-stage-mod").addEventListener("click", () => stageGit(false).catch((e) => showProblem(e.message)));
  $("git-stage-mod-workbench").addEventListener("click", () => stageGit(true).catch((e) => showProblem(e.message)));
  $("git-commit").addEventListener("click", () => commitGit().catch((e) => showProblem(e.message)));
  $("git-save-remote").addEventListener("click", () => saveGitRemote().catch((e) => showProblem(e.message)));
  $("git-push").addEventListener("click", () => pushGit().catch((e) => showProblem(e.message)));
  $("git-copy-summary").addEventListener("click", () => copyGitSummary().catch((e) => toast(e.message)));
  $("log-search").addEventListener("input", renderProjectLog);
  $("readme-select").addEventListener("change", () => {
    const selected = $("readme-select").value;
    const readme = state.inspected?.readmes?.find((file) => file.fullName === selected);
    if (readme?.text) {
      $("readme-text").textContent = readme.text;
    } else if (readme && state.inspected?.readmes?.[0]?.fullName === selected) {
      $("readme-text").textContent = state.inspected.readmeText || "";
    } else {
      $("readme-text").textContent = `Selected note:\n${selected}\n\nUse the package path above if you need me to open this specific file for deeper review.`;
    }
  });

  $("runtime-list").addEventListener("click", async (event) => {
    try {
      const enable = event.target.getAttribute("data-enable");
      const disable = event.target.getAttribute("data-disable");
      const uninstall = event.target.getAttribute("data-uninstall");
      if (enable) {
        await api("/api/runtime/enable", { method: "POST", body: JSON.stringify({ name: enable }) });
        toast(`Enabled ${enable}. Restart Windrose before testing.`);
        await loadStatus();
        await refreshRuntime();
      }
      if (disable) {
        await api("/api/runtime/disable", { method: "POST", body: JSON.stringify({ name: disable }) });
        toast(`Disabled ${disable}. Restart Windrose before testing.`);
        await loadStatus();
        await refreshRuntime();
      }
      if (uninstall) {
        if (!confirm(`Uninstall ${uninstall} from UE4SS Mods?`)) return;
        await api("/api/runtime/uninstall", { method: "POST", body: JSON.stringify({ name: uninstall }) });
        toast(`Uninstalled ${uninstall}.`);
        await loadStatus();
        await refreshRuntime();
      }
    } catch (error) {
      showProblem(error.message);
    }
  });

  $("pak-list").addEventListener("click", async (event) => {
    try {
      const family = event.target.getAttribute("data-uninstall-pak");
      if (!family) return;
      if (!confirm(`Uninstall pak family ${family} from ~mods?`)) return;
      const data = await api("/api/paks/uninstall", { method: "POST", body: JSON.stringify({ family }) });
      toast(`Uninstalled ${family}. Removed ${data.removed?.length ?? 0} file(s).`);
      await loadStatus();
      await refreshPaks();
    } catch (error) {
      showProblem(error.message);
    }
  });

  $("asset-results").addEventListener("click", async (event) => {
    const selected = event.target.getAttribute("data-asset-path");
    if (!selected) return;
    state.selectedAssetPath = selected;
    state.editingAssetRelationshipKey = "";
    document.querySelectorAll("#asset-results .row").forEach((item) => item.classList.remove("selected"));
    event.target.closest(".row")?.classList.add("selected");
    const asset = state.assetResults.find((item) => item.fullName === selected);
    if (asset && $("asset-confidence-visible")) {
      const existing = assetConfidenceForPath(asset.relativePath);
      fillAssetConfidenceForm({
        topic: existing?.topic || $("asset-topic")?.value || "general",
        visibleName: existing?.visibleName || asset.name?.replace(/\.[^.]+$/, "") || "",
        assetPath: selected,
        confidence: existing?.confidence || "candidate",
        sessionPath: existing?.sessionPath || "",
        notes: existing?.notes || ""
      });
    }
    toast(`Selected ${selected}`);
    if (selected.toLowerCase().endsWith(".json")) {
      readSelectedAsset().catch((e) => toast(e.message));
    }
  });

  $("git-file-list").addEventListener("click", async (event) => {
    const selected = event.target.getAttribute("data-git-unstage");
    if (!selected) return;
    unstageGitPath(selected).catch((e) => showProblem(e.message));
  });
}

async function boot() {
  wireEvents();
  renderHealth([]);
  renderManifest(null);
  renderAssetConfidenceSelection();
  setAssetResearchInputsFromPreset();
  await loadStatus();
  await refreshAll();
  if ($("mod-path").value.trim()) {
    inspectMod().catch(() => {});
  }
}

boot().catch((error) => toast(error.message));
