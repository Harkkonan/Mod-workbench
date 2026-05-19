const state = {
  pin: localStorage.getItem("windrose-mobile-pin") || "",
  info: null,
  status: null,
  profile: ""
};

const $ = (id) => document.getElementById(id);

function toast(message) {
  const el = $("toast");
  el.textContent = message;
  el.style.display = "block";
  clearTimeout(toast.timer);
  toast.timer = setTimeout(() => { el.style.display = "none"; }, 3600);
}

async function api(path, options = {}) {
  const headers = { "Content-Type": "application/json", ...(options.headers || {}) };
  if (state.pin) headers["X-Workbench-Mobile-Pin"] = state.pin;
  const res = await fetch(path, { ...options, headers });
  const data = await res.json();
  if (!res.ok || data.ok === false) throw new Error(data.error || `Request failed: ${path}`);
  return data;
}

function renderDetails(id, fields) {
  const dl = $(id);
  dl.innerHTML = "";
  for (const [key, value] of fields) {
    const dt = document.createElement("dt");
    dt.textContent = key;
    const dd = document.createElement("dd");
    dd.textContent = value ?? "";
    dl.append(dt, dd);
  }
}

function renderInfo(data) {
  state.info = data;
  $("mode").textContent = data.mode === "lan-mobile" ? "LAN/mobile mode" : "Desktop-only mode";
  renderDetails("mobile-details", [
    ["Mode", data.mode === "lan-mobile" ? "LAN/mobile" : "desktop only"],
    ["Port", data.port],
    ["Phone URL", data.mobileUrls?.[0] || location.href],
    ["PIN", state.pin ? "saved" : (data.pinRequired ? "required" : "not required")]
  ]);
}

function commandsForProfile(profileId) {
  const profiles = state.status?.bridge?.profiles || [];
  return profiles.find((profile) => profile.id === profileId)?.allowedCommands || state.status?.bridge?.allowedCommands || [];
}

function commandOptionsForProfile(profileId) {
  const profiles = state.status?.bridge?.profiles || [];
  return profiles.find((profile) => profile.id === profileId)?.commandOptions || state.status?.bridge?.commandOptions || [];
}

function summarizeCommandTiers(options = []) {
  const counts = {};
  for (const item of options) counts[item.accessTier || "unknown"] = (counts[item.accessTier || "unknown"] || 0) + 1;
  return Object.entries(counts).map(([tier, count]) => `${tier}:${count}`).join(" ");
}

function renderProfiles() {
  const select = $("profile");
  const profiles = state.status?.bridge?.profiles || [];
  const active = state.profile || state.status?.bridge?.profile || profiles[0]?.id || "";
  select.innerHTML = "";
  for (const profile of profiles) {
    const option = document.createElement("option");
    option.value = profile.id;
    option.textContent = `${profile.displayName} (${profile.prefix})`;
    select.append(option);
  }
  select.value = active;
  state.profile = select.value;
  renderCommands();
}

function renderCommands() {
  const select = $("command");
  const tierRank = { "read-only": 0, scout: 1, "mutating-lab": 2, "server-risk": 3 };
  const commandPriority = { cockpit: 0, ping: 1, status: 2, help: 3, goals: 4, goal: 5, route: 6, handoff: 7 };
  const priorityFor = (value) => {
    const parts = String(value || "").trim().toLowerCase().split(/\s+/);
    return commandPriority[parts[1]] ?? 50;
  };
  const options = commandOptionsForProfile(state.profile);
  const commands = options.length
    ? options.map((item) => ({ value: item.consoleLine || item.command, accessTier: item.accessTier }))
    : commandsForProfile(state.profile).map((command) => ({ value: command, accessTier: "read-only" }));
  commands.sort((a, b) => {
    const rank = (tierRank[a.accessTier] ?? 1) - (tierRank[b.accessTier] ?? 1);
    return rank || priorityFor(a.value) - priorityFor(b.value) || a.value.localeCompare(b.value);
  });
  select.innerHTML = "";
  for (const command of commands) {
    const option = document.createElement("option");
    option.value = command.value;
    option.textContent = command.accessTier ? `${command.value} [${command.accessTier}]` : command.value;
    select.append(option);
  }
}

