---
phase: "36"
slug: the-boot-contract
status: verified
threats_open: 0
asvs_level: 1
created: 2026-12-02
---

# Phase 36 security verification

| Threat | Disposition | Evidence |
|---|---|---|
| A blank-display access crosses a device boundary | Closed | The bus checks the read class, current latch and closed graphics-memory gate after STIC catch-up. The memory system checks the generated read-view region and loaded GROM before applying the existing read mask. The public test exercises both latch states, and the existing checks cover closed register and GRAM access. |
| An earlier profile save mutates the destination on refusal | Closed | The corrected release build returned IVS_E_STATE_MISMATCH with IVS_REASON_SNAP_PROFILE_PARAMS when given the original build's live synthetic save. The destination's snapshots matched byte for byte across the refusal. |
| Operator content enters the patch or gate | Closed | The operator tool used the locally wrapped cartridge. Only the first-latch scalar is retained from the run. The test and state inputs are project-authored. |
| Toolchain growth | Closed | The existing C toolchain, profile generator and static library were reused. |

The historical broader access experiment is test-only. The supported
profile has one generated GROM policy and the existing state identity
check enforces it at restore.
