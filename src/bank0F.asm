; da65 V2.19


        .setcpu "6502"

; ----------------------------------------------------------------------------
        .include "bosses/objects.inc"

buttons_held              = $23
buttons_pressed           = $27
stage_id                  = $2A
time_stop_flags           = $AA
rematch_flags             = $BC
extra_frame_period        = $FB
extra_frame_counter       = $FC
exit_x                    = $047F
exit_y                    = $04BF
dispatch_player_state     = $84EE
update_enemy_objects      = $925B
wait_frame_and_read_pad   = $C07F
wait_extra_frame          = $C0D7
complete_stage            = $C1F0
draw_objects              = $CC74
spawn_stage_objects       = $D655
update_player_shots       = $DCCD
init_child_object         = $F13E

current_prg_bank:= $0029                        ; Software copy of the selected PRG bank.
audio_queue_count:= $0066
audio_update_pending:= $0067                    ; Checked after the MMC1 serial write completes.
prg_switch_in_progress:= $0068                  ; Set during the five serial writes.
requested_prg_bank:= $0069                      ; Bank index saved before shifting A.
audio_queue_minus_one:= $057F                   ; Use the queue count as a one-based index.
audio_queue     := $0580
PPUCTRL         := $2000
PPUMASK         := $2001
PPUSTATUS       := $2002
OAMADDR         := $2003
PPUSCROLL       := $2005
PPUADDR         := $2006
PPUDATA         := $2007
OAMDMA          := $4014
L8000           := $8000
L8003           := $8003
L8009           := $8009
; ----------------------------------------------------------------------------

.segment        "PRG_BANK_0F": absolute

; A holds the bank index. Write five bits to MMC1, least significant bit first.
select_prg_bank:
        sta     current_prg_bank                ; C000 85 29
        sta     requested_prg_bank              ; C002 85 69
        inc     prg_switch_in_progress          ; C004 E6 68
        sta     mmc1_prg_serial                 ; C006 8D F0 FF
        lsr     a                               ; C009 4A
        sta     mmc1_prg_serial                 ; C00A 8D F0 FF
        lsr     a                               ; C00D 4A
        sta     mmc1_prg_serial                 ; C00E 8D F0 FF
        lsr     a                               ; C011 4A
        sta     mmc1_prg_serial                 ; C012 8D F0 FF
        lsr     a                               ; C015 4A
        sta     mmc1_prg_serial                 ; C016 8D F0 FF
        lda     #$00                            ; C019 A9 00
        sta     prg_switch_in_progress          ; C01B 85 68
        lda     audio_update_pending            ; C01D A5 67
        bne     deferred_audio_entry            ; C01F D0 01
        rts                                     ; C021 60

; ----------------------------------------------------------------------------
; Select sound bank $0C after an audio update was deferred.
deferred_audio_entry:
        lda     #$0C                            ; C022 A9 0C
        sta     mmc1_prg_serial                 ; C024 8D F0 FF
        lsr     a                               ; C027 4A
        sta     mmc1_prg_serial                 ; C028 8D F0 FF
        lsr     a                               ; C02B 4A
        sta     mmc1_prg_serial                 ; C02C 8D F0 FF
        lsr     a                               ; C02F 4A
        sta     mmc1_prg_serial                 ; C030 8D F0 FF
        lsr     a                               ; C033 4A
        sta     mmc1_prg_serial                 ; C034 8D F0 FF
; Call bank $0C:$8000.
update_deferred_audio:
        jsr     L8000                           ; C037 20 00 80
check_deferred_audio_queue:
        ldx     audio_queue_count               ; C03A A6 66
        beq     restore_requested_prg_bank      ; C03C F0 0A
; Read the queued command and call bank $0C:$8003. Static decode.
send_deferred_audio_command:
        lda     audio_queue_minus_one,x         ; C03E BD 7F 05
        jsr     L8003                           ; C041 20 03 80
        dec     audio_queue_count               ; C044 C6 66
        bne     check_deferred_audio_queue      ; C046 D0 F2
; Clear the pending flag and tail-call select_prg_bank with the saved bank.
restore_requested_prg_bank:
        lda     #$00                            ; C048 A9 00
        sta     audio_update_pending            ; C04A 85 67
        lda     requested_prg_bank              ; C04C A5 69
        jmp     select_prg_bank                 ; C04E 4C 00 C0

; ----------------------------------------------------------------------------
; Append A if fewer than 16 commands are queued.
enqueue_audio_command:
        ldy     audio_queue_count               ; C051 A4 66
        cpy     #$10                            ; C053 C0 10
        bcs     LC05C                           ; C055 B0 05
        sta     audio_queue,y                   ; C057 99 80 05
        inc     audio_queue_count               ; C05A E6 66
LC05C:
        rts                                     ; C05C 60

; ----------------------------------------------------------------------------
; Serialize A to the MMC1 control register at $9FFF.
write_mmc1_control:
        sta     $9FFF                           ; C05D 8D FF 9F
        lsr     a                               ; C060 4A
        sta     $9FFF                           ; C061 8D FF 9F
        lsr     a                               ; C064 4A
        sta     $9FFF                           ; C065 8D FF 9F
        lsr     a                               ; C068 4A
        sta     $9FFF                           ; C069 8D FF 9F
        lsr     a                               ; C06C 4A
        sta     $9FFF                           ; C06D 8D FF 9F
        rts                                     ; C070 60

; ----------------------------------------------------------------------------
        .byte   $A9,$0D,$20,$00,$C0,$20,$06,$80 ; C071 A9 0D 20 00 C0 20 06 80
        .byte   $A9,$0E,$20,$00,$C0,$60,$A5,$23 ; C079 A9 0E 20 00 C0 60 A5 23
        .byte   $85,$25,$A5,$24,$85,$26,$20,$27 ; C081 85 25 A5 24 85 26 20 27
        .byte   $C4,$A9,$00,$85,$1D,$A5,$1D,$F0 ; C089 C4 A9 00 85 1D A5 1D F0
        .byte   $FC,$20,$D4,$D0,$A5,$23,$45,$25 ; C091 FC 20 D4 D0 A5 23 45 25
        .byte   $25,$23,$85,$27,$A5,$24,$45,$26 ; C099 25 23 85 27 A5 24 45 26
        .byte   $25,$24,$85,$28,$A9,$0E,$20,$00 ; C0A1 25 24 85 28 A9 0E 20 00
        .byte   $C0,$60                         ; C0A9 C0 60
; ----------------------------------------------------------------------------
        lda     $23                             ; C0AB A5 23
        sta     $25                             ; C0AD 85 25
        lda     $24                             ; C0AF A5 24
        sta     $26                             ; C0B1 85 26
        jsr     LC427                           ; C0B3 20 27 C4
        lda     #$00                            ; C0B6 A9 00
        sta     $1D                             ; C0B8 85 1D
LC0BA:
        lda     $1D                             ; C0BA A5 1D
        beq     LC0BA                           ; C0BC F0 FC
        .byte   $20,$D4,$D0,$A5,$23,$45,$25,$25 ; C0BE 20 D4 D0 A5 23 45 25 25
        .byte   $23,$85,$27,$A5,$24,$45,$26,$25 ; C0C6 23 85 27 A5 24 45 26 25
        .byte   $24,$85,$28,$A9,$0D,$20,$00,$C0 ; C0CE 24 85 28 A9 0D 20 00 C0
        .byte   $60,$A5,$23,$48,$A5,$24,$48,$A5 ; C0D6 60 A5 23 48 A5 24 48 A5
        .byte   $27,$48,$A9,$1E,$05,$F8,$85,$F8 ; C0DE 27 48 A9 1E 05 F8 85 F8
        .byte   $8D,$01,$20,$A9,$00,$85,$1D,$A5 ; C0E6 8D 01 20 A9 00 85 1D A5
        .byte   $1D,$F0,$FC,$68,$85,$27,$68,$85 ; C0EE 1D F0 FC 68 85 27 68 85
        .byte   $24,$68,$85,$23,$A9,$0E,$20,$00 ; C0F6 24 68 85 23 A9 0E 20 00
        .byte   $C0,$60,$48,$20,$7F,$C0,$68,$38 ; C0FE C0 60 48 20 7F C0 68 38
        .byte   $E9,$01,$D0,$F6,$60,$A9,$41,$20 ; C106 E9 01 D0 F6 60 A9 41 20
        .byte   $51,$C0,$A9,$FF,$20,$51,$C0,$A5 ; C10E 51 C0 A9 FF 20 51 C0 A5
        .byte   $2C,$D0,$65,$85,$36,$29,$01,$D0 ; C116 2C D0 65 85 36 29 01 D0
        .byte   $47,$A5,$36,$29,$07,$AA,$A0,$01 ; C11E 47 A5 36 29 07 AA A0 01
        .byte   $A9,$25,$99,$0E,$04,$A9,$80,$99 ; C126 A9 25 99 0E 04 A9 80 99
        .byte   $2E,$04,$18,$AD,$60,$04,$7D,$E0 ; C12E 2E 04 18 AD 60 04 7D E0
        .byte   $C1,$99,$6E,$04,$AD,$40,$04,$7D ; C136 C1 99 6E 04 AD 40 04 7D
        .byte   $E8,$C1,$99,$4E,$04,$AD,$A0,$04 ; C13E E8 C1 99 4E 04 AD A0 04
        .byte   $7D,$D8,$C1,$99,$AE,$04,$A9,$01 ; C146 7D D8 C1 99 AE 04 A9 01
        .byte   $99,$AE,$06,$A9,$00,$99,$2E,$06 ; C14E 99 AE 06 A9 00 99 2E 06
        .byte   $99,$0E,$06,$99,$6E,$06,$99,$4E ; C156 99 0E 06 99 6E 06 99 4E
        .byte   $06,$99,$8E,$06,$E8,$88,$10,$C0 ; C15E 06 99 8E 06 E8 88 10 C0
        .byte   $20,$52,$C3,$E6,$36,$A5,$36,$C9 ; C166 20 52 C3 E6 36 A5 36 C9
        .byte   $10,$90,$AA,$4E,$2E,$04,$4E,$2F ; C16E 10 90 AA 4E 2E 04 4E 2F
        .byte   $04,$20,$93,$C3,$A9,$A0,$D0,$02 ; C176 04 20 93 C3 A9 A0 D0 02
        .byte   $A9,$E0,$85,$36,$4E,$20,$04,$20 ; C17E A9 E0 85 36 4E 20 04 20
        .byte   $52,$C3,$C6,$36,$D0,$F6,$A9,$10 ; C186 52 C3 C6 36 D0 F6 A9 10
        .byte   $8D,$00,$20,$A9,$06,$8D,$01,$20 ; C18E 8D 00 20 A9 06 8D 01 20
        .byte   $A5,$2A,$29,$07,$20,$00,$C0,$A2 ; C196 A5 2A 29 07 20 00 C0 A2
        .byte   $00,$AD,$40,$04,$DD,$07,$BB,$90 ; C19E 00 AD 40 04 DD 07 BB 90
        .byte   $05,$E8,$E0,$05,$D0,$F6,$86,$B0 ; C1A6 05 E8 E0 05 D0 F6 86 B0
        .byte   $A2,$FF,$9A,$A9,$0E,$20,$00,$C0 ; C1AE A2 FF 9A A9 0E 20 00 C0
        .byte   $C6,$A8,$D0,$1B,$A9,$00,$85,$A7 ; C1B6 C6 A8 D0 1B A9 00 85 A7
        .byte   $A9,$0D,$20,$00,$C0,$20,$0C,$80 ; C1BE A9 0D 20 00 C0 20 0C 80
        .byte   $A9,$0E,$20,$00,$C0,$A5,$FD,$D0 ; C1C6 A9 0E 20 00 C0 A5 FD D0
        .byte   $03,$4C,$88,$80,$4C,$72,$80,$4C ; C1CE 03 4C 88 80 4C 72 80 4C
        .byte   $AB,$80,$F8,$08,$FB,$05,$00,$00 ; C1D6 AB 80 F8 08 FB 05 00 00
        .byte   $05,$FB,$00,$00,$FB,$05,$FB,$08 ; C1DE 05 FB 00 00 FB 05 FB 08
        .byte   $FB,$05,$00,$00,$FF,$00,$FF,$00 ; C1E6 FB 05 00 00 FF 00 FF 00
        .byte   $FF,$00,$20,$89,$C2,$E6,$BD,$20 ; C1EE FF 00 20 89 C2 E6 BD 20
        .byte   $16,$C8,$A5,$2A,$C9,$08,$D0,$11 ; C1F6 16 C8 A5 2A C9 08 D0 11
        .byte   $A5,$37,$C9,$03,$D0,$0B,$A9,$00 ; C1FE A5 37 C9 03 D0 0B A9 00
        .byte   $85,$BD,$A9,$01,$85,$2C,$4C,$0B ; C206 85 BD A9 01 85 2C 4C 0B
        .byte   $C1,$A5,$B1,$C9,$FF,$D0,$E0,$A9 ; C20E C1 A5 B1 C9 FF D0 E0 A9
        .byte   $00,$85,$BD,$A9,$10,$85,$F7,$8D ; C216 00 85 BD A9 10 85 F7 8D
        .byte   $00,$20,$A9,$06,$85,$F8,$8D,$01 ; C21E 00 20 A9 06 85 F8 8D 01
        .byte   $20,$A9,$00,$85,$B0,$A2,$FF,$9A ; C226 20 A9 00 85 B0 A2 FF 9A
        .byte   $A9,$0E,$20,$00,$C0,$A6,$2A,$E0 ; C22E A9 0E 20 00 C0 A6 2A E0
        .byte   $08,$B0,$28,$BD,$79,$C2,$05,$9A ; C236 08 B0 28 BD 79 C2 05 9A
        .byte   $85,$9A,$BD,$81,$C2,$05,$9B,$85 ; C23E 85 9A BD 81 C2 05 9B 85
        .byte   $9B,$A9,$0D,$20,$00,$C0,$20,$12 ; C246 9B A9 0D 20 00 C0 20 12
        .byte   $80,$A9,$0E,$20,$00,$C0,$A5,$9A ; C24E 80 A9 0E 20 00 C0 A5 9A
        .byte   $C9,$FF,$F0,$03,$4C,$76,$80,$A9 ; C256 C9 FF F0 03 4C 76 80 A9
        .byte   $07,$85,$2A,$E6,$2A,$A5,$2A,$C9 ; C25E 07 85 2A E6 2A A5 2A C9
        .byte   $0E,$D0,$0D,$A9,$0D,$20,$00,$C0 ; C266 0E D0 0D A9 0D 20 00 C0
        .byte   $20,$0F,$80,$A9,$0E,$4C,$90,$F2 ; C26E 20 0F 80 A9 0E 4C 90 F2
        .byte   $4C,$79,$80,$01,$02,$04,$08,$10 ; C276 4C 79 80 01 02 04 08 10
        .byte   $20,$40,$80,$01,$02,$00,$00,$00 ; C27E 20 40 80 01 02 00 00 00
        .byte   $04,$00,$00                     ; C286 04 00 00

; Reset the fight timers and enter the shared defeat sequence.
start_boss_defeat:
        lda     #$00                            ; C289 A9 00
        sta     boss_defeated                   ; C28B 8D AA 05
        sta     boss_aux1                       ; C28E 8D A7 05
        sta     boss_aux2                       ; C291 8D A9 05
        sta     boss_hit_timer                  ; C294 8D A8 05
        sta     time_stop_flags                 ; C297 85 AA
        lda     #$FE                            ; C299 A9 FE
        sta     boss_state                      ; C29B 85 B1
        rts                                     ; C29D 60
        .byte   $A9,$00,$85,$FD,$A9,$02,$8D,$54 ; C29E A9 00 85 FD A9 02 8D 54
        .byte   $03,$A9,$04,$8D,$55,$03,$A9,$BB ; C2A6 03 A9 04 8D 55 03 A9 BB
        .byte   $85,$FD,$20,$86,$C3,$C6,$FD,$D0 ; C2AE 85 FD 20 86 C3 C6 FD D0
        .byte   $F9,$A9,$00,$8D,$55,$03,$8D,$54 ; C2B6 F9 A9 00 8D 55 03 8D 54
        .byte   $03,$A2,$02,$BD,$21,$C3,$9D,$57 ; C2BE 03 A2 02 BD 21 C3 9D 57
        .byte   $03,$CA,$10,$F7,$A9,$86,$85,$FF ; C2C6 03 CA 10 F7 A9 86 85 FF
        .byte   $A9,$00,$85,$FE,$A9,$09,$20,$00 ; C2CE A9 00 85 FE A9 09 20 00
        .byte   $C0,$A5,$FD,$4A,$AA,$BD,$24,$C3 ; C2D6 C0 A5 FD 4A AA BD 24 C3
        .byte   $8D,$B6,$03,$BD,$3B,$C3,$8D,$B7 ; C2DE 8D B6 03 BD 3B C3 8D B7
        .byte   $03,$A5,$FD,$29,$01,$F0,$08,$AD ; C2E6 03 A5 FD 29 01 F0 08 AD
        .byte   $B7,$03,$09,$20,$8D,$B7,$03,$A0 ; C2EE B7 03 09 20 8D B7 03 A0
        .byte   $20,$B1,$FE,$99,$B8,$03,$88,$10 ; C2F6 20 B1 FE 99 B8 03 88 10
        .byte   $F8,$A9,$20,$85,$47,$18,$A5,$FE ; C2FE F8 A9 20 85 47 18 A5 FE
        .byte   $69,$20,$85,$FE,$A5,$FF,$69,$00 ; C306 69 20 85 FE A5 FF 69 00
        .byte   $85,$FF,$20,$86,$C3,$E6,$FD,$A5 ; C30E 85 FF 20 86 C3 E6 FD A5
        .byte   $FD,$C9,$2E,$D0,$B7,$A9,$0E,$20 ; C316 FD C9 2E D0 B7 A9 0E 20
        .byte   $00,$C0,$60,$28,$18,$2C,$10,$1A ; C31E 00 C0 60 28 18 2C 10 1A
        .byte   $1A,$1B,$1B,$1B,$1B,$1C,$1C,$1C ; C326 1A 1B 1B 1B 1B 1C 1C 1C
        .byte   $1C,$1D,$1D,$1D,$1D,$1E,$1E,$1E ; C32E 1C 1D 1D 1D 1D 1E 1E 1E
        .byte   $1E,$1F,$1F,$1F,$1F,$00,$80,$C0 ; C336 1E 1F 1F 1F 1F 00 80 C0
        .byte   $00,$40,$80,$C0,$00,$40,$80,$C0 ; C33E 00 40 80 C0 00 40 80 C0
        .byte   $00,$40,$80,$C0,$00,$40,$80,$C0 ; C346 00 40 80 C0 00 40 80 C0
        .byte   $00,$40,$80,$C0,$A9,$0E,$20,$00 ; C34E 00 40 80 C0 A9 0E 20 00
        .byte   $C0,$A9,$00,$8D,$80,$06,$A9,$01 ; C356 C0 A9 00 8D 80 06 A9 01
        .byte   $85,$4B,$20,$CD,$DC,$20,$55,$D6 ; C35E 85 4B 20 CD DC 20 55 D6
        .byte   $20,$A9,$C5,$20,$5B,$92,$20,$74 ; C366 20 A9 C5 20 5B 92 20 74
        .byte   $CC,$A5,$FB,$F0,$0F,$E6,$FC,$C5 ; C36E CC A5 FB F0 0F E6 FC C5
        .byte   $FC,$F0,$02,$B0,$07,$20,$D7,$C0 ; C376 FC F0 02 B0 07 20 D7 C0
        .byte   $A9,$00,$85,$FC,$20,$7F,$C0,$60 ; C37E A9 00 85 FC 20 7F C0 60
        .byte   $A2,$1F,$A9,$00,$9D,$80,$06,$CA ; C386 A2 1F A9 00 9D 80 06 CA
        .byte   $10,$FA,$4C,$6C,$C3,$AD,$40,$04 ; C38E 10 FA 4C 6C C3 AD 40 04
        .byte   $85,$09,$AD,$60,$04,$85,$08,$AD ; C396 85 09 AD 60 04 85 08 AD
        .byte   $A0,$04,$85,$0A,$A9,$25,$85,$0B ; C39E A0 04 85 0A A9 25 85 0B
        .byte   $A2,$0D,$A0,$0B,$A9,$80,$19,$1B ; C3A6 A2 0D A0 0B A9 80 19 1B
        .byte   $C4,$9D,$20,$04,$A5,$0B,$9D,$00 ; C3AE C4 9D 20 04 A5 0B 9D 00
        .byte   $04,$A5,$09,$9D,$40,$04,$A5,$08 ; C3B6 04 A5 09 9D 40 04 A5 08
        .byte   $9D,$60,$04,$A5,$0A,$9D,$A0,$04 ; C3BE 9D 60 04 A5 0A 9D A0 04
        .byte   $B9,$EB,$C3,$9D,$20,$06,$B9,$F7 ; C3C6 B9 EB C3 9D 20 06 B9 F7
        .byte   $C3,$9D,$00,$06,$B9,$03,$C4,$9D ; C3CE C3 9D 00 06 B9 03 C4 9D
        .byte   $60,$06,$B9,$0F,$C4,$9D,$40,$06 ; C3D6 60 06 B9 0F C4 9D 40 06
        .byte   $A9,$00,$9D,$80,$06,$9D,$A0,$06 ; C3DE A9 00 9D 80 06 9D A0 06
        .byte   $CA,$88,$10,$C0,$60,$00,$00,$00 ; C3E6 CA 88 10 C0 60 00 00 00
        .byte   $00,$60,$60,$60,$60,$00,$C0,$00 ; C3EE 00 60 60 60 60 00 C0 00
        .byte   $E0,$00,$02,$00,$02,$01,$01,$01 ; C3F6 E0 00 02 00 02 01 01 01
        .byte   $01,$00,$00,$00,$00,$00,$00,$00 ; C3FE 01 00 00 00 00 00 00 00
        .byte   $00,$60,$A0,$A0,$60,$C0,$00,$40 ; C406 00 60 A0 A0 60 C0 00 40
        .byte   $00,$02,$00,$FE,$00,$01,$FE,$FE ; C40E 00 02 00 FE 00 01 FE FE
        .byte   $01,$00,$00,$FF,$00,$00,$40,$00 ; C416 01 00 00 FF 00 00 40 00
        .byte   $00,$40,$40,$00,$00,$00,$40,$00 ; C41E 00 40 40 00 00 00 40 00
        .byte   $00                             ; C426 00
; ----------------------------------------------------------------------------
LC427:
        lda     $AA                             ; C427 A5 AA
        bne     LC45C                           ; C429 D0 31
        lda     $0355                           ; C42B AD 55 03
        beq     LC45C                           ; C42E F0 2C
        .byte   $E6,$44,$C5,$44,$B0,$26,$A9,$00 ; C430 E6 44 C5 44 B0 26 A9 00
        .byte   $85,$44,$E6,$43,$A5,$43,$CD,$54 ; C438 85 44 E6 43 A5 43 CD 54
        .byte   $03,$90,$04,$A9,$00,$85,$43,$0A ; C440 03 90 04 A9 00 85 43 0A
        .byte   $0A,$0A,$0A,$AA,$A0,$00,$BD,$76 ; C448 0A 0A 0A AA A0 00 BD 76
        .byte   $03,$99,$56,$03,$E8,$C8,$C0,$10 ; C450 03 99 56 03 E8 C8 C0 10
        .byte   $D0,$F4,$E6,$3A                 ; C458 D0 F4 E6 3A
; ----------------------------------------------------------------------------
LC45C:
        rts                                     ; C45C 60

; ----------------------------------------------------------------------------
        .byte   $A5,$2A,$29,$07,$20,$00,$C0,$A9 ; C45D A5 2A 29 07 20 00 C0 A9
        .byte   $00,$85,$0A,$A9,$BC,$85,$0B,$A5 ; C465 00 85 0A A9 BC 85 0B A5
        .byte   $2A,$29,$08,$F0,$02,$E6,$0B,$A0 ; C46D 2A 29 08 F0 02 E6 0B A0
        .byte   $00,$B1,$0A,$85,$00,$A9,$00,$8D ; C475 00 B1 0A 85 00 A9 00 8D
        .byte   $06,$20,$8D,$06,$20,$85,$08,$C8 ; C47D 06 20 8D 06 20 85 08 C8
        .byte   $84,$01,$A4,$01,$B1,$0A,$85,$09 ; C485 84 01 A4 01 B1 0A 85 09
        .byte   $C8,$B1,$0A,$85,$02,$C8,$B1,$0A ; C48D C8 B1 0A 85 02 C8 B1 0A
        .byte   $C8,$84,$01,$20,$00,$C0,$A0,$00 ; C495 C8 84 01 20 00 C0 A0 00
        .byte   $B1,$08,$8D,$07,$20,$C8,$D0,$F8 ; C49D B1 08 8D 07 20 C8 D0 F8
        .byte   $E6,$09,$C6,$02,$D0,$F0,$A5,$2A ; C4A5 E6 09 C6 02 D0 F0 A5 2A
        .byte   $29,$07,$20,$00,$C0,$C6,$00,$D0 ; C4AD 29 07 20 00 C0 C6 00 D0
        .byte   $D1,$E6,$0B,$E6,$0B,$A0,$61,$B1 ; C4B5 D1 E6 0B E6 0B A0 61 B1
        .byte   $0A,$99,$54,$03,$88,$10,$F8,$20 ; C4BD 0A 99 54 03 88 10 F8 20
        .byte   $F2,$D0,$A9,$0E,$20,$00,$C0,$60 ; C4C5 F2 D0 A9 0E 20 00 C0 60
        .byte   $A5,$2A,$29,$07,$20,$00,$C0,$A4 ; C4CD A5 2A 29 07 20 00 C0 A4
        .byte   $B0,$B9,$06,$BB,$85,$20,$8D,$40 ; C4D5 B0 B9 06 BB 85 20 8D 40
        .byte   $04,$B9,$0C,$BB,$85,$48,$85,$49 ; C4DD 04 B9 0C BB 85 48 85 49
        .byte   $B9,$12,$BB,$85,$4C,$85,$4D,$B9 ; C4E5 B9 12 BB 85 4C 85 4D B9
        .byte   $18,$BB,$85,$17,$B9,$1E,$BB,$85 ; C4ED 18 BB 85 17 B9 1E BB 85
        .byte   $16,$B9,$24,$BB,$85,$19,$B9,$2A ; C4F5 16 B9 24 BB 85 19 B9 2A
        .byte   $BB,$85,$18,$B9,$30,$BB,$85,$38 ; C4FD BB 85 18 B9 30 BB 85 38
        .byte   $B9,$36,$BB,$85,$14,$B9,$3C,$BB ; C505 B9 36 BB 85 14 B9 3C BB
        .byte   $85,$15,$A6,$38,$20,$61,$CB,$98 ; C50D 85 15 A6 38 20 61 CB 98
        .byte   $18,$69,$0B,$A8,$A2,$0C,$B9,$60 ; C515 18 69 0B A8 A2 0C B9 60
        .byte   $B4,$48,$88,$CA,$D0,$F8,$A9,$0A ; C51D B4 48 88 CA D0 F8 A9 0A
        .byte   $8D,$06,$20,$A9,$00,$8D,$06,$20 ; C525 8D 06 20 A9 00 8D 06 20
        .byte   $85,$08,$A9,$06,$85,$00,$68,$85 ; C52D 85 08 A9 06 85 00 68 85
        .byte   $09,$68,$20,$00,$C0,$A0,$00,$B1 ; C535 09 68 20 00 C0 A0 00 B1
        .byte   $08,$8D,$07,$20,$C8,$D0,$F8,$C6 ; C53D 08 8D 07 20 C8 D0 F8 C6
        .byte   $00,$D0,$EB,$A9,$0E,$20,$00,$C0 ; C545 00 D0 EB A9 0E 20 00 C0
        .byte   $A5,$B0,$C9,$02,$D0,$03,$20,$15 ; C54D A5 B0 C9 02 D0 03 20 15
        .byte   $91,$60                         ; C555 91 60
; ----------------------------------------------------------------------------
; Select bank $0D, call $8009 and restore bank $0E.
enter_title_screen:
        lda     #$0D                            ; C557 A9 0D
        jsr     select_prg_bank                 ; C559 20 00 C0
call_title_bank_0d:
        jsr     L8009                           ; C55C 20 09 80
        lda     #$0E                            ; C55F A9 0E
        jsr     select_prg_bank                 ; C561 20 00 C0
        rts                                     ; C564 60

; ----------------------------------------------------------------------------
; Select bank $0D, call $8000 and restore bank $0E.
enter_stage_select:
        lda     #$0D                            ; C565 A9 0D
        jsr     select_prg_bank                 ; C567 20 00 C0
call_stage_select_bank_0d:
        jsr     L8000                           ; C56A 20 00 80
        lda     #$0E                            ; C56D A9 0E
        jsr     select_prg_bank                 ; C56F 20 00 C0
        rts                                     ; C572 60

; ----------------------------------------------------------------------------
        .byte   $A2,$0F,$BD,$20,$04,$30,$2E,$CA ; C573 A2 0F BD 20 04 30 2E CA
        .byte   $E0,$01,$D0,$F6,$A5,$47,$F0,$03 ; C57B E0 01 D0 F6 A5 47 F0 03
        .byte   $20,$7F,$C0,$AD,$B6,$03,$48,$AD ; C583 20 7F C0 AD B6 03 48 AD
        .byte   $B7,$03,$48,$A9,$32,$20,$51,$C0 ; C58B B7 03 48 A9 32 20 51 C0
        .byte   $A9,$0D,$20,$00,$C0,$20,$03,$80 ; C593 A9 0D 20 00 C0 20 03 80
        .byte   $68,$8D,$B7,$03,$68,$8D,$B6,$03 ; C59B 68 8D B7 03 68 8D B6 03
        .byte   $A9,$0E,$20,$00,$C0,$60         ; C5A3 A9 0E 20 00 C0 60

; The main loop calls here with bank $0E mapped. State zero skips the boss.
update_boss:
        lda     boss_state                      ; C5A9 A5 B1
        beq     boss_update_done                ; C5AB F0 43
        lda     #$0B                            ; C5AD A9 0B
        jsr     select_prg_bank                 ; C5AF 20 00 C0

; Bank $0B:$8003 dispatches by boss_id, then by boss_state.
        jsr     L8003                           ; C5B2 20 03 80
        lda     #$0E                            ; C5B5 A9 0E
        jsr     select_prg_bank                 ; C5B7 20 00 C0
        lda     boss_defeated                   ; C5BA AD AA 05
        beq     boss_update_done                ; C5BD F0 31
        lda     stage_id                        ; C5BF A5 2A
        cmp     #$0C                            ; C5C1 C9 0C
        bne     finish_boss_stage               ; C5C3 D0 28
        lda     rematch_flags                   ; C5C5 A5 BC
        cmp     #$FF                            ; C5C7 C9 FF
        beq     finish_boss_stage               ; C5C9 F0 22

; The rematch room clears objects and spawns an exit after a defeat.
        ldx     #$0F                            ; C5CB A2 0F
clear_rematch_objects:
        lsr     enemy_flags,x                   ; C5CD 5E 30 04
        dex                                     ; C5D0 CA
        bpl     clear_rematch_objects           ; C5D1 10 FA
        jsr     start_boss_defeat               ; C5D3 20 89 C2
        lda     #$00                            ; C5D6 A9 00
        sta     object_slot                     ; C5D8 85 2B
        lda     #$7D                            ; C5DA A9 7D
        ldx     #$0F                            ; C5DC A2 0F
        jsr     init_child_object               ; C5DE 20 3E F1
        lda     #$20                            ; C5E1 A9 20
        sta     exit_x                          ; C5E3 8D 7F 04
        lda     #$AB                            ; C5E6 A9 AB
        sta     exit_y                          ; C5E8 8D BF 04
        bne     boss_update_done                ; C5EB D0 03
finish_boss_stage:
        jmp     complete_stage                  ; C5ED 4C F0 C1

boss_update_done:
        rts                                     ; C5F0 60

        .byte   $48,$AD                         ; C5F1 48 AD
        .byte   $A7,$05,$85,$09,$AD,$A9,$05,$85 ; C5F3 A7 05 85 09 AD A9 05 85
        .byte   $08,$68,$20,$09,$C7,$18,$AD,$B7 ; C5FB 08 68 20 09 C7 18 AD B7
        .byte   $03,$69,$20,$8D,$B7,$03,$AD,$B6 ; C603 03 69 20 8D B7 03 AD B6
        .byte   $03,$69,$00,$8D,$B6,$03,$18,$AD ; C60B 03 69 00 8D B6 03 18 AD
        .byte   $A9,$05,$69,$20,$8D,$A9,$05,$AD ; C613 A9 05 69 20 8D A9 05 AD
        .byte   $A7,$05,$69,$00,$8D,$A7,$05,$A9 ; C61B A7 05 69 00 8D A7 05 A9
        .byte   $0B,$20,$00,$C0,$60,$20,$00,$C0 ; C623 0B 20 00 C0 60 20 00 C0
        .byte   $A9,$00,$85,$08,$A2,$04,$B1,$08 ; C62B A9 00 85 08 A2 04 B1 08
        .byte   $8D,$07,$20,$C8,$D0,$F8,$E6,$09 ; C633 8D 07 20 C8 D0 F8 E6 09
        .byte   $CA,$D0,$F3,$A9,$0D,$20,$00,$C0 ; C63B CA D0 F3 A9 0D 20 00 C0
        .byte   $60                             ; C643 60
