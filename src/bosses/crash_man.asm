; $07 Crash Man. Patrol, jump in response to fire and drop an aimed bomb.

crash_man:
        dex                                     ; 8CC3 CA
        lda     crash_states_lo,x               ; 8CC4 BD 08 8E
        sta     $08                             ; 8CC7 85 08
        lda     crash_states_hi,x               ; 8CC9 BD 0C 8E
        sta     $09                             ; 8CCC 85 09
        jmp     ($08)                           ; 8CCE 6C 08 00

; State 2. Resume the patrol direction saved in boss_phase.
crash_start_patrol:
        lda     boss_phase                      ; 8CD1 AD E1 04
        ora     #$83                            ; 8CD4 09 83
        sta     boss_flags                      ; 8CD6 8D 21 04
        lda     #$00                            ; 8CD9 A9 00
        sta     boss_vy_fraction                ; 8CDB 8D 61 06
        sta     boss_vy                         ; 8CDE 8D 41 06
        lda     #$47                            ; 8CE1 A9 47
        sta     boss_vx_fraction                ; 8CE3 8D 21 06
        lda     #$01                            ; 8CE6 A9 01
        sta     boss_vx                         ; 8CE8 8D 01 06
        lda     #$6A                            ; 8CEB A9 6A
        jsr     set_boss_animation              ; 8CED 20 0C A1
        inc     boss_state                      ; 8CF0 E6 B1
        jsr     crash_update                    ; 8CF2 20 F0 8D
        rts                                     ; 8CF5 60

; State 3. A B press triggers a jump even when the timer is zero.
crash_patrol:
        lda     buttons_pressed                 ; 8CF6 A5 27
        and     #BUTTON_B                       ; 8CF8 29 02
        bne     crash_start_jump                ; 8CFA D0 0A
        lda     boss_aux1                       ; 8CFC AD A7 05
        beq     crash_check_edge                ; 8CFF F0 57
        dec     boss_aux1                       ; 8D01 CE A7 05
        bne     crash_check_edge                ; 8D04 D0 52

; Aim towards the player and save the direction for the full jump.
crash_start_jump:
        lda     #$87                            ; 8D06 A9 87
        sta     boss_flags                      ; 8D08 8D 21 04
        jsr     face_player                     ; 8D0B 20 09 A2
        lda     boss_flags                      ; 8D0E AD 21 04
        sta     boss_aux2                       ; 8D11 8D A9 05
        lda     #$ED                            ; 8D14 A9 ED
        sta     boss_vy_fraction                ; 8D16 8D 61 06
        lda     #$06                            ; 8D19 A9 06
        sta     boss_vy                         ; 8D1B 8D 41 06

; Use the low random bit to choose a range 32 pixels beyond or short.
        clc                                     ; 8D1E 18
        lda     $00                             ; 8D1F A5 00
        adc     #$20                            ; 8D21 69 20
        sta     $0B                             ; 8D23 85 0B
        lda     random_byte                     ; 8D25 A5 4A
        and     #$01                            ; 8D27 29 01
        beq     crash_set_velocity              ; 8D29 F0 0B
        sec                                     ; 8D2B 38
        lda     $0B                             ; 8D2C A5 0B
        sbc     #$40                            ; 8D2E E9 40
        bcs     crash_store_distance            ; 8D30 B0 02
        lda     #$00                            ; 8D32 A9 00
crash_store_distance:
        sta     $0B                             ; 8D34 85 0B
crash_set_velocity:
        lda     #$37                            ; 8D36 A9 37
        sta     $0D                             ; 8D38 85 0D
        lda     #$00                            ; 8D3A A9 00
        sta     $0A                             ; 8D3C 85 0A
        sta     $0C                             ; 8D3E 85 0C
        jsr     divide_fixed                    ; 8D40 20 71 C8
        lda     $0F                             ; 8D43 A5 0F
        sta     boss_vx                         ; 8D45 8D 01 06
        lda     $0E                             ; 8D48 A5 0E
        sta     boss_vx_fraction                ; 8D4A 8D 21 06
        lda     #$6B                            ; 8D4D A9 6B
        jsr     set_boss_animation              ; 8D4F 20 0C A1
        lda     #$04                            ; 8D52 A9 04
        sta     boss_state                      ; 8D54 85 B1
        bne     crash_finish_patrol             ; 8D56 D0 24

; Turn when moving left below $38 or moving right at or above $C8.
crash_check_edge:
        ldx     boss_x                          ; 8D58 AE 61 04
        lda     boss_flags                      ; 8D5B AD 21 04
        and     #$40                            ; 8D5E 29 40
        bne     crash_right_edge                ; 8D60 D0 06
        cpx     #$38                            ; 8D62 E0 38
        bcs     crash_finish_patrol             ; 8D64 B0 16
        bcc     crash_turn                      ; 8D66 90 04
crash_right_edge:
        cpx     #$C8                            ; 8D68 E0 C8
        bcc     crash_finish_patrol             ; 8D6A 90 10