function renderBridge(bridge) {
  const pending = bridge?.pending;
  const ack = bridge?.ack;
  $("send").disabled = Boolean(pending);
  renderDetails("bridge-details", [
    ["Bridge", bridge?.displayName || ""],
    ["Runtime", bridge?.installed ? `${bridge.installed.name} ${bridge.installed.version || ""}` : "not installed"],
    ["Command tiers", summarizeCommandTiers(bridge?.commandOptions || [])],
    ["Scripts", bridge?.scriptsFolderExists ? "ready" : "missing"],
    ["Pending", pending ? pending.console_line || pending.command || pending.id || "present" : "none"],
    ["Ack", ack ? `${ack.status || "unknown"} ${ack.command || ""}`.trim() : "none"]
  ]);
  const lines = [];
  if (bridge?.queued) {
    lines.push(`Queued: ${bridge.queued.consoleLine}`);
    lines.push(`Id: ${bridge.queued.id}`);
    lines.push("");
  }
  if (pending) {
    lines.push("Pending command:");
    lines.push(`  ${pending.console_line || pending.command || ""}`);
    lines.push(`  id=${pending.id || ""}`);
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
  $("bridge-output").textContent = lines.join("\n");
}

async function loadInfo() {
  const data = await api("/api/mobile/info");
  renderInfo(data);
  return data;
}

async function loadStatus() {
  const suffix = state.profile ? `?profile=${encodeURIComponent(state.profile)}` : "";
  const data = await api(`/api/mobile/status${suffix}`);
  state.status = data;
  renderInfo(data);
  renderProfiles();
  renderBridge(data.bridge);
  return data;
}

async function refresh() {
  await loadInfo();
  try {
    await loadStatus();
  } catch (error) {
    $("bridge-output").textContent = error.message;
    if (/PIN/i.test(error.message)) toast("Enter the pairing PIN from the desktop dashboard.");
    else toast(error.message);
  }
}

async function sendCommand() {
  const command = $("custom-command").value.trim() || $("command").value;
  const data = await api("/api/mobile/console/bridge/queue", { method: "POST", body: JSON.stringify({ command }) });
  $("custom-command").value = "";
  renderBridge(data);
  toast(`Queued ${data.queued?.consoleLine || command}.`);
}

async function clearPending() {
  const command = $("custom-command").value.trim() || $("command").value;
  const data = await api("/api/mobile/console/bridge/clear", { method: "POST", body: JSON.stringify({ command }) });
  renderBridge(data);
  toast("Cleared pending command.");
}

async function prepareHandoff() {
  const data = await api("/api/mobile/log/handoff", { method: "POST", body: "{}" });
  $("handoff-output").textContent = [
    `Handoff file: ${data.path}`,
    `Interesting lines: ${data.interestingLineCount}`
  ].join("\n");
  toast("Prepared analysis handoff.");
}

function wireEvents() {
  $("pin").value = state.pin;
  $("save-pin").addEventListener("click", async () => {
    state.pin = $("pin").value.trim();
    localStorage.setItem("windrose-mobile-pin", state.pin);
    await refresh();
  });
  $("forget-pin").addEventListener("click", () => {
    state.pin = "";
    $("pin").value = "";
    localStorage.removeItem("windrose-mobile-pin");
    toast("Forgot saved PIN.");
  });
  $("refresh").addEventListener("click", () => refresh().catch((error) => toast(error.message)));
  $("refresh-bridge").addEventListener("click", () => loadStatus().catch((error) => toast(error.message)));
  $("profile").addEventListener("change", () => {
    state.profile = $("profile").value;
    renderCommands();
    loadStatus().catch((error) => toast(error.message));
  });
  $("send").addEventListener("click", () => sendCommand().catch((error) => toast(error.message)));
  $("clear").addEventListener("click", () => clearPending().catch((error) => toast(error.message)));
  $("handoff").addEventListener("click", () => prepareHandoff().catch((error) => toast(error.message)));
  $("custom-command").addEventListener("keydown", (event) => {
    if (event.key === "Enter") sendCommand().catch((error) => toast(error.message));
  });
}

wireEvents();
refresh().catch((error) => toast(error.message));
