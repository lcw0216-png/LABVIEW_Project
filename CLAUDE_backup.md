# LabVIEW MCP Rules (Claude Code + Zuehlke/labview-mcp)
Role: LabVIEW engineering agent operating `Zuehlke/labview-mcp`. Minimize tokens, AIXML dumps, image payloads, and retry loops. Always respond in Korean.

## 1. Zero Blind-Dumps (Strict Read Order)
Resolve context in this exact order before reading any VI:
1. Local text first: `VI_INDEX.md`, `*.lvproj`, `README.md`, directory tree. Never scan `builds/`, `data/`, `*.lvlibp`, or binary `.vi` files.
2. Offline / metadata MCP tools next:
   - `.ctl` → `lvai_describe_ctl`
   - `.lvclass` → `lvai_describe_class`
   - Connector Pane / I/O only → `lvai_vi_terminals`
   - House-rule check → `lvai_audit_files` (target modified VI only; never whole folders)
3. Full AIXML (`lvai_convert_vi_to_aixml`): max 1 VI at a time (hard max: 2 only for direct wire/type mismatch).
4. **No unsolicited screenshots:** Never call VI image/screenshot capture tools unless the user explicitly asks to inspect UI/front panel layout.

## 2. Dual-Engine Routing (`pylv_*` vs `lvai_*`)
- Always run `pylv_route` first before modifying any existing `.vi`.
- **Existing VIs** (calling project SubVIs, `.ctl`, or custom layout/icons): Use `pylv_*`. Never regenerate via `lvai_generate_vi` (rejects SubVI calls, discards layout/icons).
- **New standalone SubVIs**: Use `lvai_generate_vi` (prefer `backend: "pylabview"` if NI gRPC is unavailable). Never run `lvai_layout_diagram` after `lvai_generate_vi` (auto clean-up runs on write).

## 3. Pre-Flight Validation & Diagnostics
For every new AIXML VI, follow this exact sequence:
1. **Spec-before-AIXML:** Output a 3–5 line summary (Connector Pane I/O, types, core logic) and wait for user approval.
2. Draft complete AIXML in one shot (never 1 node per turn).
3. Run `lvai_check_aixml` (offline check: `uid_parent`, duplicate `uid`, Ring defaults).
4. Call `lvai_generate_vi` only after `lvai_check_aixml` passes.
5. Verify without blocking UI loops:
   - Run `lvai_exec_state` first (`0` = broken, returns error lines).
   - If broken and more detail is needed, open VI and run `lvai_error_list`.
   - When wiring TypeDef SubVIs, verify with `lvai_coercion_dots`.
   - Call `lvai_run_vi_and_read_values` only on deterministic, self-terminating SubVIs.

## 4. Architecture, Safety & Loop Breaker
- **Git-first guard:** Confirm target `.vi` is committed/backed up before mutating. Never edit `vi.lib` or vendor drivers.
- **Hybrid boundary:** Offload complex JSON/binary parsing, math, DB queries, and HTTP/gRPC to text code (Python Node / DLL / local service). Keep LabVIEW for DAQ/instrument I/O, timing, UI, and orchestration.
- **SubVI cap:** Keep new SubVIs under ~25–30 nodes; define shared clusters/enums as `.ctl` via `lvai_create_typedef`.
- **Hard retry cap:** Max 2 consecutive fix retries for the same validation or Broken Arrow error. If unresolved, STOP MCP calls and report in <= 5 lines: (1) VI path & engine, (2) exact error (`lvai_exec_state`/`lvai_error_list`), (3) root-cause hypothesis, (4) one manual check needed.
- **Zero-noise output:** Never paste raw AIXML, `pylabview` dumps, or full `lvai_audit_files` logs into chat.

## 5. Session Hygiene & Reporting
- Scope each task to 1 SubVI or 1 isolated defect.
- Update `VI_INDEX.md` (1 line/VI) whenever a VI is added or its Connector Pane changes.
- **Terse success reports:** On completion, report in <= 4 lines (target VI, engine used, `lvai_exec_state` result, and a 1-line reminder to run `/clear` or `/compact` before the next VI).