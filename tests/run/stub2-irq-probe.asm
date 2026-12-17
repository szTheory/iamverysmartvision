# id: stub2-irq-probe
# kind: cart
# profile: intv-2609-ntsc-family-p1
# window: 5000-5024
# label: build-time probe cartridge of the interrupt-release test, not a fixture
# entry: 5000
# stack: 0340
; Test data, not a fixture: no manifest, no committed listing, built in the build tree only (ivs_asm, then
; ivs_pack --ivsc) for run.stub2.irq-release (quick task: release the VBLANK interrupt request on acceptance,
; discrepancy C91). It proves nothing about any program or console. Nothing here comes from an owner image.
;
; Shape: the service routine strobes the display first, waits with interrupts off, turns them on again while the
; frame's request window (3,791 cycles) is still open, then does a long stretch with interrupts off. If the request
; is still up after it was accepted, the routine is entered a second time in the same frame: the second strobe is
; past the 2,000-cycle register window (refused), and the second long stretch covers the next frame's whole request
; window, so that frame runs no routine and is not displayed. Hand figures (uniform CPU cycles, bus windows not
; counted): entry 9 + JD 12, strobe MVO 11, counter MVI 10 + INCR 6 + MVO 11; WAIT1 = 160 passes of DECR 6 +
; BNZE 9 = 2,400; EIS therefore near cycle 2,470 (past 2,000, before 3,791). WAIT2 = 480 passes = 7,200.
STROBE  EQU   $0020            ; STIC display-enable strobe (any write)
COUNT   EQU   $02F1            ; entry counter word, RAM (zero after a power-on reset)

        ORG   $5000
        EIS                    ; interrupts on (the stub left them off)
spin:   B     spin             ; idle
        ORG   $5004
isr:    MVO   R0, STROBE       ; strobe first
        MVI   COUNT, R1
        INCR  R1
        MVO   R1, COUNT        ; one more entry
        MVII  #160, R1
wait1:  DECR  R1
        BNZE  wait1
        EIS                    ; on again inside the frame's request window
        NOP                    ; EIS is not interruptible: this opens the next boundary
        DIS
        MVII  #480, R1
wait2:  DECR  R1
        BNZE  wait2
        EIS
        PULR  R7               ; return
