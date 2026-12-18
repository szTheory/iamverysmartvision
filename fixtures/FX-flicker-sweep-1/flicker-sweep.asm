# id: flicker-sweep
# kind: cart
# profile: intv-2609-ntsc-family-p1
# window: 5000-50FF
# label: flicker-sweep, the frame-counted strobe-offset sweep
# entry: 5000
# stack: 0340
; flicker-sweep (plan 92-01, PRB-01, D60-04). Source of truth of the listing
; fixtures/FX-flicker-sweep-1/flicker-sweep.listing.txt, which ivs_asm generates from this file; the
; listing is committed unedited and a suite test regenerates it and requires byte equality.
; Project-authored under the repository MIT licence and written from docs/video/flicker-sweep-derivation.md
; only, which is committed before this file is assembled: no byte, glyph, tune or routine of another
; program, no EXEC call, no graphics ROM read, no text, no title-derived content, and no controller
; read or selector (the guest takes no input).
;
; The ordering rule: the derivation page is the oracle and is committed first; the source is written
; from it, not tuned against any probe row. The strobe offset is affine in the frame counter:
; offset(f) = 177 + (f - 1) * 111 frame cycles, so frames 1 to 17 stamp before the 2,000-cycle close
; and frame 18 after it (exactly one transition predicted).
;
; The witness: frame 0 writes GRAM card 0 row 0 ($3800 = $0080) and BACKTAB word 0 ($0200 = $0802),
; stores the mode selector and arms (EIS) after a counted wait that lands past the frame-0 interrupt
; level, so frame 0 is not displayed. From frame 1 on one interrupt routine per frame increments the
; frame counter $02F1, copies the new count into R2, executes one nested counted delay iteration per
; frame, then writes $0020 once and re-arms. One strobe arms one frame; the guest never halts.

ENTRY     EQU   $5000          ; cartridge reset entry (boot stub contract 2)
ISRADR    EQU   $5004          ; cartridge interrupt entry (boot stub contract 2)
STROBE    EQU   $0020          ; display strobe, a write of any value
MODESEL   EQU   $0021          ; a write selects Foreground/Background mode
BACKTAB   EQU   $0200          ; first BACKTAB word (card cell row 0, column 0)
V_FRAME   EQU   $02F1          ; frame counter, one increment per routine
GRAM0     EQU   $3800          ; graphics RAM card 0, row 0
CARD_ROW0 EQU   $0080          ; bit 7 set: the leftmost card pixel is foreground
WORD_FG2  EQU   $0802          ; GRAM select, card 0, foreground 2, background 0
INNER     EQU   6              ; inner pass count, 15 cycles per unit
DELAY     EQU   500            ; re-arm wait, N iterations of 15 cycles

; Reset entry: skip the interrupt entry words. Words 5002 and 5003 are zero fill, never executed.
        ORG   ENTRY
        B     init

; The interrupt service routine (contract 2), entered with interrupts off and one return address on the
; stack. R0 holds the frame number, R2 its copy as the outer count. The nested delay's outer count is
; the frame number, so the strobe offset grows by 111 cycles per frame: 177 + (f - 1) * 111. The
; re-arm drops the return word and waits N iterations before EIS, so the EIS lands past this frame's
; level and before the next frame's.
        ORG   ISRADR
        MVI   V_FRAME, R0
        INCR  R0
        MVO   R0, V_FRAME
        MOVR  R0, R2
outer:  MVII  #INNER, R1
inner:  DECR  R1
        BNZE  inner
        DECR  R2
        BNZE  outer
        MVO   R0, STROBE
        DECR  R6
        J     wait

; Initialization (frame 0): choose Foreground/Background mode, write one GRAM card row and the BACKTAB
; word that references it, then join the arming wait. No input is read. Frame 0 is not displayed.
init:   MVO   R0, MODESEL
        SDBD
        MVII  #GRAM0, R2
        MVII  #CARD_ROW0, R0
        MVO@  R0, R2
        SDBD
        MVII  #WORD_FG2, R0
        MVO   R0, BACKTAB
        B     wait

; The arming wait and the idle branch.
wait:   MVII  #DELAY, R1
dly:    DECR  R1
        BNZE  dly
arm:    EIS
idle:   B     idle
