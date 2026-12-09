# Secondary MacBook as compute satellite

Plan (2026-12-09) for offloading browsers and the small-text rewriting
assistant from the primary M3 Max (36 GB) to the secondary machine:

- MacBook Pro 13" (A2338 / EMC 3578), M1, **16 GB unified memory**, 1 TB SSD
- Links available: Thunderbolt 3 / USB4 cable (40 Gbps), Wi-Fi 6, Bluetooth 5.0

## Role split

| Workload | Primary (M3 Max, 36 GB) | Secondary (M1, 16 GB) |
|---|---|---|
| Coding models (9B Q4/Q5, ctx 32–64k) | llama.cpp router `:18080` | — (too memory-tight next to browsers) |
| PromptHub daemon/orchestrator | llama router alias `lfm2` | — |
| Text rewrites/summaries/extraction | via peripheral daemon (below) | **llama.cpp router + `daemon` (LFM2-1.2B-Tool)**, alias `lfm2` on demand |
| Browser automation (agent-driven) | chrome-devtools-mcp client side | **Chrome/Chromium with remote debugging (CDP)** |
| Interactive browsing | local only when needed | **Native Chrome/Firefox on secondary**, screen-shared on demand |
| Ephemeral dev services (DBs, test stacks) | local Colima (small) | **Colima + Docker** (primary accesses via remote docker context) |

## Transport

- **Thunderbolt cable is the primary link.** IP-over-Thunderbolt gives a
  private 40 Gbps point-to-point network (~0.1 ms RTT, no LAN exposure).
  Assign static link-local addresses on the TB bridge interfaces
  (e.g. `192.168.99.1` primary / `192.168.99.2` secondary) and bind services
  to the TB address, never `0.0.0.0`.
- Wi-Fi 6 is the fallback/control path (SSH, file sync when untethered).
- Bluetooth 5.0 is irrelevant for data services (HID/audio only).

## Rewriting assistant placement

Run a second llama.cpp router instance on the secondary with a reduced
preset set (`daemon` + optionally `lfm2`), seeded by copying the two GGUFs
over Thunderbolt (`rsync` is minutes at 40 Gbps) or downloading on-device.

The primary's `llm-daemon-mcp` keeps running locally and just changes
endpoint: `LLAMA_ROUTER_URL=http://192.168.99.2:18080`. Classification
fallback (`lfm2`) then also runs remotely. The primary router keeps the
coding presets; the secondary router never needs the 9B models.

Alternative considered: run the MCP server itself on the secondary and
attach it over SSH stdio from OpenCode (`ssh host python server.py`).
Rejected for now — an HTTP endpoint is simpler, and the MCP server is
stateless. Revisit if MCP-over-HTTP transport is adopted.

## Browsers

- **Agent browsing:** Chrome on the secondary with
  `--remote-debugging-port=9222` bound to the TB address; point the existing
  chrome-devtools-mcp at it. Frees the primary from Chrome's multi-GB
  footprint and isolates agent browsing from daily-driver profiles.
- **Disposable automation:** headless Chromium in Colima containers
  (Playwright-style) for screenshots/scraping that shouldn't touch a real
  profile.
- **Interactive use:** native browser on the secondary + screen sharing
  (or just walk to the machine) — no VNC-in-Docker complexity.

## Colima on the secondary

`colima start --cpu 4 --memory 8 --disk 100` caps the Linux VM at half the
RAM, leaving room for macOS + Chrome + the llama router. From the primary:

```bash
docker context create secondary --docker "host=ssh://user@192.168.99.2"
docker --context secondary ps   # builds/runs land on the M1
```

## Memory budget (16 GB, secondary)

| Resident | Approx. |
|---|---|
| macOS + basics | ~3 GB |
| llama router: daemon (0.73 GB) + lfm2 8B (4.5 GB) weights | ~5.2 GB + KV |
| Chrome (agent profile, a few tabs) | 2–4 GB |
| Colima VM cap | 8 GB (shared ceiling, not pre-allocated) |

Peak coexistence is the constraint: when Chrome + Colima VM + both models
are hot simultaneously the machine will swap. Mitigations are built into
the split (models are small; Colima cap is a ceiling) — if pressure bites,
drop the secondary `lfm2` preset load or shrink Colima to 6 GB.

## Rollout checklist

1. TB cable link: static IPs on both bridge interfaces, `ping` verify.
2. SSH key auth both directions; disable password auth on secondary.
3. Secondary: install llama.cpp (build or binary), copy `daemon` + `lfm2`
   GGUFs + a reduced `presets.ini`, launchd service bound to TB IP.
4. Primary: point `llm-daemon-mcp` env at the secondary router; verify
   rewrite/classify latency over TB vs local.
5. Secondary: Chrome remote debugging on TB IP; point chrome-devtools-mcp.
6. Secondary: Colima profile + docker context from primary; smoke-test a
   container build/run remotely.
7. Power/display: prevent sleep on AC (the node is useless asleep);
   lid-open or clamshell policy decision.

## Open questions

- Hostname/usernames and static IP assignment on the TB segment.
- Sync strategy for Chrome profiles (keep agent profile disposable and
  separate from the daily driver — recommended).
- Whether PromptHub's enhancement `daemon` profile should follow the
  router split (primary `lfm2` for classification latency vs secondary
  for offload) — decide after step 4 latency measurements.
