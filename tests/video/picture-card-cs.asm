# id: picture-card-cs
# kind: cart
# profile: intv-2609-ntsc-family-p1
# window: 5000-50FF
# label: the same two sprites in Color Stack mode for the libretro picture judge, not a fixture
# entry: 5000
# stack: 0340
; Test data, not a fixture (plan 88-01, PIC-03): project-authored under the repository MIT licence, no
; manifest, no listing is committed, and the image is built at test time (ivs_asm, then ivs_pack --ivsc). It is
; not an original diagnostic and proves nothing about any program or about hardware behaviour.
;
; Color Stack mode (a read of 0021), all four stack colours 0, border colour 0, the card layer cleared, and two sprites:
; MOB0 takes graphics ROM card 74, colour 2, plane x 40; MOB1 takes graphics RAM with card field 70, colour 5,
; plane x 80; both at row 40. GRAM card 6 holds 00F0 in its eight words.
BACKTAB EQU   $0200
GRAM0   EQU   $3800
GRAM6   EQU   $3830
STROBE  EQU   $0020            ; display strobe
MODE    EQU   $0021            ; a write selects Foreground/Background, a read Color Stack
BORDER  EQU   $002C            ; border colour
MOB0X   EQU   $0000
MOB1X   EQU   $0001
MOB0Y   EQU   $0008
MOB1Y   EQU   $0009
MOB0A   EQU   $0010
MOB1A   EQU   $0011

        ORG   $5000
        B     init

        ORG   $5004            ; interrupt entry
        MVO   R0, STROBE
        MVI   MODE, R0
        CLRR  R0
        MVO   R0, BORDER
        MVO   R0, $0028
        MVO   R0, $0029
        MVO   R0, $002A
        MVO   R0, $002B
        SDBD
        MVII  #$0230, R0
        MVO   R0, MOB0X
        SDBD
        MVII  #$0130, R0
        MVO   R0, MOB0Y
        SDBD
        MVII  #$0252, R0
        MVO   R0, MOB0A
        SDBD
        MVII  #$0258, R0
        MVO   R0, MOB1X
        SDBD
        MVII  #$0130, R0
        MVO   R0, MOB1Y
        SDBD
        MVII  #$0A35, R0
        MVO   R0, MOB1A
        DECR  R6               ; drop the saved return address
        J     wait

init:   MVI   MODE, R0
        CLRR  R0
        SDBD
        MVII  #GRAM0, R4
        MVII  #8, R1
card:   MVO@  R0, R4
        DECR  R1
        BNZE  card
        SDBD
        MVII  #GRAM6, R4
        MVII  #8, R1
        SDBD
        MVII  #$00F0, R0
half:   MVO@  R0, R4
        DECR  R1
        BNZE  half
        MVII  #BACKTAB, R4
        MVII  #240, R1
        SDBD
        MVII  #$0800, R0       ; GRAM card 0, colour 0 behind
fill:   MVO@  R0, R4
        DECR  R1
        BNZE  fill
        B     wait

wait:   MVII  #500, R1
dly:    DECR  R1
        BNZE  dly
        EIS
idle:   B     idle