; ----------------------------------------------------------------------------
        sta     $00                             ; C644 85 00
        tax                                     ; C646 AA
        lda     LC689,x                         ; C647 BD 89 C6
        sta     $01                             ; C64A 85 01
        lda     LC690,x                         ; C64C BD 90 C6
        sta     $02                             ; C64F 85 02
        lda     #$00                            ; C651 A9 00
        sta     $08                             ; C653 85 08
        sta     PPUADDR                         ; C655 8D 06 20
        sta     PPUADDR                         ; C658 8D 06 20
LC65B:
        ldx     $02                             ; C65B A6 02
        lda     LC6BD,x                         ; C65D BD BD C6
        sta     $09                             ; C660 85 09
        lda     LC6E3,x                         ; C662 BD E3 C6
        sta     $03                             ; C665 85 03
        lda     LC697,x                         ; C667 BD 97 C6
        jsr     select_prg_bank                 ; C66A 20 00 C0
        ldy     #$00                            ; C66D A0 00
LC66F:
        lda     ($08),y                         ; C66F B1 08
        sta     PPUDATA                         ; C671 8D 07 20
        iny                                     ; C674 C8
        bne     LC66F                           ; C675 D0 F8
        inc     $09                             ; C677 E6 09
        dec     $03                             ; C679 C6 03
        bne     LC66F                           ; C67B D0 F2
        inc     $02                             ; C67D E6 02
        dec     $01                             ; C67F C6 01
        bne     LC65B                           ; C681 D0 D8
        lda     #$0D                            ; C683 A9 0D
        jsr     select_prg_bank                 ; C685 20 00 C0
        rts                                     ; C688 60

; ----------------------------------------------------------------------------
LC689:
        .byte   $02,$02,$02,$06,$0E,$04,$08     ; C689 02 02 02 06 0E 04 08
LC690:
        .byte   $00,$02,$04,$06,$0C,$1A,$1E     ; C690 00 02 04 06 0C 1A 1E
LC697:
        .byte   $05,$08,$06,$09,$06,$09,$00,$09 ; C697 05 08 06 09 06 09 00 09
        .byte   $08,$09,$08,$09,$03,$03,$04,$04 ; C69F 08 09 08 09 03 03 04 04
        .byte   $06,$04,$05,$05,$05,$07,$07,$02 ; C6A7 06 04 05 05 05 07 07 02
        .byte   $08,$07,$05,$08,$09,$08,$00,$06 ; C6AF 08 07 05 08 09 08 00 06
        .byte   $07,$07,$07,$02,$02,$09         ; C6B7 07 07 07 02 02 09
LC6BD:
        .byte   $90,$88,$90,$90,$90,$A0,$98,$AC ; C6BD 90 88 90 90 90 A0 98 AC
        .byte   $80,$AC,$84,$9F,$99,$9C,$9D,$9B ; C6C5 80 AC 84 9F 99 9C 9D 9B
        .byte   $B2,$97,$93,$96,$9C,$9D,$9F,$95 ; C6CD B2 97 93 96 9C 9D 9F 95
        .byte   $A4,$B2,$90,$88,$9F,$8C,$98,$B2 ; C6D5 A4 B2 90 88 9F 8C 98 B2
        .byte   $9D,$9F,$AE,$96,$94,$AC         ; C6DD 9D 9F AE 96 94 AC
LC6E3:
        .byte   $10,$10,$10,$10,$10,$10,$0E,$02 ; C6E3 10 10 10 10 10 10 0E 02
        .byte   $04,$02,$04,$06,$02,$01,$01,$01 ; C6EB 04 02 04 06 02 01 01 01
        .byte   $02,$01,$01,$02,$01,$01,$01,$02 ; C6F3 02 01 01 02 01 01 01 02
        .byte   $0C,$02,$10,$03,$01,$0C,$08,$01 ; C6FB 0C 02 10 03 01 0C 08 01
        .byte   $01,$01,$01,$01,$01,$02,$20,$00 ; C703 01 01 01 01 01 02 20 00
        .byte   $C0,$A0,$1F,$B1,$08,$99,$B8,$03 ; C70B C0 A0 1F B1 08 99 B8 03
        .byte   $88,$10,$F8,$A9,$20,$85,$47,$A9 ; C713 88 10 F8 A9 20 85 47 A9
        .byte   $0D,$20,$00,$C0,$60,$A9,$01,$20 ; C71B 0D 20 00 C0 60 A9 01 20
        .byte   $00,$C0,$A2,$1F,$BD,$D0,$9C,$9D ; C723 00 C0 A2 1F BD D0 9C 9D
        .byte   $B8,$03,$CA,$10,$F7,$A9,$08,$8D ; C72B B8 03 CA 10 F7 A9 08 8D
        .byte   $B6,$03,$A9,$00,$8D,$B7,$03,$A9 ; C733 B6 03 A9 00 8D B7 03 A9
        .byte   $20,$85,$47,$A9,$0D,$20,$00,$C0 ; C73B 20 85 47 A9 0D 20 00 C0
        .byte   $60,$A9,$09,$20,$00,$C0,$A0,$1F ; C743 60 A9 09 20 00 C0 A0 1F
        .byte   $B1,$FE,$99,$B8,$03,$88,$10,$F8 ; C74B B1 FE 99 B8 03 88 10 F8
        .byte   $A9,$20,$85,$47,$A9,$0D,$20,$00 ; C753 A9 20 85 47 A9 0D 20 00
        .byte   $C0,$60,$A5,$FD,$85,$09,$A9,$00 ; C75B C0 60 A5 FD 85 09 A9 00
        .byte   $46,$09,$6A,$46,$09,$6A,$46,$09 ; C763 46 09 6A 46 09 6A 46 09
        .byte   $6A,$8D,$B7,$03,$85,$08,$A5,$FD ; C76B 6A 8D B7 03 85 08 A5 FD
        .byte   $C9,$08,$90,$05,$A5,$09,$4C,$80 ; C773 C9 08 90 05 A5 09 4C 80
        .byte   $C7,$A5,$09,$69,$09,$8D,$B6,$03 ; C77B C7 A5 09 69 09 8D B6 03
        .byte   $18,$98,$65,$09,$85,$09,$8A,$20 ; C783 18 98 65 09 85 09 8A 20
        .byte   $00,$C0,$A0,$1F,$B1,$08,$99,$B8 ; C78B 00 C0 A0 1F B1 08 99 B8
        .byte   $03,$88,$10,$F8,$A9,$20,$85,$47 ; C793 03 88 10 F8 A9 20 85 47
        .byte   $A9,$0D,$20,$00,$C0,$60,$A5,$2A ; C79B A9 0D 20 00 C0 60 A5 2A
        .byte   $29,$07,$20,$00,$C0,$B9,$00,$B4 ; C7A3 29 07 20 00 C0 B9 00 B4
        .byte   $A8,$A9,$0E,$20,$00,$C0,$60,$A9 ; C7AB A8 A9 0E 20 00 C0 60 A9
        .byte   $C0,$8D,$20,$04,$A9,$80,$8D,$60 ; C7B3 C0 8D 20 04 A9 80 8D 60
        .byte   $04,$A9,$14,$8D,$A0,$04,$A9,$1A ; C7BB 04 A9 14 8D A0 04 A9 1A
        .byte   $8D,$00,$04,$A5,$2A,$29,$07,$20 ; C7C3 8D 00 04 A5 2A 29 07 20
        .byte   $00,$C0,$A9,$00,$8D,$80,$06,$8D ; C7CB 00 C0 A9 00 8D 80 06 8D
        .byte   $A0,$06,$18,$AD,$A0,$04,$69,$10 ; C7D3 A0 06 18 AD A0 04 69 10
        .byte   $8D,$A0,$04,$A6,$B0,$DD,$00,$BB ; C7DB 8D A0 04 A6 B0 DD 00 BB
        .byte   $F0,$09,$20,$74,$CC,$20,$7F,$C0 ; C7E3 F0 09 20 74 CC 20 7F C0
        .byte   $4C,$C6,$C7,$A9,$30,$20,$51,$C0 ; C7EB 4C C6 C7 A9 30 20 51 C0
        .byte   $A9,$00,$85,$2C,$85,$3E,$85,$3F ; C7F3 A9 00 85 2C 85 3E 85 3F
        .byte   $A9,$40,$85,$42,$A9,$0E,$20,$00 ; C7FB A9 40 85 42 A9 0E 20 00
        .byte   $C0,$60                         ; C803 C0 60

; Normal entry copies stage_id. Rematches enter at $C809 with boss_id set.
start_stage_boss:
        lda     stage_id                        ; C805 A5 2A
        sta     boss_id                         ; C807 85 B3
start_selected_boss:
        lda     #$0B                            ; C809 A9 0B
        jsr     select_prg_bank                 ; C80B 20 00 C0

; Bank $0B:$8000 initializes the boss in object slot 1.
        jsr     L8000                           ; C80E 20 00 80
        lda     #$0E                            ; C811 A9 0E
        jsr     select_prg_bank                 ; C813 20 00 C0

; Hold player input at zero until the intro and HP refill are complete.
run_boss_intro_frame:
        lda     #$00                            ; C816 A9 00
        sta     buttons_held                    ; C818 85 23
        sta     buttons_pressed                 ; C81A 85 27
        jsr     dispatch_player_state           ; C81C 20 EE 84
        jsr     update_player_shots             ; C81F 20 CD DC
        jsr     spawn_stage_objects             ; C822 20 55 D6
        jsr     update_boss                     ; C825 20 A9 C5
        jsr     update_enemy_objects            ; C828 20 5B 92
        jsr     draw_objects                    ; C82B 20 74 CC
        lda     extra_frame_period              ; C82E A5 FB
        beq     wait_boss_intro_frame           ; C830 F0 0F
        inc     extra_frame_counter             ; C832 E6 FC
        cmp     extra_frame_counter             ; C834 C5 FC
        beq     wait_extra_intro_frame          ; C836 F0 02
        bcs     wait_boss_intro_frame           ; C838 B0 07
wait_extra_intro_frame:
        jsr     wait_extra_frame                ; C83A 20 D7 C0
        lda     #$00                            ; C83D A9 00
        sta     extra_frame_counter             ; C83F 85 FC
wait_boss_intro_frame:
        jsr     wait_frame_and_read_pad         ; C841 20 7F C0
        lda     boss_state                      ; C844 A5 B1
        cmp     #$02                            ; C846 C9 02
        bcc     run_boss_intro_frame            ; C848 90 CC
        rts                                     ; C84A 60
        .byte   $A9,$00,$85,$03,$85,$04,$A5,$01 ; C84B A9 00 85 03 85 04 A5 01
        .byte   $05,$02,$D0,$03,$85,$03,$60,$A0 ; C853 05 02 D0 03 85 03 60 A0
        .byte   $08,$06,$03,$26,$01,$26,$04,$38 ; C85B 08 06 03 26 01 26 04 38
        .byte   $A5,$04,$E5,$02,$90,$04,$85,$04 ; C863 A5 04 E5 02 90 04 85 04
        .byte   $E6,$03,$88,$D0,$EC,$60,$A9,$00 ; C86B E6 03 88 D0 EC 60 A9 00
        .byte   $85,$11,$85,$10,$A5,$0B,$05,$0A ; C873 85 11 85 10 A5 0B 05 0A
        .byte   $05,$0D,$05,$0C,$D0,$05,$85,$0F ; C87B 05 0D 05 0C D0 05 85 0F
        .byte   $85,$0E,$60,$A0,$10,$06,$10,$26 ; C883 85 0E 60 A0 10 06 10 26
        .byte   $0A,$26,$0B,$26,$11,$38,$A5,$0B ; C88B 0A 26 0B 26 11 38 A5 0B
        .byte   $E5,$0C,$AA,$A5,$11,$E5,$0D,$90 ; C893 E5 0C AA A5 11 E5 0D 90
        .byte   $06,$86,$09,$85,$11,$E6,$10,$88 ; C89B 06 86 09 85 11 E6 10 88
        .byte   $D0,$E3,$A5,$0A,$85,$0F,$A5,$10 ; C8A3 D0 E3 A5 0A 85 0F A5 10
        .byte   $85,$0E,$60,$A6,$1B,$A0,$20,$A5 ; C8AB 85 0E 60 A6 1B A0 20 A5
        .byte   $09,$29,$01,$F0,$02,$A0,$24,$84 ; C8B3 09 29 01 F0 02 A0 24 84
        .byte   $0B,$A5,$08,$4A,$4A,$48,$4A,$29 ; C8BB 0B A5 08 4A 4A 48 4A 29
        .byte   $03,$05,$0B,$9D,$00,$03,$68,$48 ; C8C3 03 05 0B 9D 00 03 68 48
        .byte   $6A,$29,$FC,$9D,$04,$03,$A5,$0B ; C8CB 6A 29 FC 9D 04 03 A5 0B
        .byte   $09,$03,$9D,$08,$03,$68,$85,$0A ; C8D3 09 03 9D 08 03 68 85 0A
        .byte   $4A,$4A,$4A,$06,$0A,$06,$0A,$06 ; C8DB 4A 4A 4A 06 0A 06 0A 06
        .byte   $0A,$05,$0A,$09,$C0,$9D,$0C,$03 ; C8E3 0A 05 0A 09 C0 9D 0C 03
        .byte   $60,$A6,$51,$A0,$08,$A5,$09,$29 ; C8EB 60 A6 51 A0 08 A5 09 29
        .byte   $01,$F0,$02,$A0,$09,$84,$0B,$A5 ; C8F3 01 F0 02 A0 09 84 0B A5
        .byte   $0A,$29,$F8,$0A,$26,$0B,$0A,$26 ; C8FB 0A 29 F8 0A 26 0B 0A 26
        .byte   $0B,$9D,$BC,$03,$A5,$08,$4A,$4A ; C903 0B 9D BC 03 A5 08 4A 4A
        .byte   $4A,$1D,$BC,$03,$9D,$BC,$03,$A5 ; C90B 4A 1D BC 03 9D BC 03 A5
        .byte   $0B,$9D,$B6,$03,$60,$48,$A5,$08 ; C913 0B 9D B6 03 60 48 A5 08
        .byte   $48,$A6,$51,$A5,$0A,$29,$E0,$4A ; C91B 48 A6 51 A5 0A 29 E0 4A
        .byte   $4A,$85,$0B,$06,$08,$2A,$06,$08 ; C923 4A 85 0B 06 08 2A 06 08
        .byte   $2A,$06,$08,$2A,$05,$0B,$09,$C0 ; C92B 2A 06 08 2A 05 0B 09 C0
        .byte   $9D,$C8,$03,$A0,$23,$A5,$09,$29 ; C933 9D C8 03 A0 23 A5 09 29
        .byte   $01,$F0,$02,$A0,$27,$98,$9D,$C2 ; C93B 01 F0 02 A0 27 98 9D C2
        .byte   $03,$A0,$00,$68,$29,$10,$F0,$01 ; C943 03 A0 00 68 29 10 F0 01
        .byte   $C8,$A5,$0A,$29,$10,$F0,$02,$C8 ; C94B C8 A5 0A 29 10 F0 02 C8
        .byte   $C8,$68,$39,$64,$C9,$9D,$CE,$03 ; C953 C8 68 39 64 C9 9D CE 03
        .byte   $B9,$64,$C9,$49,$FF,$9D,$D4,$03 ; C95B B9 64 C9 49 FF 9D D4 03
        .byte   $60,$03,$0C,$30,$C0,$A5,$2A,$29 ; C963 60 03 0C 30 C0 A5 2A 29
        .byte   $07,$20,$00,$C0,$A9,$20,$85,$0B ; C96B 07 20 00 C0 A9 20 85 0B
        .byte   $A0,$00,$B1,$08,$AA,$A8,$B9,$00 ; C973 A0 00 B1 08 AA A8 B9 00
        .byte   $84,$48,$8A,$0A,$26,$0B,$0A,$26 ; C97B 84 48 8A 0A 26 0B 0A 26
        .byte   $0B,$85,$0A,$A5,$1B,$0A,$0A,$0A ; C983 0B 85 0A A5 1B 0A 0A 0A
        .byte   $0A,$AA,$48,$A0,$00,$18,$68,$48 ; C98B 0A AA 48 A0 00 18 68 48
        .byte   $79,$04,$CA,$AA,$B1,$0A,$0A,$0A ; C993 79 04 CA AA B1 0A 0A 0A
        .byte   $18,$9D,$10,$03,$69,$01,$9D,$14 ; C99B 18 9D 10 03 69 01 9D 14
        .byte   $03,$69,$01,$9D,$11,$03,$69,$01 ; C9A3 03 69 01 9D 11 03 69 01
        .byte   $9D,$15,$03,$C8,$C0,$04,$D0,$DD ; C9AB 9D 15 03 C8 C0 04 D0 DD
        .byte   $68,$A0,$20,$A5,$08,$29,$40,$F0 ; C9B3 68 A0 20 A5 08 29 40 F0
        .byte   $02,$A0,$24,$84,$0D,$A5,$1A,$85 ; C9BB 02 A0 24 84 0D A5 1A 85
        .byte   $0C,$4A,$66,$0C,$A5,$0C,$48,$29 ; C9C3 0C 4A 66 0C A5 0C 48 29
        .byte   $03,$05,$0D,$85,$0D,$68,$29,$FC ; C9CB 03 05 0D 85 0D 68 29 FC
        .byte   $A6,$1B,$9D,$04,$03,$A5,$0D,$9D ; C9D3 A6 1B 9D 04 03 A5 0D 9D
        .byte   $00,$03,$A5,$0D,$09,$03,$9D,$08 ; C9DB 00 03 A5 0D 09 03 9D 08
        .byte   $03,$A5,$1A,$85,$0C,$4A,$4A,$4A ; C9E3 03 A5 1A 85 0C 4A 4A 4A
        .byte   $06,$0C,$06,$0C,$06,$0C,$09,$C0 ; C9EB 06 0C 06 0C 06 0C 09 C0
        .byte   $05,$0C,$9D,$0C,$03,$68,$9D,$50 ; C9F3 05 0C 9D 0C 03 68 9D 50
        .byte   $03,$E6,$1B,$A9,$0E,$20,$00,$C0 ; C9FB 03 E6 1B A9 0E 20 00 C0
        .byte   $60,$00,$08,$02,$0A,$A5,$29,$48 ; CA03 60 00 08 02 0A A5 29 48
        .byte   $20,$68,$C9,$68,$20,$00,$C0,$60 ; CA0B 20 68 C9 68 20 00 C0 60
        .byte   $A5,$2A,$29,$07,$20,$00,$C0,$A5 ; CA13 A5 2A 29 07 20 00 C0 A5
        .byte   $39,$4A,$4A,$4A,$4A,$8D,$00,$03 ; CA1B 39 4A 4A 4A 4A 8D 00 03
        .byte   $A5,$39,$0A,$0A,$0A,$48,$29,$18 ; CA23 A5 39 0A 0A 0A 48 29 18
        .byte   $8D,$01,$03,$68,$0A,$29,$C0,$0D ; CA2B 8D 01 03 68 0A 29 C0 0D
        .byte   $01,$03,$8D,$01,$03,$A5,$39,$29 ; CA33 01 03 8D 01 03 A5 39 29
        .byte   $F8,$09,$C0,$8D,$13,$03,$A5,$39 ; CA3B F8 09 C0 8D 13 03 A5 39
        .byte   $29,$03,$0A,$0D,$13,$03,$8D,$13 ; CA43 29 03 0A 0D 13 03 8D 13
        .byte   $03,$A2,$20,$A5,$20,$29,$01,$F0 ; CA4B 03 A2 20 A5 20 29 01 F0
        .byte   $02,$A2,$24,$8A,$0D,$00,$03,$8D ; CA53 02 A2 24 8A 0D 00 03 8D
        .byte   $00,$03,$8A,$09,$03,$8D,$12,$03 ; CA5B 00 03 8A 09 03 8D 12 03
        .byte   $A9,$00,$85,$00,$A5,$39,$29,$3B ; CA63 A9 00 85 00 A5 39 29 3B
        .byte   $4A,$66,$00,$4A,$66,$00,$4A,$66 ; CA6B 4A 66 00 4A 66 00 4A 66
        .byte   $00,$46,$00,$05,$00,$85,$00,$AD ; CA73 00 46 00 05 00 85 00 AD
        .byte   $40,$04,$A2,$00,$86,$08,$4A,$66 ; CA7B 40 04 A2 00 86 08 4A 66
        .byte   $08,$4A,$66,$08,$18,$69,$85,$85 ; CA83 08 4A 66 08 18 69 85 85
        .byte   $09,$86,$01,$A4,$00,$B1,$08,$85 ; CA8B 09 86 01 A4 00 B1 08 85
        .byte   $03,$85,$0A,$A9,$20,$06,$0A,$2A ; CA93 03 85 0A A9 20 06 0A 2A
        .byte   $06,$0A,$2A,$85,$0B,$A0,$00,$A5 ; CA9B 06 0A 2A 85 0B A0 00 A5
        .byte   $39,$29,$04,$F0,$01,$C8,$A9,$02 ; CAA3 39 29 04 F0 01 C8 A9 02
        .byte   $85,$02,$B1,$0A,$0A,$0A,$18,$9D ; CAAB 85 02 B1 0A 0A 0A 18 9D
        .byte   $02,$03,$69,$01,$9D,$0A,$03,$69 ; CAB3 02 03 69 01 9D 0A 03 69
        .byte   $01,$9D,$03,$03,$69,$01,$9D,$0B ; CABB 01 9D 03 03 69 01 9D 0B
        .byte   $03,$E8,$E8,$C8,$C8,$C6,$02,$D0 ; CAC3 03 E8 E8 C8 C8 C6 02 D0
        .byte   $E1,$A5,$39,$A0,$0F,$29,$04,$F0 ; CACB E1 A5 39 A0 0F 29 04 F0
        .byte   $02,$A0,$F0,$8C,$14,$03,$A4,$03 ; CAD3 02 A0 F0 8C 14 03 A4 03
        .byte   $B9,$00,$84,$2D,$14,$03,$A4,$01 ; CADB B9 00 84 2D 14 03 A4 01
        .byte   $99,$15,$03,$A5,$00,$09,$08,$85 ; CAE3 99 15 03 A5 00 09 08 85
        .byte   $00,$E6,$01,$A5,$01,$C9,$02,$F0 ; CAEB 00 E6 01 A5 01 C9 02 F0
        .byte   $03,$4C,$8E,$CA,$A9,$80,$85,$1B ; CAF3 03 4C 8E CA A9 80 85 1B
        .byte   $A9,$FF,$4D,$14,$03,$8D,$14,$03 ; CAFB A9 FF 4D 14 03 8D 14 03
        .byte   $A9,$0E,$20,$00,$C0,$60,$A5,$FD ; CB03 A9 0E 20 00 C0 60 A5 FD
        .byte   $C9,$60,$90,$01,$60,$A5,$29,$48 ; CB0B C9 60 90 01 60 A5 29 48
        .byte   $A5,$FD,$29,$F0,$4A,$4A,$4A,$48 ; CB13 A5 FD 29 F0 4A 4A 4A 48
        .byte   $4A,$18,$69,$0A,$8D,$B6,$03,$A5 ; CB1B 4A 18 69 0A 8D B6 03 A5
        .byte   $FD,$0A,$0A,$0A,$0A,$8D,$B7,$03 ; CB23 FD 0A 0A 0A 0A 8D B7 03
        .byte   $85,$08,$A5,$2A,$29,$07,$20,$00 ; CB2B 85 08 A5 2A 29 07 20 00
        .byte   $C0,$A6,$FE,$20,$61,$CB,$18,$68 ; CB33 C0 A6 FE 20 61 CB 18 68
        .byte   $7D,$2C,$B4,$AA,$BD,$60,$B4,$85 ; CB3B 7D 2C B4 AA BD 60 B4 85
        .byte   $09,$BD,$61,$B4,$20,$00,$C0,$A0 ; CB43 09 BD 61 B4 20 00 C0 A0
        .byte   $1F,$B1,$08,$99,$B8,$03,$88,$10 ; CB4B 1F B1 08 99 B8 03 88 10
        .byte   $F8,$A9,$20,$85,$47,$E6,$FD,$E6 ; CB53 F8 A9 20 85 47 E6 FD E6
        .byte   $FD,$68,$20,$00,$C0,$60,$BC,$2C ; CB5B FD 68 20 00 C0 60 BC 2C
        .byte   $B4,$B9,$6C,$B4,$8D,$6F,$03,$B9 ; CB63 B4 B9 6C B4 8D 6F 03 B9
        .byte   $6D,$B4,$8D,$70,$03,$B9,$6E,$B4 ; CB6B 6D B4 8D 70 03 B9 6E B4
        .byte   $8D,$71,$03,$B9,$6F,$B4,$8D,$73 ; CB73 8D 71 03 B9 6F B4 8D 73
        .byte   $03,$B9,$70,$B4,$8D,$74,$03,$B9 ; CB7B 03 B9 70 B4 8D 74 03 B9
        .byte   $71,$B4,$8D,$75,$03,$60,$A2,$0F ; CB83 71 B4 8D 75 03 60 A2 0F
        .byte   $A0,$00,$BD,$30,$04,$10,$07,$29 ; CB8B A0 00 BD 30 04 10 07 29
        .byte   $10,$F0,$03,$96,$56,$C8,$CA,$10 ; CB93 10 F0 03 96 56 C8 CA 10
        .byte   $F1,$84,$55,$60,$A4,$55,$88,$30 ; CB9B F1 84 55 60 A4 55 88 30
        .byte   $1C,$B6,$56,$A5,$08,$3D,$10,$06 ; CBA3 1C B6 56 A5 08 3D 10 06
        .byte   $DD,$50,$06,$D0,$F1,$A5,$0A,$3D ; CBAB DD 50 06 D0 F1 A5 0A 3D
        .byte   $30,$06,$DD,$70,$06,$D0,$E7,$BD ; CBB3 30 06 DD 70 06 D0 E7 BD
        .byte   $F0,$04,$85,$00,$60,$A5,$2A,$29 ; CBBB F0 04 85 00 60 A5 2A 29
        .byte   $07,$20,$00,$C0,$A9,$00,$85,$00 ; CBC3 07 20 00 C0 A9 00 85 00
        .byte   $A5,$0B,$F0,$09,$30,$03,$4C,$3E ; CBCB A5 0B F0 09 30 03 4C 3E
        .byte   $CC,$A9,$00,$85,$0A,$A5,$08,$4A ; CBD3 CC A9 00 85 0A A5 08 4A
        .byte   $4A,$29,$38,$85,$00,$A5,$0A,$0A ; CBDB 4A 29 38 85 00 A5 0A 0A
        .byte   $2A,$2A,$2A,$29,$07,$05,$00,$85 ; CBE3 2A 2A 2A 29 07 05 00 85
        .byte   $00,$A9,$00,$85,$0C,$A5,$09,$4A ; CBEB 00 A9 00 85 0C A5 09 4A
        .byte   $66,$0C,$4A,$66,$0C,$18,$69,$85 ; CBF3 66 0C 4A 66 0C 18 69 85
        .byte   $85,$0D,$A4,$00,$B1,$0C,$85,$0C ; CBFB 85 0D A4 00 B1 0C 85 0C
        .byte   $A9,$20,$06,$0C,$2A,$06,$0C,$2A ; CC03 A9 20 06 0C 2A 06 0C 2A
        .byte   $85,$0D,$A0,$00,$A5,$08,$29,$10 ; CC0B 85 0D A0 00 A5 08 29 10
        .byte   $F0,$02,$C8,$C8,$A5,$0A,$29,$10 ; CC13 F0 02 C8 C8 A5 0A 29 10
        .byte   $F0,$01,$C8,$B1,$0C,$85,$00,$06 ; CC1B F0 01 C8 B1 0C 85 00 06
        .byte   $00,$2A,$06,$00,$2A,$29,$03,$85 ; CC23 00 2A 06 00 2A 29 03 85
        .byte   $00,$4A,$F0,$0F,$C6,$00,$C6,$00 ; CC2B 00 4A F0 0F C6 00 C6 00
        .byte   $A5,$2A,$0A,$65,$00,$AA,$BD,$44 ; CC33 A5 2A 0A 65 00 AA BD 44
        .byte   $CC,$85,$00,$A9,$0E,$20,$00,$C0 ; CC3B CC 85 00 A9 0E 20 00 C0
        .byte   $60,$02,$03,$02,$03,$02,$00,$04 ; CC43 60 02 03 02 03 02 00 04
        .byte   $03,$00,$03,$02,$07,$05,$06,$02 ; CC4B 03 00 03 02 07 05 06 02
        .byte   $03,$02,$00,$02,$03,$04,$03,$02 ; CC53 03 02 00 02 03 04 03 02
        .byte   $03,$00,$00,$00,$00,$20,$9F,$CB ; CC5B 03 00 00 00 00 20 9F CB
        .byte   $A9,$0B,$20,$00,$C0,$60,$A9,$F8 ; CC63 A9 0B 20 00 C0 60 A9 F8
        .byte   $A2,$00,$9D,$00,$02,$E8,$D0,$FA ; CC6B A2 00 9D 00 02 E8 D0 FA
        .byte   $60,$A9,$0A,$20,$00,$C0,$20,$69 ; CC73 60 A9 0A 20 00 C0 20 69
        .byte   $CC,$A9,$00,$85,$06,$85,$0D,$85 ; CC7B CC A9 00 85 06 85 0D 85
        .byte   $0C,$A5,$AA,$F0,$03,$4C,$02,$CD ; CC83 0C A5 AA F0 03 4C 02 CD
        .byte   $A5,$1C,$29,$01,$D0,$2C,$A9,$FF ; CC8B A5 1C 29 01 D0 2C A9 FF
        .byte   $85,$0C,$A9,$00,$85,$2B,$20,$E4 ; CC93 85 0C A9 00 85 2B 20 E4
        .byte   $CD,$B0,$1C,$E6,$2B,$A5,$2B,$C9 ; CC9B CD B0 1C E6 2B A5 2B C9
        .byte   $10,$D0,$F3,$20,$F6,$CE,$B0,$0F ; CCA3 10 D0 F3 20 F6 CE B0 0F
        .byte   $E6,$2B,$A5,$2B,$C9,$20,$D0,$F3 ; CCAB E6 2B A5 2B C9 20 D0 F3
        .byte   $A5,$06,$85,$0C,$20,$5A,$CF,$4C ; CCB3 A5 06 85 0C 20 5A CF 4C
        .byte   $E2,$CC,$20,$5A,$CF,$A5,$06,$85 ; CCBB E2 CC 20 5A CF A5 06 85
        .byte   $0D,$A9,$1F,$85,$2B,$20,$F6,$CE ; CCC3 0D A9 1F 85 2B 20 F6 CE
        .byte   $B0,$15,$C6,$2B,$A5,$2B,$C9,$0F ; CCCB B0 15 C6 2B A5 2B C9 0F
        .byte   $D0,$F3,$20,$E4,$CD,$B0,$08,$C6 ; CCD3 D0 F3 20 E4 CD B0 08 C6
        .byte   $2B,$10,$F7,$A5,$06,$85,$0C,$A5 ; CCDB 2B 10 F7 A5 06 85 0C A5
        .byte   $2A,$C9,$01,$D0,$14,$A6,$0D,$E4 ; CCE3 2A C9 01 D0 14 A6 0D E4
        .byte   $0C,$F0,$0E,$BD,$02,$02,$09,$20 ; CCEB 0C F0 0E BD 02 02 09 20
        .byte   $9D,$02,$02,$E8,$E8,$E8,$E8,$D0 ; CCF3 9D 02 02 E8 E8 E8 E8 D0
        .byte   $EE,$A9,$0E,$20,$00,$C0,$60,$A5 ; CCFB EE A9 0E 20 00 C0 60 A5
        .byte   $1C,$29,$01,$D0,$49,$A9,$FF,$85 ; CD03 1C 29 01 D0 49 A9 FF 85
        .byte   $0C,$A9,$00,$85,$2B,$A5,$AA,$29 ; CD0B 0C A9 00 85 2B A5 AA 29
        .byte   $04,$F0,$06,$20,$94,$CD,$4C,$1F ; CD13 04 F0 06 20 94 CD 4C 1F
        .byte   $CD,$20,$E4,$CD,$E6,$2B,$A5,$AA ; CD1B CD 20 E4 CD E6 2B A5 AA
        .byte   $29,$02,$D0,$06,$20,$E4,$CD,$4C ; CD23 29 02 D0 06 20 E4 CD 4C
        .byte   $30,$CD,$20,$94,$CD,$B0,$1C,$E6 ; CD2B 30 CD 20 94 CD B0 1C E6
        .byte   $2B,$A5,$2B,$C9,$10,$D0,$E7,$20 ; CD33 2B A5 2B C9 10 D0 E7 20
        .byte   $BC,$CD,$B0,$0F,$E6,$2B,$A5,$2B ; CD3B BC CD B0 0F E6 2B A5 2B
        .byte   $C9,$20,$D0,$F3,$A5,$06,$85,$0C ; CD43 C9 20 D0 F3 A5 06 85 0C
        .byte   $20,$5A,$CF,$4C,$E2,$CC,$20,$5A ; CD4B 20 5A CF 4C E2 CC 20 5A
        .byte   $CF,$A5,$06,$85,$0D,$A9,$1F,$85 ; CD53 CF A5 06 85 0D A9 1F 85
        .byte   $2B,$20,$BC,$CD,$B0,$30,$C6,$2B ; CD5B 2B 20 BC CD B0 30 C6 2B
        .byte   $A5,$2B,$C9,$0F,$D0,$F3,$A5,$AA ; CD63 A5 2B C9 0F D0 F3 A5 AA
        .byte   $29,$02,$D0,$06,$20,$E4,$CD,$4C ; CD6B 29 02 D0 06 20 E4 CD 4C
        .byte   $78,$CD,$20,$94,$CD,$B0,$17,$C6 ; CD73 78 CD 20 94 CD B0 17 C6
        .byte   $2B,$D0,$EB,$A5,$AA,$29,$04,$F0 ; CD7B 2B D0 EB A5 AA 29 04 F0
        .byte   $06,$20,$94,$CD,$4C,$8D,$CD,$20 ; CD83 06 20 94 CD 4C 8D CD 20
        .byte   $E4,$CD,$A5,$06,$85,$0C,$4C,$E2 ; CD8B E4 CD A5 06 85 0C 4C E2
        .byte   $CC,$A6,$2B,$BD,$20,$04,$30,$02 ; CD93 CC A6 2B BD 20 04 30 02
        .byte   $18,$60,$BC,$00,$04,$B9,$00,$F9 ; CD9B 18 60 BC 00 04 B9 00 F9
        .byte   $85,$08,$B9,$00,$FA,$85,$09,$BD ; CDA3 85 08 B9 00 FA 85 09 BD
        .byte   $A0,$06,$18,$69,$02,$A8,$B1,$08 ; CDAB A0 06 18 69 02 A8 B1 08
        .byte   $F0,$03,$4C,$2C,$CE,$5E,$20,$04 ; CDB3 F0 03 4C 2C CE 5E 20 04
        .byte   $60,$A6,$2B,$BD,$20,$04,$30,$02 ; CDBB 60 A6 2B BD 20 04 30 02
        .byte   $18,$60,$BC,$00,$04,$B9,$80,$F9 ; CDC3 18 60 BC 00 04 B9 80 F9
        .byte   $85,$08,$B9,$80,$FA,$85,$09,$BD ; CDCB 85 08 B9 80 FA 85 09 BD
        .byte   $A0,$06,$18,$69,$02,$A8,$B1,$08 ; CDD3 A0 06 18 69 02 A8 B1 08
        .byte   $F0,$03,$4C,$3E,$CF,$5E,$20,$04 ; CDDB F0 03 4C 3E CF 5E 20 04
        .byte   $60,$A6,$2B,$BD,$20,$04,$30,$02 ; CDE3 60 A6 2B BD 20 04 30 02
        .byte   $18,$60,$BC,$00,$04,$B9,$00,$F9 ; CDEB 18 60 BC 00 04 B9 00 F9
        .byte   $85,$08,$B9,$00,$FA,$85,$09,$BD ; CDF3 85 08 B9 00 FA 85 09 BD
        .byte   $A0,$06,$48,$FE,$80,$06,$A0,$01 ; CDFB A0 06 48 FE 80 06 A0 01
        .byte   $B1,$08,$DD,$80,$06,$B0,$15,$A9 ; CE03 B1 08 DD 80 06 B0 15 A9
        .byte   $00,$9D,$80,$06,$FE,$A0,$06,$88 ; CE0B 00 9D 80 06 FE A0 06 88
        .byte   $B1,$08,$DD,$A0,$06,$B0,$05,$A9 ; CE13 B1 08 DD A0 06 B0 05 A9
        .byte   $00,$9D,$A0,$06,$68,$18,$69,$02 ; CE1B 00 9D A0 06 68 18 69 02
        .byte   $A8,$B1,$08,$D0,$04,$5E,$20,$04 ; CE23 A8 B1 08 D0 04 5E 20 04
        .byte   $60,$A8,$E0,$01,$B0,$15,$A5,$4B ; CE2B 60 A8 E0 01 B0 15 A5 4B
        .byte   $F0,$0B,$C6,$4B,$A5,$1C,$29,$02 ; CE33 F0 0B C6 4B A5 1C 29 02
        .byte   $F0,$03,$4C,$F2,$CE,$A5,$F9,$D0 ; CE3B F0 03 4C F2 CE A5 F9 D0
        .byte   $F9,$F0,$12,$D0,$10,$AD,$A8,$05 ; CE43 F9 F0 12 D0 10 AD A8 05
        .byte   $F0,$0B,$A5,$1C,$29,$02,$D0,$02 ; CE4B F0 0B A5 1C 29 02 D0 02
        .byte   $A0,$18,$CE,$A8,$05,$B9,$00,$80 ; CE53 A0 18 CE A8 05 B9 00 80
        .byte   $85,$08,$B9,$00,$82,$85,$09,$A9 ; CE5B 85 08 B9 00 82 85 09 A9
        .byte   $00,$85,$03,$A0,$00,$B1,$08,$85 ; CE63 00 85 03 A0 00 B1 08 85
        .byte   $04,$C8,$B1,$08,$A8,$B9,$00,$84 ; CE6B 04 C8 B1 08 A8 B9 00 84
        .byte   $85,$0A,$B9,$00,$85,$85,$0B,$38 ; CE73 85 0A B9 00 85 85 0B 38
        .byte   $BD,$60,$04,$E5,$1F,$85,$00,$BD ; CE7B BD 60 04 E5 1F 85 00 BD
        .byte   $40,$04,$E5,$20,$BD,$A0,$04,$85 ; CE83 40 04 E5 20 BD A0 04 85
        .byte   $01,$BD,$20,$04,$29,$40,$85,$02 ; CE8B 01 BD 20 04 29 40 85 02
        .byte   $A9,$02,$85,$07,$A6,$06,$A4,$07 ; CE93 A9 02 85 07 A6 06 A4 07
        .byte   $B1,$08,$9D,$01,$02,$18,$B1,$0A ; CE9B B1 08 9D 01 02 18 B1 0A
        .byte   $65,$01,$9D,$00,$02,$C8,$A5,$03 ; CEA3 65 01 9D 00 02 C8 A5 03
        .byte   $F0,$08,$B1,$08,$29,$F0,$05,$03 ; CEAB F0 08 B1 08 29 F0 05 03
        .byte   $D0,$02,$B1,$08,$45,$02,$9D,$02 ; CEB3 D0 02 B1 08 45 02 9D 02
        .byte   $02,$A5,$02,$F0,$09,$B1,$0A,$A8 ; CEBB 02 A5 02 F0 09 B1 0A A8
        .byte   $B9,$00,$86,$4C,$CB,$CE,$B1,$0A ; CEC3 B9 00 86 4C CB CE B1 0A
        .byte   $18,$30,$06,$65,$00,$90,$0D,$B0 ; CECB 18 30 06 65 00 90 0D B0
        .byte   $04,$65,$00,$B0,$07,$A9,$F8,$9D ; CED3 04 65 00 B0 07 A9 F8 9D
        .byte   $00,$02,$D0,$0B,$9D,$03,$02,$18 ; CEDB 00 02 D0 0B 9D 03 02 18
        .byte   $8A,$69,$04,$85,$06,$F0,$0A,$E6 ; CEE3 8A 69 04 85 06 F0 0A E6
        .byte   $07,$E6,$07,$C6,$04,$D0,$A5,$18 ; CEEB 07 E6 07 C6 04 D0 A5 18
        .byte   $60,$38,$60,$A6,$2B,$BD,$20,$04 ; CEF3 60 38 60 A6 2B BD 20 04
        .byte   $30,$02,$18,$60,$BC,$00,$04,$B9 ; CEFB 30 02 18 60 BC 00 04 B9
        .byte   $80,$F9,$85,$08,$B9,$80,$FA,$85 ; CF03 80 F9 85 08 B9 80 FA 85
        .byte   $09,$BD,$A0,$06,$48,$FE,$80,$06 ; CF0B 09 BD A0 06 48 FE 80 06
        .byte   $A0,$01,$B1,$08,$DD,$80,$06,$B0 ; CF13 A0 01 B1 08 DD 80 06 B0
        .byte   $15,$A9,$00,$9D,$80,$06,$FE,$A0 ; CF1B 15 A9 00 9D 80 06 FE A0
        .byte   $06,$88,$B1,$08,$DD,$A0,$06,$B0 ; CF23 06 88 B1 08 DD A0 06 B0
        .byte   $05,$A9,$00,$9D,$A0,$06,$68,$18 ; CF2B 05 A9 00 9D A0 06 68 18
        .byte   $69,$02,$A8,$B1,$08,$D0,$04,$5E ; CF33 69 02 A8 B1 08 D0 04 5E
        .byte   $20,$04,$60,$A8,$BD,$20,$04,$29 ; CF3B 20 04 60 A8 BD 20 04 29
        .byte   $20,$D0,$12,$B9,$00,$81,$85,$08 ; CF43 20 D0 12 B9 00 81 85 08
        .byte   $B9,$00,$83,$85,$09,$BD,$00,$01 ; CF4B B9 00 83 85 09 BD 00 01
        .byte   $85,$03,$4C,$66,$CE,$18,$60,$AD ; CF53 85 03 4C 66 CE 18 60 AD
        .byte   $C0,$06,$85,$00,$A6,$06,$A9,$01 ; CF5B C0 06 85 00 A6 06 A9 01
        .byte   $85,$02,$A9,$18,$85,$01,$20,$A5 ; CF63 85 02 A9 18 85 01 20 A5
        .byte   $CF,$B0,$36,$A4,$A9,$F0,$12,$B9 ; CF6B CF B0 36 A4 A9 F0 12 B9
        .byte   $9B,$00,$85,$00,$A9,$00,$85,$02 ; CF73 9B 00 85 00 A9 00 85 02
        .byte   $A9,$10,$85,$01,$20,$A5,$CF,$B0 ; CF7B A9 10 85 01 20 A5 CF B0
        .byte   $20,$A5,$B1,$F0,$1C,$AD,$C1,$06 ; CF83 20 A5 B1 F0 1C AD C1 06
        .byte   $85,$00,$A9,$03,$A4,$B3,$C0,$08 ; CF8B 85 00 A9 03 A4 B3 C0 08
        .byte   $F0,$04,$C0,$0D,$D0,$02,$A9,$01 ; CF93 F0 04 C0 0D D0 02 A9 01
        .byte   $85,$02,$A9,$28,$85,$01,$20,$A5 ; CF9B 85 02 A9 28 85 01 20 A5
        .byte   $CF,$60,$A0,$06,$B9,$E2,$CF,$9D ; CFA3 CF 60 A0 06 B9 E2 CF 9D
        .byte   $00,$02,$38,$A5,$00,$E9,$04,$B0 ; CFAB 00 02 38 A5 00 E9 04 B0
        .byte   $0E,$A6,$00,$A9,$00,$85,$00,$BD ; CFB3 0E A6 00 A9 00 85 00 BD
        .byte   $E9,$CF,$A6,$06,$4C,$C6,$CF,$85 ; CFBB E9 CF A6 06 4C C6 CF 85
        .byte   $00,$A9,$87,$9D,$01,$02,$A5,$02 ; CFC3 00 A9 87 9D 01 02 A5 02
        .byte   $9D,$02,$02,$A5,$01,$9D,$03,$02 ; CFCB 9D 02 02 A5 01 9D 03 02
        .byte   $E8,$E8,$E8,$E8,$86,$06,$F0,$05 ; CFD3 E8 E8 E8 E8 86 06 F0 05
        .byte   $88,$10,$C9,$18,$60,$38,$60,$18 ; CFDB 88 10 C9 18 60 38 60 18
        .byte   $20,$28,$30,$38,$40,$48,$8B,$8A ; CFE3 20 28 30 38 40 48 8B 8A
        .byte   $89,$88                         ; CFEB 89 88
