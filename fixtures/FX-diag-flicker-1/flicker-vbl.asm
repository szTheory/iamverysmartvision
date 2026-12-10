# id: flicker-vbl
# kind: cart
# profile: intv-2609-ntsc-family-p1
# window: 5000-50FF
# label: flicker-vbl, the interrupt-driven register-window strobe selector
# entry: 5000
# stack: 0340
; flicker-vbl (plan 63-01, FLK-02, D-111). Source of truth of the listing
; fixtures/FX-diag-flicker-1/flicker-vbl.listing.txt, which ivs_asm generates from this file; the
; listing is committed unedited and a suite test regenerates it and requires byte equality.
; Project-authored under the repository MIT licence and written from docs/video/diag-flicker-1-derivation.md
; only: no byte, glyph, tune or routine of another program, no EXEC call, no graphics ROM read, no
; text, no title-derived content. The only outside input is one read of the controller port $01FE in
; the initialization; its low byte selects the limb (FF steady, 7E skip, any other value steady).
;
; The witness: frame 0 writes GRAM card 0 row 0 ($3800 = $0080) and BACKTAB word 0 ($0200 = $0802,
; GRAM card 0, foreground 2, background 0), stores the selector and arms (EIS) after a counted wait
; that lands past the frame-0 interrupt level, so frame 0 is not displayed. From frame 1 on one
; interrupt routine per frame increments the frame counter $02F1 and writes $0020 inside the register
; window; skip mode omits the strobe on frame 2 only. One strobe arms one frame.
;
; Timing (derivation section (b); frame = 14,934 CPU cycles = 59,736 ticks): the routine starts about
; frame cycle 29 (entry 9 cycles plus the stub's JD 12 after the 9-cycle idle branch), and the steady
; strobe unit starts at cycle 15,017, stamped 15,023 (frame cycle 89), well below the register close at
; frame cycle 2,000 and ahead of the first bus window at frame cycle 3,791. The first EIS starts at
; cycle 7,666 (frame 0), after the level drops at frame cycle 3,791.

ENTRY     EQU   $5000          ; cartridge reset entry (boot stub contract 2)
ISRADR    EQU   $5004          ; cartridge interrupt entry (boot stub contract 2)
PORT0     EQU   $01FE          ; controller port 0, read once in the initialization
STROBE    EQU   $0020          ; display strobe, a write of any value
MODESEL   EQU   $0021          ; a write selects Foreground/Background mode
BACKTAB   EQU   $0200          ; first BACKTAB word (card cell row 0, column 0)
V_FRAME   EQU   $02F1          ; frame counter, one increment per routine
V_SEL     EQU   $02F2          ; selector word, the low byte of the port read
GRAM0     EQU   $3800          ; graphics RAM card 0, row 0
CARD_ROW0 EQU   $0080          ; bit 7 set: the leftmost card pixel is foreground
WORD_FG2  EQU   $0802          ; GRAM select, card 0, foreground 2, background 0
DELAY     EQU   500            ; re-arm wait, N iterations of 15 cycles

; Reset entry: skip the interrupt entry words. Words 5002 and 5003 are zero fill, never executed.
        ORG   ENTRY
        B     init

; The interrupt service routine (contract 2), entered with interrupts off and one return address on the
; stack. R0 holds the frame number, R1 the selector. The strobe is inside the register window; in skip
; mode the routine omits it on frame 2 only. The re-arm drops the return word and waits N iterations
; before EIS, so the EIS lands past this frame's level and before the next frame's.
        ORG   ISRADR
        MVI   V_SEL, R1
        MVI   V_FRAME, R0
        INCR  R0
        MVO   R0, V_FRAME
        CMPI  #$007E, R1
        BNZE  stb
        CMPI  #2, R0
        BZE   nostb
stb:    MVO   R0, STROBE
nostb:  DECR  R6
        J     wait

; Initialization (frame 0): choose Foreground/Background mode, write one GRAM card row and the BACKTAB
; word that references it, read the selector once, then join the arming wait. Frame 0 is not displayed.
init:   MVO   R0, MODESEL
        SDBD
        MVII  #GRAM0, R2
        MVII  #CARD_ROW0, R0
        MVO@  R0, R2
        SDBD
        MVII  #WORD_FG2, R0
        MVO   R0, BACKTAB
        MVI   PORT0, R1
        ANDI  #$00FF, R1
        MVO   R1, V_SEL
        B     wait

; The arming wait and the idle branch.
wait:   MVII  #DELAY, R1
dly:    DECR  R1
        BNZE  dly
arm:    EIS
idle:   B     idle
