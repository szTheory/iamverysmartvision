# id: flicker-edge
# kind: cart
# profile: intv-2609-ntsc-family-p1
# window: 5000-50FF
# label: flicker-edge, the non-interrupt register-window edge selector
# entry: 5000
# stack: 0340
; flicker-edge (plan 63-01, FLK-02, D-111). Source of truth of the listing
; fixtures/FX-diag-flicker-1/flicker-edge.listing.txt, which ivs_asm generates from this file; the
; listing is committed unedited and a suite test regenerates it and requires byte equality.
; Project-authored under the repository MIT licence and written from docs/video/diag-flicker-1-derivation.md
; only: no byte, glyph, tune or routine of another program, no EXEC call, no graphics ROM read, no
; text, no title-derived content. The only outside input is one read of the controller port $01FE in
; the initialization; its low byte selects the limb (BE late at S_1 + 8000, DE early at S_1 - 4, any
; other value steady with a frame-1 strobe inside the window).
;
; The witness: frame 0 writes GRAM card 0 row 0 ($3800 = $0080) and BACKTAB word 0 ($0200 = $0802,
; GRAM card 0, foreground 2, background 0). One counted delay places the selected frame-1 $0020 write
; at the limb; the late and early writes are both blocked, so frame 1 is blank and the display latch
; stays clear. A second counted delay places an accepted $0020 write inside frame 2's register window
; (about frame cycle 991), so frame 2 is displayed with foreground 2 at plane (0,0). A third delay
; reaches HLT and its TSTR R0 follower, so the CPU halts in frame 3 before its end.
;
; Timing (derivation section (b); frame = 14,934 CPU cycles = 59,736 ticks; a direct MVO has access
; offset 6 cycles and every stamp is a multiple of 4 ticks): the late write is stamped at tick 67,736
; (S_1 + 8,000, at close, blocked by the tie rule); the early write at tick 59,732 (S_1 - 4, before
; open, blocked because frame 0's register gate closed at tick 8,000); the frame-2 write is stamped at
; tick 123,460 (late) or 123,436 (early), inside [119,472, 127,472). The pure-instruction HLT start is
; cycle 45,991 = tick 183,964, inside frame 3; bus grants in the displayed frame 2 only add machine
; time, so the halt stays between S_3 and S_4 and frame 3 is never delivered.

ENTRY     EQU   $5000          ; cartridge reset entry (boot stub contract 1)
PORT0     EQU   $01FE          ; controller port 0, read once in the initialization
STROBE    EQU   $0020          ; display strobe, a write of any value
MODESEL   EQU   $0021          ; a write selects Foreground/Background mode
BACKTAB   EQU   $0200          ; first BACKTAB word (card cell row 0, column 0)
GRAM0     EQU   $3800          ; graphics RAM card 0, row 0
CARD_ROW0 EQU   $0080          ; bit 7 set: the leftmost card pixel is foreground
WORD_FG2  EQU   $0802          ; GRAM select, card 0, foreground 2, background 0

; Reset entry: the program is not interrupt driven, so no entry words are reserved.
        ORG   ENTRY
        B     init

; Initialization (frame 0): choose Foreground/Background mode, read the selector once, write one GRAM
; card row and the BACKTAB word that references it, then dispatch. The two stores are in frame 0 with
; the display latch clear, so the graphics gate is open for the blank frame.
init:   MVO   R0, MODESEL
        MVI   PORT0, R1
        ANDI  #$00FF, R1
        SDBD
        MVII  #GRAM0, R2
        MVII  #CARD_ROW0, R0
        MVO@  R0, R2
        SDBD
        MVII  #WORD_FG2, R0
        MVO   R0, BACKTAB
        CMPI  #$00BE, R1
        BZE   late
        CMPI  #$00DE, R1
        BZE   early
        B     steady

; Late limb (BE): two NOP and the SDBD of the 16-bit count pad the delay; the MVO unit starts at cycle 16,928 and its stamp 16,934 is
; tick 67,736 = S_1 + 8,000, where REG_CLOSE applies first and the write is blocked. The frame-2
; strobe is stamped at tick 123,460 (accepted), then the guest waits to HLT at cycle 45,991.
late:   NOP
        NOP
        SDBD
        MVII  #1117, R1
lw1:    DECR  R1
        BNZE  lw1
        MVO   R0, STROBE
        B     late2
late2:  MVII  #927, R1
lw2:    DECR  R1
        BNZE  lw2
        MVO   R0, STROBE
        MVI   BACKTAB, R0
        MVII  #1007, R1
lw3:    DECR  R1
        BNZE  lw3
        HLT
        TSTR  R0

; Early limb (DE): one NOP and the SDBD of the 16-bit count pad the delay; the MVO unit starts at cycle 14,927 and its stamp 14,933 is
; tick 59,732 = S_1 - 4, before open and blocked. The frame-2 strobe is stamped at tick 123,436
; (accepted), then the guest waits to the same HLT at cycle 45,991.
early:  NOP
        SDBD
        MVII  #983, R1
ew1:    DECR  R1
        BNZE  ew1
        MVO   R0, STROBE
        B     early2
early2: SDBD
        MVII  #1060, R1
ew2:    DECR  R1
        BNZE  ew2
        MVO   R0, STROBE
        MVI   BACKTAB, R0
        MVII  #1007, R1
ew3:    DECR  R1
        BNZE  ew3
        HLT
        TSTR  R0

; Steady limb (any other selector): a frame-1 strobe inside the register window (stamp tick 62,024),
; a frame-2 strobe inside the window (stamp tick 120,024), then the same HLT at cycle 45,991.
steady: MVII  #0, R2
        MVII  #1021, R1
sw1:    DECR  R1
        BNZE  sw1
        MVO   R0, STROBE
        MVII  #0, R2
        MVII  #965, R1
sw2:    DECR  R1
        BNZE  sw2
        MVO   R0, STROBE
        MVII  #0, R2
        SDBD
        MVII  #1064, R1
sw3:    DECR  R1
        BNZE  sw3
        HLT
        TSTR  R0