; ----------------------------------------------------------------------------
; NMI vector target observed in the startup trace.
nmi_handler:
        pha                                     ; CFED 48
        php                                     ; CFEE 08
        txa                                     ; CFEF 8A
        pha                                     ; CFF0 48
        tya                                     ; CFF1 98
        pha                                     ; CFF2 48
        lda     $1D                             ; CFF3 A5 1D
        beq     LCFFA                           ; CFF5 F0 03
        .byte   $4C,$8A,$D0                     ; CFF7 4C 8A D0
; ----------------------------------------------------------------------------
LCFFA:
        lda     $F7                             ; CFFA A5 F7
        and     #$7C                            ; CFFC 29 7C
        sta     $F7                             ; CFFE 85 F7
        sta     PPUCTRL                         ; D000 8D 00 20
        lda     $F8                             ; D003 A5 F8
        and     #$E7                            ; D005 29 E7
        sta     $F8                             ; D007 85 F8
        sta     PPUMASK                         ; D009 8D 01 20
        lda     PPUSTATUS                       ; D00C AD 02 20
        lda     #$00                            ; D00F A9 00
        sta     OAMADDR                         ; D011 8D 03 20
        lda     #$02                            ; D014 A9 02
        sta     OAMDMA                          ; D016 8D 14 40
        lda     $1B                             ; D019 A5 1B
        beq     LD020                           ; D01B F0 03
        .byte   $20,$18,$D1                     ; D01D 20 18 D1
; ----------------------------------------------------------------------------
LD020:
        jsr     LD0F2                           ; D020 20 F2 D0
        lda     $47                             ; D023 A5 47
        beq     LD02A                           ; D025 F0 03
        .byte   $20,$DC,$D1                     ; D027 20 DC D1
; ----------------------------------------------------------------------------
LD02A:
        lda     $51                             ; D02A A5 51
        beq     LD031                           ; D02C F0 03
        .byte   $20,$F6,$D1                     ; D02E 20 F6 D1
; ----------------------------------------------------------------------------
LD031:
        lda     PPUSTATUS                       ; D031 AD 02 20
        lda     #$00                            ; D034 A9 00
        sta     $01                             ; D036 85 01
        lda     $1F                             ; D038 A5 1F
        sta     $00                             ; D03A 85 00
        lda     $B8                             ; D03C A5 B8
        beq     LD04F                           ; D03E F0 0F
        .byte   $38,$A5,$00,$E5,$B8,$85,$00,$A9 ; D040 38 A5 00 E5 B8 85 00 A9
        .byte   $00,$E5,$B9,$29,$01,$85,$01     ; D048 00 E5 B9 29 01 85 01
; ----------------------------------------------------------------------------
LD04F:
        lda     $00                             ; D04F A5 00
        sta     PPUSCROLL                       ; D051 8D 05 20
        lda     $22                             ; D054 A5 22
        sta     $00                             ; D056 85 00
        lda     $B6                             ; D058 A5 B6
        beq     LD063                           ; D05A F0 07
        .byte   $38,$A5,$00,$E5,$B6,$85,$00     ; D05C 38 A5 00 E5 B6 85 00
; ----------------------------------------------------------------------------
LD063:
        lda     $00                             ; D063 A5 00
        sta     PPUSCROLL                       ; D065 8D 05 20
        lda     $F8                             ; D068 A5 F8
        ora     #$1E                            ; D06A 09 1E
        sta     $F8                             ; D06C 85 F8
        sta     PPUMASK                         ; D06E 8D 01 20
        lda     $F7                             ; D071 A5 F7
        ora     #$80                            ; D073 09 80
        sta     $F7                             ; D075 85 F7
        lda     $20                             ; D077 A5 20
        eor     $01                             ; D079 45 01
        and     #$01                            ; D07B 29 01
        ora     $F7                             ; D07D 05 F7
        ora     $AE                             ; D07F 05 AE
        sta     $F7                             ; D081 85 F7
        sta     PPUCTRL                         ; D083 8D 00 20
        sta     $1D                             ; D086 85 1D
        inc     $1C                             ; D088 E6 1C
; Check whether a PRG bank switch is in progress.
nmi_audio_dispatch:
        lda     prg_switch_in_progress          ; D08A A5 68
        beq     nmi_select_audio_bank           ; D08C F0 04
; Increment the pending audio flag. Static decode.
nmi_defer_audio:
        inc     audio_update_pending            ; D08E E6 67
        bne     finish_nmi                      ; D090 D0 31
; Normal NMI audio path observed in Mesen.
nmi_select_audio_bank:
        lda     #$0C                            ; D092 A9 0C
        sta     mmc1_prg_serial                 ; D094 8D F0 FF
        lsr     a                               ; D097 4A
        sta     mmc1_prg_serial                 ; D098 8D F0 FF
        lsr     a                               ; D09B 4A
        sta     mmc1_prg_serial                 ; D09C 8D F0 FF
        lsr     a                               ; D09F 4A
        sta     mmc1_prg_serial                 ; D0A0 8D F0 FF
        lsr     a                               ; D0A3 4A
        sta     mmc1_prg_serial                 ; D0A4 8D F0 FF
        jsr     L8000                           ; D0A7 20 00 80
LD0AA:
        ldx     audio_queue_count               ; D0AA A6 66
        beq     nmi_restore_prg_bank            ; D0AC F0 10
        lda     audio_queue_minus_one,x         ; D0AE BD 7F 05
        cmp     #$FD                            ; D0B1 C9 FD
        bne     send_nmi_audio_command          ; D0B3 D0 02
        ldy     #$A0                            ; D0B5 A0 A0
; Call bank $0C:$8003. Observed twice in the natural NMI trace.
send_nmi_audio_command:
        jsr     L8003                           ; D0B7 20 03 80
        dec     audio_queue_count               ; D0BA C6 66
        bne     LD0AA                           ; D0BC D0 EC
; Restore the bank saved in current_prg_bank.
nmi_restore_prg_bank:
        lda     current_prg_bank                ; D0BE A5 29
        jsr     select_prg_bank                 ; D0C0 20 00 C0
finish_nmi:
        lda     $0480                           ; D0C3 AD 80 04
        eor     $4A                             ; D0C6 45 4A
        adc     $1C                             ; D0C8 65 1C
        lsr     a                               ; D0CA 4A
        sta     $4A                             ; D0CB 85 4A
        pla                                     ; D0CD 68
        tay                                     ; D0CE A8
        pla                                     ; D0CF 68
        tax                                     ; D0D0 AA
        plp                                     ; D0D1 28
        pla                                     ; D0D2 68
        rti                                     ; D0D3 40

; ----------------------------------------------------------------------------
        .byte   $A2,$01,$8E,$16,$40,$CA,$8E,$16 ; D0D4 A2 01 8E 16 40 CA 8E 16
        .byte   $40,$E8,$A0,$08,$BD,$16,$40,$85 ; D0DC 40 E8 A0 08 BD 16 40 85
        .byte   $27,$4A,$05,$27,$4A,$76,$23,$88 ; D0E4 27 4A 05 27 4A 76 23 88
        .byte   $D0,$F2,$CA,$10,$ED,$60         ; D0EC D0 F2 CA 10 ED 60
; ----------------------------------------------------------------------------
LD0F2:
        ldy     #$3F                            ; D0F2 A0 3F
        sty     PPUADDR                         ; D0F4 8C 06 20
        ldx     #$00                            ; D0F7 A2 00
        stx     PPUADDR                         ; D0F9 8E 06 20
LD0FC:
        lda     $0356,x                         ; D0FC BD 56 03
        sta     PPUDATA                         ; D0FF 8D 07 20
        inx                                     ; D102 E8
        cpx     #$20                            ; D103 E0 20
        bne     LD0FC                           ; D105 D0 F5
        sty     PPUADDR                         ; D107 8C 06 20
        lda     #$00                            ; D10A A9 00
        sta     PPUADDR                         ; D10C 8D 06 20
        sta     PPUADDR                         ; D10F 8D 06 20
        sta     PPUADDR                         ; D112 8D 06 20
        sta     $3A                             ; D115 85 3A
        rts                                     ; D117 60

