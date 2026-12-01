# VI Index (1 line per VI/CTL)
<!-- Keep each entry to 1 line. Update whenever a VI is added or its Connector Pane changes. -->

## TypeDefs (.ctl)
| Path | Type | Description |
| :--- | :--- | :--- |
| `Controls/AI_Action.ctl` | Enum U16 (Strict TypeDef) | AI action commands (Init, Start, Read, Stop) |

## VIs
| Path | Role | Inputs (Connector Pane) | Outputs (Connector Pane) | Engine / Notes |
| :--- | :--- | :--- | :--- | :--- |
| `SubVIs/Scale_Signal.vi` | Linear scaling ($ax+b$) | `raw (DBL, req)`, `gain (DBL, =1.0)`, `offset (DBL, =0.0)` | `scaled (DBL)` | Standalone (`lvai_generate_vi`, pylabview), pane 4815, no error cluster |
| `SubVIs/Analog_Input.vi` | DAQmx AI FGV (Init/Start/Read/Stop, uninit SR holds Task) | `action (AI_Action.ctl, req)`, `physical channel (DAQmx PhysChan, ="Dev1/ai0")`, `sample rate (DBL, =1000.0)`, `samples per channel (I32, =100)`, `min val (DBL, =-10.0)`, `max val (DBL, =10.0)`, `error in (req)` | `data (1D DBL)`, `error out` | Standalone (`lvai_generate_vi`, pylabview), pane 4833, Read = 1Chan NSamp fixed, non-reentrant; error in → skip all but Stop (Clear always); no task → err 5000; Init clears old task; HW I/O — do not auto-run |
## AI DAQ md test (128ch, 2x cDAQ-9178 + 16x NI 9203)
| Path | Type | Description |
| :--- | :--- | :--- |
| `AI DAQ md test/Controls/Main_State.ctl` | Enum U16 (TypeDef) | Main SM states (Init, Idle, Config, Start, Acquire, Log Toggle, Graph Popup, Stop, Exit, Error) |
| `AI DAQ md test/Controls/AI_Settings.ctl` | Cluster (TypeDef) | Sample Rate (DBL), Samples per Channel (I32), Chassis 1/2 (Str), Sync Terminal (Str), TDMS Folder (Path) |
| `AI DAQ md test/Controls/Ch_Config.ctl` | Cluster (TypeDef) | Name, Value, Alarm, High/Low Limit, Scale Min/Max (4-20 mA map), Save, Graph |
| `AI DAQ md test/SubVIs/DAQ_Create_Tasks.vi` | VI | In: `AI Settings (AI_Settings.ctl)`, `error in (req)` / Out: `Task 1 (Master)`, `Task 2 (Slave)`, `error out`. 2x64ch AI-Current +-20 mA, cont. clock, master exports SampleClock to /Ch1/PFI, slave clock from /Ch2/PFI; no Start. pane 4833, pylabview |
| `AI DAQ md test/Controls/DAQ_Cmd.ctl` | Enum U16 (Strict TypeDef) | DAQ_Read command (Start, Read, Stop) |
| `AI DAQ md test/SubVIs/DAQ_Read.vi` | VI | In: `command (DAQ_Cmd.ctl, req)`, `Task 1 (Master)`, `Task 2 (Slave)`, `samples per channel (I32, =100)`, `error in (req)` / Out: `Task 1 out`, `Task 2 out`, `data (mA) [128 x N] (2D DBL)`, `error out`. Start=slave then master; Read=2D NChan NSamp x2, concat rows, x1000; Stop=stop+clear both. pane 4833, pylabview |
| `AI DAQ md test/SubVIs/Scale_mA_to_EU.vi` | VI | In: `data (mA) [128 x N] (2D DBL, req)`, `Ch Config [128] (1D Ch_Config cluster, req)`, `error in (req)` / Out: `data (EU) [128 x N]`, `latest (EU) [128]`, `error out`. EU=Min+(mA-4)/16*(Max-Min) per row; latest=last sample; error pass-through. pane 4833, pylabview, run-tested |
| `AI DAQ md test/SubVIs/Limit_Check.vi` | VI | In: `latest (EU) [128] (1D DBL, req)`, `Ch Config [128] (req)`, `blink phase (Bool, =T)`, `error in (req)` / Out: `Ch Config out [128]`, `out of range [128] (1D Bool)`, `error out`. OOR = V>High OR V<Low; Value written; Alarm = OOR AND blink. pane 4833, pylabview, run-tested |
| `AI DAQ md test/SubVIs/Select_Channels.vi` | VI | In: `data (EU) [128 x N] (req)`, `Ch Config [128] (req)`, `use Save flag (T) / Graph flag (F) (Bool, =F)`, `error in (req)` / Out: `selected data [M x N]`, `selected names [M]`, `error out`. Conditional index tunnels; error pass-through. pane 4833, pylabview, run-tested |
| `AI DAQ md test/Controls/Log_Cmd.ctl` | Enum U16 (Strict TypeDef) | TDMS_Logger command (Open, Write, Close) |
| `AI DAQ md test/SubVIs/TDMS_Logger.vi` | VI (FGV, non-reentrant) | In: `command (Log_Cmd.ctl, req)`, `folder (Path)`, `sample rate (S/s) (DBL)`, `selected data [M x N]`, `selected names [M]`, `error in (req)` / Out: `error out`. TDMS ref in uninit SR. Open=create/replace folder\AI_yyyymmdd_HHMMSS.tdms + SampleRate prop; Write=group AI, rows=channels; Close. pane 4833, **gRPC** (pylabview cannot compose TDMS refnum); icon not set |
| `AI DAQ md test/SubVIs/Settings_Dialog.vi` | VI (modal dialog) | In: `AI Settings (AI_Settings.ctl, req)`, `error in (req)` / Out: `settings out (AI_Settings.ctl)`, `cancelled (Bool)`, `error out`. Opens own FP; OK=coerce rate 1..10000, samples>=10; Cancel/close box=cancelled T (settings out empty, caller keeps old). pane 4833, pylabview events |
| `AI DAQ md test/SubVIs/Graph_Popup.vi` | VI (non-modal popup) | In: `sample rate (S/s) (DBL, =1000)`, `error in (req)` / Out: `error out`. Obtains named notifier `AI_Graph` {names [], data 2D}; Timeout 200 ms -> Wait(0) -> Waveform Graph (rows=plots, plot names, X mult=1/rate); Close / close box ends; Release (no destroy). pane 4833, pylabview events. Close-button stop NOT verified by run |
| `AI DAQ md test/AI_DAQ_128ch.lvproj` | Project | Controls + SubVIs folders (hand-written, opened OK in LV2026) |
| `AI DAQ md test/SubVIs/Acquire_Step.vi` | VI | In: `Task 1 (Master) (req)`, `Task 2 (Slave) (req)`, `AI Settings (AI_Settings.ctl)`, `Ch Config [128] (req)`, `error in (req)`, `blink phase`, `logging`, `log selection [128]`, `graph notifier (Notifier ref)` / Out: `Ch Config out [128]`, `graph data [M x N]`, `graph names [M]`, `error out`. DAQ_Read->Scale->Limit->Select(Graph)->Send Notification; if logging Select(Save of snapshot)->TDMS_Logger Write. pane 4833, pylabview. coercion dots clean (TDMS command const fixed by hand) |
| `AI DAQ md test/Main.vi` | Top-level UI + SM | No pane. UI loop: Event Structure (Settings/Start/Stop/Save Data/Graph/Exit/Panel Close?) -> enqueue Main_State (queue AI_Main_States). SM loop: Dequeue, error forces Error; SR T1,T2,SET,RUN,LOG,BLINK,LOGSEL,ERR; Acquire re-enqueues; Channels 16x8 via Property Node Value; Graph_Popup via Run VI (no wait); notifier AI_Graph. pylabview events. TODO: 4 enum consts in nested cases still plain (coercion dots); BD 4272x888 over budget; FP layout/style manual |