crash_turn:
        lda     boss_phase                      ; 8D6C AD E1 04
        eor     #$40                            ; 8D6F 49 40
        sta     boss_phase                      ; 8D71 8D E1 04
        lda     boss_flags                      ; 8D74 AD 21 04
        eor     #$40                            ; 8D77 49 40
        sta     boss_flags                      ; 8D79 8D 21 04
crash_finish_patrol:
        jsr     crash_update                    ; 8D7C 20 F0 8D
        rts                                     ; 8D7F 60

; State 4. Advance the throwing animation when vertical velocity changes sign.
crash_jump:
        lda     boss_aux2                       ; 8D80 AD A9 05
        sta     boss_flags                      ; 8D83 8D 21 04
        lda     boss_vy                         ; 8D86 AD 41 06
        php                                     ; 8D89 08
        jsr     crash_update                    ; 8D8A 20 F0 8D
        lda     #$0B                            ; 8D8D A9 0B
        sta     $01                             ; 8D8F 85 01
        lda     #$0C                            ; 8D91 A9 0C
        sta     $02                             ; 8D93 85 02
        jsr     check_boss_terrain              ; 8D95 20 D4 A2
        plp                                     ; 8D98 28
        bmi     crash_falling                   ; 8D99 30 0C
        lda     boss_vy                         ; 8D9B AD 41 06
        bpl     crash_check_frame               ; 8D9E 10 44
        lda     #$01                            ; 8DA0 A9 01
        sta     boss_frame                      ; 8DA2 8D A1 06
        bne     crash_check_frame               ; 8DA5 D0 3D

; Landing arms the next automatic jump after 156 patrol ticks.
crash_falling:
        lda     $00                             ; 8DA7 A5 00
        beq     crash_check_throw               ; 8DA9 F0 0B
        lda     #$02                            ; 8DAB A9 02
        sta     boss_state                      ; 8DAD 85 B1
        lda     #$9C                            ; 8DAF A9 9C
        sta     boss_aux1                       ; 8DB1 8D A7 05
        bne     crash_check_frame               ; 8DB4 D0 2E

; Only throw on frame 2 and only when no other bomb is active.
crash_check_throw:
        lda     boss_frame                      ; 8DB6 AD A1 06
        cmp     #$02                            ; 8DB9 C9 02
        bne     crash_check_frame               ; 8DBB D0 27
        lda     boss_frame_tick                 ; 8DBD AD 81 06
        bne     crash_check_frame               ; 8DC0 D0 22
        lda     #OBJ_CRASH_BOMB                 ; 8DC2 A9 5E
        jsr     find_attack                     ; 8DC4 20 2D A2
        bcc     crash_check_frame               ; 8DC7 90 1B
        lda     #OBJ_CRASH_BOMB                 ; 8DC9 A9 5E
        ldx     #$01                            ; 8DCB A2 01
        jsr     spawn_boss_attack               ; 8DCD 20 52 A3
        bcs     crash_check_frame               ; 8DD0 B0 12
        clc                                     ; 8DD2 18
        tya                                     ; 8DD3 98
        adc     #$10                            ; 8DD4 69 10
        tax                                     ; 8DD6 AA
        stx     object_slot                     ; 8DD7 86 2B
        lda     #$24                            ; 8DD9 A9 24
        sta     $08                             ; 8DDB 85 08
        lda     #$06                            ; 8DDD A9 06
        sta     $09                             ; 8DDF 85 09
        jsr     aim_at_player                   ; 8DE1 20 8C A3
crash_check_frame:
        lda     boss_frame                      ; 8DE4 AD A1 06
        bne     crash_face_player               ; 8DE7 D0 03
        sta     boss_frame_tick                 ; 8DE9 8D 81 06

; Turn the sprite towards the player without changing the saved heading.
crash_face_player:
        jsr     face_player                     ; 8DEC 20 09 A2
        rts                                     ; 8DEF 60

crash_update:
        lda     boss_hit_timer                  ; 8DF0 AD A8 05
        beq     crash_check_hit                 ; 8DF3 F0 04
        jsr     move_boss                       ; 8DF5 20 4F A1
        rts                                     ; 8DF8 60

crash_check_hit:
        jsr     check_hits_and_move             ; 8DF9 20 46 A1
        lda     $02                             ; 8DFC A5 02
        cmp     #$01                            ; 8DFE C9 01
        bne     crash_done                      ; 8E00 D0 05
        lda     #$12                            ; 8E02 A9 12
        sta     boss_hit_timer                  ; 8E04 8D A8 05
crash_done:
        rts                                     ; 8E07 60

crash_states_lo:
        .lobytes boss_intro, crash_start_patrol, crash_patrol, crash_jump ; 8E08 D3 D1 F6 80

crash_states_hi:
        .hibytes boss_intro, crash_start_patrol, crash_patrol, crash_jump ; 8E0C 80 8C 8C 8D
