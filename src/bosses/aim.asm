; Boss attack allocation and two-axis aiming.

; A is the attack type. On success Y indexes the 16 enemy slots, C is clear.
spawn_boss_attack:
        pha                                     ; A352 48
        jsr     find_enemy_slot                 ; A353 20 40 DA
        bcs     attack_slots_full               ; A356 B0 31
        pla                                     ; A358 68

; Copy facing, position and subpixel coordinates from the boss.
init_boss_attack:
        jsr     init_enemy_slot                 ; A359 20 79 D7
        txa                                     ; A35C 8A
        tay                                     ; A35D A8
        lda     boss_flags                      ; A35E AD 21 04
        and     #$40                            ; A361 29 40
        ora     enemy_flags,y                   ; A363 19 30 04
        sta     enemy_flags,y                   ; A366 99 30 04
        lda     boss_x_fraction                 ; A369 AD 81 04
        sta     enemy_x_fraction,y              ; A36C 99 90 04
        lda     boss_x                          ; A36F AD 61 04
        sta     enemy_x,y                       ; A372 99 70 04
        lda     boss_page                       ; A375 AD 41 04
        sta     enemy_page,y                    ; A378 99 50 04
        lda     boss_y_fraction                 ; A37B AD C1 04
        sta     enemy_y_fraction,y              ; A37E 99 D0 04
        lda     boss_y                          ; A381 AD A1 04
        sta     enemy_y,y                       ; A384 99 B0 04
        clc                                     ; A387 18
        rts                                     ; A388 60

attack_slots_full:
        pla                                     ; A389 68
        sec                                     ; A38A 38
        rts                                     ; A38B 60

; X is an absolute object slot. $09:$08 sets the speed on the longer axis.
aim_at_player:
        ldy     #$40                            ; A38C A0 40
        sec                                     ; A38E 38
        lda     player_x_pixels                 ; A38F AD 60 04
        sbc     object_x,x                      ; A392 FD 60 04
        sta     $00                             ; A395 85 00
        bcs     aim_with_horizontal_delta       ; A397 B0 0A
        lda     $00                             ; A399 A5 00
        eor     #$FF                            ; A39B 49 FF
        adc     #$01                            ; A39D 69 01
        ldy     #$00                            ; A39F A0 00
        sta     $00                             ; A3A1 85 00

; Alternate entry for Flash Man. Y supplies direction and $00 supplies distance.
aim_with_horizontal_delta:
        lda     object_flags,x                  ; A3A3 BD 20 04
        and     #$BF                            ; A3A6 29 BF
        sta     object_flags,x                  ; A3A8 9D 20 04
        tya                                     ; A3AB 98
        ora     object_flags,x                  ; A3AC 1D 20 04
        sta     object_flags,x                  ; A3AF 9D 20 04
        sec                                     ; A3B2 38
        lda     player_y_pixels                 ; A3B3 AD A0 04
        sbc     object_y,x                      ; A3B6 FD A0 04
        php                                     ; A3B9 08
        bcs     choose_aim_axis                 ; A3BA B0 04
        eor     #$FF                            ; A3BC 49 FF
        adc     #$01                            ; A3BE 69 01
choose_aim_axis:
        sta     $01                             ; A3C0 85 01
        cmp     $00                             ; A3C2 C5 00
        bcs     aim_vertical_major              ; A3C4 B0 3B
        lda     $09                             ; A3C6 A5 09
        sta     $0D                             ; A3C8 85 0D
        sta     object_vx,x                     ; A3CA 9D 00 06
        lda     $08                             ; A3CD A5 08
        sta     $0C                             ; A3CF 85 0C
        sta     object_vx_fraction,x            ; A3D1 9D 20 06
        lda     $00                             ; A3D4 A5 00
        sta     $0B                             ; A3D6 85 0B
        lda     #$00                            ; A3D8 A9 00
        sta     $0A                             ; A3DA 85 0A
        jsr     divide_fixed                    ; A3DC 20 71 C8
        lda     $0F                             ; A3DF A5 0F
        sta     $0D                             ; A3E1 85 0D
        lda     $0E                             ; A3E3 A5 0E
        sta     $0C                             ; A3E5 85 0C
        lda     $01                             ; A3E7 A5 01
        sta     $0B                             ; A3E9 85 0B
        lda     #$00                            ; A3EB A9 00
        sta     $0A                             ; A3ED 85 0A
        jsr     divide_fixed                    ; A3EF 20 71 C8
        ldx     object_slot                     ; A3F2 A6 2B
        lda     $0F                             ; A3F4 A5 0F
        sta     object_vy,x                     ; A3F6 9D 40 06
        lda     $0E                             ; A3F9 A5 0E
        sta     object_vy_fraction,x            ; A3FB 9D 60 06
        jmp     sign_vertical_speed             ; A3FE 4C 39 A4

aim_vertical_major:
        lda     $09                             ; A401 A5 09
        sta     $0D                             ; A403 85 0D
        sta     object_vy,x                     ; A405 9D 40 06
        lda     $08                             ; A408 A5 08
        sta     $0C                             ; A40A 85 0C
        sta     object_vy_fraction,x            ; A40C 9D 60 06
        lda     $01                             ; A40F A5 01
        sta     $0B                             ; A411 85 0B
        lda     #$00                            ; A413 A9 00
        sta     $0A                             ; A415 85 0A
        jsr     divide_fixed                    ; A417 20 71 C8
        lda     $0F                             ; A41A A5 0F
        sta     $0D                             ; A41C 85 0D
        lda     $0E                             ; A41E A5 0E
        sta     $0C                             ; A420 85 0C
        lda     $00                             ; A422 A5 00
        sta     $0B                             ; A424 85 0B
        lda     #$00                            ; A426 A9 00
        sta     $0A                             ; A428 85 0A
        jsr     divide_fixed                    ; A42A 20 71 C8
        ldx     object_slot                     ; A42D A6 2B
        lda     $0F                             ; A42F A5 0F
        sta     object_vx,x                     ; A431 9D 00 06
        lda     $0E                             ; A434 A5 0E
        sta     object_vx_fraction,x            ; A436 9D 20 06

; Convert downward movement to a negative Y speed.
sign_vertical_speed:
        plp                                     ; A439 28
        bcc     aim_done                        ; A43A 90 14
        lda     object_vy_fraction,x            ; A43C BD 60 06
        eor     #$FF                            ; A43F 49 FF
        adc     #$01                            ; A441 69 01
        sta     object_vy_fraction,x            ; A443 9D 60 06
        lda     object_vy,x                     ; A446 BD 40 06
        eor     #$FF                            ; A449 49 FF
        adc     #$00                            ; A44B 69 00
        sta     object_vy,x                     ; A44D 9D 40 06
aim_done:
        rts                                     ; A450 60
