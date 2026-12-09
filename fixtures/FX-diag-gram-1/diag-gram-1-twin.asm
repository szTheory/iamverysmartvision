# id: diag-gram-1-twin
# kind: cart
# profile: intv-2609-ntsc-family-p1
# window: 5000-50FF
# label: diag-gram-1-twin, the display-on twin of the graphics-RAM witness
# entry: 5000
# stack: 0340
; diag-gram-1-twin (plan 60-01, D60-03). Source of truth of the listing
; fixtures/FX-diag-gram-1/diag-gram-1-twin.listing.txt, which ivs_asm generates from this file; the
; listing is committed unedited and a suite test regenerates it and requires byte equality.
; Project-authored under the repository MIT licence and written from docs/video/diag-gram-1-derivation.md
; only: no byte, glyph, tune or routine of another program, no EXEC call, no graphics ROM read, no
; text, no title-derived content.
;
; The display-on twin of diag-gram-1: identical EXCEPT it strobes $0020 immediately after the $0021
; Foreground/Background write and before the first delay, so the frame-0 out-of-window GRAM card write
; is made with the display enabled; it also keeps the frame-1 $0020 strobe so the frame that carries
; the BACKTAB reference is displayed. It is the control that isolates the defect to the display-off
; plus out-of-window condition: under the intended policy the out-of-window card write is still
; dropped, so the twin keeps card 26 absent and both probe pixels background before and after the fix.
; Entered through the project boot stub contract 1 (reset at $1000, J $5000, interrupts off, R6 = $0340).
;
; Timing (derivation section (b); the extra strobe shifts every later stamp by 11 CPU cycles, and the
; GRAM address is loaded with SDBD + MVII into R2 and stored with MVO@ at stamp offset 4 cycles): the
; out-of-window store is stamped at cycle 4,609 (tick 18,436, still past the graphics-memory close at
; tick 15,120); the frame-1 strobe at cycle 15,449 (tick 61,796, inside the register window
; 59,736..67,735); the BACKTAB store at tick 61,896; the marker at tick 119,808 (after frame 1 ends at
; tick 119,472). Frame 0 is displayed because of the early strobe.

ENTRY     EQU   $5000          ; cartridge reset entry (boot stub contract 1)
STROBE    EQU   $0020          ; display strobe, a write of any value
MODESEL   EQU   $0021          ; a write selects Foreground/Background mode
BACKTAB   EQU   $0200          ; first BACKTAB word (card cell row 0, column 0)
GRAM_26   EQU   $38D0          ; graphics RAM card 26, row 0 ($3800 + 26 * 8)
V_MARK    EQU   $02F0          ; init marker
CARD_ROW0 EQU   $0080          ; bit 7 set: the leftmost card pixel is foreground
WORD_BG   EQU   $08D1          ; GRAM select, card 26, foreground 1, background 0
MARKER    EQU   $03C5          ; the marker value, written after frame 1 ends

; Reset entry: skip the interrupt entry words. Words 5002 and 5003 are zero fill, never executed.
        ORG   ENTRY
        B     init

; Frame 0: choose Foreground/Background mode, enable the display, delay past the graphics-memory window,
; then write one GRAM card row with the display on. Frame 1: strobe and reference the card. End: mark
; and halt.
init:   MVO   R0, MODESEL      ; the value is ignored; a write selects Foreground/Background
        MVO   R0, STROBE       ; the twin: display enabled before the out-of-window write
        MVII  #300, R1         ; 4,506 cycles: past the 3,780-cycle graphics-memory window
dly0:   DECR  R1
        BNZE  dly0
        SDBD
        MVII  #GRAM_26, R2     ; the GRAM address is above the 10-bit direct-address field
        MVII  #CARD_ROW0, R0
        MVO@  R0, R2           ; frame 0, out of the graphics-memory window, display on
        MVII  #721, R1         ; 10,821 cycles: to frame 1's register window
dly1:   DECR  R1
        BNZE  dly1
        MVO   R0, STROBE       ; frame 1: strobe inside the register window
        SDBD
        MVII  #WORD_BG, R0
        MVO   R0, BACKTAB      ; BACKTAB word 0 references GRAM card 26
        MVII  #963, R1         ; 14,451 cycles: past the end of frame 1
dly2:   DECR  R1
        BNZE  dly2
        MVII  #MARKER, R0
        MVO   R0, V_MARK       ; the last store: liveness marker
        HLT                    ; stop latch; the next instruction still runs
        TSTR  R0               ; the follower: the CPU halts after it
