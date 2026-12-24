; $01 Air Man. Blow three formations across the room, then change sides.

air_man:
        dex                                     ; 82E3 CA
        lda     air_states_lo,x                 ; 82E4 BD F3 84
        sta     $08                             ; 82E7 85 08
        lda     air_states_hi,x                 ; 82E9 BD F7 84
        sta     $09                             ; 82EC 85 09
        jmp     ($08)                           ; 82EE 6C 08 00

; State 2. Reset the push before starting another wave or changing sides.
air_start_wave:
        lda     #$00                            ; 82F1 A9 00
        sta     floor_effect                    ; 82F3 85 40
        sta     push_speed_fraction             ; 82F5 85 4F
        sta     push_speed                      ; 82F7 85 50
        lda     boss_counter                    ; 82F9 A5 B2
        cmp     #$03                            ; 82FB C9 03
        bne     air_choose_pattern              ; 82FD D0 1C
        lda     #$00                            ; 82FF A9 00
        sta     boss_counter                    ; 8301 85 B2
        lda     #$68                            ; 8303 A9 68
        jsr     set_boss_animation              ; 8305 20 0C A1
        lda     boss_flags                      ; 8308 AD 21 04
        ora     #$04                            ; 830B 09 04
        sta     boss_flags                      ; 830D 8D 21 04
        lda     #$04                            ; 8310 A9 04
        sta     boss_state                      ; 8312 85 B1
        lda     #$FF                            ; 8314 A9 FF
        sta     boss_vy                         ; 8316 8D 41 06
        bne     air_finish_wave                 ; 8319 D0 5F

; Pick one of five formations. Its first entry is six times the remainder.
air_choose_pattern:
        lda     random_byte                     ; 831B A5 4A
        sta     $01                             ; 831D 85 01
        lda     #$05                            ; 831F A9 05
        sta     $02                             ; 8321 85 02
        jsr     divide_u8                       ; 8323 20 4B C8
        ldx     $04                             ; 8326 A6 04
        lda     air_wind_delays,x               ; 8328 BD 7E 83
        sta     boss_phase                      ; 832B 8D E1 04
        lda     $04                             ; 832E A5 04
        asl     a                               ; 8330 0A
        sta     $01                             ; 8331 85 01
        asl     a                               ; 8333 0A
        adc     $01                             ; 8334 65 01
        sta     $01                             ; 8336 85 01
        lda     #$06                            ; 8338 A9 06
        sta     $02                             ; 833A 85 02

; Spawn all six tornadoes and give each its own speed and travel time.
air_spawn_tornado:
        lda     #OBJ_AIR_TORNADO                ; 833C A9 5D
        ldx     #$01                            ; 833E A2 01
        jsr     spawn_boss_attack               ; 8340 20 52 A3
        ldx     $01                             ; 8343 A6 01
        lda     air_tornado_vy_fraction,x       ; 8345 BD 83 83
        sta     enemy_vy_fraction,y             ; 8348 99 70 06
        lda     air_tornado_vy,x                ; 834B BD A1 83
        sta     enemy_vy,y                      ; 834E 99 50 06
        lda     air_tornado_vx_fraction,x       ; 8351 BD BF 83
        sta     enemy_vx_fraction,y             ; 8354 99 30 06
        lda     air_tornado_vx,x                ; 8357 BD DD 83
        sta     enemy_vx,y                      ; 835A 99 10 06
        lda     air_tornado_duration,x          ; 835D BD FB 83
        sta     enemy_phase,y                   ; 8360 99 F0 04
        inc     $01                             ; 8363 E6 01
        dec     $02                             ; 8365 C6 02
        bne     air_spawn_tornado               ; 8367 D0 D3
        lda     #$3F                            ; 8369 A9 3F
        jsr     enqueue_audio_command           ; 836B 20 51 C0
        inc     boss_counter                    ; 836E E6 B2
        inc     boss_state                      ; 8370 E6 B1
        lda     #$00                            ; 8372 A9 00
        sta     boss_frame                      ; 8374 8D A1 06
        sta     boss_frame_tick                 ; 8377 8D 81 06
air_finish_wave:
        jsr     air_update                      ; 837A 20 D9 84
        rts                                     ; 837D 60

; One wind delay per formation. Each row below holds six tornadoes.
air_wind_delays:
        .byte   $44,$4A,$42,$43,$43             ; 837E 44 4A 42 43 43