; ----------------------------------------------------------------------------
        .byte   $10,$03,$4C,$7E,$D1,$A0,$00,$84 ; D118 10 03 4C 7E D1 A0 00 84
        .byte   $00,$98,$0A,$0A,$0A,$0A,$AA,$A9 ; D120 00 98 0A 0A 0A 0A AA A9
        .byte   $04,$85,$01,$B9,$00,$03,$85,$0B ; D128 04 85 01 B9 00 03 85 0B
        .byte   $B9,$04,$03,$85,$0A,$C9,$80,$90 ; D130 B9 04 03 85 0A C9 80 90
        .byte   $0C,$A5,$0B,$29,$03,$C9,$03,$D0 ; D138 0C A5 0B 29 03 C9 03 D0
        .byte   $04,$A9,$02,$85,$01,$B9,$08,$03 ; D140 04 A9 02 85 01 B9 08 03
        .byte   $8D,$06,$20,$B9,$0C,$03,$8D,$06 ; D148 8D 06 20 B9 0C 03 8D 06
        .byte   $20,$B9,$50,$03,$8D,$07,$20,$A5 ; D150 20 B9 50 03 8D 07 20 A5
        .byte   $0B,$8D,$06,$20,$18,$A5,$0A,$8D ; D158 0B 8D 06 20 18 A5 0A 8D
        .byte   $06,$20,$69,$20,$85,$0A,$A0,$04 ; D160 06 20 69 20 85 0A A0 04
        .byte   $BD,$10,$03,$8D,$07,$20,$E8,$88 ; D168 BD 10 03 8D 07 20 E8 88
        .byte   $D0,$F6,$C6,$01,$D0,$E1,$A4,$00 ; D170 D0 F6 C6 01 D0 E1 A4 00
        .byte   $C8,$C6,$1B,$D0,$A2,$60,$A2,$00 ; D178 C8 C6 1B D0 A2 60 A2 00
        .byte   $86,$1B,$AD,$00,$03,$8D,$06,$20 ; D180 86 1B AD 00 03 8D 06 20
        .byte   $AD,$01,$03,$8D,$06,$20,$BD,$02 ; D188 AD 01 03 8D 06 20 BD 02
        .byte   $03,$8D,$07,$20,$E8,$8A,$29,$07 ; D190 03 8D 07 20 E8 8A 29 07
        .byte   $D0,$F4,$18,$AD,$01,$03,$69,$20 ; D198 D0 F4 18 AD 01 03 69 20
        .byte   $8D,$01,$03,$AD,$12,$03,$8D,$06 ; D1A0 8D 01 03 AD 12 03 8D 06
        .byte   $20,$AD,$13,$03,$8D,$06,$20,$AD ; D1A8 20 AD 13 03 8D 06 20 AD
        .byte   $07,$20,$AD,$07,$20,$A4,$1B,$2D ; D1B0 07 20 AD 07 20 A4 1B 2D
        .byte   $14,$03,$19,$15,$03,$48,$AD,$12 ; D1B8 14 03 19 15 03 48 AD 12
        .byte   $03,$8D,$06,$20,$AD,$13,$03,$8D ; D1C0 03 8D 06 20 AD 13 03 8D
        .byte   $06,$20,$68,$8D,$07,$20,$E6,$1B ; D1C8 06 20 68 8D 07 20 E6 1B
        .byte   $EE,$13,$03,$E0,$10,$D0,$AB,$A9 ; D1D0 EE 13 03 E0 10 D0 AB A9
        .byte   $00,$85,$1B,$60,$AD,$B6,$03,$8D ; D1D8 00 85 1B 60 AD B6 03 8D
        .byte   $06,$20,$AD,$B7,$03,$8D,$06,$20 ; D1E0 06 20 AD B7 03 8D 06 20
        .byte   $A2,$00,$BD,$B8,$03,$8D,$07,$20 ; D1E8 A2 00 BD B8 03 8D 07 20
        .byte   $E8,$C6,$47,$D0,$F5,$60,$A5,$F7 ; D1F0 E8 C6 47 D0 F5 60 A5 F7
        .byte   $09,$04,$8D,$00,$20,$A5,$54,$D0 ; D1F8 09 04 8D 00 20 A5 54 D0
        .byte   $65,$A4,$51,$30,$25,$B9,$B5,$03 ; D200 65 A4 51 30 25 B9 B5 03
        .byte   $8D,$06,$20,$B9,$BB,$03,$8D,$06 ; D208 8D 06 20 B9 BB 03 8D 06
        .byte   $20,$B9,$C1,$03,$8D,$07,$20,$18 ; D210 20 B9 C1 03 8D 07 20 18
        .byte   $69,$01,$8D,$07,$20,$88,$D0,$E5 ; D218 69 01 8D 07 20 88 D0 E5
        .byte   $84,$51,$A5,$F7,$29,$FB,$8D,$00 ; D220 84 51 A5 F7 29 FB 8D 00
        .byte   $20,$60,$98,$29,$7F,$A8,$A9,$02 ; D228 20 60 98 29 7F A8 A9 02
        .byte   $85,$00,$A9,$E4,$85,$01,$B9,$B5 ; D230 85 00 A9 E4 85 01 B9 B5
        .byte   $03,$8D,$06,$20,$B9,$BB,$03,$8D ; D238 03 8D 06 20 B9 BB 03 8D
        .byte   $06,$20,$A9,$02,$85,$02,$A5,$01 ; D240 06 20 A9 02 85 02 A5 01
        .byte   $8D,$07,$20,$E6,$01,$C6,$02,$D0 ; D248 8D 07 20 E6 01 C6 02 D0
        .byte   $F5,$C6,$00,$F0,$0C,$18,$B9,$BB ; D250 F5 C6 00 F0 0C 18 B9 BB
        .byte   $03,$69,$01,$99,$BB,$03,$4C,$36 ; D258 03 69 01 99 BB 03 4C 36
        .byte   $D2,$88,$D0,$CA,$F0,$BA,$10,$18 ; D260 D2 88 D0 CA F0 BA 10 18
        .byte   $AD,$B6,$03,$8D,$06,$20,$AE,$BC ; D268 AD B6 03 8D 06 20 AE BC
        .byte   $03,$CA,$CA,$8E,$06,$20,$AD,$07 ; D270 03 CA CA 8E 06 20 AD 07
        .byte   $20,$AD,$07,$20,$AA,$4C,$82,$D2 ; D278 20 AD 07 20 AA 4C 82 D2
        .byte   $A2,$20,$A0,$02,$AD,$B6,$03,$8D ; D280 A2 20 A0 02 AD B6 03 8D
        .byte   $06,$20,$AD,$BC,$03,$8D,$06,$20 ; D288 06 20 AD BC 03 8D 06 20
        .byte   $8E,$07,$20,$E8,$8E,$07,$20,$E8 ; D290 8E 07 20 E8 8E 07 20 E8
        .byte   $EE,$BC,$03,$88,$D0,$E6,$AD,$C2 ; D298 EE BC 03 88 D0 E6 AD C2
        .byte   $03,$8D,$06,$20,$AD,$C8,$03,$8D ; D2A0 03 8D 06 20 AD C8 03 8D
        .byte   $06,$20,$A5,$54,$10,$1B,$AD,$07 ; D2A8 06 20 A5 54 10 1B AD 07
        .byte   $20,$AD,$07,$20,$85,$00,$AD,$D4 ; D2B0 20 AD 07 20 85 00 AD D4
        .byte   $03,$49,$FF,$4A,$4A,$25,$00,$0A ; D2B8 03 49 FF 4A 4A 25 00 0A
        .byte   $0A,$8D,$CE,$03,$A5,$00,$4C,$CF ; D2C0 0A 8D CE 03 A5 00 4C CF
        .byte   $D2,$AD,$07,$20,$AD,$07,$20,$2D ; D2C8 D2 AD 07 20 AD 07 20 2D
        .byte   $D4,$03,$0D,$CE,$03,$AA,$AD,$C2 ; D2D0 D4 03 0D CE 03 AA AD C2
        .byte   $03,$8D,$06,$20,$AD,$C8,$03,$8D ; D2D8 03 8D 06 20 AD C8 03 8D
        .byte   $06,$20,$8E,$07,$20,$84,$54,$4C ; D2E0 06 20 8E 07 20 84 54 4C
        .byte   $20,$D2,$A5,$A9,$0A,$0A,$AA,$E8 ; D2E8 20 D2 A5 A9 0A 0A AA E8
        .byte   $A0,$01,$BD,$FF,$D2,$99,$66,$03 ; D2F0 A0 01 BD FF D2 99 66 03
        .byte   $C8,$E8,$C0,$04,$D0,$F4,$60,$0F ; D2F8 C8 E8 C0 04 D0 F4 60 0F
        .byte   $0F,$2C,$11,$0F,$0F,$28,$15,$0F ; D300 0F 2C 11 0F 0F 28 15 0F
        .byte   $0F,$30,$11,$0F,$0F,$30,$19,$0F ; D308 0F 30 11 0F 0F 30 19 0F
        .byte   $0F,$30,$00,$0F,$0F,$34,$25,$0F ; D310 0F 30 00 0F 0F 34 25 0F
        .byte   $0F,$34,$14,$0F,$0F,$37,$18,$0F ; D318 0F 34 14 0F 0F 37 18 0F
        .byte   $0F,$30,$26,$0F,$0F,$30,$16,$0F ; D320 0F 30 26 0F 0F 30 16 0F
        .byte   $0F,$30,$16,$0F,$0F,$30,$16,$A9 ; D328 0F 30 16 0F 0F 30 16 A9
        .byte   $26,$20,$51,$C0,$A9,$00,$85,$3D ; D330 26 20 51 C0 A9 00 85 3D
        .byte   $85,$36,$A9,$02,$85,$2C,$20,$A5 ; D338 85 36 A9 02 85 2C 20 A5
        .byte   $D3,$A9,$01,$8D,$A0,$06,$A9,$6F ; D340 D3 A9 01 8D A0 06 A9 6F
        .byte   $85,$4B,$A9,$01,$8D,$40,$06,$A9 ; D348 85 4B A9 01 8D 40 06 A9
        .byte   $40,$8D,$60,$06,$A9,$00,$8D,$00 ; D350 40 8D 60 06 A9 00 8D 00
        .byte   $06,$A9,$90,$8D,$20,$06,$4E,$2F ; D358 06 A9 90 8D 20 06 4E 2F
        .byte   $04,$A9,$00,$85,$AA,$A2,$0E,$BD ; D360 04 A9 00 85 AA A2 0E BD
        .byte   $20,$04,$10,$06,$CA,$E0,$01,$D0 ; D368 20 04 10 06 CA E0 01 D0
        .byte   $F6,$60,$A9,$80,$9D,$20,$04,$A9 ; D370 F6 60 A9 80 9D 20 04 A9
        .byte   $24,$9D,$00,$04,$AD,$40,$04,$9D ; D378 24 9D 00 04 AD 40 04 9D
        .byte   $40,$04,$AD,$60,$04,$9D,$60,$04 ; D380 40 04 AD 60 04 9D 60 04
        .byte   $AD,$A0,$04,$9D,$A0,$04,$A9,$08 ; D388 AD A0 04 9D A0 04 A9 08
        .byte   $9D,$60,$06,$A9,$00,$9D,$40,$06 ; D390 9D 60 06 A9 00 9D 40 06
        .byte   $9D,$20,$06,$9D,$00,$06,$9D,$80 ; D398 9D 20 06 9D 00 06 9D 80
        .byte   $06,$9D,$A0,$06,$60,$A6,$2C,$18 ; D3A0 06 9D A0 06 60 A6 2C 18
        .byte   $BD,$D1,$D3,$65,$3D,$CD,$00,$04 ; D3A8 BD D1 D3 65 3D CD 00 04
        .byte   $F0,$08,$A2,$00,$8E,$A0,$06,$8E ; D3B0 F0 08 A2 00 8E A0 06 8E
        .byte   $80,$06,$8D,$00,$04,$A5,$36,$F0 ; D3B8 80 06 8D 00 04 A5 36 F0
        .byte   $03,$C6,$36,$60,$A9,$00,$85,$3D ; D3C0 03 C6 36 60 A9 00 85 3D
        .byte   $A6,$2C,$BD,$D1,$D3,$8D,$00,$04 ; D3C8 A6 2C BD D1 D3 8D 00 04
        .byte   $60,$1A,$19,$18,$00,$04,$08,$0C ; D3D0 60 1A 19 18 00 04 08 0C
        .byte   $10,$14,$1B,$1F,$26,$B9,$4C,$D4 ; D3D8 10 14 1B 1F 26 B9 4C D4
        .byte   $9D,$00,$04,$AD,$20,$04,$29,$40 ; D3E0 9D 00 04 AD 20 04 29 40
        .byte   $08,$19,$5E,$D4,$9D,$20,$04,$28 ; D3E8 08 19 5E D4 9D 20 04 28
        .byte   $D0,$15,$38,$AD,$60,$04,$F9,$70 ; D3F0 D0 15 38 AD 60 04 F9 70
        .byte   $D4,$9D,$60,$04,$AD,$40,$04,$E9 ; D3F8 D4 9D 60 04 AD 40 04 E9
        .byte   $00,$9D,$40,$04,$4C,$19,$D4,$18 ; D400 00 9D 40 04 4C 19 D4 18
        .byte   $AD,$60,$04,$79,$70,$D4,$9D,$60 ; D408 AD 60 04 79 70 D4 9D 60
        .byte   $04,$AD,$40,$04,$69,$00,$9D,$40 ; D410 04 AD 40 04 69 00 9D 40
        .byte   $04,$AD,$A0,$04,$9D,$A0,$04,$B9 ; D418 04 AD A0 04 9D A0 04 B9
        .byte   $82,$D4,$9D,$20,$06,$B9,$94,$D4 ; D420 82 D4 9D 20 06 B9 94 D4
        .byte   $9D,$00,$06,$B9,$A6,$D4,$9D,$60 ; D428 9D 00 06 B9 A6 D4 9D 60
        .byte   $06,$B9,$B8,$D4,$9D,$40,$06,$B9 ; D430 06 B9 B8 D4 9D 40 06 B9
        .byte   $CA,$D4,$9D,$90,$05,$A9,$00,$9D ; D438 CA D4 9D 90 05 A9 00 9D
        .byte   $A0,$06,$9D,$80,$06,$9D,$E0,$04 ; D440 A0 06 9D 80 06 9D E0 04
        .byte   $9D,$C0,$06,$60,$23,$30,$31,$32 ; D448 9D C0 06 60 23 30 31 32
        .byte   $33,$34,$35,$36,$37,$38,$39,$3A ; D450 33 34 35 36 37 38 39 3A
        .byte   $2F,$3E,$3F,$74,$79,$7C,$81,$83 ; D458 2F 3E 3F 74 79 7C 81 83
        .byte   $83,$82,$87,$83,$83,$81,$82,$82 ; D460 83 82 87 83 83 81 82 82
        .byte   $82,$86,$81,$82,$80,$80,$80,$80 ; D468 82 86 81 82 80 80 80 80
        .byte   $10,$00,$10,$00,$10,$10,$10,$00 ; D470 10 00 10 00 10 10 10 00
        .byte   $00,$20,$20,$00,$00,$00,$00,$00 ; D478 00 20 20 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$71 ; D480 00 00 00 00 00 00 00 71
        .byte   $00,$00,$0F,$00,$00,$27,$00,$00 ; D488 00 00 0F 00 00 27 00 00
        .byte   $00,$00,$00,$00,$04,$00,$00,$00 ; D490 00 00 00 00 04 00 00 00
        .byte   $01,$04,$04,$00,$00,$00,$00,$01 ; D498 01 04 04 00 00 00 00 01
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; D4A0 00 00 00 00 00 00 00 00
        .byte   $40,$00,$00,$AA,$00,$00,$00,$41 ; D4A8 40 00 00 AA 00 00 00 41
        .byte   $00,$76,$00,$00,$00,$C0,$00,$00 ; D4B0 00 76 00 00 00 C0 00 00
        .byte   $00,$00,$00,$00,$02,$02,$00,$00 ; D4B8 00 00 00 00 02 02 00 00
        .byte   $00,$00,$00,$03,$00,$00,$00,$FE ; D4C0 00 00 00 03 00 00 00 FE
        .byte   $00,$00,$01,$01,$02,$04,$02,$01 ; D4C8 00 00 01 01 02 04 02 01
        .byte   $02,$02,$00,$00,$00,$00,$02,$00 ; D4D0 02 02 00 00 00 00 02 00
        .byte   $00,$00,$00,$00,$00,$20,$40,$60 ; D4D8 00 00 00 00 00 20 40 60
        .byte   $80,$0E,$12,$12,$12,$0A,$16,$2E ; D4E0 80 0E 12 12 12 0A 16 2E
        .byte   $0E,$12,$16,$09,$2E,$0A,$16,$0E ; D4E8 0E 12 16 09 2E 0A 16 0E
        .byte   $0C,$0A,$1E,$1E,$26,$46,$02,$06 ; D4F0 0C 0A 1E 1E 26 46 02 06
        .byte   $06,$06,$06,$06,$06,$06,$06,$06 ; D4F8 06 06 06 06 06 06 06 06
        .byte   $06,$0C,$10,$10,$10,$08,$14,$2C ; D500 06 0C 10 10 10 08 14 2C
        .byte   $0C,$10,$14,$04,$2C,$08,$14,$0C ; D508 0C 10 14 04 2C 08 14 0C
        .byte   $0A,$08,$1C,$1C,$24,$44,$02,$04 ; D510 0A 08 1C 1C 24 44 02 04
        .byte   $04,$04,$04,$04,$04,$04,$04,$04 ; D518 04 04 04 04 04 04 04 04
        .byte   $04,$10,$14,$14,$14,$0C,$18,$30 ; D520 04 10 14 14 14 0C 18 30
        .byte   $10,$14,$18,$08,$30,$0C,$18,$10 ; D528 10 14 18 08 30 0C 18 10
        .byte   $0E,$0A,$20,$20,$28,$48,$02,$08 ; D530 0E 0A 20 20 28 48 02 08
        .byte   $08,$08,$08,$08,$08,$08,$08,$08 ; D538 08 08 08 08 08 08 08 08
        .byte   $08,$14,$18,$18,$18,$10,$1C,$34 ; D540 08 14 18 18 18 10 1C 34
        .byte   $14,$18,$1C,$0C,$34,$10,$1C,$14 ; D548 14 18 1C 0C 34 10 1C 14
        .byte   $12,$10,$24,$24,$2C,$4C,$02,$0C ; D550 12 10 24 24 2C 4C 02 0C
        .byte   $0C,$0C,$0C,$0C,$0C,$0C,$0C,$0C ; D558 0C 0C 0C 0C 0C 0C 0C 0C
        .byte   $0C,$18,$1C,$1C,$1C,$14,$20,$38 ; D560 0C 18 1C 1C 1C 14 20 38
        .byte   $18,$1C,$20,$10,$38,$14,$20,$18 ; D568 18 1C 20 10 38 14 20 18
        .byte   $16,$14,$28,$28,$30,$50,$02,$10 ; D570 16 14 28 28 30 50 02 10
        .byte   $10,$10,$10,$10,$10,$10,$10,$10 ; D578 10 10 10 10 10 10 10 10
        .byte   $10,$18,$14,$10,$0C,$0C,$10,$28 ; D580 10 18 14 10 0C 0C 10 28
        .byte   $10,$1E,$18,$28,$30,$14,$24,$0C ; D588 10 1E 18 28 30 14 24 0C
        .byte   $10,$18,$10,$20,$38,$18,$18,$08 ; D590 10 18 10 20 38 18 18 08
        .byte   $08,$08,$08,$08,$08,$08,$08,$08 ; D598 08 08 08 08 08 08 08 08
        .byte   $08,$14,$10,$0C,$08,$08,$0C,$24 ; D5A0 08 14 10 0C 08 08 0C 24
        .byte   $0C,$1A,$14,$24,$2C,$10,$20,$08 ; D5A8 0C 1A 14 24 2C 10 20 08
        .byte   $0C,$14,$0C,$1C,$34,$14,$14,$04 ; D5B0 0C 14 0C 1C 34 14 14 04
        .byte   $04,$04,$04,$04,$04,$04,$04,$04 ; D5B8 04 04 04 04 04 04 04 04
        .byte   $04,$18,$14,$10,$0C,$0C,$10,$28 ; D5C0 04 18 14 10 0C 0C 10 28
        .byte   $10,$1E,$18,$28,$30,$14,$24,$0C ; D5C8 10 1E 18 28 30 14 24 0C
        .byte   $10,$18,$10,$20,$38,$18,$18,$08 ; D5D0 10 18 10 20 38 18 18 08
        .byte   $08,$08,$08,$08,$08,$08,$08,$08 ; D5D8 08 08 08 08 08 08 08 08
        .byte   $08,$1C,$18,$14,$10,$10,$14,$2C ; D5E0 08 1C 18 14 10 10 14 2C
        .byte   $14,$22,$1C,$2C,$34,$18,$28,$10 ; D5E8 14 22 1C 2C 34 18 28 10
        .byte   $14,$1C,$14,$24,$3C,$1C,$1C,$0C ; D5F0 14 1C 14 24 3C 1C 1C 0C
        .byte   $0C,$0C,$0C,$0C,$0C,$0C,$0C,$0C ; D5F8 0C 0C 0C 0C 0C 0C 0C 0C
        .byte   $0C,$20,$1C,$18,$14,$14,$18,$30 ; D600 0C 20 1C 18 14 14 18 30
        .byte   $18,$26,$20,$30,$38,$1C,$2C,$14 ; D608 18 26 20 30 38 1C 2C 14
        .byte   $18,$20,$18,$28,$40,$20,$20,$10 ; D610 18 20 18 28 40 20 20 10
        .byte   $10,$10,$10,$10,$10,$10,$10,$10 ; D618 10 10 10 10 10 10 10 10
        .byte   $10,$AC,$00,$04,$84,$01,$A9,$09 ; D620 10 AC 00 04 84 01 A9 09
        .byte   $20,$00,$C0,$20,$00,$86,$A9,$0D ; D628 20 00 C0 20 00 86 A9 0D
        .byte   $20,$00,$C0,$60,$A9,$09,$20,$00 ; D630 20 00 C0 60 A9 09 20 00
        .byte   $C0,$20,$03,$86,$4C,$2E,$D6,$A9 ; D638 C0 20 03 86 4C 2E D6 A9
        .byte   $09,$20,$00,$C0,$20,$06,$86,$4C ; D640 09 20 00 C0 20 06 86 4C
        .byte   $2E,$D6,$A9,$09,$20,$00,$C0,$20 ; D648 2E D6 A9 09 20 00 C0 20
        .byte   $09,$86,$4C,$2E,$D6,$A5,$2A,$29 ; D650 09 86 4C 2E D6 A5 2A 29
        .byte   $07,$20,$00,$C0,$18,$A5,$1F,$85 ; D658 07 20 00 C0 18 A5 1F 85
        .byte   $0A,$69,$FF,$85,$08,$A5,$20,$85 ; D660 0A 69 FF 85 08 A5 20 85
        .byte   $0B,$69,$00,$85,$09,$A5,$42,$29 ; D668 0B 69 00 85 09 A5 42 29
        .byte   $40,$D0,$72,$A4,$48,$F0,$18,$B9 ; D670 40 D0 72 A4 48 F0 18 B9
        .byte   $FF,$B5,$C5,$0B,$90,$11,$D0,$07 ; D678 FF B5 C5 0B 90 11 D0 07
        .byte   $B9,$FF,$B6,$C5,$0A,$90,$08,$88 ; D680 B9 FF B6 C5 0A 90 08 88
        .byte   $20,$50,$D7,$C6,$48,$D0,$E4,$A4 ; D688 20 50 D7 C6 48 D0 E4 A4
        .byte   $49,$F0,$13,$B9,$FF,$B5,$C5,$09 ; D690 49 F0 13 B9 FF B5 C5 09
        .byte   $90,$0C,$D0,$07,$B9,$FF,$B6,$C5 ; D698 90 0C D0 07 B9 FF B6 C5
        .byte   $08,$90,$03,$88,$D0,$ED,$84,$49 ; D6A0 08 90 03 88 D0 ED 84 49
        .byte   $A4,$4C,$F0,$1D,$B9,$FF,$B9,$C5 ; D6A8 A4 4C F0 1D B9 FF B9 C5
        .byte   $0B,$90,$16,$D0,$07,$B9,$3F,$BA ; D6B0 0B 90 16 D0 07 B9 3F BA
        .byte   $C5,$0A,$90,$0D,$B9,$3F,$01,$F0 ; D6B8 C5 0A 90 0D B9 3F 01 F0
        .byte   $04,$88,$20,$C9,$D7,$C6,$4C,$D0 ; D6C0 04 88 20 C9 D7 C6 4C D0
        .byte   $DF,$A4,$4D,$F0,$13,$B9,$FF,$B9 ; D6C8 DF A4 4D F0 13 B9 FF B9
        .byte   $C5,$09,$90,$0C,$D0,$07,$B9,$3F ; D6D0 C5 09 90 0C D0 07 B9 3F
        .byte   $BA,$C5,$08,$90,$03,$88,$D0,$ED ; D6D8 BA C5 08 90 03 88 D0 ED
        .byte   $84,$4D,$4C,$4A,$D7,$A4,$49,$A5 ; D6E0 84 4D 4C 4A D7 A4 49 A5
        .byte   $09,$D9,$00,$B6,$90,$10,$D0,$07 ; D6E8 09 D9 00 B6 90 10 D0 07
        .byte   $A5,$08,$D9,$00,$B7,$90,$07,$20 ; D6F0 A5 08 D9 00 B7 90 07 20
        .byte   $50,$D7,$E6,$49,$D0,$E7,$A4,$48 ; D6F8 50 D7 E6 49 D0 E7 A4 48
        .byte   $A5,$0B,$D9,$00,$B6,$90,$0C,$D0 ; D700 A5 0B D9 00 B6 90 0C D0
        .byte   $07,$A5,$0A,$D9,$00,$B7,$90,$03 ; D708 07 A5 0A D9 00 B7 90 03
        .byte   $C8,$D0,$ED,$84,$48,$A4,$4D,$A5 ; D710 C8 D0 ED 84 48 A4 4D A5
        .byte   $09,$D9,$00,$BA,$90,$15,$D0,$07 ; D718 09 D9 00 BA 90 15 D0 07
        .byte   $A5,$08,$D9,$40,$BA,$90,$0C,$B9 ; D720 A5 08 D9 40 BA 90 0C B9
        .byte   $40,$01,$F0,$03,$20,$C9,$D7,$E6 ; D728 40 01 F0 03 20 C9 D7 E6
        .byte   $4D,$D0,$E2,$A4,$4C,$A5,$0B,$D9 ; D730 4D D0 E2 A4 4C A5 0B D9
        .byte   $00,$BA,$90,$0C,$D0,$07,$A5,$0A ; D738 00 BA 90 0C D0 07 A5 0A
        .byte   $D9,$40,$BA,$90,$03,$C8,$D0,$ED ; D740 D9 40 BA 90 03 C8 D0 ED
        .byte   $84,$4C,$A9,$0E,$20,$00,$C0,$60 ; D748 84 4C A9 0E 20 00 C0 60
        .byte   $98,$A2,$0F,$DD,$00,$01,$F0,$70 ; D750 98 A2 0F DD 00 01 F0 70
        .byte   $CA,$10,$F8,$20,$40,$DA,$B0,$68 ; D758 CA 10 F8 20 40 DA B0 68
        .byte   $98,$9D,$00,$01,$B9,$00,$B6,$9D ; D760 98 9D 00 01 B9 00 B6 9D
        .byte   $50,$04,$B9,$00,$B7,$9D,$70,$04 ; D768 50 04 B9 00 B7 9D 70 04
        .byte   $B9,$00,$B8,$9D,$B0,$04,$B9,$00 ; D770 B9 00 B8 9D B0 04 B9 00
        .byte   $B9,$9D,$10,$04,$A8,$48,$B9,$02 ; D778 B9 9D 10 04 A8 48 B9 02
        .byte   $D8,$9D,$30,$04,$B9,$7E,$D9,$9D ; D780 D8 9D 30 04 B9 7E D9 9D
        .byte   $F0,$06,$A9,$14,$9D,$D0,$06,$B9 ; D788 F0 06 A9 14 9D D0 06 B9
        .byte   $82,$D8,$A8,$B9,$FE,$D9,$9D,$10 ; D790 82 D8 A8 B9 FE D9 9D 10
        .byte   $06,$B9,$FF,$D9,$9D,$30,$06,$68 ; D798 06 B9 FF D9 9D 30 06 68
        .byte   $A8,$B9,$FE,$D8,$A8,$B9,$1E,$DA ; D7A0 A8 B9 FE D8 A8 B9 1E DA
        .byte   $9D,$50,$06,$B9,$1F,$DA,$9D,$70 ; D7A8 9D 50 06 B9 1F DA 9D 70
        .byte   $06,$A9,$00,$9D,$B0,$06,$9D,$90 ; D7B0 06 A9 00 9D B0 06 9D 90
        .byte   $06,$9D,$F0,$04,$9D,$20,$01,$9D ; D7B8 06 9D F0 04 9D 20 01 9D
        .byte   $90,$04,$9D,$D0,$04,$9D,$10,$01 ; D7C0 90 04 9D D0 04 9D 10 01
        .byte   $60,$98,$A2,$0F,$DD,$30,$01,$F0 ; D7C8 60 98 A2 0F DD 30 01 F0
        .byte   $F7,$CA,$10,$F8,$20,$40,$DA,$B0 ; D7D0 F7 CA 10 F8 20 40 DA B0
        .byte   $EF,$98,$48,$9D,$30,$01,$B9,$00 ; D7D8 EF 98 48 9D 30 01 B9 00
        .byte   $BA,$9D,$50,$04,$B9,$40,$BA,$9D ; D7E0 BA 9D 50 04 B9 40 BA 9D
        .byte   $70,$04,$B9,$80,$BA,$9D,$B0,$04 ; D7E8 70 04 B9 80 BA 9D B0 04
        .byte   $B9,$C0,$BA,$20,$79,$D7,$68,$9D ; D7F0 B9 C0 BA 20 79 D7 68 9D
        .byte   $20,$01,$A8,$B9,$40,$01,$9D,$D0 ; D7F8 20 01 A8 B9 40 01 9D D0
        .byte   $06,$60,$83,$83,$A0,$A0,$83,$A0 ; D800 06 60 83 83 A0 A0 83 A0
        .byte   $80,$A0,$83,$A0,$83,$83,$83,$87 ; D808 80 A0 83 A0 83 83 83 87
        .byte   $80,$83,$83,$A0,$80,$80,$A0,$A0 ; D810 80 83 83 A0 80 80 A0 A0
        .byte   $8B,$87,$81,$83,$80,$81,$A0,$A3 ; D818 8B 87 81 83 80 81 A0 A3
        .byte   $A0,$87,$A0,$A0,$83,$83,$85,$A0 ; D820 A0 87 A0 A0 83 83 85 A0
        .byte   $A0,$A0,$A0,$83,$87,$A0,$87,$92 ; D828 A0 A0 A0 83 87 A0 87 92
        .byte   $B0,$B0,$83,$87,$AB,$87,$8F,$81 ; D830 B0 B0 83 87 AB 87 8F 81
        .byte   $83,$A0,$83,$A0,$80,$84,$83,$83 ; D838 83 A0 83 A0 80 84 83 83
        .byte   $80,$85,$A0,$A0,$A0,$A0,$8B,$83 ; D840 80 85 A0 A0 A0 A0 8B 83
        .byte   $83,$A0,$83,$83,$A0,$83,$C3,$85 ; D848 83 A0 83 83 A0 83 C3 85
        .byte   $83,$8F,$83,$83,$A1,$A0,$A0,$A0 ; D850 83 8F 83 83 A1 A0 A0 A0
        .byte   $A0,$92,$81,$81,$81,$85,$81,$8B ; D858 A0 92 81 81 81 85 81 8B
        .byte   $81,$81,$80,$8B,$81,$80,$A0,$8B ; D860 81 81 80 8B 81 80 A0 8B
        .byte   $8B,$80,$81,$8B,$87,$81,$80,$83 ; D868 8B 80 81 8B 87 81 80 83
        .byte   $81,$81,$80,$A3,$81,$81,$85,$00 ; D870 81 81 80 A3 81 81 85 00
        .byte   $81,$81,$81,$81,$81,$81,$81,$81 ; D878 81 81 81 81 81 81 81 81
        .byte   $81,$00,$00,$02,$02,$02,$02,$02 ; D880 81 00 00 02 02 02 02 02
        .byte   $02,$02,$02,$02,$04,$06,$02,$02 ; D888 02 02 02 02 04 06 02 02
        .byte   $02,$02,$02,$02,$02,$02,$02,$08 ; D890 02 02 02 02 02 02 02 08
        .byte   $02,$02,$02,$02,$02,$0A,$02,$02 ; D898 02 02 02 02 02 0A 02 02
        .byte   $02,$0C,$02,$02,$02,$02,$02,$02 ; D8A0 02 0C 02 02 02 02 02 02
        .byte   $02,$02,$02,$02,$02,$02,$02,$1C ; D8A8 02 02 02 02 02 02 02 1C
        .byte   $0E,$0E,$02,$10,$02,$02,$02,$02 ; D8B0 0E 0E 02 10 02 02 02 02
        .byte   $02,$02,$12,$02,$02,$14,$02,$02 ; D8B8 02 02 12 02 02 14 02 02
        .byte   $02,$16,$02,$02,$02,$02,$02,$18 ; D8C0 02 16 02 02 02 02 02 18
        .byte   $02,$02,$02,$02,$02,$02,$02,$02 ; D8C8 02 02 02 02 02 02 02 02
        .byte   $02,$02,$02,$02,$02,$1A,$1A,$1A ; D8D0 02 02 02 02 02 1A 1A 1A
        .byte   $02,$0E,$02,$02,$08,$14,$02,$02 ; D8D8 02 0E 02 02 08 14 02 02
        .byte   $02,$02,$02,$02,$02,$02,$02,$02 ; D8E0 02 02 02 02 02 02 02 02
        .byte   $02,$02,$02,$02,$02,$02,$08,$1E ; D8E8 02 02 02 02 02 02 08 1E
        .byte   $02,$02,$02,$02,$02,$02,$02,$02 ; D8F0 02 02 02 02 02 02 02 02
        .byte   $02,$02,$02,$02,$02,$02,$00,$02 ; D8F8 02 02 02 02 02 02 00 02
        .byte   $02,$02,$04,$02,$04,$04,$06,$04 ; D900 02 02 04 02 04 04 06 04
        .byte   $02,$08,$02,$08,$0A,$02,$02,$02 ; D908 02 08 02 08 0A 02 02 02
        .byte   $02,$02,$02,$02,$02,$02,$02,$01 ; D910 02 02 02 02 02 02 02 01
        .byte   $02,$0E,$0C,$02,$02,$02,$02,$02 ; D918 02 0E 0C 02 02 02 02 02
        .byte   $02,$02,$10,$02,$02,$02,$02,$02 ; D920 02 02 10 02 02 02 02 02
        .byte   $02,$02,$04,$02,$02,$02,$02,$02 ; D928 02 02 04 02 02 02 02 02
        .byte   $02,$02,$02,$02,$02,$02,$02,$02 ; D930 02 02 02 02 02 02 02 02
        .byte   $0A,$10,$02,$02,$02,$10,$02,$02 ; D938 0A 10 02 02 02 10 02 02
        .byte   $02,$02,$20,$02,$02,$02,$14,$16 ; D940 02 02 20 02 02 02 14 16
        .byte   $02,$02,$02,$02,$02,$18,$02,$02 ; D948 02 02 02 02 02 18 02 02
        .byte   $02,$02,$02,$02,$02,$02,$02,$02 ; D950 02 02 02 02 02 02 02 02
        .byte   $02,$1C,$02,$02,$02,$02,$02,$02 ; D958 02 1C 02 02 02 02 02 02
        .byte   $10,$02,$02,$02,$02,$14,$02,$02 ; D960 10 02 02 02 02 14 02 02
        .byte   $02,$1E,$02,$02,$02,$02,$02,$02 ; D968 02 1E 02 02 02 02 02 02
        .byte   $02,$02,$02,$02,$02,$02,$02,$02 ; D970 02 02 02 02 02 02 02 02
        .byte   $02,$02,$02,$02,$02,$02,$00,$00 ; D978 02 02 02 02 02 02 00 00
        .byte   $00,$01,$01,$01,$01,$01,$02,$02 ; D980 00 01 01 01 01 01 02 02
        .byte   $01,$01,$01,$04,$00,$05,$06,$01 ; D988 01 01 01 04 00 05 06 01
        .byte   $01,$01,$07,$07,$02,$01,$04,$08 ; D990 01 01 07 07 02 01 04 08
        .byte   $02,$04,$08,$09,$00,$00,$00,$00 ; D998 02 04 08 09 00 00 00 00
        .byte   $07,$09,$07,$00,$00,$00,$00,$09 ; D9A0 07 09 07 00 00 00 00 09
        .byte   $00,$00,$00,$10,$00,$00,$05,$07 ; D9A8 00 00 00 10 00 00 05 07
        .byte   $0A,$07,$07,$04,$09,$00,$07,$00 ; D9B0 0A 07 07 04 09 00 07 00
        .byte   $07,$04,$04,$01,$03,$07,$0B,$0B ; D9B8 07 04 04 01 03 07 0B 0B
        .byte   $00,$00,$07,$07,$07,$00,$0C,$0C ; D9C0 00 00 07 07 07 00 0C 0C
        .byte   $00,$01,$01,$04,$0D,$01,$0E,$0F ; D9C8 00 01 01 04 0D 01 0E 0F
        .byte   $0A,$00,$00,$00,$13,$10,$04,$04 ; D9D0 0A 00 00 00 13 10 04 04
        .byte   $0E,$07,$07,$07,$07,$07,$00,$12 ; D9D8 0E 07 07 07 07 07 00 12
        .byte   $07,$00,$00,$13,$00,$00,$02,$00 ; D9E0 07 00 00 13 00 00 02 00
        .byte   $07,$09,$00,$04,$04,$04,$00,$0D ; D9E8 07 09 00 04 04 04 00 0D
        .byte   $04,$04,$04,$00,$07,$04,$07,$04 ; D9F0 04 04 04 00 07 04 07 04
        .byte   $07,$07,$15,$15,$15,$00,$01,$E3 ; D9F8 07 07 15 15 15 00 01 E3
        .byte   $00,$00,$00,$83,$00,$C4,$04,$40 ; DA00 00 00 00 83 00 C4 04 40
        .byte   $03,$80,$01,$A9,$F0,$E0,$00,$41 ; DA08 03 80 01 A9 F0 E0 00 41
        .byte   $02,$0C,$01,$00,$01,$40,$00,$6C ; DA10 02 0C 01 00 01 40 00 6C
        .byte   $F0,$F0,$F0,$C0,$01,$77,$00,$C7 ; DA18 F0 F0 F0 C0 01 77 00 C7
        .byte   $00,$00,$FF,$5D,$FE,$98,$04,$E6 ; DA20 00 00 FF 5D FE 98 04 E6
        .byte   $01,$00,$F8,$00,$FC,$00,$04,$00 ; DA28 01 00 F8 00 FC 00 04 00
        .byte   $01,$47,$08,$00,$F8,$00,$02,$D4 ; DA30 01 47 08 00 F8 00 02 D4
        .byte   $02,$00,$03,$76,$FC,$8A,$00,$20 ; DA38 02 00 03 76 FC 8A 00 20
        .byte   $A2,$0F,$BD,$30,$04,$10,$05,$CA ; DA40 A2 0F BD 30 04 10 05 CA
        .byte   $10,$F8,$38,$60,$18,$60,$A5,$F9 ; DA48 10 F8 38 60 18 60 A5 F9
        .byte   $D0,$15,$A6,$A9,$F0,$04,$B5,$9B ; DA50 D0 15 A6 A9 F0 04 B5 9B
        .byte   $F0,$0D,$BD,$B5,$DC,$85,$08,$BD ; DA58 F0 0D BD B5 DC 85 08 BD
        .byte   $C1,$DC,$85,$09,$6C,$08,$00,$38 ; DA60 C1 DC 85 09 6C 08 00 38
        .byte   $60,$A5,$27,$29,$02,$F0,$2B,$A2 ; DA68 60 A5 27 29 02 F0 2B A2
        .byte   $04,$BD,$20,$04,$10,$07,$CA,$E0 ; DA70 04 BD 20 04 10 07 CA E0
        .byte   $01,$D0,$F6,$F0,$1D,$A9,$24,$20 ; DA78 01 D0 F6 F0 1D A9 24 20
        .byte   $51,$C0,$A0,$00,$20,$DD,$D3,$A9 ; DA80 51 C0 A0 00 20 DD D3 A9
        .byte   $0F,$85,$36,$A9,$01,$85,$3D,$A6 ; DA88 0F 85 36 A9 01 85 3D A6
        .byte   $2C,$18,$7D,$D1,$D3,$8D,$00,$04 ; DA90 2C 18 7D D1 D3 8D 00 04
        .byte   $18,$60,$38,$60,$A5,$27,$29,$02 ; DA98 18 60 38 60 A5 27 29 02
        .byte   $F0,$0C,$A2,$02,$A0,$01,$20,$DD ; DAA0 F0 0C A2 02 A0 01 20 DD
        .byte   $D3,$A9,$82,$9D,$20,$04,$38,$60 ; DAA8 D3 A9 82 9D 20 04 38 60
        .byte   $A5,$27,$29,$02,$F0,$2B,$A2,$04 ; DAB0 A5 27 29 02 F0 2B A2 04
        .byte   $BD,$20,$04,$30,$24,$CA,$E0,$01 ; DAB8 BD 20 04 30 24 CA E0 01
        .byte   $D0,$F6,$A2,$04,$86,$01,$A0,$02 ; DAC0 D0 F6 A2 04 86 01 A0 02
        .byte   $20,$DD,$D3,$A6,$01,$CA,$E0,$01 ; DAC8 20 DD D3 A6 01 CA E0 01
        .byte   $D0,$F2,$A9,$3F,$20,$51,$C0,$38 ; DAD0 D0 F2 A9 3F 20 51 C0 38
        .byte   $A5,$9D,$E9,$02,$85,$9D,$4C,$87 ; DAD8 A5 9D E9 02 85 9D 4C 87
        .byte   $DA,$38,$60,$A5,$27,$29,$02,$F0 ; DAE0 DA 38 60 A5 27 29 02 F0
        .byte   $1C,$AD,$22,$04,$30,$17,$38,$A5 ; DAE8 1C AD 22 04 30 17 38 A5
        .byte   $9E,$E9,$03,$90,$10,$A2,$05,$86 ; DAF0 9E E9 03 90 10 A2 05 86
        .byte   $02,$A0,$03,$20,$DD,$D3,$A6,$02 ; DAF8 02 A0 03 20 DD D3 A6 02
        .byte   $CA,$E0,$01,$D0,$F2,$38,$60,$A5 ; DB00 CA E0 01 D0 F2 38 60 A5
        .byte   $27,$29,$02,$F0,$29,$A2,$03,$BD ; DB08 27 29 02 F0 29 A2 03 BD
        .byte   $20,$04,$10,$07,$CA,$E0,$01,$D0 ; DB10 20 04 10 07 CA E0 01 D0
        .byte   $F6,$F0,$1B,$A0,$04,$20,$DD,$D3 ; DB18 F6 F0 1B A0 04 20 DD D3
        .byte   $A9,$24,$20,$51,$C0,$E6,$AC,$A5 ; DB20 A9 24 20 51 C0 E6 AC A5
        .byte   $AC,$C9,$02,$D0,$06,$A9,$00,$85 ; DB28 AC C9 02 D0 06 A9 00 85
        .byte   $AC,$C6,$9F,$4C,$87,$DA,$38,$60 ; DB30 AC C6 9F 4C 87 DA 38 60
        .byte   $A5,$27,$29,$02,$D0,$0A,$A5,$AB ; DB38 A5 27 29 02 D0 0A A5 AB
        .byte   $C9,$0B,$F0,$04,$E6,$AB,$18,$60 ; DB40 C9 0B F0 04 E6 AB 18 60
        .byte   $A2,$05,$BD,$20,$04,$10,$07,$CA ; DB48 A2 05 BD 20 04 10 07 CA
        .byte   $E0,$01,$D0,$F6,$F0,$1F,$A0,$05 ; DB50 E0 01 D0 F6 F0 1F A0 05
        .byte   $20,$DD,$D3,$A9,$24,$20,$51,$C0 ; DB58 20 DD D3 A9 24 20 51 C0
        .byte   $E6,$AC,$A5,$AC,$C9,$08,$D0,$06 ; DB60 E6 AC A5 AC C9 08 D0 06
        .byte   $A9,$00,$85,$AC,$C6,$A0,$A9,$00 ; DB68 A9 00 85 AC C6 A0 A9 00
        .byte   $85,$AB,$4C,$87,$DA,$38,$60,$A5 ; DB70 85 AB 4C 87 DA 38 60 A5
        .byte   $27,$29,$02,$F0,$1D,$AD,$22,$04 ; DB78 27 29 02 F0 1D AD 22 04
        .byte   $30,$18,$38,$A5,$A3,$E9,$04,$90 ; DB80 30 18 38 A5 A3 E9 04 90
        .byte   $11,$85,$A3,$A2,$02,$A0,$06,$20 ; DB88 11 85 A3 A2 02 A0 06 20
        .byte   $DD,$D3,$A9,$24,$20,$51,$C0,$4C ; DB90 DD D3 A9 24 20 51 C0 4C
        .byte   $87,$DA,$38,$60,$A5,$27,$29,$02 ; DB98 87 DA 38 60 A5 27 29 02
        .byte   $F0,$4A,$A2,$04,$BD,$20,$04,$10 ; DBA0 F0 4A A2 04 BD 20 04 10
        .byte   $07,$CA,$E0,$01,$D0,$F6,$F0,$3C ; DBA8 07 CA E0 01 D0 F6 F0 3C
        .byte   $A0,$07,$20,$DD,$D3,$A9,$23,$20 ; DBB0 A0 07 20 DD D3 A9 23 20
        .byte   $51,$C0,$E6,$AC,$A5,$AC,$C9,$04 ; DBB8 51 C0 E6 AC A5 AC C9 04
        .byte   $D0,$06,$A9,$00,$85,$AC,$C6,$A2 ; DBC0 D0 06 A9 00 85 AC C6 A2
        .byte   $A5,$23,$29,$F0,$4A,$4A,$4A,$4A ; DBC8 A5 23 29 F0 4A 4A 4A 4A
        .byte   $A8,$B9,$EE,$DB,$9D,$60,$06,$B9 ; DBD0 A8 B9 EE DB 9D 60 06 B9
        .byte   $FE,$DB,$9D,$40,$06,$B9,$0E,$DC ; DBD8 FE DB 9D 40 06 B9 0E DC
        .byte   $9D,$20,$06,$B9,$1E,$DC,$9D,$00 ; DBE0 9D 20 06 B9 1E DC 9D 00
        .byte   $06,$4C,$4A,$DC,$38,$60,$00,$00 ; DBE8 06 4C 4A DC 38 60 00 00
        .byte   $00,$00,$00,$D4,$2C,$00,$00,$D4 ; DBF0 00 00 00 D4 2C 00 00 D4
        .byte   $2C,$00,$00,$00,$00,$00,$00,$04 ; DBF8 2C 00 00 00 00 00 00 04
        .byte   $FC,$00,$00,$02,$FD,$00,$00,$02 ; DC00 FC 00 00 02 FD 00 00 02
        .byte   $FD,$00,$00,$00,$00,$00,$00,$00 ; DC08 FD 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$D4,$D4,$00,$00,$D4 ; DC10 00 00 00 D4 D4 00 00 D4
        .byte   $D4,$00,$00,$00,$00,$00,$04,$00 ; DC18 D4 00 00 00 00 00 04 00
        .byte   $00,$00,$04,$02,$02,$00,$04,$02 ; DC20 00 00 04 02 02 00 04 02
        .byte   $02,$00,$00,$00,$00,$00,$A5,$27 ; DC28 02 00 00 00 00 00 A5 27
        .byte   $29,$02,$F0,$1F,$A2,$02,$AD,$22 ; DC30 29 02 F0 1F A2 02 AD 22
        .byte   $04,$30,$18,$A0,$08,$20,$DD,$D3 ; DC38 04 30 18 A0 08 20 DD D3
        .byte   $A9,$01,$8D,$A6,$05,$A9,$21,$20 ; DC40 A9 01 8D A6 05 A9 21 20
        .byte   $51,$C0,$A9,$0F,$85,$36,$A9,$03 ; DC48 51 C0 A9 0F 85 36 A9 03
        .byte   $4C,$8D,$DA,$38,$60,$A5,$27,$29 ; DC50 4C 8D DA 38 60 A5 27 29
        .byte   $02,$F0,$F8,$A2,$04,$BD,$20,$04 ; DC58 02 F0 F8 A2 04 BD 20 04
        .byte   $10,$07,$CA,$E0,$01,$D0,$F6,$F0 ; DC60 10 07 CA E0 01 D0 F6 F0
        .byte   $0F,$A0,$09,$20,$DD,$D3,$38,$A5 ; DC68 0F A0 09 20 DD D3 38 A5
        .byte   $A4,$E9,$02,$85,$A4,$4C,$4A,$DC ; DC70 A4 E9 02 85 A4 4C 4A DC
        .byte   $38,$60,$A5,$27,$29,$02,$F0,$19 ; DC78 38 60 A5 27 29 02 F0 19
        .byte   $AD,$22,$04,$30,$14,$A2,$02,$A0 ; DC80 AD 22 04 30 14 A2 02 A0
        .byte   $0A,$20,$DD,$D3,$A9,$3E,$8D,$E2 ; DC88 0A 20 DD D3 A9 3E 8D E2
        .byte   $04,$A9,$13,$8D,$C2,$06,$4C,$4A ; DC90 04 A9 13 8D C2 06 4C 4A
        .byte   $DC,$60,$A5,$27,$29,$02,$F0,$14 ; DC98 DC 60 A5 27 29 02 F0 14
        .byte   $AD,$22,$04,$30,$0F,$A2,$02,$A0 ; DCA0 AD 22 04 30 0F A2 02 A0
        .byte   $0B,$20,$DD,$D3,$A9,$1F,$8D,$C2 ; DCA8 0B 20 DD D3 A9 1F 8D C2
        .byte   $06,$4C,$4A,$DC,$60,$69,$9C,$B0 ; DCB0 06 4C 4A DC 60 69 9C B0
        .byte   $E3,$07,$38,$2E,$9C,$77,$55,$7A ; DCB8 E3 07 38 2E 9C 77 55 7A
        .byte   $9A,$DA,$DA,$DA,$DA,$DB,$DB,$DC ; DCC0 9A DA DA DA DA DB DB DC
        .byte   $DB,$DB,$DC,$DC,$DC,$A2,$0F,$86 ; DCC8 DB DB DC DC DC A2 0F 86
        .byte   $2B,$BD,$20,$04,$10,$10,$29,$02 ; DCD0 2B BD 20 04 10 10 29 02
        .byte   $D0,$14,$38,$BD,$60,$04,$E5,$1F ; DCD8 D0 14 38 BD 60 04 E5 1F
        .byte   $9D,$E0,$06,$20,$CD,$EE,$A6,$2B ; DCE0 9D E0 06 20 CD EE A6 2B
        .byte   $CA,$E0,$01,$D0,$E2,$60,$A9,$DC ; DCE8 CA E0 01 D0 E2 60 A9 DC
        .byte   $48,$A9,$E5,$48,$38,$BD,$60,$04 ; DCF0 48 A9 E5 48 38 BD 60 04
        .byte   $E5,$1F,$9D,$E0,$06,$38,$BD,$00 ; DCF8 E5 1F 9D E0 06 38 BD 00
        .byte   $04,$E9,$2F,$A8,$B9,$11,$DD,$85 ; DD00 04 E9 2F A8 B9 11 DD 85
        .byte   $08,$B9,$21,$DD,$85,$09,$6C,$08 ; DD08 08 B9 21 DD 85 09 6C 08
        .byte   $00,$31,$31,$45,$71,$6C,$CB,$13 ; DD10 00 31 31 45 71 6C CB 13
        .byte   $55,$55,$8D,$0D,$DA,$6E,$E1,$E1 ; DD18 55 55 8D 0D DA 6E E1 E1
        .byte   $E5,$DD,$DD,$DE,$DE,$DF,$DF,$E0 ; DD20 E5 DD DD DE DE DF DF E0
        .byte   $E1,$E1,$E1,$E2,$E2,$E4,$E4,$E4 ; DD28 E1 E1 E1 E2 E2 E4 E4 E4
        .byte   $E4,$BD,$E0,$04,$F0,$03,$4C,$E9 ; DD30 E4 BD E0 04 F0 03 4C E9
        .byte   $DD,$A9,$00,$9D,$A0,$06,$9D,$80 ; DD38 DD A9 00 9D A0 06 9D 80
        .byte   $06,$A5,$AC,$C9,$FF,$F0,$02,$E6 ; DD40 06 A5 AC C9 FF F0 02 E6
        .byte   $AC,$A0,$02,$A5,$AC,$C9,$7D,$90 ; DD48 AC A0 02 A5 AC C9 7D 90
        .byte   $08,$C8,$C8,$C9,$BB,$90,$02,$C8 ; DD50 08 C8 C8 C9 BB 90 02 C8
        .byte   $C8,$84,$00,$A5,$1C,$29,$04,$D0 ; DD58 C8 84 00 A5 1C 29 04 D0
        .byte   $02,$A0,$00,$20,$15,$DE,$AD,$A0 ; DD60 02 A0 00 20 15 DE AD A0
        .byte   $04,$9D,$A0,$04,$AD,$60,$04,$9D ; DD68 04 9D A0 04 AD 60 04 9D
        .byte   $60,$04,$AD,$40,$04,$9D,$40,$04 ; DD70 60 04 AD 40 04 9D 40 04
        .byte   $A5,$00,$4A,$A8,$B9,$41,$DE,$C5 ; DD78 A5 00 4A A8 B9 41 DE C5
        .byte   $9C,$90,$0D,$F0,$0B,$A0,$00,$84 ; DD80 9C 90 0D F0 0B A0 00 84
        .byte   $AC,$20,$15,$DE,$5E,$20,$04,$60 ; DD88 AC 20 15 DE 5E 20 04 60
        .byte   $A5,$23,$29,$02,$F0,$01,$60,$A0 ; DD90 A5 23 29 02 F0 01 60 A0
        .byte   $00,$84,$AC,$20,$15,$DE,$4E,$22 ; DD98 00 84 AC 20 15 DE 4E 22
        .byte   $04,$A2,$04,$BD,$20,$04,$10,$06 ; DDA0 04 A2 04 BD 20 04 10 06
        .byte   $CA,$E0,$02,$D0,$F6,$60,$A5,$F9 ; DDA8 CA E0 02 D0 F6 60 A5 F9
        .byte   $D0,$1E,$A0,$01,$20,$DD,$D3,$A5 ; DDB0 D0 1E A0 01 20 DD D3 A5
        .byte   $00,$4A,$9D,$E0,$04,$9D,$90,$05 ; DDB8 00 4A 9D E0 04 9D 90 05
        .byte   $A8,$B9,$3E,$DE,$9D,$A0,$06,$38 ; DDC0 A8 B9 3E DE 9D A0 06 38
        .byte   $BD,$60,$04,$E5,$1F,$9D,$E0,$06 ; DDC8 BD 60 04 E5 1F 9D E0 06
        .byte   $38,$A5,$9C,$F9,$41,$DE,$85,$9C ; DDD0 38 A5 9C F9 41 DE 85 9C
        .byte   $A9,$38,$20,$51,$C0,$A9,$04,$9D ; DDD8 A9 38 20 51 C0 A9 04 9D
        .byte   $00,$06,$A5,$2C,$F0,$C7,$4C,$87 ; DDE0 00 06 A5 2C F0 C7 4C 87
        .byte   $DA,$C9,$02,$B0,$0B,$BD,$A0,$06 ; DDE8 DA C9 02 B0 0B BD A0 06
        .byte   $C9,$03,$D0,$1D,$A9,$01,$D0,$16 ; DDF0 C9 03 D0 1D A9 01 D0 16
        .byte   $D0,$0B,$BD,$A0,$06,$C9,$06,$D0 ; DDF8 D0 0B BD A0 06 C9 06 D0
        .byte   $10,$A9,$04,$D0,$09,$BD,$A0,$06 ; DE00 10 A9 04 D0 09 BD A0 06
        .byte   $C9,$09,$D0,$05,$A9,$07,$9D,$A0 ; DE08 C9 09 D0 05 A9 07 9D A0
        .byte   $06,$20,$CD,$EE,$60,$B9,$36,$DE ; DE10 06 20 CD EE 60 B9 36 DE
        .byte   $8D,$67,$03,$B9,$37,$DE,$8D,$69 ; DE18 8D 67 03 B9 37 DE 8D 69
        .byte   $03,$A5,$1C,$29,$07,$D0,$0A,$A5 ; DE20 03 A5 1C 29 07 D0 0A A5
        .byte   $00,$4A,$A8,$B9,$32,$DE,$20,$51 ; DE28 00 4A A8 B9 32 DE 20 51
        .byte   $C0,$60,$35,$35,$36,$37,$0F,$15 ; DE30 C0 60 35 35 36 37 0F 15
        .byte   $31,$15,$35,$2C,$30,$30,$00,$01 ; DE38 31 15 35 2C 30 30 00 01
        .byte   $04,$07,$01,$06,$0A,$8A,$38,$E9 ; DE40 04 07 01 06 0A 8A 38 E9
        .byte   $02,$A8,$B9,$6B,$DE,$9D,$20,$06 ; DE48 02 A8 B9 6B DE 9D 20 06
        .byte   $B9,$6E,$DE,$9D,$00,$06,$18,$BD ; DE50 B9 6E DE 9D 00 06 18 BD
        .byte   $60,$06,$69,$10,$9D,$60,$06,$BD ; DE58 60 06 69 10 9D 60 06 BD
        .byte   $40,$06,$69,$00,$9D,$40,$06,$20 ; DE60 40 06 69 00 9D 40 06 20
        .byte   $CD,$EE,$60,$19,$99,$33,$01,$01 ; DE68 CD EE 60 19 99 33 01 01
        .byte   $02,$BD,$E0,$04,$D0,$74,$A9,$00 ; DE70 02 BD E0 04 D0 74 A9 00
        .byte   $9D,$80,$06,$BD,$C0,$06,$85,$01 ; DE78 9D 80 06 BD C0 06 85 01
        .byte   $8A,$38,$E9,$02,$85,$00,$29,$01 ; DE80 8A 38 E9 02 85 00 29 01
        .byte   $D0,$11,$38,$AD,$60,$04,$E5,$01 ; DE88 D0 11 38 AD 60 04 E5 01
        .byte   $9D,$60,$04,$AD,$40,$04,$E9,$00 ; DE90 9D 60 04 AD 40 04 E9 00
        .byte   $4C,$A9,$DE,$18,$AD,$60,$04,$65 ; DE98 4C A9 DE 18 AD 60 04 65
        .byte   $01,$9D,$60,$04,$AD,$40,$04,$69 ; DEA0 01 9D 60 04 AD 40 04 69
        .byte   $00,$9D,$40,$04,$A5,$00,$29,$02 ; DEA8 00 9D 40 04 A5 00 29 02
        .byte   $D0,$09,$38,$AD,$A0,$04,$E5,$01 ; DEB0 D0 09 38 AD A0 04 E5 01
        .byte   $4C,$C1,$DE,$18,$AD,$A0,$04,$65 ; DEB8 4C C1 DE 18 AD A0 04 65
        .byte   $01,$9D,$A0,$04,$A5,$01,$C9,$0C ; DEC0 01 9D A0 04 A5 01 C9 0C
        .byte   $F0,$07,$18,$69,$02,$9D,$C0,$06 ; DEC8 F0 07 18 69 02 9D C0 06
        .byte   $60,$4E,$23,$04,$4E,$24,$04,$4E ; DED0 60 4E 23 04 4E 24 04 4E
        .byte   $25,$04,$A9,$83,$8D,$22,$04,$A9 ; DED8 25 04 A9 83 8D 22 04 A9
        .byte   $01,$8D,$E2,$04,$A9,$01,$8D,$A2 ; DEE0 01 8D E2 04 A9 01 8D A2
        .byte   $06,$60,$A5,$F9,$F0,$04,$A9,$06 ; DEE8 06 60 A5 F9 F0 04 A9 06
        .byte   $D0,$09,$BD,$A0,$06,$C9,$05,$90 ; DEF0 D0 09 BD A0 06 C9 05 90
        .byte   $05,$A9,$01,$9D,$A0,$06,$BD,$E0 ; DEF8 05 A9 01 9D A0 06 BD E0
        .byte   $04,$C9,$01,$D0,$61,$A5,$1C,$29 ; DF00 04 C9 01 D0 61 A5 1C 29
        .byte   $07,$D0,$05,$A9,$31,$20,$51,$C0 ; DF08 07 D0 05 A9 31 20 51 C0
        .byte   $AD,$60,$04,$9D,$60,$04,$AD,$40 ; DF10 AD 60 04 9D 60 04 AD 40
        .byte   $04,$9D,$40,$04,$AD,$A0,$04,$9D ; DF18 04 9D 40 04 AD A0 04 9D
        .byte   $A0,$04,$A5,$F9,$F0,$05,$A9,$00 ; DF20 A0 04 A5 F9 F0 05 A9 00
        .byte   $9D,$A0,$04,$A5,$23,$29,$F0,$F0 ; DF28 9D A0 04 A5 23 29 F0 F0
        .byte   $34,$A4,$F9,$F0,$04,$5E,$20,$04 ; DF30 34 A4 F9 F0 04 5E 20 04
        .byte   $60,$29,$C0,$F0,$0F,$4A,$29,$40 ; DF38 60 29 C0 F0 0F 4A 29 40
        .byte   $09,$83,$9D,$20,$04,$A9,$04,$9D ; DF40 09 83 9D 20 04 A9 04 9D
        .byte   $00,$06,$D0,$0F,$A0,$00,$A5,$23 ; DF48 00 06 D0 0F A0 00 A5 23
        .byte   $29,$10,$D0,$01,$C8,$B9,$6A,$DF ; DF50 29 10 D0 01 C8 B9 6A DF
        .byte   $9D,$40,$06,$38,$A5,$9E,$E9,$03 ; DF58 9D 40 06 38 A5 9E E9 03
        .byte   $85,$9E,$FE,$E0,$04,$60,$20,$CD ; DF60 85 9E FE E0 04 60 20 CD
        .byte   $EE,$60,$04,$FC,$A9,$07,$85,$01 ; DF68 EE 60 04 FC A9 07 85 01
        .byte   $A9,$07,$85,$02,$20,$AD,$F0,$BD ; DF70 A9 07 85 02 20 AD F0 BD
        .byte   $E0,$04,$D0,$20,$A5,$00,$F0,$47 ; DF78 E0 04 D0 20 A5 00 F0 47
        .byte   $FE,$E0,$04,$BD,$20,$04,$29,$FB ; DF80 FE E0 04 BD 20 04 29 FB
        .byte   $9D,$20,$04,$A9,$C0,$9D,$60,$06 ; DF88 9D 20 04 A9 C0 9D 60 06
        .byte   $A9,$FF,$9D,$40,$06,$A9,$02,$9D ; DF90 A9 FF 9D 40 06 A9 02 9D
        .byte   $00,$06,$D0,$2B,$C9,$01,$D0,$1E ; DF98 00 06 D0 2B C9 01 D0 1E
        .byte   $A5,$03,$F0,$04,$5E,$20,$04,$60 ; DFA0 A5 03 F0 04 5E 20 04 60
        .byte   $A5,$00,$D0,$1B,$A9,$00,$9D,$00 ; DFA8 A5 00 D0 1B A9 00 9D 00
        .byte   $06,$9D,$60,$06,$A9,$FE,$9D,$40 ; DFB0 06 9D 60 06 A9 FE 9D 40
        .byte   $06,$FE,$E0,$04,$D0,$09,$A5,$00 ; DFB8 06 FE E0 04 D0 09 A5 00
        .byte   $F0,$05,$DE,$E0,$04,$D0,$C4,$20 ; DFC0 F0 05 DE E0 04 D0 C4 20
        .byte   $CD,$EE,$60,$BD,$E0,$04,$C9,$12 ; DFC8 CD EE 60 BD E0 04 C9 12
        .byte   $B0,$14,$38,$BD,$60,$06,$E9,$4B ; DFD0 B0 14 38 BD 60 06 E9 4B
        .byte   $9D,$60,$06,$BD,$40,$06,$E9,$00 ; DFD8 9D 60 06 BD 40 06 E9 00
        .byte   $9D,$40,$06,$4C,$0C,$E0,$D0,$08 ; DFE0 9D 40 06 4C 0C E0 D0 08
        .byte   $BD,$20,$04,$49,$40,$9D,$20,$04 ; DFE8 BD 20 04 49 40 9D 20 04
        .byte   $BD,$E0,$04,$C9,$23,$D0,$04,$5E ; DFF0 BD E0 04 C9 23 D0 04 5E
        .byte   $20,$04,$60,$18,$BD,$60,$06,$69 ; DFF8 20 04 60 18 BD 60 06 69
        .byte   $4B,$9D,$60,$06,$BD,$40,$06,$69 ; E000 4B 9D 60 06 BD 40 06 69
        .byte   $00,$9D,$40,$06,$FE,$E0,$04,$20 ; E008 00 9D 40 06 FE E0 04 20
        .byte   $CD,$EE,$60,$BD,$E0,$04,$D0,$77 ; E010 CD EE 60 BD E0 04 D0 77
        .byte   $A9,$00,$9D,$A0,$06,$9D,$80,$06 ; E018 A9 00 9D A0 06 9D 80 06
        .byte   $38,$BD,$A0,$04,$E9,$08,$85,$0A ; E020 38 BD A0 04 E9 08 85 0A
        .byte   $A9,$00,$85,$0B,$BD,$20,$04,$29 ; E028 A9 00 85 0B BD 20 04 29
        .byte   $40,$D0,$10,$38,$BD,$60,$04,$E9 ; E030 40 D0 10 38 BD 60 04 E9
        .byte   $06,$85,$08,$BD,$40,$04,$E9,$00 ; E038 06 85 08 BD 40 04 E9 00
        .byte   $4C,$50,$E0,$18,$BD,$60,$04,$69 ; E040 4C 50 E0 18 BD 60 04 69
        .byte   $06,$85,$08,$BD,$40,$04,$69,$00 ; E048 06 85 08 BD 40 04 69 00
        .byte   $85,$09,$20,$9F,$CB,$A4,$00,$A6 ; E050 85 09 20 9F CB A4 00 A6
        .byte   $2B,$B9,$4C,$E1,$D0,$17,$18,$A5 ; E058 2B B9 4C E1 D0 17 18 A5
        .byte   $0A,$69,$10,$85,$0A,$20,$9F,$CB ; E060 0A 69 10 85 0A 20 9F CB
        .byte   $A4,$00,$A6,$2B,$B9,$4C,$E1,$D0 ; E068 A4 00 A6 2B B9 4C E1 D0
        .byte   $04,$20,$CD,$EE,$60,$A9,$2E,$20 ; E070 04 20 CD EE 60 A9 2E 20
        .byte   $51,$C0,$BD,$20,$04,$29,$FE,$9D ; E078 51 C0 BD 20 04 29 FE 9D
        .byte   $20,$04,$FE,$A0,$06,$FE,$E0,$04 ; E080 20 04 FE A0 06 FE E0 04
        .byte   $A9,$7E,$9D,$C0,$06,$D0,$27,$C9 ; E088 A9 7E 9D C0 06 D0 27 C9
        .byte   $01,$D0,$27,$BD,$A0,$06,$C9,$04 ; E090 01 D0 27 BD A0 06 C9 04
        .byte   $D0,$05,$A9,$02,$9D,$A0,$06,$DE ; E098 D0 05 A9 02 9D A0 06 DE
        .byte   $C0,$06,$D0,$12,$A9,$05,$9D,$A0 ; E0A0 C0 06 D0 12 A9 05 9D A0
        .byte   $06,$A9,$00,$9D,$80,$06,$A9,$38 ; E0A8 06 A9 00 9D 80 06 A9 38
        .byte   $9D,$C0,$06,$FE,$E0,$04,$20,$E6 ; E0B0 9D C0 06 FE E0 04 20 E6
        .byte   $E4,$60,$A9,$00,$9D,$80,$06,$BD ; E0B8 E4 60 A9 00 9D 80 06 BD
        .byte   $C0,$06,$29,$07,$D0,$47,$A9,$2B ; E0C0 C0 06 29 07 D0 47 A9 2B
        .byte   $20,$51,$C0,$BD,$C0,$06,$4A,$29 ; E0C8 20 51 C0 BD C0 06 4A 29
        .byte   $0C,$85,$02,$A9,$06,$85,$01,$A5 ; E0D0 0C 85 02 A9 06 85 01 A5
        .byte   $01,$C9,$02,$F0,$30,$85,$00,$A0 ; E0D8 01 C9 02 F0 30 85 00 A0
        .byte   $0C,$20,$FC,$E4,$A4,$00,$A6,$02 ; E0E0 0C 20 FC E4 A4 00 A6 02
        .byte   $18,$B9,$A0,$04,$7D,$1C,$E1,$99 ; E0E8 18 B9 A0 04 7D 1C E1 99
        .byte   $A0,$04,$18,$B9,$60,$04,$7D,$2C ; E0F0 A0 04 18 B9 60 04 7D 2C
        .byte   $E1,$99,$60,$04,$B9,$40,$04,$7D ; E0F8 E1 99 60 04 B9 40 04 7D
        .byte   $3C,$E1,$99,$40,$04,$A6,$2B,$E6 ; E100 3C E1 99 40 04 A6 2B E6
        .byte   $02,$C6,$01,$D0,$CA,$A6,$2B,$DE ; E108 02 C6 01 D0 CA A6 2B DE
        .byte   $C0,$06,$10,$04,$5E,$20,$04,$60 ; E110 C0 06 10 04 5E 20 04 60
        .byte   $20,$E6,$E4,$60,$F8,$F0,$08,$00 ; E118 20 E6 E4 60 F8 F0 08 00
        .byte   $F8,$F8,$08,$00,$F0,$00,$10,$10 ; E120 F8 F8 08 00 F0 00 10 10
        .byte   $F0,$F8,$08,$08,$F8,$08,$00,$10 ; E128 F0 F8 08 08 F8 08 00 10
        .byte   $F8,$10,$F0,$08,$00,$00,$F8,$10 ; E130 F8 10 F0 08 00 00 F8 10
        .byte   $F0,$10,$F0,$08,$FF,$00,$00,$00 ; E138 F0 10 F0 08 FF 00 00 00
        .byte   $FF,$00,$FF,$00,$00,$00,$FF,$00 ; E140 FF 00 FF 00 00 00 FF 00
        .byte   $FF,$00,$FF,$00,$00,$01,$00,$00 ; E148 FF 00 FF 00 00 01 00 00
        .byte   $00,$01,$01,$01,$01,$DE,$20,$06 ; E150 00 01 01 01 01 DE 20 06
        .byte   $D0,$15,$A9,$0F,$9D,$20,$06,$C6 ; E158 D0 15 A9 0F 9D 20 06 C6
        .byte   $A1,$D0,$0C,$5E,$20,$04,$A9,$00 ; E160 A1 D0 0C 5E 20 04 A9 00
        .byte   $85,$AA,$A9,$01,$85,$50,$60,$A9 ; E168 85 AA A9 01 85 50 60 A9
        .byte   $01,$85,$AA,$A9,$00,$85,$50,$85 ; E170 01 85 AA A9 00 85 50 85
        .byte   $4F,$A9,$80,$9D,$A0,$04,$18,$65 ; E178 4F A9 80 9D A0 04 18 65
        .byte   $1F,$9D,$60,$04,$AD,$40,$04,$69 ; E180 1F 9D 60 04 AD 40 04 69
        .byte   $00,$9D,$40,$04,$60,$BD,$E0,$04 ; E188 00 9D 40 04 60 BD E0 04
        .byte   $D0,$23,$FE,$C0,$06,$BD,$C0,$06 ; E190 D0 23 FE C0 06 BD C0 06
        .byte   $C9,$BB,$F0,$0F,$BD,$A0,$06,$C9 ; E198 C9 BB F0 0F BD A0 06 C9
        .byte   $02,$D0,$05,$A9,$00,$9D,$A0,$06 ; E1A0 02 D0 05 A9 00 9D A0 06
        .byte   $4C,$CA,$E1,$A9,$3E,$9D,$C0,$06 ; E1A8 4C CA E1 A9 3E 9D C0 06
        .byte   $FE,$E0,$04,$D0,$15,$C9,$01,$D0 ; E1B0 FE E0 04 D0 15 C9 01 D0
        .byte   $49,$BD,$A0,$06,$C9,$07,$D0,$05 ; E1B8 49 BD A0 06 C9 07 D0 05
        .byte   $A9,$03,$9D,$A0,$06,$DE,$C0,$06 ; E1C0 A9 03 9D A0 06 DE C0 06
        .byte   $F0,$26,$38,$BD,$A0,$04,$E9,$04 ; E1C8 F0 26 38 BD A0 04 E9 04
        .byte   $9D,$A1,$05,$A9,$14,$9D,$9E,$05 ; E1D0 9D A1 05 A9 14 9D 9E 05
        .byte   $A9,$0B,$85,$01,$A9,$1D,$85,$02 ; E1D8 A9 0B 85 01 A9 1D 85 02
        .byte   $A9,$04,$85,$03,$20,$EA,$E3,$A5 ; E1E0 A9 04 85 03 20 EA E3 A5
        .byte   $00,$F0,$17,$A9,$00,$9D,$60,$06 ; E1E8 00 F0 17 A9 00 9D 60 06
        .byte   $A9,$02,$9D,$E0,$04,$A9,$08,$9D ; E1F0 A9 02 9D E0 04 A9 08 9D
        .byte   $A0,$06,$A9,$00,$9D,$80,$06,$9D ; E1F8 A0 06 A9 00 9D 80 06 9D
        .byte   $9E,$05,$20,$CD,$EE,$90,$05,$A9 ; E200 9E 05 20 CD EE 90 05 A9
        .byte   $00,$9D,$9E,$05,$60,$BD,$E0,$04 ; E208 00 9D 9E 05 60 BD E0 04
        .byte   $F0,$05,$DE,$E0,$04,$D0,$4C,$DE ; E210 F0 05 DE E0 04 D0 4C DE
        .byte   $C0,$06,$D0,$26,$A9,$13,$9D,$C0 ; E218 C0 06 D0 26 A9 13 9D C0
        .byte   $06,$C6,$A5,$D0,$1D,$A9,$05,$9D ; E220 06 C6 A5 D0 1D A9 05 9D
        .byte   $A0,$06,$A9,$00,$8D,$A0,$05,$9D ; E228 A0 06 A9 00 8D A0 05 9D
        .byte   $00,$06,$9D,$20,$06,$9D,$80,$06 ; E230 00 06 9D 20 06 9D 80 06
        .byte   $A9,$80,$9D,$20,$04,$F0,$03,$4C ; E238 A9 80 9D 20 04 F0 03 4C
        .byte   $CF,$E2,$BD,$00,$06,$C9,$02,$F0 ; E240 CF E2 BD 00 06 C9 02 F0
        .byte   $1A,$18,$BD,$20,$06,$69,$08,$9D ; E248 1A 18 BD 20 06 69 08 9D
        .byte   $20,$06,$BD,$00,$06,$69,$00,$9D ; E250 20 06 BD 00 06 69 00 9D
        .byte   $00,$06,$C9,$02,$D0,$05,$A9,$00 ; E258 00 06 C9 02 D0 05 A9 00
        .byte   $9D,$20,$06,$A9,$0F,$85,$01,$A9 ; E260 9D 20 06 A9 0F 85 01 A9
        .byte   $08,$85,$02,$20,$AD,$F0,$A5,$03 ; E268 08 85 02 20 AD F0 A5 03
        .byte   $D0,$B3,$38,$BD,$A0,$04,$E9,$20 ; E270 D0 B3 38 BD A0 04 E9 20
        .byte   $85,$0A,$A9,$00,$85,$0B,$38,$BD ; E278 85 0A A9 00 85 0B 38 BD
        .byte   $60,$04,$E9,$10,$85,$08,$BD,$40 ; E280 60 04 E9 10 85 08 BD 40
        .byte   $04,$E9,$00,$85,$09,$20,$9F,$CB ; E288 04 E9 00 85 09 20 9F CB
        .byte   $A6,$2B,$A4,$00,$B9,$4C,$E1,$D0 ; E290 A6 2B A4 00 B9 4C E1 D0
        .byte   $19,$18,$A5,$08,$69,$20,$85,$08 ; E298 19 18 A5 08 69 20 85 08
        .byte   $A5,$09,$69,$00,$85,$09,$20,$9F ; E2A0 A5 09 69 00 85 09 20 9F
        .byte   $CB,$A6,$2B,$A4,$00,$B9,$4C,$E1 ; E2A8 CB A6 2B A4 00 B9 4C E1
        .byte   $F0,$03,$4C,$25,$E2,$38,$BD,$A0 ; E2B0 F0 03 4C 25 E2 38 BD A0
        .byte   $04,$E9,$04,$9D,$A1,$05,$A9,$18 ; E2B8 04 E9 04 9D A1 05 A9 18
        .byte   $9D,$9E,$05,$BD,$A0,$06,$C9,$04 ; E2C0 9D 9E 05 BD A0 06 C9 04
        .byte   $D0,$05,$A9,$00,$9D,$A0,$06,$20 ; E2C8 D0 05 A9 00 9D A0 06 20
        .byte   $CD,$EE,$90,$05,$A9,$00,$9D,$9E ; E2D0 CD EE 90 05 A9 00 9D 9E
        .byte   $05,$60,$BD,$E0,$04,$D0,$65,$BD ; E2D8 05 60 BD E0 04 D0 65 BD
        .byte   $40,$06,$85,$04,$A9,$0A,$85,$01 ; E2E0 40 06 85 04 A9 0A 85 01
        .byte   $A9,$08,$85,$02,$20,$AD,$F0,$A5 ; E2E8 A9 08 85 02 20 AD F0 A5
        .byte   $03,$F0,$1D,$A9,$62,$9D,$60,$06 ; E2F0 03 F0 1D A9 62 9D 60 06
        .byte   $A9,$00,$9D,$40,$06,$9D,$20,$06 ; E2F8 A9 00 9D 40 06 9D 20 06
        .byte   $9D,$00,$06,$BD,$20,$04,$29,$FB ; E300 9D 00 06 BD 20 04 29 FB
        .byte   $9D,$20,$04,$FE,$E0,$04,$D0,$12 ; E308 9D 20 04 FE E0 04 D0 12
        .byte   $A5,$04,$10,$0E,$A5,$00,$F0,$0A ; E310 A5 04 10 0E A5 00 F0 0A
        .byte   $A9,$03,$9D,$40,$06,$A9,$76,$9D ; E318 A9 03 9D 40 06 A9 76 9D
        .byte   $60,$06,$A9,$00,$9D,$90,$05,$BD ; E320 60 06 A9 00 9D 90 05 BD
        .byte   $A0,$06,$C9,$04,$D0,$05,$A9,$00 ; E328 A0 06 C9 04 D0 05 A9 00
        .byte   $9D,$A0,$06,$DE,$C0,$06,$D0,$09 ; E330 9D A0 06 DE C0 06 D0 09
        .byte   $A9,$1F,$9D,$C0,$06,$C6,$A6,$F0 ; E338 A9 1F 9D C0 06 C6 A6 F0
        .byte   $59,$4C,$DF,$E3,$38,$BD,$A0,$04 ; E340 59 4C DF E3 38 BD A0 04
        .byte   $E9,$08,$9D,$A1,$05,$A9,$14,$9D ; E348 E9 08 9D A1 05 A9 14 9D
        .byte   $9E,$05,$A9,$0C,$85,$01,$A9,$21 ; E350 9E 05 A9 0C 85 01 A9 21
        .byte   $85,$02,$A9,$08,$85,$03,$20,$EA ; E358 85 02 A9 08 85 03 20 EA
        .byte   $E3,$BD,$E0,$04,$29,$0F,$C9,$02 ; E360 E3 BD E0 04 29 0F C9 02
        .byte   $B0,$49,$BD,$E0,$04,$10,$05,$FE ; E368 B0 49 BD E0 04 10 05 FE
        .byte   $E0,$04,$D0,$00,$A5,$00,$D0,$22 ; E370 E0 04 D0 00 A5 00 D0 22
        .byte   $A5,$03,$D0,$A6,$A9,$00,$9D,$40 ; E378 A5 03 D0 A6 A9 00 9D 40
        .byte   $06,$9D,$60,$06,$BD,$A0,$06,$C9 ; E380 06 9D 60 06 BD A0 06 C9
        .byte   $09,$D0,$05,$A9,$05,$9D,$A0,$06 ; E388 09 D0 05 A9 05 9D A0 06
        .byte   $FE,$90,$05,$BD,$90,$05,$C9,$3E ; E390 FE 90 05 BD 90 05 C9 3E
        .byte   $90,$99,$A9,$0A,$9D,$A0,$06,$A9 ; E398 90 99 A9 0A 9D A0 06 A9
        .byte   $00,$9D,$40,$06,$9D,$60,$06,$9D ; E3A0 00 9D 40 06 9D 60 06 9D
        .byte   $80,$06,$9D,$9E,$05,$A9,$80,$9D ; E3A8 80 06 9D 9E 05 A9 80 9D
        .byte   $20,$04,$60,$BD,$E0,$04,$10,$11 ; E3B0 20 04 60 BD E0 04 10 11
        .byte   $29,$0F,$9D,$E0,$04,$A9,$62,$9D ; E3B8 29 0F 9D E0 04 A9 62 9D
        .byte   $60,$06,$A9,$00,$9D,$40,$06,$F0 ; E3C0 60 06 A9 00 9D 40 06 F0
        .byte   $AB,$BD,$40,$06,$10,$04,$A5,$00 ; E3C8 AB BD 40 06 10 04 A5 00
        .byte   $D0,$C8,$A9,$9E,$9D,$60,$06,$A9 ; E3D0 D0 C8 A9 9E 9D 60 06 A9
        .byte   $FF,$9D,$40,$06,$4C,$74,$E3,$20 ; E3D8 FF 9D 40 06 4C 74 E3 20
        .byte   $CD,$EE,$90,$05,$A9,$00,$9D,$9E ; E3E0 CD EE 90 05 A9 00 9D 9E
        .byte   $05,$60,$BD,$20,$04,$29,$40,$D0 ; E3E8 05 60 BD 20 04 29 40 D0
        .byte   $10,$38,$BD,$60,$04,$E5,$01,$85 ; E3F0 10 38 BD 60 04 E5 01 85
        .byte   $08,$BD,$40,$04,$E9,$00,$4C,$0E ; E3F8 08 BD 40 04 E9 00 4C 0E
        .byte   $E4,$18,$BD,$60,$04,$65,$01,$85 ; E400 E4 18 BD 60 04 65 01 85
        .byte   $08,$BD,$40,$04,$69,$00,$85,$09 ; E408 08 BD 40 04 69 00 85 09
        .byte   $38,$BD,$A0,$04,$E9,$08,$85,$0A ; E410 38 BD A0 04 E9 08 85 0A
        .byte   $A9,$00,$E9,$00,$85,$0B,$20,$9F ; E418 A9 00 E9 00 85 0B 20 9F
        .byte   $CB,$A6,$2B,$A4,$00,$B9,$65,$E4 ; E420 CB A6 2B A4 00 B9 65 E4
        .byte   $48,$BD,$40,$06,$10,$0F,$18,$BD ; E428 48 BD 40 06 10 0F 18 BD
        .byte   $A0,$04,$65,$03,$85,$0A,$A9,$00 ; E430 A0 04 65 03 85 0A A9 00
        .byte   $69,$00,$4C,$49,$E4,$38,$BD,$A0 ; E438 69 00 4C 49 E4 38 BD A0
        .byte   $04,$E5,$02,$85,$0A,$A9,$00,$E9 ; E440 04 E5 02 85 0A A9 00 E9
        .byte   $00,$85,$0B,$BD,$60,$04,$85,$08 ; E448 00 85 0B BD 60 04 85 08
        .byte   $BD,$40,$04,$85,$09,$20,$9F,$CB ; E450 BD 40 04 85 09 20 9F CB
        .byte   $A6,$2B,$A4,$00,$B9,$65,$E4,$85 ; E458 A6 2B A4 00 B9 65 E4 85
        .byte   $00,$68,$85,$03,$60,$00,$01,$00 ; E460 00 68 85 03 60 00 01 00
        .byte   $01,$00,$01,$01,$01,$01,$A9,$00 ; E468 01 00 01 01 01 01 A9 00
        .byte   $9D,$80,$06,$BD,$E0,$04,$D0,$33 ; E470 9D 80 06 BD E0 04 D0 33
        .byte   $BD,$C0,$06,$D0,$5D,$BD,$20,$04 ; E478 BD C0 06 D0 5D BD 20 04
        .byte   $49,$40,$9D,$20,$04,$FE,$A0,$06 ; E480 49 40 9D 20 04 FE A0 06
        .byte   $29,$40,$F0,$03,$FE,$A0,$06,$A9 ; E488 29 40 F0 03 FE A0 06 A9
        .byte   $00,$9D,$20,$06,$9D,$60,$06,$A9 ; E490 00 9D 20 06 9D 60 06 A9
        .byte   $FE,$9D,$40,$06,$A9,$01,$9D,$00 ; E498 FE 9D 40 06 A9 01 9D 00
        .byte   $06,$A9,$10,$9D,$C0,$06,$FE,$E0 ; E4A0 06 A9 10 9D C0 06 FE E0
        .byte   $04,$D0,$2F,$18,$BD,$20,$06,$69 ; E4A8 04 D0 2F 18 BD 20 06 69
        .byte   $40,$9D,$20,$06,$BD,$00,$06,$69 ; E4B0 40 9D 20 06 BD 00 06 69
        .byte   $00,$9D,$00,$06,$BD,$C0,$06,$D0 ; E4B8 00 9D 00 06 BD C0 06 D0
        .byte   $19,$A9,$00,$9D,$A0,$06,$9D,$20 ; E4C0 19 A9 00 9D A0 06 9D 20
        .byte   $06,$9D,$00,$06,$9D,$60,$06,$9D ; E4C8 06 9D 00 06 9D 60 06 9D
        .byte   $40,$06,$A9,$02,$9D,$C0,$06,$DE ; E4D0 40 06 A9 02 9D C0 06 DE
        .byte   $E0,$04,$DE,$C0,$06,$20,$CD,$EE ; E4D8 E0 04 DE C0 06 20 CD EE
        .byte   $60,$20,$E6,$E4,$60,$60,$38,$BD ; E4E0 60 20 E6 E4 60 60 38 BD
        .byte   $60,$04,$E5,$1F,$BD,$40,$04,$E5 ; E4E8 60 04 E5 1F BD 40 04 E5
        .byte   $20,$90,$04,$D0,$02,$18,$60,$5E ; E4F0 20 90 04 D0 02 18 60 5E
        .byte   $20,$04,$38,$60,$BD,$60,$04,$85 ; E4F8 20 04 38 60 BD 60 04 85
        .byte   $08,$BD,$40,$04,$85,$09,$BD,$A0 ; E500 08 BD 40 04 85 09 BD A0
        .byte   $04,$85,$0A,$A6,$00,$B9,$4C,$D4 ; E508 04 85 0A A6 00 B9 4C D4
        .byte   $9D,$00,$04,$B9,$5E,$D4,$9D,$20 ; E510 9D 00 04 B9 5E D4 9D 20
        .byte   $04,$A5,$08,$9D,$60,$04,$A5,$09 ; E518 04 A5 08 9D 60 04 A5 09
        .byte   $9D,$40,$04,$A5,$0A,$9D,$A0,$04 ; E520 9D 40 04 A5 0A 9D A0 04
        .byte   $B9,$82,$D4,$9D,$20,$06,$B9,$94 ; E528 B9 82 D4 9D 20 06 B9 94
        .byte   $D4,$9D,$00,$06,$B9,$A6,$D4,$9D ; E530 D4 9D 00 06 B9 A6 D4 9D
        .byte   $60,$06,$B9,$B8,$D4,$9D,$40,$06 ; E538 60 06 B9 B8 D4 9D 40 06
        .byte   $A9,$00,$9D,$A0,$06,$9D,$80,$06 ; E540 A9 00 9D A0 06 9D 80 06
        .byte   $9D,$E0,$04,$38,$BD,$60,$04,$E5 ; E548 9D E0 04 38 BD 60 04 E5
        .byte   $1F,$9D,$E0,$06,$A6,$2B,$60,$A9 ; E550 1F 9D E0 06 A6 2B 60 A9
        .byte   $00,$85,$01,$A5,$2C,$F0,$6A,$A5 ; E558 00 85 01 A5 2C F0 6A A5
        .byte   $BD,$D0,$66,$A5,$F9,$D0,$62,$38 ; E560 BD D0 66 A5 F9 D0 62 38
        .byte   $A5,$2D,$E5,$2E,$B0,$04,$49,$FF ; E568 A5 2D E5 2E B0 04 49 FF
        .byte   $69,$01,$BC,$E0,$06,$D9,$E1,$D4 ; E570 69 01 BC E0 06 D9 E1 D4
        .byte   $B0,$4F,$38,$AD,$A0,$04,$FD,$A0 ; E578 B0 4F 38 AD A0 04 FD A0
        .byte   $04,$B0,$04,$49,$FF,$69,$01,$D9 ; E580 04 B0 04 49 FF 69 01 D9
        .byte   $81,$D5,$B0,$3D,$BC,$00,$04,$C0 ; E588 81 D5 B0 3D BC 00 04 C0
        .byte   $76,$B0,$37,$A5,$4B,$D0,$32,$38 ; E590 76 B0 37 A5 4B D0 32 38
        .byte   $AD,$C0,$06,$F9,$3A,$ED,$8D,$C0 ; E598 AD C0 06 F9 3A ED 8D C0
        .byte   $06,$F0,$02,$B0,$0A,$A9,$00,$85 ; E5A0 06 F0 02 B0 0A A9 00 85
        .byte   $2C,$8D,$C0,$06,$4C,$0B,$C1,$AD ; E5A8 2C 8D C0 06 4C 0B C1 AD
        .byte   $20,$04,$29,$BF,$8D,$20,$04,$BD ; E5B0 20 04 29 BF 8D 20 04 BD
        .byte   $20,$04,$29,$40,$49,$40,$0D,$20 ; E5B8 20 04 29 40 49 40 0D 20
        .byte   $04,$8D,$20,$04,$20,$2F,$D3,$E6 ; E5C0 04 8D 20 04 20 2F D3 E6
        .byte   $01,$60,$A5,$AD,$D0,$1A,$5E,$20 ; E5C8 01 60 A5 AD D0 1A 5E 20
        .byte   $04,$84,$AD,$E6,$01,$BD,$E0,$04 ; E5D0 04 84 AD E6 01 BD E0 04
        .byte   $D0,$0E,$A9,$FF,$9D,$20,$01,$BD ; E5D8 D0 0E A9 FF 9D 20 01 BD
        .byte   $10,$01,$A8,$A9,$00,$99,$40,$01 ; E5E0 10 01 A8 A9 00 99 40 01
        .byte   $60,$BD,$A0,$04,$85,$00,$BD,$E0 ; E5E8 60 BD A0 04 85 00 BD E0
        .byte   $06,$85,$08,$A2,$09,$A5,$1C,$29 ; E5F0 06 85 08 A2 09 A5 1C 29
        .byte   $01,$D0,$01,$CA,$BD,$20,$04,$10 ; E5F8 01 D0 01 CA BD 20 04 10
        .byte   $30,$29,$01,$F0,$2C,$18,$BC,$90 ; E600 30 29 01 F0 2C 18 BC 90
        .byte   $05,$B9,$DC,$D4,$65,$08,$A8,$38 ; E608 05 B9 DC D4 65 08 A8 38
        .byte   $A5,$2E,$FD,$E0,$06,$B0,$04,$49 ; E610 A5 2E FD E0 06 B0 04 49
        .byte   $FF,$69,$01,$D9,$E1,$D4,$B0,$11 ; E618 FF 69 01 D9 E1 D4 B0 11
        .byte   $38,$A5,$00,$FD,$A0,$04,$B0,$04 ; E620 38 A5 00 FD A0 04 B0 04
        .byte   $49,$FF,$69,$01,$D9,$81,$D5,$90 ; E628 49 FF 69 01 D9 81 D5 90
        .byte   $0F,$CA,$CA,$E0,$02,$B0,$C5,$A6 ; E630 0F CA CA E0 02 B0 C5 A6
        .byte   $2B,$A9,$00,$9D,$00,$01,$18,$60 ; E638 2B A9 00 9D 00 01 18 60
        .byte   $A4,$A9,$B9,$64,$E9,$85,$08,$B9 ; E640 A4 A9 B9 64 E9 85 08 B9
        .byte   $6D,$E9,$85,$09,$6C,$08,$00,$A4 ; E648 6D E9 85 09 6C 08 00 A4
        .byte   $2B,$B9,$20,$04,$29,$08,$D0,$31 ; E650 2B B9 20 04 29 08 D0 31
        .byte   $B9,$00,$04,$A8,$B9,$76,$E9,$85 ; E658 B9 00 04 A8 B9 76 E9 85
        .byte   $00,$F0,$26,$5E,$20,$04,$A9,$2B ; E660 00 F0 26 5E 20 04 A9 2B
        .byte   $20,$51,$C0,$A6,$2B,$BD,$00,$01 ; E668 20 51 C0 A6 2B BD 00 01
        .byte   $D0,$30,$FE,$00,$01,$38,$BD,$C0 ; E670 D0 30 FE 00 01 38 BD C0
        .byte   $06,$E5,$00,$9D,$C0,$06,$F0,$02 ; E678 06 E5 00 9D C0 06 F0 02
        .byte   $B0,$20,$A9,$00,$9D,$C0,$06,$38 ; E680 B0 20 A9 00 9D C0 06 38
        .byte   $60,$BD,$20,$04,$49,$40,$29,$FE ; E688 60 BD 20 04 49 40 29 FE
        .byte   $9D,$20,$04,$A9,$05,$9D,$40,$06 ; E690 9D 20 04 A9 05 9D 40 06
        .byte   $9D,$00,$06,$A9,$2D,$20,$51,$C0 ; E698 9D 00 06 A9 2D 20 51 C0
        .byte   $A6,$2B,$18,$60,$A4,$2B,$B9,$20 ; E6A0 A6 2B 18 60 A4 2B B9 20
        .byte   $04,$29,$08,$D0,$4C,$B9,$00,$04 ; E6A8 04 29 08 D0 4C B9 00 04
        .byte   $A8,$BD,$E0,$04,$C9,$02,$90,$13 ; E6B0 A8 BD E0 04 C9 02 90 13
        .byte   $F0,$06,$B9,$F2,$E9,$4C,$CE,$E6 ; E6B8 F0 06 B9 F2 E9 4C CE E6
        .byte   $18,$B9,$76,$E9,$0A,$79,$76,$E9 ; E6C0 18 B9 76 E9 0A 79 76 E9
        .byte   $4C,$CE,$E6,$B9,$76,$E9,$85,$00 ; E6C8 4C CE E6 B9 76 E9 85 00
        .byte   $F0,$27,$8A,$48,$A9,$2B,$20,$51 ; E6D0 F0 27 8A 48 A9 2B 20 51
        .byte   $C0,$68,$A8,$A6,$2B,$BD,$00,$01 ; E6D8 C0 68 A8 A6 2B BD 00 01
        .byte   $D0,$27,$FE,$00,$01,$38,$BD,$C0 ; E6E0 D0 27 FE 00 01 38 BD C0
        .byte   $06,$E5,$00,$9D,$C0,$06,$F0,$02 ; E6E8 06 E5 00 9D C0 06 F0 02
        .byte   $B0,$12,$A9,$00,$9D,$C0,$06,$38 ; E6F0 B0 12 A9 00 9D C0 06 38
        .byte   $60,$A9,$2D,$20,$51,$C0,$5E,$20 ; E6F8 60 A9 2D 20 51 C0 5E 20
        .byte   $04,$4C,$09,$E7,$A9,$00,$99,$20 ; E700 04 4C 09 E7 A9 00 99 20
        .byte   $04,$A6,$2B,$18,$60,$A4,$2B,$B9 ; E708 04 A6 2B 18 60 A4 2B B9
        .byte   $20,$04,$29,$08,$D0,$32,$B9,$00 ; E710 20 04 29 08 D0 32 B9 00
        .byte   $04,$A8,$B9,$6A,$EA,$85,$00,$F0 ; E718 04 A8 B9 6A EA 85 00 F0
        .byte   $27,$8A,$48,$A9,$2B,$20,$51,$C0 ; E720 27 8A 48 A9 2B 20 51 C0
        .byte   $68,$A8,$A6,$2B,$BD,$00,$01,$D0 ; E728 68 A8 A6 2B BD 00 01 D0
        .byte   $33,$FE,$00,$01,$38,$BD,$C0,$06 ; E730 33 FE 00 01 38 BD C0 06
        .byte   $E5,$00,$9D,$C0,$06,$F0,$02,$B0 ; E738 E5 00 9D C0 06 F0 02 B0
        .byte   $C3,$A9,$00,$9D,$C0,$06,$38,$60 ; E740 C3 A9 00 9D C0 06 38 60
        .byte   $A9,$2D,$20,$51,$C0,$BD,$20,$04 ; E748 A9 2D 20 51 C0 BD 20 04
        .byte   $29,$FE,$9D,$20,$04,$A9,$3D,$9D ; E750 29 FE 9D 20 04 A9 3D 9D
        .byte   $00,$04,$A9,$00,$9D,$A0,$06,$9D ; E758 00 04 A9 00 9D A0 06 9D
        .byte   $80,$06,$A6,$2B,$18,$60,$A4,$2B ; E760 80 06 A6 2B 18 60 A4 2B
        .byte   $B9,$20,$04,$29,$08,$D0,$32,$B9 ; E768 B9 20 04 29 08 D0 32 B9
        .byte   $00,$04,$A8,$B9,$E2,$EA,$85,$00 ; E770 00 04 A8 B9 E2 EA 85 00
        .byte   $F0,$27,$8A,$48,$A9,$2B,$20,$51 ; E778 F0 27 8A 48 A9 2B 20 51
        .byte   $C0,$68,$A8,$A6,$2B,$BD,$00,$01 ; E780 C0 68 A8 A6 2B BD 00 01
        .byte   $D0,$39,$FE,$00,$01,$38,$BD,$C0 ; E788 D0 39 FE 00 01 38 BD C0
        .byte   $06,$E5,$00,$9D,$C0,$06,$F0,$02 ; E790 06 E5 00 9D C0 06 F0 02
        .byte   $B0,$2B,$A9,$00,$9D,$C0,$06,$38 ; E798 B0 2B A9 00 9D C0 06 38
        .byte   $60,$A9,$2D,$20,$51,$C0,$BD,$20 ; E7A0 60 A9 2D 20 51 C0 BD 20
        .byte   $04,$29,$F2,$9D,$20,$04,$A9,$3B ; E7A8 04 29 F2 9D 20 04 A9 3B
        .byte   $9D,$00,$04,$A9,$00,$9D,$A0,$06 ; E7B0 9D 00 04 A9 00 9D A0 06
        .byte   $9D,$80,$06,$9D,$E0,$04,$9D,$C0 ; E7B8 9D 80 06 9D E0 04 9D C0
        .byte   $06,$A6,$2B,$18,$60,$A9,$00,$99 ; E7C0 06 A6 2B 18 60 A9 00 99
        .byte   $20,$04,$F0,$F5,$A4,$2B,$B9,$20 ; E7C8 20 04 F0 F5 A4 2B B9 20
        .byte   $04,$29,$08,$D0,$32,$B9,$00,$04 ; E7D0 04 29 08 D0 32 B9 00 04
        .byte   $A8,$B9,$5A,$EB,$85,$00,$F0,$27 ; E7D8 A8 B9 5A EB 85 00 F0 27
        .byte   $8A,$48,$A9,$2B,$20,$51,$C0,$68 ; E7E0 8A 48 A9 2B 20 51 C0 68
        .byte   $A8,$A6,$2B,$BD,$00,$01,$D0,$33 ; E7E8 A8 A6 2B BD 00 01 D0 33
        .byte   $FE,$00,$01,$38,$BD,$C0,$06,$E5 ; E7F0 FE 00 01 38 BD C0 06 E5
        .byte   $00,$9D,$C0,$06,$F0,$02,$B0,$C5 ; E7F8 00 9D C0 06 F0 02 B0 C5
        .byte   $A9,$00,$9D,$C0,$06,$38,$60,$A9 ; E800 A9 00 9D C0 06 38 60 A9
        .byte   $00,$9D,$00,$06,$9D,$20,$06,$9D ; E808 00 9D 00 06 9D 20 06 9D
        .byte   $60,$06,$A9,$04,$9D,$40,$06,$A9 ; E810 60 06 A9 04 9D 40 06 A9
        .byte   $80,$9D,$20,$04,$A9,$2D,$20,$51 ; E818 80 9D 20 04 A9 2D 20 51
        .byte   $C0,$A6,$2B,$18,$60,$A4,$2B,$B9 ; E820 C0 A6 2B 18 60 A4 2B B9
        .byte   $20,$04,$29,$08,$D0,$32,$B9,$00 ; E828 20 04 29 08 D0 32 B9 00
        .byte   $04,$A8,$B9,$D2,$EB,$85,$00,$F0 ; E830 04 A8 B9 D2 EB 85 00 F0
        .byte   $27,$8A,$48,$A9,$2B,$20,$51,$C0 ; E838 27 8A 48 A9 2B 20 51 C0
        .byte   $68,$A8,$A6,$2B,$BD,$00,$01,$D0 ; E840 68 A8 A6 2B BD 00 01 D0
        .byte   $47,$FE,$00,$01,$38,$BD,$C0,$06 ; E848 47 FE 00 01 38 BD C0 06
        .byte   $E5,$00,$9D,$C0,$06,$F0,$02,$B0 ; E850 E5 00 9D C0 06 F0 02 B0
        .byte   $39,$A9,$00,$9D,$C0,$06,$38,$60 ; E858 39 A9 00 9D C0 06 38 60
        .byte   $A9,$3C,$9D,$00,$04,$BD,$20,$04 ; E860 A9 3C 9D 00 04 BD 20 04
        .byte   $29,$C0,$49,$40,$09,$04,$9D,$20 ; E868 29 C0 49 40 09 04 9D 20
        .byte   $04,$A9,$00,$9D,$A0,$06,$9D,$80 ; E870 04 A9 00 9D A0 06 9D 80
        .byte   $06,$9D,$00,$06,$9D,$60,$06,$A9 ; E878 06 9D 00 06 9D 60 06 A9
        .byte   $C0,$9D,$20,$06,$A9,$04,$9D,$40 ; E880 C0 9D 20 06 A9 04 9D 40
        .byte   $06,$A9,$2D,$20,$51,$C0,$A6,$2B ; E888 06 A9 2D 20 51 C0 A6 2B
        .byte   $18,$60,$A9,$00,$99,$20,$04,$F0 ; E890 18 60 A9 00 99 20 04 F0
        .byte   $F5,$A4,$2B,$B9,$20,$04,$29,$08 ; E898 F5 A4 2B B9 20 04 29 08
        .byte   $D0,$32,$B9,$00,$04,$A8,$B9,$4A ; E8A0 D0 32 B9 00 04 A8 B9 4A
        .byte   $EC,$85,$00,$F0,$27,$8A,$48,$A9 ; E8A8 EC 85 00 F0 27 8A 48 A9
        .byte   $2B,$20,$51,$C0,$68,$A8,$A6,$2B ; E8B0 2B 20 51 C0 68 A8 A6 2B
        .byte   $BD,$00,$01,$D0,$3C,$FE,$00,$01 ; E8B8 BD 00 01 D0 3C FE 00 01
        .byte   $38,$BD,$C0,$06,$E5,$00,$9D,$C0 ; E8C0 38 BD C0 06 E5 00 9D C0
        .byte   $06,$F0,$02,$B0,$C5,$A9,$00,$9D ; E8C8 06 F0 02 B0 C5 A9 00 9D
        .byte   $C0,$06,$38,$60,$BD,$00,$04,$C9 ; E8D0 C0 06 38 60 BD 00 04 C9
        .byte   $2F,$F0,$1E,$BD,$E0,$04,$C9,$02 ; E8D8 2F F0 1E BD E0 04 C9 02
        .byte   $F0,$17,$A9,$05,$9D,$A0,$06,$A9 ; E8E0 F0 17 A9 05 9D A0 06 A9
        .byte   $00,$9D,$80,$06,$A9,$38,$9D,$C0 ; E8E8 00 9D 80 06 A9 38 9D C0
        .byte   $06,$FE,$E0,$04,$A9,$2D,$20,$51 ; E8F0 06 FE E0 04 A9 2D 20 51
        .byte   $C0,$A6,$2B,$18,$60,$A4,$2B,$B9 ; E8F8 C0 A6 2B 18 60 A4 2B B9
        .byte   $20,$04,$29,$08,$D0,$32,$B9,$00 ; E900 20 04 29 08 D0 32 B9 00
        .byte   $04,$A8,$B9,$C2,$EC,$85,$00,$F0 ; E908 04 A8 B9 C2 EC 85 00 F0
        .byte   $27,$8A,$48,$A9,$2B,$20,$51,$C0 ; E910 27 8A 48 A9 2B 20 51 C0
        .byte   $68,$A8,$A6,$2B,$BD,$00,$01,$D0 ; E918 68 A8 A6 2B BD 00 01 D0
        .byte   $3A,$FE,$00,$01,$38,$BD,$C0,$06 ; E920 3A FE 00 01 38 BD C0 06
        .byte   $E5,$00,$9D,$C0,$06,$F0,$02,$B0 ; E928 E5 00 9D C0 06 F0 02 B0
        .byte   $2C,$A9,$00,$9D,$C0,$06,$38,$60 ; E930 2C A9 00 9D C0 06 38 60
        .byte   $A9,$03,$9D,$40,$06,$A9,$B2,$9D ; E938 A9 03 9D 40 06 A9 B2 9D
        .byte   $60,$06,$A9,$01,$9D,$00,$06,$A9 ; E940 60 06 A9 01 9D 00 06 A9
        .byte   $87,$9D,$20,$06,$BD,$20,$04,$29 ; E948 87 9D 20 06 BD 20 04 29
        .byte   $F0,$9D,$20,$04,$A9,$2D,$20,$51 ; E950 F0 9D 20 04 A9 2D 20 51
        .byte   $C0,$A6,$2B,$18,$60,$A9,$00,$99 ; E958 C0 A6 2B 18 60 A9 00 99
        .byte   $20,$04,$F0,$F5,$4F,$A4,$0D,$66 ; E960 20 04 F0 F5 4F A4 0D 66
        .byte   $CC,$25,$64,$FD,$99,$E6,$E6,$E7 ; E968 CC 25 64 FD 99 E6 E6 E7
        .byte   $E7,$E7,$E8,$E9,$E8,$E8,$07,$07 ; E970 E7 E7 E8 E9 E8 E8 07 07
        .byte   $14,$14,$14,$14,$14,$14,$14,$14 ; E978 14 14 14 14 14 14 14 14
        .byte   $0A,$0A,$02,$14,$14,$02,$00,$00 ; E980 0A 0A 02 14 14 02 00 00
        .byte   $00,$00,$00,$00,$0A,$02,$00,$01 ; E988 00 00 00 00 0A 02 00 01
        .byte   $00,$00,$00,$07,$00,$02,$00,$00 ; E990 00 00 00 07 00 02 00 00
        .byte   $14,$02,$00,$00,$00,$00,$00,$06 ; E998 14 02 00 00 00 00 00 06
        .byte   $14,$00,$04,$00,$00,$00,$00,$0A ; E9A0 14 00 04 00 00 00 00 0A
        .byte   $00,$00,$14,$00,$04,$00,$14,$00 ; E9A8 00 00 14 00 04 00 14 00
        .byte   $14,$00,$14,$07,$00,$00,$00,$00 ; E9B0 14 00 14 07 00 00 00 00
        .byte   $00,$00,$00,$14,$00,$00,$04,$04 ; E9B8 00 00 00 14 00 00 04 04
        .byte   $00,$04,$04,$00,$01,$02,$04,$04 ; E9C0 00 04 04 00 01 02 04 04
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; E9C8 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; E9D0 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; E9D8 00 00 00 00 00 00 00 00
        .byte   $07,$00,$00,$00,$00,$00,$00,$00 ; E9E0 07 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; E9E8 00 00 00 00 00 00 00 00
        .byte   $00,$00,$14,$14,$00,$00,$14,$00 ; E9F0 00 00 14 14 00 00 14 00
        .byte   $14,$00,$14,$00,$14,$14,$14,$14 ; E9F8 14 00 14 00 14 14 14 14
        .byte   $00,$14,$00,$00,$00,$00,$00,$00 ; EA00 00 14 00 00 00 00 00 00
        .byte   $14,$14,$00,$14,$00,$00,$00,$14 ; EA08 14 14 00 14 00 00 00 14
        .byte   $00,$14,$00,$00,$14,$00,$00,$00 ; EA10 00 14 00 00 14 00 00 00
        .byte   $00,$00,$00,$14,$14,$00,$14,$00 ; EA18 00 00 00 14 14 00 14 00
        .byte   $00,$00,$00,$14,$00,$00,$14,$14 ; EA20 00 00 00 14 00 00 14 14
        .byte   $00,$00,$14,$00,$14,$14,$14,$00 ; EA28 00 00 14 00 14 14 14 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$14 ; EA30 00 00 00 00 00 00 00 14
        .byte   $14,$00,$14,$14,$00,$14,$14,$00 ; EA38 14 00 14 14 00 14 14 00
        .byte   $14,$14,$14,$14,$00,$00,$00,$00 ; EA40 14 14 14 14 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; EA48 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; EA50 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$14,$00,$00,$00 ; EA58 00 00 00 00 14 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; EA60 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$14,$00 ; EA68 00 00 00 00 00 00 14 00
        .byte   $14,$00,$14,$00,$00,$14,$00,$14 ; EA70 14 00 14 00 00 14 00 14
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; EA78 00 00 00 00 00 00 00 00
        .byte   $14,$00,$00,$00,$00,$00,$00,$00 ; EA80 14 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$14,$14,$00,$00 ; EA88 00 00 00 00 14 14 00 00
        .byte   $00,$00,$00,$00,$14,$00,$14,$00 ; EA90 00 00 00 00 14 00 14 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; EA98 00 00 00 00 00 00 00 00
        .byte   $00,$00,$14,$00,$07,$00,$14,$14 ; EAA0 00 00 14 00 07 00 14 14
        .byte   $00,$00,$00,$00,$00,$00,$00,$14 ; EAA8 00 00 00 00 00 00 00 14
        .byte   $00,$00,$07,$07,$00,$07,$07,$00 ; EAB0 00 00 07 07 00 07 07 00
        .byte   $07,$04,$14,$14,$00,$00,$00,$00 ; EAB8 07 04 14 14 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; EAC0 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; EAC8 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; EAD0 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; EAD8 00 00 00 00 00 00 00 00
        .byte   $00,$00,$14,$14,$00,$00,$14,$00 ; EAE0 00 00 14 14 00 00 14 00
        .byte   $14,$00,$14,$00,$14,$14,$00,$14 ; EAE8 14 00 14 00 14 14 00 14
        .byte   $00,$07,$00,$00,$00,$00,$00,$00 ; EAF0 00 07 00 00 00 00 00 00
        .byte   $14,$14,$00,$14,$00,$00,$00,$14 ; EAF8 14 14 00 14 00 00 00 14
        .byte   $00,$14,$00,$00,$14,$07,$00,$00 ; EB00 00 14 00 00 14 07 00 00
        .byte   $00,$00,$00,$07,$14,$00,$07,$00 ; EB08 00 00 00 07 14 00 07 00
        .byte   $00,$00,$00,$00,$00,$00,$14,$00 ; EB10 00 00 00 00 00 00 14 00
        .byte   $07,$00,$14,$00,$14,$00,$14,$14 ; EB18 07 00 14 00 14 00 14 14
        .byte   $00,$00,$00,$00,$00,$00,$00,$14 ; EB20 00 00 00 00 00 00 00 14
        .byte   $14,$00,$14,$14,$00,$14,$14,$00 ; EB28 14 00 14 14 00 14 14 00
        .byte   $07,$07,$14,$14,$00,$00,$00,$00 ; EB30 07 07 14 14 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; EB38 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; EB40 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; EB48 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; EB50 00 00 00 00 00 00 00 00
        .byte   $00,$00,$14,$14,$00,$00,$00,$00 ; EB58 00 00 14 14 00 00 00 00
        .byte   $14,$00,$14,$00,$00,$14,$04,$14 ; EB60 14 00 14 00 00 14 04 14
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; EB68 00 00 00 00 00 00 00 00
        .byte   $00,$07,$00,$00,$00,$00,$00,$00 ; EB70 00 07 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$07,$00,$00 ; EB78 00 00 00 00 00 07 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; EB80 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$14,$00 ; EB88 00 00 00 00 00 00 14 00
        .byte   $07,$00,$00,$00,$00,$00,$14,$14 ; EB90 07 00 00 00 00 00 14 14
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; EB98 00 00 00 00 00 00 00 00
        .byte   $07,$00,$00,$00,$00,$02,$02,$00 ; EBA0 07 00 00 00 00 02 02 00
        .byte   $00,$04,$07,$07,$00,$00,$00,$00 ; EBA8 00 04 07 07 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; EBB0 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; EBB8 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$14,$00,$00,$00 ; EBC0 00 00 00 00 14 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; EBC8 00 00 00 00 00 00 00 00
        .byte   $00,$00,$07,$07,$00,$00,$14,$00 ; EBD0 00 00 07 07 00 00 14 00
        .byte   $14,$00,$07,$00,$04,$14,$04,$14 ; EBD8 14 00 07 00 04 14 04 14
        .byte   $00,$02,$00,$00,$00,$00,$00,$00 ; EBE0 00 02 00 00 00 00 00 00
        .byte   $0A,$04,$00,$02,$00,$00,$00,$07 ; EBE8 0A 04 00 02 00 00 00 07
        .byte   $00,$02,$00,$00,$14,$02,$00,$00 ; EBF0 00 02 00 00 14 02 00 00
        .byte   $00,$00,$00,$07,$07,$00,$04,$00 ; EBF8 00 00 00 07 07 00 04 00
        .byte   $00,$00,$00,$0A,$00,$00,$14,$00 ; EC00 00 00 00 0A 00 00 14 00
        .byte   $04,$00,$14,$00,$00,$00,$14,$07 ; EC08 04 00 14 00 00 00 14 07
        .byte   $00,$00,$00,$00,$00,$00,$00,$14 ; EC10 00 00 00 00 00 00 00 14
        .byte   $07,$00,$04,$04,$00,$04,$04,$00 ; EC18 07 00 04 04 00 04 04 00
        .byte   $04,$04,$04,$04,$00,$00,$00,$00 ; EC20 04 04 04 04 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; EC28 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; EC30 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$07,$00,$00,$00 ; EC38 00 00 00 00 07 00 00 00
        .byte   $00,$00,$00,$14,$00,$00,$00,$00 ; EC40 00 00 00 14 00 00 00 00
        .byte   $00,$00,$14,$14,$00,$00,$14,$00 ; EC48 00 00 14 14 00 00 14 00
        .byte   $14,$00,$14,$00,$14,$14,$00,$14 ; EC50 14 00 14 00 14 14 00 14
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; EC58 00 00 00 00 00 00 00 00
        .byte   $14,$14,$00,$00,$00,$00,$00,$14 ; EC60 14 14 00 00 00 00 00 14
        .byte   $00,$14,$00,$00,$14,$00,$00,$00 ; EC68 00 14 00 00 14 00 00 00
        .byte   $00,$00,$00,$14,$14,$00,$14,$0A ; EC70 00 00 00 14 14 00 14 0A
        .byte   $00,$00,$00,$14,$00,$00,$14,$00 ; EC78 00 00 00 14 00 00 14 00
        .byte   $07,$00,$14,$00,$14,$00,$14,$14 ; EC80 07 00 14 00 14 00 14 14
        .byte   $00,$00,$00,$00,$00,$00,$00,$14 ; EC88 00 00 00 00 00 00 00 14
        .byte   $07,$00,$04,$04,$00,$04,$04,$00 ; EC90 07 00 04 04 00 04 04 00
        .byte   $04,$02,$04,$04,$00,$00,$00,$00 ; EC98 04 02 04 04 00 00 00 00
        .byte   $00,$0A,$00,$00,$00,$00,$00,$00 ; ECA0 00 0A 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; ECA8 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$14 ; ECB0 00 00 00 00 00 00 00 14
        .byte   $00,$00,$00,$14,$00,$00,$00,$00 ; ECB8 00 00 00 14 00 00 00 00
        .byte   $00,$00,$14,$14,$00,$00,$14,$00 ; ECC0 00 00 14 14 00 00 14 00
        .byte   $14,$00,$14,$00,$04,$14,$02,$14 ; ECC8 14 00 14 00 04 14 02 14
        .byte   $00,$04,$00,$00,$00,$00,$00,$00 ; ECD0 00 04 00 00 00 00 00 00
        .byte   $14,$04,$00,$02,$00,$00,$00,$07 ; ECD8 14 04 00 02 00 00 00 07
        .byte   $00,$00,$00,$00,$14,$04,$00,$00 ; ECE0 00 00 00 00 14 04 00 00
        .byte   $00,$00,$00,$00,$14,$00,$14,$00 ; ECE8 00 00 00 00 14 00 14 00
        .byte   $00,$00,$00,$0A,$00,$00,$14,$00 ; ECF0 00 00 00 0A 00 00 14 00
        .byte   $04,$00,$14,$00,$14,$00,$14,$07 ; ECF8 04 00 14 00 14 00 14 07
        .byte   $00,$00,$00,$00,$00,$00,$00,$14 ; ED00 00 00 00 00 00 00 00 14
        .byte   $00,$00,$07,$07,$00,$04,$04,$00 ; ED08 00 00 07 07 00 04 04 00
        .byte   $00,$02,$14,$14,$00,$00,$00,$00 ; ED10 00 02 14 14 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; ED18 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; ED20 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$07,$00,$00,$00 ; ED28 00 00 00 00 07 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; ED30 00 00 00 00 00 00 00 00
        .byte   $00,$00,$02,$02,$02,$02,$02,$02 ; ED38 00 00 02 02 02 02 02 02
        .byte   $04,$04,$04,$04,$04,$04,$04,$01 ; ED40 04 04 04 04 04 04 04 01
        .byte   $00,$0C,$0C,$00,$00,$00,$00,$1C ; ED48 00 0C 0C 00 00 00 00 1C
        .byte   $04,$04,$02,$08,$08,$04,$00,$04 ; ED50 04 04 02 08 08 04 00 04
        .byte   $00,$04,$00,$00,$02,$08,$03,$00 ; ED58 00 04 00 00 02 08 03 00
        .byte   $00,$00,$00,$04,$04,$00,$04,$00 ; ED60 00 00 00 04 04 00 04 00
        .byte   $00,$00,$08,$08,$08,$04,$04,$02 ; ED68 00 00 08 08 08 04 04 02
        .byte   $06,$00,$04,$00,$04,$00,$02,$04 ; ED70 06 00 04 00 04 00 02 04
        .byte   $00,$02,$00,$00,$00,$00,$02,$02 ; ED78 00 02 00 00 00 00 02 02
        .byte   $04,$00,$04,$04,$00,$04,$04,$02 ; ED80 04 00 04 04 00 04 04 02
        .byte   $08,$04,$02,$02,$08,$00,$00,$00 ; ED88 08 04 02 02 08 00 00 00
        .byte   $0A,$00,$04,$04,$02,$04,$03,$04 ; ED90 0A 00 04 04 02 04 03 04
        .byte   $04,$04,$00,$08,$04,$04,$00,$1C ; ED98 04 04 00 08 04 04 00 1C
        .byte   $1C,$04,$06,$04,$08,$06,$00,$04 ; EDA0 1C 04 06 04 08 06 00 04
        .byte   $04,$06,$00,$00,$0A,$0A,$0A,$00 ; EDA8 04 06 00 00 0A 0A 0A 00
        .byte   $00,$00,$00,$00,$00,$00,$A9,$14 ; EDB0 00 00 00 00 00 00 A9 14
        .byte   $9D,$50,$01,$20,$91,$EF,$90,$05 ; EDB8 9D 50 01 20 91 EF 90 05
        .byte   $A9,$00,$9D,$50,$01,$38,$BD,$A0 ; EDC0 A9 00 9D 50 01 38 BD A0
        .byte   $04,$E9,$04,$9D,$60,$01,$60,$A9 ; EDC8 04 E9 04 9D 60 01 60 A9
        .byte   $18,$9D,$50,$01,$20,$91,$EF,$90 ; EDD0 18 9D 50 01 20 91 EF 90
        .byte   $05,$A9,$00,$9D,$50,$01,$38,$BD ; EDD8 05 A9 00 9D 50 01 38 BD
        .byte   $A0,$04,$E9,$08,$9D,$60,$01,$60 ; EDE0 A0 04 E9 08 9D 60 01 60
        .byte   $A9,$18,$9D,$50,$01,$20,$91,$EF ; EDE8 A9 18 9D 50 01 20 91 EF
        .byte   $90,$05,$A9,$00,$9D,$50,$01,$38 ; EDF0 90 05 A9 00 9D 50 01 38
        .byte   $BD,$A0,$04,$E9,$08,$9D,$60,$01 ; EDF8 BD A0 04 E9 08 9D 60 01
        .byte   $60,$20,$CC,$EF,$38,$BD,$00,$04 ; EE00 60 20 CC EF 38 BD 00 04
        .byte   $E9,$40,$A8,$B9,$79,$AF,$85,$01 ; EE08 E9 40 A8 B9 79 AF 85 01
        .byte   $BD,$20,$04,$29,$20,$F0,$1B,$A4 ; EE10 BD 20 04 29 20 F0 1B A4
        .byte   $01,$A9,$15,$D9,$58,$03,$D0,$07 ; EE18 01 A9 15 D9 58 03 D0 07
        .byte   $A9,$04,$9D,$20,$06,$D0,$06,$A5 ; EE20 A9 04 9D 20 06 D0 06 A5
        .byte   $00,$C9,$60,$B0,$29,$A9,$82,$9D ; EE28 00 C9 60 B0 29 A9 82 9D
        .byte   $20,$04,$BD,$20,$06,$C9,$04,$B0 ; EE30 20 04 BD 20 06 C9 04 B0
        .byte   $1D,$BD,$E0,$04,$29,$03,$D0,$13 ; EE38 1D BD E0 04 29 03 D0 13
        .byte   $9D,$E0,$04,$BD,$20,$06,$FE,$20 ; EE40 9D E0 04 BD 20 06 FE 20
        .byte   $06,$0A,$0A,$A8,$A6,$01,$20,$4C ; EE48 06 0A 0A A8 A6 01 20 4C
        .byte   $AF,$A6,$2B,$FE,$E0,$04,$20,$91 ; EE50 AF A6 2B FE E0 04 20 91
        .byte   $EF,$60,$BD,$20,$06,$D0,$22,$A9 ; EE58 EF 60 BD 20 06 D0 22 A9
        .byte   $6E,$9D,$E0,$04,$FE,$20,$06,$A9 ; EE60 6E 9D E0 04 FE 20 06 A9
        .byte   $00,$9D,$20,$04,$A9,$01,$85,$01 ; EE68 00 9D 20 04 A9 01 85 01
        .byte   $A9,$23,$20,$CF,$96,$A9,$83,$9D ; EE70 A9 23 20 CF 96 A9 83 9D
        .byte   $20,$04,$B0,$05,$A9,$26,$20,$37 ; EE78 20 04 B0 05 A9 26 20 37
        .byte   $F1,$20,$91,$EF,$90,$0C,$A9,$23 ; EE80 F1 20 91 EF 90 0C A9 23
        .byte   $20,$EE,$EF,$90,$05,$A9,$28,$20 ; EE88 20 EE EF 90 05 A9 28 20
        .byte   $37,$F1,$60,$60,$A9,$01,$D0,$02 ; EE90 37 F1 60 60 A9 01 D0 02
        .byte   $A9,$00,$85,$4E,$BD,$20,$04,$29 ; EE98 A9 00 85 4E BD 20 04 29
        .byte   $03,$F0,$2A,$48,$29,$01,$F0,$03 ; EEA0 03 F0 2A 48 29 01 F0 03
        .byte   $20,$57,$E5,$68,$29,$02,$F0,$1D ; EEA8 20 57 E5 68 29 02 F0 1D
        .byte   $20,$E9,$E5,$90,$18,$20,$38,$F2 ; EEB0 20 E9 E5 90 18 20 38 F2
        .byte   $A9,$06,$9D,$00,$04,$A9,$80,$9D ; EEB8 A9 06 9D 00 04 A9 80 9D
        .byte   $20,$04,$A9,$00,$9D,$80,$06,$9D ; EEC0 20 04 A9 00 9D 80 06 9D
        .byte   $A0,$06,$4C,$6D,$EF,$38,$BD,$C0 ; EEC8 A0 06 4C 6D EF 38 BD C0
        .byte   $04,$FD,$60,$06,$9D,$C0,$04,$BD ; EED0 04 FD 60 06 9D C0 04 BD
        .byte   $A0,$04,$FD,$40,$06,$9D,$A0,$04 ; EED8 A0 04 FD 40 06 9D A0 04
        .byte   $C9,$F0,$90,$03,$4C,$6A,$EF,$BD ; EEE0 C9 F0 90 03 4C 6A EF BD
        .byte   $20,$04,$29,$04,$F0,$11,$18,$BD ; EEE8 20 04 29 04 F0 11 18 BD
        .byte   $60,$06,$E5,$30,$9D,$60,$06,$BD ; EEF0 60 06 E5 30 9D 60 06 BD
        .byte   $40,$06,$E5,$31,$9D,$40,$06,$BD ; EEF8 40 06 E5 31 9D 40 06 BD
        .byte   $20,$04,$29,$40,$D0,$32,$38,$BD ; EF00 20 04 29 40 D0 32 38 BD
        .byte   $80,$04,$FD,$20,$06,$9D,$80,$04 ; EF08 80 04 FD 20 06 9D 80 04
        .byte   $BD,$60,$04,$FD,$00,$06,$9D,$60 ; EF10 BD 60 04 FD 00 06 9D 60
        .byte   $04,$BD,$40,$04,$E9,$00,$9D,$40 ; EF18 04 BD 40 04 E9 00 9D 40
        .byte   $04,$38,$BD,$60,$04,$E5,$1F,$85 ; EF20 04 38 BD 60 04 E5 1F 85
        .byte   $08,$BD,$40,$04,$E5,$20,$D0,$3A ; EF28 08 BD 40 04 E5 20 D0 3A
        .byte   $A5,$08,$C9,$08,$90,$34,$B0,$30 ; EF30 A5 08 C9 08 90 34 B0 30
        .byte   $18,$BD,$80,$04,$7D,$20,$06,$9D ; EF38 18 BD 80 04 7D 20 06 9D
        .byte   $80,$04,$BD,$60,$04,$7D,$00,$06 ; EF40 80 04 BD 60 04 7D 00 06
        .byte   $9D,$60,$04,$BD,$40,$04,$69,$00 ; EF48 9D 60 04 BD 40 04 69 00
        .byte   $9D,$40,$04,$38,$BD,$60,$04,$E5 ; EF50 9D 40 04 38 BD 60 04 E5
        .byte   $1F,$85,$08,$BD,$40,$04,$E5,$20 ; EF58 1F 85 08 BD 40 04 E5 20
        .byte   $D0,$08,$A5,$08,$C9,$F8,$B0,$02 ; EF60 D0 08 A5 08 C9 F8 B0 02
        .byte   $18,$60,$5E,$20,$04,$E0,$10,$90 ; EF68 18 60 5E 20 04 E0 10 90
        .byte   $09,$A5,$4E,$D0,$07,$A9,$FF,$9D ; EF70 09 A5 4E D0 07 A9 FF 9D
        .byte   $F0,$00,$38,$60,$A9,$FF,$9D,$20 ; EF78 F0 00 38 60 A9 FF 9D 20
        .byte   $01,$BD,$10,$01,$A8,$BD,$C0,$06 ; EF80 01 BD 10 01 A8 BD C0 06
        .byte   $99,$40,$01,$38,$60,$A9,$01,$D0 ; EF88 99 40 01 38 60 A9 01 D0
        .byte   $02,$A9,$00,$85,$4E,$BD,$20,$04 ; EF90 02 A9 00 85 4E BD 20 04
        .byte   $29,$03,$F0,$2A,$48,$29,$01,$F0 ; EF98 29 03 F0 2A 48 29 01 F0
        .byte   $03,$20,$57,$E5,$68,$29,$02,$F0 ; EFA0 03 20 57 E5 68 29 02 F0
        .byte   $1D,$20,$E9,$E5,$90,$18,$20,$38 ; EFA8 1D 20 E9 E5 90 18 20 38
        .byte   $F2,$A9,$06,$9D,$00,$04,$A9,$80 ; EFB0 F2 A9 06 9D 00 04 A9 80
        .byte   $9D,$20,$04,$A9,$00,$9D,$80,$06 ; EFB8 9D 20 04 A9 00 9D 80 06
        .byte   $9D,$A0,$06,$4C,$6D,$EF,$A5,$2F ; EFC0 9D A0 06 4C 6D EF A5 2F
        .byte   $D0,$A0,$18,$60,$BD,$20,$04,$29 ; EFC8 D0 A0 18 60 BD 20 04 29
        .byte   $BF,$9D,$20,$04,$38,$A5,$2E,$E5 ; EFD0 BF 9D 20 04 38 A5 2E E5
        .byte   $2D,$85,$00,$B0,$10,$A5,$00,$49 ; EFD8 2D 85 00 B0 10 A5 00 49
        .byte   $FF,$69,$01,$85,$00,$A9,$40,$1D ; EFE0 FF 69 01 85 00 A9 40 1D
        .byte   $20,$04,$9D,$20,$04,$60,$85,$00 ; EFE8 20 04 9D 20 04 60 85 00
        .byte   $A0,$0F,$A5,$00,$D9,$10,$04,$F0 ; EFF0 A0 0F A5 00 D9 10 04 F0
        .byte   $05,$88,$10,$F8,$38,$60,$B9,$30 ; EFF8 05 88 10 F8 38 60 B9 30
        .byte   $04,$30,$05,$88,$10,$EC,$38,$60 ; F000 04 30 05 88 10 EC 38 60
        .byte   $18,$60,$A9,$00,$85,$0B,$BD,$40 ; F008 18 60 A9 00 85 0B BD 40
        .byte   $06,$08,$10,$09,$18,$BD,$A0,$04 ; F010 06 08 10 09 18 BD A0 04
        .byte   $65,$02,$4C,$23,$F0,$38,$BD,$A0 ; F018 65 02 4C 23 F0 38 BD A0
        .byte   $04,$E5,$02,$85,$0A,$18,$BD,$60 ; F020 04 E5 02 85 0A 18 BD 60
        .byte   $04,$65,$01,$85,$08,$BD,$40,$04 ; F028 04 65 01 85 08 BD 40 04
        .byte   $69,$00,$85,$09,$E0,$0F,$B0,$06 ; F030 69 00 85 09 E0 0F B0 06
        .byte   $20,$9F,$CB,$4C,$41,$F0,$20,$C0 ; F038 20 9F CB 4C 41 F0 20 C0
        .byte   $CB,$A4,$00,$B9,$2E,$F1,$85,$02 ; F040 CB A4 00 B9 2E F1 85 02
        .byte   $A6,$2B,$38,$BD,$60,$04,$E5,$01 ; F048 A6 2B 38 BD 60 04 E5 01
        .byte   $85,$08,$BD,$40,$04,$E9,$00,$85 ; F050 85 08 BD 40 04 E9 00 85
        .byte   $09,$E0,$0F,$B0,$06,$20,$9F,$CB ; F058 09 E0 0F B0 06 20 9F CB
        .byte   $4C,$66,$F0,$20,$C0,$CB,$A6,$2B ; F060 4C 66 F0 20 C0 CB A6 2B
        .byte   $A4,$00,$B9,$2E,$F1,$05,$02,$85 ; F068 A4 00 B9 2E F1 05 02 85
        .byte   $00,$F0,$38,$28,$30,$0D,$A5,$0A ; F070 00 F0 38 28 30 0D A5 0A
        .byte   $29,$0F,$49,$0F,$38,$7D,$A0,$04 ; F078 29 0F 49 0F 38 7D A0 04
        .byte   $4C,$91,$F0,$BD,$A0,$04,$48,$A5 ; F080 4C 91 F0 BD A0 04 48 A5
        .byte   $0A,$29,$0F,$85,$02,$68,$38,$E5 ; F088 0A 29 0F 85 02 68 38 E5
        .byte   $02,$9D,$A0,$04,$A9,$00,$9D,$C0 ; F090 02 9D A0 04 A9 00 9D C0
        .byte   $04,$BD,$20,$04,$29,$04,$F0,$0A ; F098 04 BD 20 04 29 04 F0 0A
        .byte   $A9,$C0,$9D,$60,$06,$A9,$FF,$9D ; F0A0 A9 C0 9D 60 06 A9 FF 9D
        .byte   $40,$06,$60,$28,$60,$BD,$A0,$04 ; F0A8 40 06 60 28 60 BD A0 04
        .byte   $85,$0A,$A9,$00,$85,$0B,$BD,$20 ; F0B0 85 0A A9 00 85 0B BD 20
        .byte   $04,$29,$40,$08,$F0,$10,$38,$BD ; F0B8 04 29 40 08 F0 10 38 BD
        .byte   $60,$04,$65,$01,$85,$08,$BD,$40 ; F0C0 60 04 65 01 85 08 BD 40
        .byte   $04,$69,$00,$4C,$DB,$F0,$18,$BD ; F0C8 04 69 00 4C DB F0 18 BD
        .byte   $60,$04,$E5,$01,$85,$08,$BD,$40 ; F0D0 60 04 E5 01 85 08 BD 40
        .byte   $04,$E9,$00,$85,$09,$E0,$0F,$B0 ; F0D8 04 E9 00 85 09 E0 0F B0
        .byte   $06,$20,$9F,$CB,$4C,$EA,$F0,$20 ; F0E0 06 20 9F CB 4C EA F0 20
        .byte   $C0,$CB,$A6,$2B,$A4,$00,$B9,$2E ; F0E8 C0 CB A6 2B A4 00 B9 2E
        .byte   $F1,$85,$03,$F0,$35,$28,$F0,$1A ; F0F0 F1 85 03 F0 35 28 F0 1A
        .byte   $A5,$08,$29,$0F,$85,$00,$38,$BD ; F0F8 A5 08 29 0F 85 00 38 BD
        .byte   $60,$04,$E5,$00,$9D,$60,$04,$BD ; F100 60 04 E5 00 9D 60 04 BD
        .byte   $40,$04,$E9,$00,$9D,$40,$04,$4C ; F108 40 04 E9 00 9D 40 04 4C
        .byte   $0A,$F0,$A5,$08,$29,$0F,$49,$0F ; F110 0A F0 A5 08 29 0F 49 0F
        .byte   $38,$7D,$60,$04,$9D,$60,$04,$BD ; F118 38 7D 60 04 9D 60 04 BD
        .byte   $40,$04,$69,$00,$9D,$40,$04,$4C ; F120 40 04 69 00 9D 40 04 4C
        .byte   $0A,$F0,$28,$4C,$0A,$F0,$00,$01 ; F128 0A F0 28 4C 0A F0 00 01
        .byte   $00,$01,$00,$01,$01,$01,$01,$48 ; F130 00 01 00 01 01 01 01 48
        .byte   $20,$40,$DA,$B0,$33,$68,$20,$79 ; F138 20 40 DA B0 33 68 20 79
        .byte   $D7,$8A,$A8,$A6,$2B,$BD,$20,$04 ; F140 D7 8A A8 A6 2B BD 20 04
        .byte   $29,$40,$19,$30,$04,$99,$30,$04 ; F148 29 40 19 30 04 99 30 04
        .byte   $BD,$80,$04,$99,$90,$04,$BD,$60 ; F150 BD 80 04 99 90 04 BD 60
        .byte   $04,$99,$70,$04,$BD,$40,$04,$99 ; F158 04 99 70 04 BD 40 04 99
        .byte   $50,$04,$BD,$C0,$04,$99,$D0,$04 ; F160 50 04 BD C0 04 99 D0 04
        .byte   $BD,$A0,$04,$99,$B0,$04,$18,$60 ; F168 BD A0 04 99 B0 04 18 60
        .byte   $68,$A6,$2B,$38,$60,$A0,$40,$38 ; F170 68 A6 2B 38 60 A0 40 38
        .byte   $A5,$2D,$E5,$2E,$85,$00,$B0,$0A ; F178 A5 2D E5 2E 85 00 B0 0A
        .byte   $A5,$00,$49,$FF,$69,$01,$A0,$00 ; F180 A5 00 49 FF 69 01 A0 00
        .byte   $85,$00,$BD,$20,$04,$29,$BF,$9D ; F188 85 00 BD 20 04 29 BF 9D
        .byte   $20,$04,$98,$1D,$20,$04,$9D,$20 ; F190 20 04 98 1D 20 04 9D 20
        .byte   $04,$38,$AD,$A0,$04,$FD,$A0,$04 ; F198 04 38 AD A0 04 FD A0 04
        .byte   $08,$B0,$04,$49,$FF,$69,$01,$85 ; F1A0 08 B0 04 49 FF 69 01 85
        .byte   $01,$C5,$00,$B0,$3B,$A5,$09,$85 ; F1A8 01 C5 00 B0 3B A5 09 85
        .byte   $0D,$9D,$00,$06,$A5,$08,$85,$0C ; F1B0 0D 9D 00 06 A5 08 85 0C
        .byte   $9D,$20,$06,$A5,$00,$85,$0B,$A9 ; F1B8 9D 20 06 A5 00 85 0B A9
        .byte   $00,$85,$0A,$20,$71,$C8,$A5,$0F ; F1C0 00 85 0A 20 71 C8 A5 0F
        .byte   $85,$0D,$A5,$0E,$85,$0C,$A5,$01 ; F1C8 85 0D A5 0E 85 0C A5 01
        .byte   $85,$0B,$A9,$00,$85,$0A,$20,$71 ; F1D0 85 0B A9 00 85 0A 20 71
        .byte   $C8,$A6,$2B,$A5,$0F,$9D,$40,$06 ; F1D8 C8 A6 2B A5 0F 9D 40 06
        .byte   $A5,$0E,$9D,$60,$06,$4C,$20,$F2 ; F1E0 A5 0E 9D 60 06 4C 20 F2
        .byte   $A5,$09,$85,$0D,$9D,$40,$06,$A5 ; F1E8 A5 09 85 0D 9D 40 06 A5
        .byte   $08,$85,$0C,$9D,$60,$06,$A5,$01 ; F1F0 08 85 0C 9D 60 06 A5 01
        .byte   $85,$0B,$A9,$00,$85,$0A,$20,$71 ; F1F8 85 0B A9 00 85 0A 20 71
        .byte   $C8,$A5,$0F,$85,$0D,$A5,$0E,$85 ; F200 C8 A5 0F 85 0D A5 0E 85
        .byte   $0C,$A5,$00,$85,$0B,$A9,$00,$85 ; F208 0C A5 00 85 0B A9 00 85
        .byte   $0A,$20,$71,$C8,$A6,$2B,$A5,$0F ; F210 0A 20 71 C8 A6 2B A5 0F
        .byte   $9D,$00,$06,$A5,$0E,$9D,$20,$06 ; F218 9D 00 06 A5 0E 9D 20 06
        .byte   $28,$90,$14,$BD,$60,$06,$49,$FF ; F220 28 90 14 BD 60 06 49 FF
        .byte   $69,$01,$9D,$60,$06,$BD,$40,$06 ; F228 69 01 9D 60 06 BD 40 06
        .byte   $49,$FF,$69,$00,$9D,$40,$06,$60 ; F230 49 FF 69 00 9D 40 06 60
        .byte   $A5,$B1,$F0,$01,$60,$A5,$4A,$85 ; F238 A5 B1 F0 01 60 A5 4A 85
        .byte   $01,$A9,$64,$85,$02,$20,$4B,$C8 ; F240 01 A9 64 85 02 20 4B C8
        .byte   $A5,$04,$C9,$30,$90,$14,$C9,$49 ; F248 A5 04 C9 30 90 14 C9 49
        .byte   $90,$11,$C9,$58,$90,$11,$C9,$5D ; F250 90 11 C9 58 90 11 C9 5D
        .byte   $90,$11,$C9,$61,$90,$11,$C9,$62 ; F258 90 11 C9 61 90 11 C9 62
        .byte   $F0,$11,$60,$A9,$79,$D0,$14,$A9 ; F260 F0 11 60 A9 79 D0 14 A9
        .byte   $77,$D0,$10,$A9,$78,$D0,$0C,$A9 ; F268 77 D0 10 A9 78 D0 0C A9
        .byte   $76,$D0,$08,$A9,$7B,$D0,$04,$A9 ; F270 76 D0 08 A9 7B D0 04 A9
        .byte   $7A,$D0,$00,$20,$37,$F1,$B0,$0F ; F278 7A D0 00 20 37 F1 B0 0F
        .byte   $A9,$84,$99,$30,$04,$A9,$02,$99 ; F280 A9 84 99 30 04 A9 02 99
        .byte   $50,$06,$A9,$01,$99,$F0,$04,$60 ; F288 50 06 A9 01 99 F0 04 60
