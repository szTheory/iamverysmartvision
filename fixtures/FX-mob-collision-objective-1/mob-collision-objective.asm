# id: ivs-mob-collision-objective-1
# kind: cart
# profile: intv-2609-ntsc-family-p1
# window: 5000-53FF
# entry: 5000
# stack: 0340
# label: ivs-mob-collision-objective-1, a two-object input-to-score witness
; Project-authored CP-1610 cartridge for boot-stub-2 and zero-GROM.
; Its two geometric GRAM objects are separate from the flat color-1 card field.
; V_INPUT records the scheduled response; V_MOVE independently selects MOB1's X.
; The selected profile's MOB-X read mask is zero, so V_MOB1_X records the low
; byte of the exact X word written. Raw frame pixels independently prove motion.
; C0 is copied before it is cleared, and only the latched collision can score.

ENTRY         EQU   $5000
ISR           EQU   $5004
PORT0         EQU   $01FE
STROBE        EQU   $0020
MODESEL       EQU   $0021
COLL0         EQU   $0018
BACKTAB       EQU   $0200
MOB0_X        EQU   $0000
MOB1_X        EQU   $0001
MOB0_Y        EQU   $0008
MOB1_Y        EQU   $0009
MOB0_A        EQU   $0010
MOB1_A        EQU   $0011
GRAM0         EQU   $3800
V_START       EQU   $02F0
V_FRAME       EQU   $02F1
V_INPUT       EQU   $02F2
V_MOB1_X      EQU   $02F3
V_COLLISION   EQU   $02F4
V_SCORE       EQU   $02F5
V_MOVE        EQU   $02F6
V_SCRATCH     EQU   $02F7
MARKER        EQU   $03C5
WAIT_COUNT    EQU   300

; Contract 2 enters at 5000 and vectors interrupts to 5004.
        ORG   ENTRY
        B     init

; Each display service observes and clears the preceding frame's C0 first.
        ORG   ISR
display_strobe: MVO   R0, STROBE
        MVO   R0, MODESEL
        MVI   V_FRAME, R0
        INCR  R0
        MVO   R0, V_FRAME

        MVI   COLL0, R0
        ANDI  #$0002, R0
        MVO   R0, V_COLLISION
        TSTR  R0
        BZE   clear_collision
collision_to_score: B score_transition
score_transition:
        MVI   V_SCORE, R2
        TSTR  R2
        BNZE  clear_collision
        MVII  #1, R2
        MVO   R2, V_SCORE
clear_collision:
        CLRR  R0
        MVO   R0, COLL0

; KEY_3 grounds the two masked low-byte lines. Record its response separately
; from the movement selector so a response-only suppression keeps motion live.
        MVI   PORT0, R0
        ANDI  #$00FF, R0
        MOVR  R0, R1
        ANDI  #$0021, R1
        TSTR  R1
        BNZE  input_saved
        MVII  #1, R2
store_input_response: MVO   R2, V_INPUT
        MVII  #1, R2
        MVO   R2, V_MOVE
input_saved:

; MOB0 covers only the left side of MOB1's moved position. At old X=60 it
; cannot collide; at X=44 the two patterns overlap while plane pixel X=42
; remains owned by MOB1. The visible bit and act bit are distinct in the X word.
        MVI   V_MOVE, R2
        TSTR  R2
        BNZE  render_mob1_move
        SDBD
        MVII  #$033C, R0
        B     mob1_x_ready
render_mob1_move: SDBD
        MVII  #$032C, R0
mob1_x_ready:
        MVO   R0, MOB1_X
        ANDI  #$00FF, R0
        MVO   R0, V_MOB1_X

        SDBD
        MVII  #$0328, R0
        MVO   R0, MOB0_X
        MVII  #48, R0
        MVO   R0, MOB0_Y
        MVO   R0, MOB1_Y
        SDBD
        MVII  #$0804, R0
        MVO   R0, MOB0_A
        SDBD
        MVII  #$080D, R0
        MVO   R0, MOB1_A

; Drop the saved return address and wait for the next frame service.
        DECR  R6
        J     wait

wait:   MVII  #WAIT_COUNT, R1
wait_loop:
        DECR  R1
        BNZE  wait_loop
        EIS
idle:   B     idle

; Build two original 8x8 GRAM shapes and a flat foreground/background field.
init:
        SDBD
        MVII  #GRAM0, R5
        SDBD
        MVII  #MOB_PATTERN_ROWS, R4
        MVII  #16, R2
pattern_loop:
        MVI@  R4, R0
        MVO@  R0, R5
        DECR  R2
        BNZE  pattern_loop

        SDBD
        MVII  #BACKTAB, R4
        SDBD
        MVII  #$0200, R0
        MVII  #240, R2
backtab_loop:
        MVO@  R0, R4
        DECR  R2
        BNZE  backtab_loop

        CLRR  R0
        MVO   R0, V_FRAME
        MVO   R0, V_INPUT
        MVO   R0, V_COLLISION
        MVO   R0, V_SCORE
        MVO   R0, V_MOVE
        MVO   R0, V_SCRATCH
        MVII  #60, R0
        MVO   R0, V_MOB1_X
        SDBD
        MVII  #$0328, R0
        MVO   R0, MOB0_X
        SDBD
        MVII  #$033C, R0
        MVO   R0, MOB1_X
        MVII  #48, R0
        MVO   R0, MOB0_Y
        MVO   R0, MOB1_Y
        SDBD
        MVII  #$0804, R0
        MVO   R0, MOB0_A
        SDBD
        MVII  #$080D, R0
        MVO   R0, MOB1_A
        SDBD
        MVII  #MARKER, R0
        MVO   R0, V_START
        B     wait

; MOB0 row FC reaches two columns into the later MOB1 position. MOB1 is solid.
MOB_PATTERN_ROWS:
        DECLE $00FC,$00FC,$00FC,$00FC,$00FC,$00FC,$00FC,$00FC
        DECLE $00FF,$00FF,$00FF,$00FF,$00FF,$00FF,$00FF,$00FF
