---
phase: 36
slug: the-boot-contract
status: validated
nyquist_compliant: true
wave_0_complete: true
---

# Phase 36 validation

| Criterion | Check |
|---|---|
| Red-first | Closed-window GROM guest with display off copies the wrong word before the fix, then passes |
| Narrow correction | Same guest with display active remains blocked. Existing GRAM and register gate cases pass. Peek stays pure. |
| Save-state compatibility | Old build restores and saves its own synthetic state byte-identically. New build refuses that state by name without mutation and round-trips its own state. |
| Boot contract | Private owner route reports the first live display latch as `stic.regs20-display=1`. |
| W32 | Phase 35 baseline and final native and Ubuntu gates retain the fixed counts |