air_tornado_vy_fraction:
        .byte   $00,$F0,$50,$3C,$00,$00         ; 8383 00 F0 50 3C 00 00
        .byte   $D3,$CD,$68,$0F,$1A,$00         ; 8389 D3 CD 68 0F 1A 00
        .byte   $A7,$68,$00,$7F,$B1,$A7         ; 838F A7 68 00 7F B1 A7
        .byte   $88,$50,$D4,$D0,$D0,$B9         ; 8395 88 50 D4 D0 D0 B9
        .byte   $98,$50,$3C,$1A,$7C,$35         ; 839B 98 50 3C 1A 7C 35

air_tornado_vy:
        .byte   $04,$03,$03,$02,$02,$00         ; 83A1 04 03 03 02 02 00
        .byte   $03,$03,$02,$02,$01,$00         ; 83A7 03 03 02 02 01 00
        .byte   $03,$02,$02,$01,$00,$FF         ; 83AD 03 02 02 01 00 FF
        .byte   $03,$03,$02,$01,$01,$FF         ; 83B3 03 03 02 01 01 FF
        .byte   $03,$03,$02,$01,$00,$00         ; 83B9 03 03 02 01 00 00

air_tornado_vx_fraction:
        .byte   $00,$B1,$3C,$50,$76,$00         ; 83BF 00 B1 3C 50 76 00
        .byte   $2B,$3C,$31,$6B,$DB,$00         ; 83C5 2B 3C 31 6B DB 00
        .byte   $A0,$31,$76,$B5,$F0,$FC         ; 83CB A0 31 76 B5 F0 FC
        .byte   $E0,$3C,$D4,$90,$90,$FD         ; 83D1 E0 3C D4 90 90 FD
        .byte   $C0,$3C,$50,$DB,$F8,$FE         ; 83D7 C0 3C 50 DB F8 FE

air_tornado_vx:
        .byte   $00,$00,$02,$03,$03,$04         ; 83DD 00 00 02 03 03 04
        .byte   $01,$01,$03,$03,$03,$04         ; 83E3 01 01 03 03 03 04
        .byte   $01,$03,$03,$03,$03,$03         ; 83E9 01 03 03 03 03 03
        .byte   $01,$02,$02,$03,$03,$03         ; 83EF 01 02 02 03 03 03
        .byte   $01,$02,$03,$03,$03,$03         ; 83F5 01 02 03 03 03 03

air_tornado_duration:
        .byte   $0C,$16,$24,$0E,$24,$18         ; 83FB 0C 16 24 0E 24 18
        .byte   $1B,$0E,$1E,$2A,$1D,$0C         ; 8401 1B 0E 1E 2A 1D 0C
        .byte   $0D,$0A,$20,$15,$22,$18         ; 8407 0D 0A 20 15 22 18
        .byte   $21,$15,$05,$0D,$23,$1C         ; 840D 21 15 05 0D 23 1C
        .byte   $1A,$0E,$1C,$1D,$10,$24         ; 8413 1A 0E 1C 1D 10 24

; State 3. Let the formation spread out before blowing it across the room.
air_blow:
        lda     boss_phase                      ; 8419 AD E1 04
        beq     air_check_tornadoes             ; 841C F0 0C
air_wait:
        lda     #$00                            ; 841E A9 00
        sta     boss_frame_tick                 ; 8420 8D 81 06
        dec     boss_phase                      ; 8423 CE E1 04
        jsr     air_update                      ; 8426 20 D9 84
        rts                                     ; 8429 60

; A set carry means the last tornado has left the active object list.
air_check_tornadoes:
        lda     #OBJ_AIR_TORNADO                ; 842A A9 5D
        jsr     find_attack                     ; 842C 20 2D A2
        bcc     air_apply_wind                  ; 842F 90 05
        dec     boss_state                      ; 8431 C6 B1
        jmp     air_wait                        ; 8433 4C 1E 84

; Accelerate the player and the tornadoes together by $00.10 per update.
air_apply_wind:
        lda     #$01                            ; 8436 A9 01
        sta     floor_effect                    ; 8438 85 40
        lda     boss_flags                      ; 843A AD 21 04
        and     #$40                            ; 843D 29 40
        sta     push_direction                  ; 843F 85 AF
        clc                                     ; 8441 18
        lda     push_speed_fraction             ; 8442 A5 4F
        adc     #$10                            ; 8444 69 10
        sta     push_speed_fraction             ; 8446 85 4F
        lda     push_speed                      ; 8448 A5 50
        adc     #$00                            ; 844A 69 00
        sta     push_speed                      ; 844C 85 50
        cmp     #$04                            ; 844E C9 04
        bne     air_scan_tornadoes              ; 8450 D0 04
        lda     #$00                            ; 8452 A9 00
        sta     push_speed_fraction             ; 8454 85 4F

