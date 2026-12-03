# id: ivs-beacon-catch-1
# kind: cart
# profile: intv-2609-ntsc-family-p1
# window: 5000-53FF
# entry: 5000
# stack: 0340
# label: ivs-beacon-catch-1, Beacon Catch, a two-lane one-catch objective
; Project-authored assembly for the boot-stub-2 and zero-GROM runner contract.
; Card rows below are original geometric glyphs and markers, not copied artwork.
; V_START is written last during init; V_PROGRESS advances once per frame service.
; The observable input byte is the low byte read from port 0 at $01FE.

ENTRY       EQU   $5000
ISR         EQU   $5004
PORT0       EQU   $01FE
STROBE      EQU   $0020
MODESEL     EQU   $0021
PSG_MIX     EQU   $01F8
PSG_FINE_C  EQU   $01F2
PSG_COARSE_A EQU  $01F4
PSG_COARSE_B EQU  $01F5
PSG_COARSE_C EQU  $01F6
PSG_AMP_A   EQU   $01FB
PSG_AMP_B   EQU   $01FC
PSG_AMP_C   EQU   $01FD
GRAM1       EQU   $3808
TITLE_CELL  EQU   $0218          ; row 1, column 4
CATCH_TOP   EQU   $027C          ; row 6, column 4
CATCH_BOTTOM EQU  $02A4          ; row 8, column 4
BEACON_TOP  EQU   $0283          ; row 6, column 11
BEACON_BOTTOM EQU $02AB          ; row 8, column 11
SCORE_CELL  EQU   $024B          ; row 3, column 15
V_START     EQU   $02F0
V_PROGRESS EQU   $02F1
V_PORT      EQU   $02F2
V_PREV      EQU   $02F3
V_CATCHER   EQU   $02F4
V_BEACON_LANE EQU $02F5
V_BEACON_X  EQU   $02F6
V_BEACON_Y  EQU   $02F7
V_PHASE     EQU   $02F8
V_ACTIONS   EQU   $02F9
V_SCORE     EQU   $02FA
V_TONE      EQU   $02FB
V_BEACON_ADDR EQU $02FC
V_CATCH_ADDR EQU  $02FD
MARKER      EQU   $03C5
WAIT_COUNT  EQU   300

; Reset entry skips the interrupt entry words. Contract 2 hands each interrupt to ISR.
        ORG   ENTRY
        B     init

; One bounded service per frame: input and score are guest-owned; display is raw STIC output.
        ORG   ISR
display_strobe: MVO   R0, STROBE
        MVO   R0, MODESEL
        MVI   V_PROGRESS, R0
progress_step: INCR  R0
        MVO   R0, V_PROGRESS

; A three-service tone countdown is processed before input, so a score starts a full three frames.
        MVI   V_TONE, R2
        TSTR  R2
        BZE   tone_count_done
        DECR  R2
        MVO   R2, V_TONE
        TSTR  R2
        BNZE  tone_count_done
        CLRR  R0
        MVO   R0, PSG_AMP_C
tone_count_done:

; KEY_1 selects lane 0; KEY_3 selects lane 1; no direction key preserves the lane.
        MVI   PORT0, R0
        ANDI  #$00FF, R0
        MVO   R0, V_PORT
        MOVR  R0, R1
        ANDI  #$0081, R1
        TSTR  R1
        BNZE  try_lane1
        CLRR  R2
        MVO   R2, V_CATCHER
        B     check_action
try_lane1:
        MOVR  R0, R1
        ANDI  #$0021, R1
        TSTR  R1
        BNZE  check_action
set_lane1:
        MVII  #1, R2
        MVO   R2, V_CATCHER

; KEY_9 counts only on a fresh press; scoring is once-only and compares the two guest lanes.
check_action:
        MOVR  R0, R1
        ANDI  #$0024, R1
        TSTR  R1
        BNZE  input_saved
        MVI   V_PREV, R1
        ANDI  #$0024, R1
        TSTR  R1
        BZE   input_saved
        MVI   V_ACTIONS, R2
        INCR  R2
        MVO   R2, V_ACTIONS
        MVI   V_SCORE, R2
        TSTR  R2
        BNZE  input_saved
        MVI   V_CATCHER, R2
        CMP   V_BEACON_LANE, R2
        BNZE  input_saved
        MVII  #1, R2
        MVO   R2, V_SCORE
        SDBD
        MVII  #$085E, R2        ; GRAM card 11, foreground color 6
        MVO   R2, SCORE_CELL
        MVII  #3, R2
        MVO   R2, V_TONE
score_tone_on:
        MVII  #15, R2
        MVO   R2, PSG_AMP_C
input_saved:
        MVO   R0, V_PREV

; The beacon advances on a fixed three-frame phase, independent of controller input.
        MVI   V_BEACON_ADDR, R4
        CLRR  R0
        MVO@  R0, R4
        MVI   V_PHASE, R2
        INCR  R2
        CMPI  #3, R2
        BZE   beacon_turn
        MVO   R2, V_PHASE
        B     beacon_select
beacon_turn:
        CLRR  R2
        MVO   R2, V_PHASE
        MVI   V_BEACON_LANE, R2
        TSTR  R2
        BZE   beacon_to_bottom
        CLRR  R2
        MVO   R2, V_BEACON_LANE
        B     beacon_select
beacon_to_bottom:
        MVII  #1, R2
        MVO   R2, V_BEACON_LANE
