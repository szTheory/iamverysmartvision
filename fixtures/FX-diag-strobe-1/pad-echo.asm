# id: pad-echo
# kind: cart
# profile: intv-2609-ntsc-family-p1
# window: 5000-50FF
# label: pad-echo, the controller port byte shown as eight cards
# entry: 5000
# stack: 0340
; pad-echo (plan 112-01, REF-01, REF-02). Source of truth of the listing
; fixtures/FX-diag-strobe-1/pad-echo.listing.txt, which ivs_asm generates from this file; the listing is
; committed unedited and a suite test regenerates it and requires byte equality.
; Project-authored under the repository MIT licence and written from docs/video/diag-strobe-1-derivation.md
; only, which is committed before this file is assembled: no byte, glyph, tune or routine of another
; program, no EXEC call, no graphics ROM read, no text and no title-derived content. The only outside
; input is one read of the controller port $01FE per frame.
;
; One interrupt routine per frame strobes the display first, writes the witness card at BACKTAB word 0,
; reads the port and writes eight words at BACKTAB row 1, columns 0 to 7: the card for a set bit of the
; low byte, zero for a clear bit, bit 0 in column 0.

ENTRY     EQU   $5000          ; cartridge reset entry (boot stub contract 2)
ISRADR    EQU   $5004          ; cartridge interrupt entry (boot stub contract 2)
STROBE    EQU   $0020          ; display strobe, a write of any value
MODESEL   EQU   $0021          ; a write selects Foreground/Background mode
BORDER    EQU   $002C          ; border colour register
PORT0     EQU   $01FE          ; controller port 0, read once per frame
BACKTAB   EQU   $0200          ; first BACKTAB word (card cell row 0, column 0)
ECHO      EQU   $0214          ; card cell row 1, column 0
CELLS     EQU   240            ; BACKTAB words
GRAM0     EQU   $3800          ; graphics RAM card 0, row 0
CARD_ROW0 EQU   $0080          ; bit 7 set: the leftmost card pixel is foreground
WORD_FG2  EQU   $0802          ; GRAM select, card 0, foreground 2, background 0
BITS      EQU   8              ; port bits shown
DELAY     EQU   500            ; arming wait, N iterations of 15 cycles

; Reset entry: skip the interrupt entry words. Words 5002 and 5003 are zero fill, never executed.
        ORG   ENTRY
        B     init

; The interrupt service routine (contract 2). The strobe comes first, inside every register window.
        ORG   ISRADR
        MVO   R0, STROBE
        MVII  #1, R0
        MVO   R0, BORDER
        MVO   R0, MODESEL
        SDBD
        MVII  #GRAM0, R4
        MVII  #CARD_ROW0, R0
        MVO@  R0, R4
        SDBD
        MVII  #WORD_FG2, R2
        MVO   R2, BACKTAB       ; witness card at plane (0,0)
        MVI   PORT0, R1
        ANDI  #$00FF, R1
        MVII  #ECHO, R4
        MVII  #BITS, R3
echo:   CLRR  R0
        SARC  R1                ; the next port bit into carry
        BNC   put
        MOVR  R2, R0
put:    MVO@  R0, R4
        DECR  R3
        BNZE  echo
        MVII  #DELAY, R1
rearm:  DECR  R1
        BNZE  rearm
        DECR  R6
        EIS
idle:   B     idle

; Initialization (frame 0): clear BACKTAB, wait past the frame-0 interrupt level and arm. No strobe is
; written, so frame 0 is not displayed.
init:   CLRR  R0
        MVII  #BACKTAB, R4
        MVII  #CELLS, R1
clr:    MVO@  R0, R4
        DECR  R1
        BNZE  clr
        MVII  #DELAY, R1
dly:    DECR  R1
        BNZE  dly
        EIS
        B     idle
