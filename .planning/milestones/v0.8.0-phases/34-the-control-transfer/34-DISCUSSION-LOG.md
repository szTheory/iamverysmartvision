# Phase 34 discussion log

## Decided autonomously

[auto] [CPU oracle] — Q: "What does the isolated jump prove?" → Selected: "Check the encoded RAM address and saved return." The primary manual and isolated step agree.

[auto] [Causal diagnosis] — Q: "What separates decode from setup?" → Selected: "Measure the graphics-ROM read and RAM write before observing the call." The two events are visible with existing reports.

[auto] [Synthetic witness] — Q: "How is transfer verified without operator images?" → Selected: "Use original synthetic RAM setup, plus a stand-in that misses the target." The runner-process inventory owns the case.

[auto] [Phase boundary] — Q: "Where does the upstream repair belong?" → Selected: "Use A18 for Phase 34 and give the graphics-memory repair to Phase 36." D-82 already establishes that route.