beacon_select:
        MVI   V_BEACON_LANE, R2
        TSTR  R2
        BNZE  beacon_bottom
        MVII  #BEACON_TOP, R4
        MVO   R4, V_BEACON_ADDR
        MVII  #48, R2
        MVO   R2, V_BEACON_Y
        B     draw_beacon
beacon_bottom:
        MVII  #BEACON_BOTTOM, R4
        MVO   R4, V_BEACON_ADDR
        MVII  #64, R2
        MVO   R2, V_BEACON_Y
draw_beacon:
        MVI   V_BEACON_ADDR, R4
        SDBD
        MVII  #$0855, R0        ; GRAM card 10, foreground color 5
        MVO@  R0, R4

; Erase the previous catcher cell and draw the selected lane with a different shape/color.
        MVI   V_CATCH_ADDR, R4
        CLRR  R0
        MVO@  R0, R4
        MVI   V_CATCHER, R2
        TSTR  R2
        BNZE  catcher_bottom
        MVII  #CATCH_TOP, R4
        MVO   R4, V_CATCH_ADDR
        B     draw_catcher
catcher_bottom:
        MVII  #CATCH_BOTTOM, R4
        MVO   R4, V_CATCH_ADDR
draw_catcher:
        MVI   V_CATCH_ADDR, R4
        SDBD
        MVII  #$084C, R0        ; GRAM card 9, foreground color 4
        MVO@  R0, R4

; Re-arm in the profile's frame service band. No register is live across interrupts.
        DECR  R6
        J     wait

wait:   MVII  #WAIT_COUNT, R1
wait_loop:
        DECR  R1
        BNZE  wait_loop
        EIS
idle:   B     idle

; Initialization writes GRAM first, then the state/PSG/title, and the start marker last.
init:
        SDBD
        MVII  #GRAM1, R5
        SDBD
        MVII  #PATTERN_ROWS, R4
        MVII  #88, R2
pattern_loop:
        MVI@  R4, R0
        MVO@  R0, R5
        DECR  R2
        BNZE  pattern_loop

        CLRR  R0
        MVO   R0, V_PROGRESS
        MVO   R0, V_CATCHER
        MVO   R0, V_BEACON_LANE
        MVO   R0, V_PHASE
        MVO   R0, V_ACTIONS
        MVO   R0, V_SCORE
        MVO   R0, V_TONE
        MVII  #88, R0
        MVO   R0, V_BEACON_X
        MVII  #48, R0
        MVO   R0, V_BEACON_Y
        MVII  #BEACON_TOP, R0
        MVO   R0, V_BEACON_ADDR
        MVII  #CATCH_TOP, R0
        MVO   R0, V_CATCH_ADDR
        MVII  #$00FF, R0
        MVO   R0, V_PORT
        MVO   R0, V_PREV

        MVII  #$0038, R0
        MVO   R0, PSG_MIX
        CLRR  R0
        MVO   R0, PSG_COARSE_A
        MVO   R0, PSG_COARSE_B
        MVII  #$0010, R0        ; fine C period 16: a 256-tick half-period on this profile
        MVO   R0, PSG_FINE_C
        CLRR  R0
        MVO   R0, PSG_COARSE_C
        MVO   R0, PSG_AMP_A
        MVO   R0, PSG_AMP_B
        MVO   R0, PSG_AMP_C

        SDBD
        MVII  #TITLE_WORDS, R4
        MVII  #TITLE_CELL, R5
        MVII  #12, R2
title_loop:
        MVI@  R4, R0
        SDBD
        ADDI  #$0800, R0
        MVO@  R0, R5
        DECR  R2
        BNZE  title_loop
        MVII  #MARKER, R0
        MVO   R0, V_START
        B     wait

; 8x8 original glyphs: B, E, A, C, O, N, T, H; then catcher, beacon and score marker.
; A set pattern bit is the leftmost foreground pixel for bit 7.
PATTERN_ROWS:
        DECLE $00F0,$0088,$0088,$00F0,$0088,$0088,$00F0,$0000 ; card 1 B
        DECLE $00FE,$0080,$0080,$00F8,$0080,$0080,$00FE,$0000 ; card 2 E
        DECLE $0038,$0044,$0082,$0082,$00FE,$0082,$0082,$0000 ; card 3 A
        DECLE $007C,$0082,$0080,$0080,$0080,$0082,$007C,$0000 ; card 4 C
        DECLE $007C,$0082,$0082,$0082,$0082,$0082,$007C,$0000 ; card 5 O
        DECLE $0082,$00C2,$00A2,$0092,$008A,$0086,$0082,$0000 ; card 6 N
        DECLE $00FE,$0010,$0010,$0010,$0010,$0010,$0010,$0000 ; card 7 T
        DECLE $0082,$0082,$0082,$00FE,$0082,$0082,$0082,$0000 ; card 8 H
        DECLE $0018,$003C,$007E,$00DB,$00FF,$0024,$0024,$0000 ; card 9 catcher
        DECLE $0018,$003C,$007E,$00FF,$00FF,$007E,$003C,$0018 ; card 10 beacon
        DECLE $0018,$0018,$0018,$0018,$0018,$0018,$0018,$0000 ; card 11 score

; BACKTAB title values store card/color below $0400; init adds the GRAM select bit.
TITLE_WORDS:
        DECLE $000B,$0013,$001B,$0023,$002B,$0033,$0000,$0023,$001B,$003B,$0023,$0043
