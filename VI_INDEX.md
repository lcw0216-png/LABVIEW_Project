# VI Index (1 line per VI/CTL)
<!-- Keep each entry to 1 line. Update whenever a VI is added or its Connector Pane changes. -->

## Project Files
- `LV_Test.lvproj` — Main LabVIEW project file

## TypeDefs (.ctl)
| Path | Type | Description |
| :--- | :--- | :--- |
| `Controls/App_State.ctl` | Enum (TypeDef) | Main state machine states (Init, Run, Stop, Error) |
| `Controls/AI_Action.ctl` | Enum U16 (Strict TypeDef) | AI action commands (Init, Start, Read, Stop) |

## VIs
| Path | Role | Inputs (Connector Pane) | Outputs (Connector Pane) | Engine / Notes |
| :--- | :--- | :--- | :--- | :--- |
| `Main.vi` | Top-level UI & loop | — | — | `pylv_*` only (has SubVIs/UI) |
| `SubVIs/Scale_Signal.vi` | Linear scaling ($ax+b$) | `raw (DBL, req)`, `gain (DBL, =1.0)`, `offset (DBL, =0.0)` | `scaled (DBL)` | Standalone (`lvai_generate_vi`, pylabview), pane 4815, no error cluster |
| `SubVIs/Analog_Input.vi` | DAQmx AI FGV (Init/Start/Read/Stop, uninit SR holds Task) | `action (AI_Action.ctl, req)`, `physical channel (DAQmx PhysChan, ="Dev1/ai0")`, `sample rate (DBL, =1000.0)`, `samples per channel (I32, =100)`, `min val (DBL, =-10.0)`, `max val (DBL, =10.0)`, `error in (req)` | `data (1D DBL)`, `error out` | Standalone (`lvai_generate_vi`, pylabview), pane 4833, Read = 1Chan NSamp fixed, non-reentrant; error in → skip all but Stop (Clear always); no task → err 5000; Init clears old task; HW I/O — do not auto-run |