## AI_DAQ_md_test_Ver2 (128ch, 2x cDAQ-9178 + 16x NI 9203, company folder layout v0.6.1)
<!-- All VIs: pane 4833, error in (11) / error out (15), error-in bypass, icon + English VI description. Generated with pylabview except TDMS_Logger (gRPC). -->
| Path | Type | Description |
| :--- | :--- | :--- |
| `AI_DAQ_md_test_Ver2/AI_DAQ_128ch_Ver2.lvproj` | Project | VIs/{Controls,Instruments,Sub_VIs,Test_VIs} + Main.vi; TDMS default folder `Logs/Data` (git-ignored) |
| `VIs/Controls/(Ctrl)Main_State.ctl` | Enum U16 (TypeDef) | Init, Idle, Config, Config Update, Start, Acquire, Log Toggle, Graph Popup, Stop, Exit, Error |
| `VIs/Controls/(Ctrl)AI_Settings.ctl` | Cluster (TypeDef) | Sample Rate (S/s), Samples per Channel, Chassis 1/2, Sync Terminal, TDMS Folder |
| `VIs/Controls/(Ctrl)Ch_Config.ctl` | Cluster (TypeDef) | Name, Value, Alarm, High/Low Limit, Scale Min/Max, Save, Graph |
| `VIs/Controls/(Ctrl)DAQ_Cmd.ctl` | Enum U16 (Strict) | Start, Read, Stop |
| `VIs/Controls/(Ctrl)Log_Cmd.ctl` | Enum U16 (Strict) | Open, Write, Close |
| `VIs/Instruments/(Instr)DAQ_Create_Tasks.vi` | VI | In: AI Settings (ctl, req) / Out: Task 1 (Master), Task 2 (Slave). 2x64ch AI current +-20 mA, cont. clock, master exports /Ch1/PFI, slave clock /Ch2/PFI; no Start. Sim-device run OK |
| `VIs/Instruments/(Instr)DAQ_Read.vi` | VI | In: command (DAQ_Cmd), sample rate (1), Task 1/2, samples per channel / Out: Task 1/2 out, data (mA) [128 x N]. Start slave->master; Read timeout = N/rate+1 s; Stop always clears both |
| `VIs/Instruments/(Instr)TDMS_Logger.vi` | VI (FGV, gRPC) | In: command (Log_Cmd), selected names (1), folder, sample rate, selected data / Out: file path. Open creates folder + AI_yyyymmdd_HHMMSS.tdms + SampleRate; Close always runs; auto error handling off |
| `VIs/Sub_VIs/(SubVI)Scale_mA_to_EU.vi` | VI | In: data (mA) [128 x N], Ch Config [128] / Out: data (EU), latest (EU) [128]. EU = Min+(mA-4)/16*(Max-Min). Run-tested |
| `VIs/Sub_VIs/(SubVI)Limit_Check.vi` | VI | In: latest (EU), Ch Config, blink phase / Out: Ch Config out (Value, Alarm), out of range [128]. Run-tested |
| `VIs/Sub_VIs/(SubVI)Select_Channels.vi` | VI | In: data (EU), Ch Config, use Save (T) / Graph (F) / Out: selected data [M x N], selected names [M]. Run-tested |
| `VIs/Sub_VIs/(SubVI)Acquire_Step.vi` | VI | In: Task 1 (0), blink (1), logging (2), log selection (3), Task 2 (5), AI Settings (7), Ch Config (9), graph notifier (13) / Out: Ch Config out (4), graph data (6), graph names (8). Read->Scale->Limit->Select->Notify, log in parallel |
| `VIs/Sub_VIs/(SubVI)Settings_Dialog.vi` | VI (modal, events) | In: AI Settings (0) / Out: settings out (4), cancelled (6). OK coerces rate 1..10000, samples >= 10. Signal-tested |
| `VIs/Sub_VIs/(SubVI)Graph_Popup.vi` | VI (non-modal, events) | In: sample rate (0). Notifier AI_Graph, 200 ms redraw; ends on Close/close box/notifier destroyed |
| `VIs/Sub_VIs/(SubVI)Launch_Graph_Popup.vi` | VI | In: sample rate (0). Run VI if idle, else FP.Open Activate (no 2nd instance). Lifecycle-tested |
| `VIs/Sub_VIs/(SubVI)Shutdown_Cleanup.vi` | VI | In: Task 1 (0), Task 2 (1), graph notifier (2), running (5), logging (7), release graph notifier (9) / Out: running out (4), logging out (6). Always runs; merges errors |
| `VIs/Sub_VIs/(SubVI)Default_Settings.vi` | VI | Out: settings out (4) with TDMS Folder = project\Logs\Data. Run-tested |
| `VIs/Test_VIs/(TestVI)TDMS_Logger.vi` | Test VI | Open->Write x2->Close in one run; error-in case. PASS |
| `VIs/Test_VIs/(TestVI)Acquire_Chain.vi` | Test VI | Sim devices cDAQ1/cDAQ2: create->start->open->3x Acquire_Step->cleanup; 128 ch x 300 samples in TDMS. PASS |
| `VIs/Test_VIs/(TestVI)Graph_Popup_Lifecycle.vi` | Test VI | Launch, relaunch (no error), state 2 while running, 1 after notifier destroy. PASS |
| `VIs/Main.vi` | Top-level UI + SM | No pane. UI loop: Event Structure (6 buttons, Panel Close?, Channels Value Change -> AI_Cfg + Config Update at front, 250 ms timeout). SM loop: Dequeue 100 ms (timeout = Idle), 11 states, blink = tick mod 500 < 250. Exit: cleanup, destroy notifiers, release queue. 1562x940 px, coercion-dot clean. NOT run (infinite loop rule) |
