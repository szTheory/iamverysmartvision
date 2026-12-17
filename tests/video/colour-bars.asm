# id: colour-bars
# kind: cart
# profile: intv-2609-ntsc-family-p1
# window: 5000-50FF
# label: sixteen background colour cells for the libretro colour judge, not a fixture
# entry: 5000
# stack: 0340
; Test data, not a fixture (plan 87-01, PIC-01): project-authored under the repository MIT licence, no manifest,
; no listing is committed, and the image is built at test time (ivs_asm, then ivs_pack --ivsc). It is not an
; original diagnostic and proves nothing about any program or about hardware colour.
;
; Foreground/Background mode, GRAM card 0 cleared, and sixteen BACKTAB words in row 0 that show GRAM card 0
; with background 0 to 15 in order. Every pixel of cell n is therefore background colour n, and every other
; cell of the cleared BACKTAB shows background 0.
BACKTAB EQU   $0200
GRAM0   EQU   $3800
STROBE  EQU   $0020            ; display strobe
MODE    EQU   $0021            ; a write selects Foreground/Background
BORDER  EQU   $002C            ; border colour

        ORG   $5000
        B     init

        ORG   $5004            ; interrupt entry
        MVO   R0, STROBE
        MVO   R0, MODE
        CLRR  R0
        MVO   R0, BORDER
        DECR  R6               ; drop the saved return address
        J     wait

init:   MVO   R0, MODE
        CLRR  R0
        SDBD
        MVII  #GRAM0, R4
        MVII  #8, R1
card:   MVO@  R0, R4
        DECR  R1
        BNZE  card
        MVII  #BACKTAB, R4
        MVII  #240, R1
clear:  MVO@  R0, R4
        DECR  R1
        BNZE  clear
        MVII  #BACKTAB, R4
        SDBD
        MVII  #$0800, R0       ; background 0
        MVO@  R0, R4
        SDBD
        MVII  #$0A00, R0       ; background 1
        MVO@  R0, R4
        SDBD
        MVII  #$0C00, R0       ; background 2
        MVO@  R0, R4
        SDBD
        MVII  #$0E00, R0       ; background 3
        MVO@  R0, R4
        SDBD
        MVII  #$2800, R0       ; background 4
        MVO@  R0, R4
        SDBD
        MVII  #$2A00, R0       ; background 5
        MVO@  R0, R4
        SDBD
        MVII  #$2C00, R0       ; background 6
        MVO@  R0, R4
        SDBD
        MVII  #$2E00, R0       ; background 7
        MVO@  R0, R4
        SDBD
        MVII  #$1800, R0       ; background 8
        MVO@  R0, R4
        SDBD
        MVII  #$1A00, R0       ; background 9
        MVO@  R0, R4
        SDBD
        MVII  #$1C00, R0       ; background 10
        MVO@  R0, R4
        SDBD
        MVII  #$1E00, R0       ; background 11
        MVO@  R0, R4
        SDBD
        MVII  #$3800, R0       ; background 12
        MVO@  R0, R4
        SDBD
        MVII  #$3A00, R0       ; background 13
        MVO@  R0, R4
        SDBD
        MVII  #$3C00, R0       ; background 14
        MVO@  R0, R4
        SDBD
        MVII  #$3E00, R0       ; background 15
        MVO@  R0, R4
        B     wait

wait:   MVII  #500, R1
dly:    DECR  R1
        BNZE  dly
        EIS
idle:   B     idle