; ----------------------------------------------------------------------------
; Set initial PPU state and select PRG bank $0E.
reset_setup:
        lda     #$10                            ; F290 A9 10
        sta     PPUCTRL                         ; F292 8D 00 20
        lda     #$06                            ; F295 A9 06
        sta     PPUMASK                         ; F297 8D 01 20
        lda     #$0E                            ; F29A A9 0E
        jsr     select_prg_bank                 ; F29C 20 00 C0
; The startup trace mapped this jump to bank $0E at CPU $8000.
jump_to_bank_0e_startup:
        jmp     L8000                           ; F29F 4C 00 80

; ----------------------------------------------------------------------------
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F2A2 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F2AA 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F2B2 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF ; F2BA 00 00 00 00 00 00 FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F2C2 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F2CA FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F2D2 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$00 ; F2DA FF FF FF FF FF FF 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F2E2 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F2EA 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F2F2 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF ; F2FA 00 00 00 00 00 00 FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F302 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F30A FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F312 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$00 ; F31A FF FF FF FF FF FF 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F322 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F32A 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F332 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF ; F33A 00 00 00 00 00 00 FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F342 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F34A FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F352 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$00 ; F35A FF FF FF FF FF FF 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F362 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F36A 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F372 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF ; F37A 00 00 00 00 00 00 FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F382 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F38A FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F392 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$00 ; F39A FF FF FF FF FF FF 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F3A2 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F3AA 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F3B2 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF ; F3BA 00 00 00 00 00 00 FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F3C2 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F3CA FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F3D2 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$00 ; F3DA FF FF FF FF FF FF 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F3E2 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F3EA 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F3F2 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF ; F3FA 00 00 00 00 00 00 FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F402 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F40A FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F412 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$00 ; F41A FF FF FF FF FF FF 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F422 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F42A 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F432 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF ; F43A 00 00 00 00 00 00 FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F442 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F44A FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F452 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$00 ; F45A FF FF FF FF FF FF 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F462 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F46A 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F472 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF ; F47A 00 00 00 00 00 00 FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F482 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F48A FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F492 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$00 ; F49A FF FF FF FF FF FF 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F4A2 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F4AA 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F4B2 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF ; F4BA 00 00 00 00 00 00 FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F4C2 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F4CA FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F4D2 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$00 ; F4DA FF FF FF FF FF FF 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F4E2 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F4EA 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F4F2 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF ; F4FA 00 00 00 00 00 00 FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F502 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F50A FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F512 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$00 ; F51A FF FF FF FF FF FF 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F522 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F52A 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F532 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF ; F53A 00 00 00 00 00 00 FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F542 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F54A FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F552 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$00 ; F55A FF FF FF FF FF FF 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F562 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F56A 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F572 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF ; F57A 00 00 00 00 00 00 FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F582 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F58A FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F592 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$00 ; F59A FF FF FF FF FF FF 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F5A2 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F5AA 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F5B2 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF ; F5BA 00 00 00 00 00 00 FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F5C2 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F5CA FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F5D2 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$00 ; F5DA FF FF FF FF FF FF 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F5E2 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F5EA 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F5F2 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF ; F5FA 00 00 00 00 00 00 FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F602 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F60A FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F612 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$00 ; F61A FF FF FF FF FF FF 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F622 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F62A 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F632 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF ; F63A 00 00 00 00 00 00 FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F642 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F64A FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F652 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$00 ; F65A FF FF FF FF FF FF 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F662 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F66A 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F672 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF ; F67A 00 00 00 00 00 00 FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F682 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F68A FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F692 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$00 ; F69A FF FF FF FF FF FF 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F6A2 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F6AA 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F6B2 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF ; F6BA 00 00 00 00 00 00 FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F6C2 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F6CA FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F6D2 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$00 ; F6DA FF FF FF FF FF FF 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F6E2 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F6EA 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F6F2 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF ; F6FA 00 00 00 00 00 00 FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F702 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F70A FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F712 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$00 ; F71A FF FF FF FF FF FF 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F722 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F72A 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F732 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF ; F73A 00 00 00 00 00 00 FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F742 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F74A FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F752 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$00 ; F75A FF FF FF FF FF FF 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F762 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F76A 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F772 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF ; F77A 00 00 00 00 00 00 FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F782 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F78A FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F792 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$00 ; F79A FF FF FF FF FF FF 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F7A2 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F7AA 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F7B2 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF ; F7BA 00 00 00 00 00 00 FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F7C2 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F7CA FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F7D2 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$00 ; F7DA FF FF FF FF FF FF 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F7E2 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F7EA 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F7F2 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF ; F7FA 00 00 00 00 00 00 FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F802 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F80A FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F812 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$00 ; F81A FF FF FF FF FF FF 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F822 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F82A 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F832 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF ; F83A 00 00 00 00 00 00 FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F842 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F84A FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F852 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$00 ; F85A FF FF FF FF FF FF 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F862 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F86A 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F872 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF ; F87A 00 00 00 00 00 00 FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F882 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F88A FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F892 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$00 ; F89A FF FF FF FF FF FF 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F8A2 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F8AA 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F8B2 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF ; F8BA 00 00 00 00 00 00 FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F8C2 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F8CA FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F8D2 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$00 ; F8DA FF FF FF FF FF FF 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F8E2 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F8EA 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; F8F2 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$0D ; F8FA 00 00 00 00 00 00 00 0D
        .byte   $1A,$27,$34,$38,$3C,$40,$44,$4A ; F902 1A 27 34 38 3C 40 44 4A
        .byte   $50,$56,$5C,$5F,$62,$65,$68,$6D ; F90A 50 56 5C 5F 62 65 68 6D
        .byte   $72,$77,$7C,$81,$86,$8B,$90,$9C ; F912 72 77 7C 81 86 8B 90 9C
        .byte   $A4,$AB,$AF,$B3,$B3,$B7,$BB,$BF ; F91A A4 AB AF B3 B3 B7 BB BF
        .byte   $BF,$C3,$C6,$CC,$D2,$D8,$D8,$D8 ; F922 BF C3 C6 CC D2 D8 D8 D8
        .byte   $D8,$D8,$D8,$D8,$D8,$D8,$DF,$EB ; F92A D8 D8 D8 D8 D8 D8 DF EB
        .byte   $F0,$F9,$FE,$04,$0C,$10,$1B,$2A ; F932 F0 F9 FE 04 0C 10 1B 2A
        .byte   $36,$47,$4C,$4F,$56,$56,$5E,$5E ; F93A 36 47 4C 4F 56 56 5E 5E
        .byte   $5E,$5E,$5E,$5E,$5E,$5E,$5E,$5E ; F942 5E 5E 5E 5E 5E 5E 5E 5E
        .byte   $5E,$5E,$5E,$5E,$5E,$5E,$5E,$70 ; F94A 5E 5E 5E 5E 5E 5E 5E 70
        .byte   $76,$86,$8A,$96,$9A,$9E,$A2,$A8 ; F952 76 86 8A 96 9A 9E A2 A8
        .byte   $AC,$B6,$BB,$BF,$C2,$C6,$D1,$D9 ; F95A AC B6 BB BF C2 C6 D1 D9
        .byte   $DD,$E5,$ED,$F3,$F8,$0A,$10,$13 ; F962 DD E5 ED F3 F8 0A 10 13
        .byte   $19,$1F,$24,$32,$36,$3D,$43,$47 ; F96A 19 1F 24 32 36 3D 43 47
        .byte   $4B,$4F,$53,$58,$5C,$62,$66,$69 ; F972 4B 4F 53 58 5C 62 66 69
        .byte   $6D,$70,$74,$78,$78,$78,$78,$82 ; F97A 6D 70 74 78 78 78 78 82
        .byte   $8C,$8C,$8C,$90,$90,$97,$97,$9B ; F982 8C 8C 8C 90 90 97 97 9B
        .byte   $9B,$A3,$A6,$B5,$B9,$BD,$C1,$C8 ; F98A 9B A3 A6 B5 B9 BD C1 C8
        .byte   $C8,$CC,$CF,$CF,$D2,$DD,$E3,$E6 ; F992 C8 CC CF CF D2 DD E3 E6
        .byte   $F1,$FA,$FE,$04,$10,$10,$16,$16 ; F99A F1 FA FE 04 10 10 16 16
        .byte   $16,$1E,$26,$26,$26,$26,$26,$2A ; F9A2 16 1E 26 26 26 26 26 2A
        .byte   $2E,$32,$32,$40,$40,$40,$43,$46 ; F9AA 2E 32 32 40 40 40 43 46
        .byte   $58,$58,$5B,$63,$66,$79,$79,$79 ; F9B2 58 58 5B 63 66 79 79 79
        .byte   $7F,$82,$85,$89,$90,$94,$97,$97 ; F9BA 7F 82 85 89 90 94 97 97
        .byte   $97,$97,$9B,$9E,$A3,$AB,$AB,$B0 ; F9C2 97 97 9B 9E A3 AB AB B0
        .byte   $B5,$B5,$B5,$63,$C2,$C8,$CC,$CF ; F9CA B5 B5 B5 63 C2 C8 CC CF
        .byte   $CC,$E1,$E1,$E1,$E9,$40,$E9,$EE ; F9D2 CC E1 E1 E1 E9 40 E9 EE
        .byte   $F4,$F9,$FD,$01,$06,$0D,$14,$1A ; F9DA F4 F9 FD 01 06 0D 14 1A
        .byte   $20,$27,$27,$2A,$2E,$FE,$32,$36 ; F9E2 20 27 27 2A 2E FE 32 36
        .byte   $39,$42,$46,$49,$52,$63,$55,$59 ; F9EA 39 42 46 49 52 63 55 59
        .byte   $5D,$5D,$67,$6D,$6D,$71,$75,$79 ; F9F2 5D 5D 67 6D 6D 71 75 79
        .byte   $7D,$81,$84,$84,$84,$87,$FB,$FB ; F9FA 7D 81 84 84 84 87 FB FB
        .byte   $FB,$FB,$FB,$FB,$FB,$FB,$FB,$FB ; FA02 FB FB FB FB FB FB FB FB
        .byte   $FB,$FB,$FB,$FB,$FB,$FB,$FB,$FB ; FA0A FB FB FB FB FB FB FB FB
        .byte   $FB,$FB,$FB,$FB,$FB,$FB,$FB,$FB ; FA12 FB FB FB FB FB FB FB FB
        .byte   $FB,$FB,$FB,$FB,$FB,$FB,$FB,$FB ; FA1A FB FB FB FB FB FB FB FB
        .byte   $FB,$FB,$FB,$FB,$FB,$FB,$FB,$FB ; FA22 FB FB FB FB FB FB FB FB
        .byte   $FB,$FB,$FB,$FB,$FB,$FB,$FB,$FB ; FA2A FB FB FB FB FB FB FB FB
        .byte   $FB,$FB,$FB,$FC,$FC,$FC,$FC,$FC ; FA32 FB FB FB FC FC FC FC FC
        .byte   $FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC ; FA3A FC FC FC FC FC FC FC FC
        .byte   $FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC ; FA42 FC FC FC FC FC FC FC FC
        .byte   $FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC ; FA4A FC FC FC FC FC FC FC FC
        .byte   $FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC ; FA52 FC FC FC FC FC FC FC FC
        .byte   $FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC ; FA5A FC FC FC FC FC FC FC FC
        .byte   $FC,$FC,$FC,$FC,$FC,$FD,$FD,$FD ; FA62 FC FC FC FC FC FD FD FD
        .byte   $FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD ; FA6A FD FD FD FD FD FD FD FD
        .byte   $FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD ; FA72 FD FD FD FD FD FD FD FD
        .byte   $FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD ; FA7A FD FD FD FD FD FD FD FD
        .byte   $FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD ; FA82 FD FD FD FD FD FD FD FD
        .byte   $FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD ; FA8A FD FD FD FD FD FD FD FD
        .byte   $FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD ; FA92 FD FD FD FD FD FD FD FD
        .byte   $FD,$FD,$FD,$FE,$FE,$FE,$FE,$FE ; FA9A FD FD FD FE FE FE FE FE
        .byte   $FE,$FE,$FE,$FE,$FE,$FE,$FE,$FE ; FAA2 FE FE FE FE FE FE FE FE
        .byte   $FE,$FE,$FE,$FE,$FE,$FE,$FE,$FE ; FAAA FE FE FE FE FE FE FE FE
        .byte   $FE,$FE,$FE,$FE,$FE,$FE,$FE,$FE ; FAB2 FE FE FE FE FE FE FE FE
        .byte   $FE,$FE,$FE,$FE,$FE,$FE,$FE,$FE ; FABA FE FE FE FE FE FE FE FE
        .byte   $FE,$FE,$FE,$FE,$FE,$FE,$FE,$FE ; FAC2 FE FE FE FE FE FE FE FE
        .byte   $FE,$FE,$FE,$FE,$FE,$FE,$FE,$FE ; FACA FE FE FE FE FE FE FE FE
        .byte   $FE,$FE,$FE,$FE,$FE,$FE,$FE,$FE ; FAD2 FE FE FE FE FE FE FE FE
        .byte   $FE,$FE,$FE,$FF,$FF,$FF,$FF,$FF ; FADA FE FE FE FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FD,$FF,$FF ; FAE2 FF FF FF FF FF FD FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FE,$FF,$FF ; FAEA FF FF FF FF FF FE FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; FAF2 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$0A,$08 ; FAFA FF FF FF FF FF FF 0A 08
        .byte   $04,$04,$04,$04,$04,$04,$04,$04 ; FB02 04 04 04 04 04 04 04 04
        .byte   $04,$04,$05,$0A,$08,$09,$09,$09 ; FB0A 04 04 05 0A 08 09 09 09
        .byte   $09,$09,$09,$09,$09,$09,$09,$09 ; FB12 09 09 09 09 09 09 09 09
        .byte   $0A,$08,$10,$10,$10,$10,$10,$10 ; FB1A 0A 08 10 10 10 10 10 10
        .byte   $10,$10,$10,$10,$11,$0A,$08,$20 ; FB22 10 10 10 10 11 0A 08 20
        .byte   $20,$20,$20,$20,$20,$20,$20,$20 ; FB2A 20 20 20 20 20 20 20 20
        .byte   $20,$20,$01,$05,$06,$06,$01,$05 ; FB32 20 20 01 05 06 06 01 05
        .byte   $09,$09,$01,$05,$12,$12,$01,$05 ; FB3A 09 09 01 05 12 12 01 05
        .byte   $20,$20,$03,$06,$01,$03,$02,$03 ; FB42 20 20 03 06 01 03 02 03
        .byte   $03,$06,$0A,$0C,$0B,$0C,$03,$06 ; FB4A 03 06 0A 0C 0B 0C 03 06
        .byte   $0D,$0F,$0E,$0F,$03,$06,$20,$20 ; FB52 0D 0F 0E 0F 03 06 20 20
        .byte   $20,$20,$00,$00,$08,$00,$00,$14 ; FB5A 20 20 00 00 08 00 00 14
        .byte   $00,$00,$13,$00,$00,$1E,$02,$03 ; FB62 00 00 13 00 00 1E 02 03
        .byte   $06,$06,$06,$02,$03,$09,$09,$09 ; FB6A 06 06 06 02 03 09 09 09
        .byte   $02,$03,$12,$12,$12,$02,$06,$20 ; FB72 02 03 12 12 12 02 06 20
        .byte   $20,$20,$02,$01,$02,$04,$04,$02 ; FB7A 20 20 02 01 02 04 04 02
        .byte   $01,$0B,$09,$09,$02,$01,$0E,$10 ; FB82 01 0B 09 09 02 01 0E 10
        .byte   $10,$02,$01,$20,$20,$20,$09,$02 ; FB8A 10 02 01 20 20 20 09 02
        .byte   $18,$07,$07,$18,$07,$07,$18,$07 ; FB92 18 07 07 18 07 07 18 07
        .byte   $07,$18,$05,$07,$1A,$1A,$1A,$1A ; FB9A 07 18 05 07 1A 1A 1A 1A
        .byte   $1A,$1A,$04,$02,$1B,$1C,$1D,$1B ; FBA2 1A 1A 04 02 1B 1C 1D 1B
        .byte   $1B,$01,$08,$15,$16,$01,$08,$19 ; FBAA 1B 01 08 15 16 01 08 19
        .byte   $19,$01,$08,$1F,$1F,$01,$0A,$17 ; FBB2 19 01 08 1F 1F 01 0A 17
        .byte   $21,$01,$0A,$19,$19,$01,$0A,$1F ; FBBA 21 01 0A 19 19 01 0A 1F
        .byte   $1F,$00,$00,$22,$03,$08,$23,$24 ; FBC2 1F 00 00 22 03 08 23 24
        .byte   $25,$00,$03,$01,$26,$27,$28,$29 ; FBCA 25 00 03 01 26 27 28 29
        .byte   $03,$02,$1B,$1D,$1C,$1B,$04,$02 ; FBD2 03 02 1B 1D 1C 1B 04 02
        .byte   $39,$3A,$3B,$3C,$00,$09,$03,$2F ; FBDA 39 3A 3B 3C 00 09 03 2F
        .byte   $4D,$4E,$4D,$4F,$50,$4F,$51,$52 ; FBE2 4D 4E 4D 4F 50 4F 51 52
        .byte   $51,$02,$01,$3D,$3E,$3F,$06,$03 ; FBEA 51 02 01 3D 3E 3F 06 03
        .byte   $53,$56,$58,$57,$59,$56,$2E,$02 ; FBF2 53 56 58 57 59 56 2E 02
        .byte   $05,$48,$49,$4A,$03,$03,$44,$45 ; FBFA 05 48 49 4A 03 03 44 45
        .byte   $46,$47,$05,$06,$2A,$2B,$2C,$2D ; FC02 46 47 05 06 2A 2B 2C 2D
        .byte   $2C,$2E,$01,$04,$4B,$4C,$08,$06 ; FC0A 2C 2E 01 04 4B 4C 08 06
        .byte   $30,$31,$32,$33,$34,$35,$36,$37 ; FC12 30 31 32 33 34 35 36 37
        .byte   $38,$0C,$02,$5A,$5B,$5A,$5A,$2E ; FC1A 38 0C 02 5A 5B 5A 5A 2E
        .byte   $5B,$2E,$5A,$39,$3A,$3B,$3C,$00 ; FC22 5B 2E 5A 39 3A 3B 3C 00
        .byte   $09,$02,$5C,$5C,$5D,$5D,$5C,$39 ; FC2A 09 02 5C 5C 5D 5D 5C 39
        .byte   $3A,$3B,$3C,$00,$0E,$02,$5E,$5E ; FC32 3A 3B 3C 00 0E 02 5E 5E
        .byte   $5F,$5F,$5E,$5E,$2E,$5F,$2E,$5E ; FC3A 5F 5F 5E 5E 2E 5F 2E 5E
        .byte   $39,$3A,$3B,$3C,$00,$02,$03,$57 ; FC42 39 3A 3B 3C 00 02 03 57
        .byte   $54,$55,$00,$00,$44,$04,$03,$40 ; FC4A 54 55 00 00 44 04 03 40
        .byte   $41,$42,$43,$00,$05,$04,$C3,$C4 ; FC52 41 42 43 00 05 04 C3 C4
        .byte   $C5,$C6,$C6,$00,$0F,$02,$65,$62 ; FC5A C5 C6 C6 00 0F 02 65 62
        .byte   $62,$61,$61,$60,$63,$64,$63,$64 ; FC62 62 61 61 60 63 64 63 64
        .byte   $63,$64,$63,$64,$63,$60,$03,$06 ; FC6A 63 64 63 64 63 60 03 06
        .byte   $60,$66,$67,$67,$0D,$02,$63,$64 ; FC72 60 66 67 67 0D 02 63 64
        .byte   $63,$68,$69,$6A,$6B,$6C,$6D,$6B ; FC7A 63 68 69 6A 6B 6C 6D 6B
        .byte   $6A,$69,$68,$62,$01,$12,$62,$62 ; FC82 6A 69 68 62 01 12 62 62
        .byte   $09,$05,$7C,$6E,$6F,$70,$71,$72 ; FC8A 09 05 7C 6E 6F 70 71 72
        .byte   $73,$74,$75,$70,$01,$06,$7C,$7B ; FC92 73 74 75 70 01 06 7C 7B
        .byte   $01,$10,$76,$76,$01,$7E,$77,$77 ; FC9A 01 10 76 76 01 7E 77 77
        .byte   $03,$05,$78,$7A,$79,$7A,$01,$24 ; FCA2 03 05 78 7A 79 7A 01 24
        .byte   $7C,$7C,$07,$06,$84,$7D,$7E,$7F ; FCAA 7C 7C 07 06 84 7D 7E 7F
        .byte   $80,$81,$82,$7F,$02,$10,$7D,$83 ; FCB2 80 81 82 7F 02 10 7D 83
        .byte   $83,$01,$08,$86,$87,$00,$00,$84 ; FCBA 83 01 08 86 87 00 00 84
        .byte   $01,$12,$85,$85,$08,$06,$88,$89 ; FCC2 01 12 85 85 08 06 88 89
        .byte   $8A,$8B,$8C,$8D,$8E,$8F,$90,$05 ; FCCA 8A 8B 8C 8D 8E 8F 90 05
        .byte   $08,$91,$91,$91,$91,$92,$93,$01 ; FCD2 08 91 91 91 91 92 93 01
        .byte   $08,$91,$96,$05,$05,$94,$95,$94 ; FCDA 08 91 96 05 05 94 95 94
        .byte   $97,$98,$97,$05,$08,$9C,$99,$99 ; FCE2 97 98 97 05 08 9C 99 99
        .byte   $99,$9A,$9B,$03,$06,$9F,$A0,$A1 ; FCEA 99 9A 9B 03 06 9F A0 A1
        .byte   $A0,$02,$08,$9C,$9D,$9E,$0F,$03 ; FCF2 A0 02 08 9C 9D 9E 0F 03
        .byte   $A5,$A2,$A3,$A4,$A3,$A4,$A2,$A3 ; FCFA A5 A2 A3 A4 A3 A4 A2 A3
        .byte   $A4,$A3,$A4,$A2,$A3,$A4,$A3,$A2 ; FD02 A4 A3 A4 A2 A3 A4 A3 A2
        .byte   $03,$03,$A6,$A3,$A4,$A3,$00,$00 ; FD0A 03 03 A6 A3 A4 A3 00 00
        .byte   $A5,$03,$08,$AA,$A7,$A8,$A9,$03 ; FD12 A5 03 08 AA A7 A8 A9 03
        .byte   $06,$AD,$AE,$AF,$AE,$02,$06,$AA ; FD1A 06 AD AE AF AE 02 06 AA
        .byte   $AB,$AC,$0B,$06,$B4,$B3,$B0,$B1 ; FD22 AB AC 0B 06 B4 B3 B0 B1
        .byte   $B2,$B1,$B2,$B1,$B2,$B1,$B2,$B0 ; FD2A B2 B1 B2 B1 B2 B1 B2 B0
        .byte   $01,$06,$B1,$B2,$04,$06,$B0,$B3 ; FD32 01 06 B1 B2 04 06 B0 B3
        .byte   $B4,$B3,$B0,$03,$08,$B0,$B5,$B6 ; FD3A B4 B3 B0 03 08 B0 B5 B6
        .byte   $B0,$01,$18,$B7,$B8,$01,$08,$B9 ; FD42 B0 01 18 B7 B8 01 08 B9
        .byte   $BA,$01,$02,$BC,$BD,$01,$04,$BE ; FD4A BA 01 02 BC BD 01 04 BE
        .byte   $BF,$02,$06,$C0,$C1,$C2,$01,$04 ; FD52 BF 02 06 C0 C1 C2 01 04
        .byte   $C7,$C8,$03,$1C,$C9,$CA,$CB,$CC ; FD5A C7 C8 03 1C C9 CA CB CC
        .byte   $01,$05,$CC,$CD,$00,$00,$BB,$01 ; FD62 01 05 CC CD 00 00 BB 01
        .byte   $06,$CE,$CF,$00,$00,$D0,$01,$0C ; FD6A 06 CE CF 00 00 D0 01 0C
        .byte   $D2,$D1,$01,$08,$D3,$D4,$07,$02 ; FD72 D2 D1 01 08 D3 D4 07 02
        .byte   $45,$45,$46,$46,$45,$47,$45,$48 ; FD7A 45 45 46 46 45 47 45 48
        .byte   $07,$02,$45,$45,$46,$46,$45,$47 ; FD82 07 02 45 45 46 46 45 47
        .byte   $45,$48,$01,$05,$39,$3A,$04,$02 ; FD8A 45 48 01 05 39 3A 04 02
        .byte   $79,$7A,$7B,$7C,$00,$01,$06,$69 ; FD92 79 7A 7B 7C 00 01 06 69
        .byte   $6A,$05,$05,$61,$62,$61,$63,$64 ; FD9A 6A 05 05 61 62 61 63 64
        .byte   $63,$00,$00,$7D,$0C,$06,$3E,$3F ; FDA2 63 00 00 7D 0C 06 3E 3F
        .byte   $3E,$3F,$3E,$3F,$3E,$40,$3E,$41 ; FDAA 3E 3F 3E 3F 3E 40 3E 41
        .byte   $42,$42,$41,$01,$02,$44,$43,$01 ; FDB2 42 42 41 01 02 44 43 01
        .byte   $04,$7E,$7F,$01,$08,$80,$81,$04 ; FDBA 04 7E 7F 01 08 80 81 04
        .byte   $08,$82,$83,$82,$83,$82,$01,$06 ; FDC2 08 82 83 82 83 82 01 06
        .byte   $84,$85,$00,$00,$86,$00,$00,$87 ; FDCA 84 85 00 00 86 00 00 87
        .byte   $08,$04,$2C,$2C,$2D,$2E,$2F,$30 ; FDD2 08 04 2C 2C 2D 2E 2F 30
        .byte   $31,$32,$30,$03,$04,$3B,$3C,$3D ; FDDA 31 32 30 03 04 3B 3C 3D
        .byte   $3C,$00,$00,$88,$08,$06,$89,$8A ; FDE2 3C 00 00 88 08 06 89 8A
        .byte   $89,$8B,$8C,$89,$8B,$8C,$89,$06 ; FDEA 89 8B 8C 89 8B 8C 89 06
        .byte   $04,$8D,$8E,$8D,$8E,$8D,$8E,$8D ; FDF2 04 8D 8E 8D 8E 8D 8E 8D
        .byte   $01,$04,$8F,$90,$03,$00,$91,$92 ; FDFA 01 04 8F 90 03 00 91 92
        .byte   $93,$93,$09,$0A,$22,$20,$20,$1F ; FE02 93 93 09 0A 22 20 20 1F
        .byte   $1E,$1D,$1E,$1F,$21,$22,$03,$04 ; FE0A 1E 1D 1E 1F 21 22 03 04
        .byte   $01,$02,$03,$02,$05,$06,$04,$05 ; FE12 01 02 03 02 05 06 04 05
        .byte   $06,$07,$08,$09,$05,$06,$71,$72 ; FE1A 06 07 08 09 05 06 71 72
        .byte   $71,$74,$73,$73,$01,$04,$75,$76 ; FE22 71 74 73 73 01 04 75 76
        .byte   $01,$06,$13,$14,$01,$08,$11,$12 ; FE2A 01 06 13 14 01 08 11 12
        .byte   $0B,$04,$0D,$0E,$0F,$0D,$0E,$0F ; FE32 0B 04 0D 0E 0F 0D 0E 0F
        .byte   $0D,$0E,$0F,$10,$0F,$10,$00,$00 ; FE3A 0D 0E 0F 10 0F 10 00 00
        .byte   $94,$00,$00,$65,$0F,$06,$6B,$6C ; FE42 94 00 00 65 0F 06 6B 6C
        .byte   $6B,$6D,$6B,$6C,$6B,$6D,$6E,$6C ; FE4A 6B 6D 6B 6C 6B 6D 6E 6C
        .byte   $6B,$6D,$6D,$6F,$66,$66,$00,$00 ; FE52 6B 6D 6D 6F 66 66 00 00
        .byte   $70,$05,$06,$5D,$5E,$5E,$5F,$60 ; FE5A 70 05 06 5D 5E 5E 5F 60
        .byte   $5F,$00,$00,$95,$10,$03,$29,$2A ; FE62 5F 00 00 95 10 03 29 2A
        .byte   $2B,$2A,$2B,$2A,$2B,$2A,$2B,$2A ; FE6A 2B 2A 2B 2A 2B 2A 2B 2A
        .byte   $2B,$2A,$2B,$2A,$2B,$2A,$2B,$03 ; FE72 2B 2A 2B 2A 2B 2A 2B 03
        .byte   $04,$15,$16,$15,$17,$00,$00,$18 ; FE7A 04 15 16 15 17 00 00 18
        .byte   $00,$00,$19,$01,$04,$1B,$1C,$04 ; FE82 00 00 19 01 04 1B 1C 04
        .byte   $08,$23,$24,$23,$25,$25,$01,$03 ; FE8A 08 23 24 23 25 25 01 03
        .byte   $27,$28,$00,$00,$26,$01,$08,$96 ; FE92 27 28 00 00 26 01 08 96
        .byte   $97,$00,$00,$98,$02,$08,$0A,$0B ; FE9A 97 00 00 98 02 08 0A 0B
        .byte   $0C,$05,$04,$99,$9A,$9B,$9C,$9D ; FEA2 0C 05 04 99 9A 9B 9C 9D
        .byte   $9A,$02,$0A,$49,$4A,$4B,$02,$0A ; FEAA 9A 02 0A 49 4A 4B 02 0A
        .byte   $4C,$4D,$4E,$0A,$04,$57,$58,$59 ; FEB2 4C 4D 4E 0A 04 57 58 59
        .byte   $5A,$5B,$5C,$5B,$5A,$59,$58,$57 ; FEBA 5A 5B 5C 5B 5A 59 58 57
        .byte   $03,$08,$52,$53,$54,$53,$01,$04 ; FEC2 03 08 52 53 54 53 01 04
        .byte   $55,$56,$00,$00,$9E,$0F,$02,$9F ; FECA 55 56 00 00 9E 0F 02 9F
        .byte   $9F,$A0,$A0,$A2,$A2,$A1,$A1,$A3 ; FED2 9F A0 A0 A2 A2 A1 A1 A3
        .byte   $A3,$A1,$79,$7A,$7B,$7C,$00,$05 ; FEDA A3 A1 79 7A 7B 7C 00 05
        .byte   $06,$A4,$A5,$A6,$A7,$A8,$A5,$02 ; FEE2 06 A4 A5 A6 A7 A8 A5 02
        .byte   $04,$B4,$B5,$B6,$03,$03,$B7,$B8 ; FEEA 04 B4 B5 B6 03 03 B7 B8
        .byte   $B9,$BA,$02,$04,$BB,$BC,$BD,$01 ; FEF2 B9 BA 02 04 BB BC BD 01
        .byte   $04,$BE,$BF,$01,$03,$C0,$C1,$02 ; FEFA 04 BE BF 01 03 C0 C1 02
        .byte   $01,$C2,$C3,$C4,$06,$04,$C5,$C6 ; FF02 01 C2 C3 C4 06 04 C5 C6
        .byte   $C7,$C8,$C7,$04,$00,$79,$7A,$7B ; FF0A C7 C8 C7 04 00 79 7A 7B
        .byte   $7C,$00,$03,$01,$79,$7A,$7B,$7C ; FF12 7C 00 03 01 79 7A 7B 7C
        .byte   $03,$03,$C9,$CA,$CB,$CC,$04,$02 ; FF1A 03 03 C9 CA CB CC 04 02
        .byte   $CD,$CE,$CF,$D0,$D1,$00,$00,$D2 ; FF22 CD CE CF D0 D1 00 00 D2
        .byte   $01,$02,$D3,$D4,$01,$05,$D6,$D5 ; FF2A 01 02 D3 D4 01 05 D6 D5
        .byte   $01,$03,$D7,$D8,$00,$00,$D9,$06 ; FF32 01 03 D7 D8 00 00 D9 06
        .byte   $04,$33,$34,$35,$36,$37,$38,$37 ; FF3A 04 33 34 35 36 37 38 37
        .byte   $01,$02,$7A,$79,$00,$00,$68,$06 ; FF42 01 02 7A 79 00 00 68 06
        .byte   $04,$4F,$50,$51,$DA,$DA,$DB,$DA ; FF4A 04 4F 50 51 DA DA DB DA
        .byte   $00,$00,$DC,$01,$04,$DD,$DE,$01 ; FF52 00 00 DC 01 04 DD DE 01
        .byte   $08,$77,$78,$07,$04,$DF,$E0,$DF ; FF5A 08 77 78 07 04 DF E0 DF
        .byte   $E1,$E2,$E2,$E3,$E1,$03,$05,$E6 ; FF62 E1 E2 E2 E3 E1 03 05 E6
        .byte   $E4,$E5,$00,$01,$04,$A9,$AA,$01 ; FF6A E4 E5 00 01 04 A9 AA 01
        .byte   $04,$AB,$AC,$01,$04,$AD,$AE,$01 ; FF72 04 AB AC 01 04 AD AE 01
        .byte   $04,$AF,$B0,$01,$04,$B1,$B2,$00 ; FF7A 04 AF B0 01 04 B1 B2 00
        .byte   $00,$B3,$00,$00,$67,$FF,$FF,$FF ; FF82 00 B3 00 00 67 FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; FF8A FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; FF92 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$00 ; FF9A FF FF FF FF FF FF 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; FFA2 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; FFAA 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; FFB2 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF ; FFBA 00 00 00 00 00 00 FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; FFC2 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; FFCA FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; FFD2 FF FF FF FF FF FF FF FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF         ; FFDA FF FF FF FF FF FF
; ----------------------------------------------------------------------------
; Shared RESET and IRQ/BRK vector target.
reset_entry:
        sei                                     ; FFE0 78
LFFE1:
        inc     LFFE1                           ; FFE1 EE E1 FF
        jmp     reset_setup                     ; FFE4 4C 90 F2

; ----------------------------------------------------------------------------
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; FFE7 00 00 00 00 00 00 00 00
        .byte   $00                             ; FFEF 00
; A CPU write here shifts one bit into MMC1.
mmc1_prg_serial:
        .byte   $1D,$46,$00,$00,$48,$04,$00,$00 ; FFF0 1D 46 00 00 48 04 00 00
        .byte   $08,$AC                         ; FFF8 08 AC
; ----------------------------------------------------------------------------
; NMI, RESET, IRQ/BRK.
interrupt_vectors:
        .addr   nmi_handler                     ; FFFA ED CF
        .addr   reset_entry                     ; FFFC E0 FF
        .addr   reset_entry                     ; FFFE E0 FF

; End of "PRG_BANK_0F" segment
; ----------------------------------------------------------------------------
.code

