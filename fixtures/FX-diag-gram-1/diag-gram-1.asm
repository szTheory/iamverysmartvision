# id: diag-gram-1
# kind: cart
# profile: intv-2609-ntsc-family-p1
# window: 5000-50FF
# label: diag-gram-1, the display-off graphics-RAM witness
# entry: 5000
# stack: 0340
; diag-gram-1 (plan 60-01, D60-01 to D60-05). Source of truth of the listing
; fixtures/FX-diag-gram-1/diag-gram-1.listing.txt, which ivs_asm generates from this file; the listing
; is committed unedited and a suite test regenerates it and requires byte equality. Project-authored
; under the repository MIT licence and written from docs/video/diag-gram-1-derivation.md only: no byte,
; glyph, tune or routine of another program, no EXEC call, no graphics ROM read, no text, no
; title-derived content.
;
; The witness: in frame 0, with the display latch clear (no $0020 strobe), delay past the modeled
; graphics-memory window and write GRAM card 26 row 0 ($38D0 = $0080). In frame 1 strobe $0020 inside
; the register window and write BACKTAB word 0 ($0200 = $08D1, GRAM card 26). After frame 1 ends write
; the marker $02F0 = $03C5, then HLT with a TSTR R0 follower so the halt is stable. Entered through the
; project boot stub contract 1 (reset at $1000, J $5000, interrupts off, R6 = $0340).
;
; Timing (derivation section (b); frame = 14,934 CPU cycles, frame 0 = ticks 0..59,735): the counted
; delay is MVII #N, R1; loop: DECR R1; BNZE loop, which takes 15 N + 6 cycles. The GRAM address is above
; the 10-bit direct-address field, so it is loaded with SDBD + MVII into R2 and stored with MVO@ (stamp
; offset 4 cycles). The out-of-window store is stamped at cycle 4,598 (tick 18,392, past the
; graphics-memory close at tick 15,120); the frame-1 strobe at cycle 15,438 (tick 61,752, inside the
; register window 59,736..67,735); the BACKTAB store at tick 61,852 (before the row-0 latch at tick
; 75,128); the marker at tick 119,764 (after frame 1 ends at tick 119,472).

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

; Frame 0: choose Foreground/Background mode, delay past the graphics-memory window with the display
; latch clear, then write one GRAM card row. Frame 1: strobe the display, reference the card. End: mark
; and halt.
init:   MVO   R0, MODESEL      ; the value is ignored; a write selects Foreground/Background
        MVII  #300, R1         ; 4,506 cycles: past the 3,780-cycle graphics-memory window
dly0:   DECR  R1
        BNZE  dly0
        SDBD
        MVII  #GRAM_26, R2     ; the GRAM address is above the 10-bit direct-address field
        MVII  #CARD_ROW0, R0
        MVO@  R0, R2           ; frame 0, out of the graphics-memory window, display off
        MVII  #721, R1         ; 10,821 cycles: to frame 1's register window
dly1:   DECR  R1
        BNZE  dly1
        MVO   R0, STROBE       ; frame 1: strobe inside the register window (display on)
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
