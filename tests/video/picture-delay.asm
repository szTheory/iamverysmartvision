# id: picture-delay
# kind: cart
# profile: intv-2609-ntsc-family-p1
# window: 5000-50FF
# label: one delayed frame for the libretro picture judge, not a fixture
# entry: 5000
# stack: 0340
; Test data, not a fixture (plan 88-01, PIC-02): project-authored under the repository MIT licence, no
; manifest, no listing is committed, and the image is built at test time (ivs_asm, then ivs_pack --ivsc). It is
; not an original diagnostic and proves nothing about any program or about hardware behaviour.
;
; Foreground/Background mode, GRAM card 0 cleared and shown by every BACKTAB word with background 1, border
; colour 2, horizontal delay HDLY and vertical delay VDLY, no border extension.
BACKTAB EQU   $0200
GRAM0   EQU   $3800
STROBE  EQU   $0020            ; display strobe
MODE    EQU   $0021            ; a write selects Foreground/Background
BORDER  EQU   $002C            ; border colour
HDELAY  EQU   $0030
VDELAY  EQU   $0031
EXTEND  EQU   $0032
HDLY    EQU   3
VDLY    EQU   2

        ORG   $5000
        B     init

        ORG   $5004            ; interrupt entry
        MVO   R0, STROBE
        MVO   R0, MODE
        MVII  #2, R0
        MVO   R0, BORDER
        MVII  #HDLY, R0
        MVO   R0, HDELAY
        MVII  #VDLY, R0
        MVO   R0, VDELAY
        CLRR  R0
        MVO   R0, EXTEND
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
        SDBD
        MVII  #$0A00, R0       ; GRAM card 0, background 1
fill:   MVO@  R0, R4
        DECR  R1
        BNZE  fill
        B     wait

wait:   MVII  #500, R1
dly:    DECR  R1
        BNZE  dly
        EIS
idle:   B     idle