; Search the enemy slots from $0F down and replace each tornado's X speed.
air_scan_tornadoes:
        ldy     #$0F                            ; 8456 A0 0F
        lda     #OBJ_AIR_TORNADO                ; 8458 A9 5D
        sta     $00                             ; 845A 85 00
air_next_tornado:
        jsr     find_attack_from_y              ; 845C 20 31 A2
        bcs     air_loop_animation              ; 845F B0 0D
        lda     push_speed_fraction             ; 8461 A5 4F
        sta     enemy_vx_fraction,y             ; 8463 99 30 06
        lda     push_speed                      ; 8466 A5 50
        sta     enemy_vx,y                      ; 8468 99 10 06
        dey                                     ; 846B 88
        bpl     air_next_tornado                ; 846C 10 EE
air_loop_animation:
        lda     boss_frame                      ; 846E AD A1 06
        cmp     #$03                            ; 8471 C9 03
        bne     air_finish_wind                 ; 8473 D0 05
        lda     #$01                            ; 8475 A9 01
        sta     boss_frame                      ; 8477 8D A1 06
air_finish_wind:
        ldx     #$01                            ; 847A A2 01
        jsr     air_update                      ; 847C 20 D9 84
        rts                                     ; 847F 60

; State 4. Three ground contacts select two jumps and a final stop.
air_jump:
        jsr     air_update                      ; 8480 20 D9 84
        lda     #$0B                            ; 8483 A9 0B
        sta     $01                             ; 8485 85 01
        lda     #$10                            ; 8487 A9 10
        sta     $02                             ; 8489 85 02
        jsr     check_boss_terrain              ; 848B 20 D4 A2
        lda     $00                             ; 848E A5 00
        beq     air_jump_done                   ; 8490 F0 3A
        ldx     boss_counter                    ; 8492 A6 B2
        lda     air_jump_vy_fraction,x          ; 8494 BD CD 84
        sta     boss_vy_fraction                ; 8497 8D 61 06
        lda     air_jump_vy,x                   ; 849A BD D0 84
        sta     boss_vy                         ; 849D 8D 41 06
        lda     air_jump_vx_fraction,x          ; 84A0 BD D3 84
        sta     boss_vx_fraction                ; 84A3 8D 21 06
        lda     air_jump_vx,x                   ; 84A6 BD D6 84
        sta     boss_vx                         ; 84A9 8D 01 06
        inc     boss_counter                    ; 84AC E6 B2
        lda     boss_counter                    ; 84AE A5 B2
        cmp     #$03                            ; 84B0 C9 03
        bne     air_jump_done                   ; 84B2 D0 18

; Turn around and start another group of three waves.
        lda     #$02                            ; 84B4 A9 02
        sta     boss_state                      ; 84B6 85 B1
        lda     boss_flags                      ; 84B8 AD 21 04
        and     #$FB                            ; 84BB 29 FB
        eor     #$40                            ; 84BD 49 40
        sta     boss_flags                      ; 84BF 8D 21 04
        lda     #$00                            ; 84C2 A9 00
        sta     boss_counter                    ; 84C4 85 B2
        lda     #$67                            ; 84C6 A9 67
        jsr     set_boss_animation              ; 84C8 20 0C A1
        rts                                     ; 84CB 60

air_jump_done:
        rts                                     ; 84CC 60

; The last entry in each table stops motion after the second jump.
air_jump_vy_fraction:
        .byte   $E6,$76,$00                     ; 84CD E6 76 00

air_jump_vy:
        .byte   $04,$07,$00                     ; 84D0 04 07 00

air_jump_vx_fraction:
        .byte   $39,$9A,$00                     ; 84D3 39 9A 00

air_jump_vx:
        .byte   $01,$01,$00                     ; 84D6 01 01 00
air_update:
        lda     boss_hit_timer                  ; 84D9 AD A8 05
        beq     air_check_hit                   ; 84DC F0 06
        jsr     move_boss                       ; 84DE 20 4F A1
        jmp     air_done                        ; 84E1 4C F2 84

air_check_hit:
        jsr     check_hits_and_move             ; 84E4 20 46 A1
        lda     $02                             ; 84E7 A5 02
        cmp     #$01                            ; 84E9 C9 01
        bne     air_done                        ; 84EB D0 05
        lda     #$12                            ; 84ED A9 12
        sta     boss_hit_timer                  ; 84EF 8D A8 05
air_done:
        rts                                     ; 84F2 60

air_states_lo:
        .lobytes boss_intro, air_start_wave, air_blow, air_jump ; 84F3 D3 F1 19 80

air_states_hi:
        .hibytes boss_intro, air_start_wave, air_blow, air_jump ; 84F7 80 82 84 84
