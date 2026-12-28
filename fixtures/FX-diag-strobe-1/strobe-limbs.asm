# id: strobe-limbs
# kind: cart
# profile: intv-2609-ntsc-family-p1
# window: 5000-50FF
# label: strobe-limbs, the interrupt-relative swept display strobe
# entry: 5000
# stack: 0340
; strobe-limbs (plan 112-01, REF-01, REF-02). Source of truth of the listing
; fixtures/FX-diag-strobe-1/strobe-limbs.listing.txt, which ivs_asm generates from this file; the
; listing is committed unedited and a suite test regenerates it and requires byte equality.
; Project-authored under the repository MIT licence and written from docs/video/diag-strobe-1-derivation.md
; only, which is committed before this file is assembled: no byte, glyph, tune or routine of another
; program, no EXEC call, no graphics ROM read, no text, no title-derived content, and no controller
; read (the guest takes no input).
;
; One interrupt routine per frame writes the display strobe $0020 at an offset chosen by the limb,
; counted from the routine's first instruction: about 1,000, 2,500, 3,300, 5,000 and 10,000 cycles for
; limbs 0 to 4. A limb lasts 8 frames, so the period is 40 frames. Frame 0 arms after the frame-0
; interrupt level and is not displayed. The card of a frame sits at BACKTAB row 0, column = limb.

ENTRY     EQU   $5000          ; cartridge reset entry (boot stub contract 2)
ISRADR    EQU   $5004          ; cartridge interrupt entry (boot stub contract 2)
STROBE    EQU   $0020          ; display strobe, a write of any value
MODESEL   EQU   $0021          ; a write selects Foreground/Background mode
BORDER    EQU   $002C          ; border colour register
BACKTAB   EQU   $0200          ; first BACKTAB word (card cell row 0, column 0)
CELLS     EQU   240            ; BACKTAB words
V_FRAME   EQU   $02F0          ; frame counter, one increment per routine
V_LIMB    EQU   $02F1          ; limb of the next frame, 0 to 4
V_BLOCK   EQU   $02F2          ; frames already spent in this limb, 0 to 7
V_PREV    EQU   $02F3          ; BACKTAB column written by the previous frame
GRAM0     EQU   $3800          ; graphics RAM card 0, row 0
CARD_ROW0 EQU   $0080          ; bit 7 set: the leftmost card pixel is foreground
WORD_FG2  EQU   $0802          ; GRAM select, card 0, foreground 2, background 0
BLOCK     EQU   8              ; frames per limb
LIMBS     EQU   5              ; limbs
DELAY     EQU   500            ; arming wait, N iterations of 15 cycles

; Reset entry: skip the interrupt entry words. Words 5002 and 5003 are zero fill, never executed.
        ORG   ENTRY
        B     init

; The interrupt service routine (contract 2), entered with interrupts off and one return address on the
; stack. R1 holds the limb of this frame. Every instruction up to the strobe has a fixed cost and none
; branches on the limb, so the stamp is 184 + 15 * tpre[limb] cycles from the first instruction.
        ORG   ISRADR
        MVI   V_LIMB, R1
        MVII  #1, R0
        MVO   R0, BORDER
        MVO   R0, MODESEL
        SDBD
        MVII  #GRAM0, R4
        MVII  #CARD_ROW0, R0
        MVO@  R0, R4
        MVI   V_PREV, R4
        ADDI  #BACKTAB, R4
        CLRR  R0
        MVO@  R0, R4            ; clear the previous card word
        MVO   R1, V_PREV
        MOVR  R1, R4
        ADDI  #BACKTAB, R4
        SDBD
        MVII  #WORD_FG2, R0
        MVO@  R0, R4            ; card word at row 0, column = limb
        SDBD
        MVII  #tpre, R4
        ADDR  R1, R4
        MVI@  R4, R2
dpre:   DECR  R2
        BNZE  dpre
        MVO   R0, STROBE        ; the swept strobe
        SDBD
        MVII  #tpost, R4
        ADDR  R1, R4
        MVI@  R4, R2
dpost:  DECR  R2
        BNZE  dpost
; Counters for the next frame, after the strobe so no path difference moves a stamp.
        MVI   V_BLOCK, R0
        INCR  R0
        CMPI  #BLOCK, R0
        BNZE  keep
        CLRR  R0
        INCR  R1
        CMPI  #LIMBS, R1
        BNZE  setl
        CLRR  R1
setl:   MVO   R1, V_LIMB
keep:   MVO   R0, V_BLOCK
        MVI   V_FRAME, R0
        INCR  R0
        MVO   R0, V_FRAME
        DECR  R6
        EIS
idle:   B     idle

; Initialization (frame 0): zero the variables, clear BACKTAB, wait past the frame-0 interrupt level and
; arm. No strobe is written, so frame 0 is not displayed.
init:   CLRR  R0
        MVO   R0, V_FRAME
        MVO   R0, V_LIMB
        MVO   R0, V_BLOCK
        MVO   R0, V_PREV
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

; Delay counts per limb, from the derivation page sections (d) and (e).
tpre:   DECLE 54, 154, 208, 321, 654
tpost:  DECLE 624, 593, 539, 426, 93
