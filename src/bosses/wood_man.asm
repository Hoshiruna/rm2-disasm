; $02 Wood Man. Raise a shield, drop leaves, throw the shield and jump.

wood_man:
        dex                                     ; 84FB CA
        lda     wood_states_lo,x                ; 84FC BD 4E 86
        sta     $08                             ; 84FF 85 08
        lda     wood_states_hi,x                ; 8501 BD 52 86
        sta     $09                             ; 8504 85 09
        jmp     ($08)                           ; 8506 6C 08 00

; State 2. Create one shield, then launch three leaves 18 ticks apart.
wood_prepare_shield:
        jsr     face_player                     ; 8509 20 09 A2
        lda     boss_phase                      ; 850C AD E1 04
        bne     wood_check_leaf_count           ; 850F D0 0D
        lda     #OBJ_LEAF_SHIELD                ; 8511 A9 61
        ldx     #$01                            ; 8513 A2 01
        jsr     spawn_boss_attack               ; 8515 20 52 A3
        inc     boss_phase                      ; 8518 EE E1 04
        jmp     wood_finish_prepare             ; 851B 4C 7B 85

wood_check_leaf_count:
        cmp     #$04                            ; 851E C9 04
        bcs     wood_wait_for_leaves            ; 8520 B0 19
        inc     boss_counter                    ; 8522 E6 B2
        lda     boss_counter                    ; 8524 A5 B2
        cmp     #$12                            ; 8526 C9 12
        bne     wood_finish_leaf                ; 8528 D0 0E
        lda     #$00                            ; 852A A9 00
        sta     boss_counter                    ; 852C 85 B2
        inc     boss_phase                      ; 852E EE E1 04
        lda     #OBJ_WOOD_LEAF                  ; 8531 A9 62
        ldx     #$01                            ; 8533 A2 01
        jsr     spawn_boss_attack               ; 8535 20 52 A3
wood_finish_leaf:
        jmp     wood_finish_prepare             ; 8538 4C 7B 85

; Wait until the rising leaves are gone, then drop four from fixed positions.
wood_wait_for_leaves:
        lda     #OBJ_WOOD_LEAF                  ; 853B A9 62
        jsr     find_attack                     ; 853D 20 2D A2
        bcc     wood_finish_prepare             ; 8540 90 39
        lda     #$03                            ; 8542 A9 03
        sta     $02                             ; 8544 85 02
wood_spawn_falling_leaf:
        lda     #OBJ_WOOD_LEAF                  ; 8546 A9 62
        ldx     #$01                            ; 8548 A2 01
        jsr     spawn_boss_attack               ; 854A 20 52 A3
        bcs     wood_ready_to_throw             ; 854D B0 25
        ldx     $02                             ; 854F A6 02
        lda     #$C1                            ; 8551 A9 C1
        sta     enemy_flags,y                   ; 8553 99 30 04
        lda     #$20                            ; 8556 A9 20
        sta     enemy_y,y                       ; 8558 99 B0 04

; A nonzero phase selects the swaying motion in bank $0E.
        lda     #$01                            ; 855B A9 01
        sta     enemy_phase,y                   ; 855D 99 F0 04
        lda     #$FE                            ; 8560 A9 FE
        sta     enemy_vy,y                      ; 8562 99 50 06
        lda     #$02                            ; 8565 A9 02
        sta     enemy_vx,y                      ; 8567 99 10 06
        lda     wood_leaf_x,x                   ; 856A BD 7F 85
        sta     enemy_x,y                       ; 856D 99 70 04
        dec     $02                             ; 8570 C6 02
        bpl     wood_spawn_falling_leaf         ; 8572 10 D2
wood_ready_to_throw:
        inc     boss_state                      ; 8574 E6 B1
        lda     #$6F                            ; 8576 A9 6F
        jsr     set_boss_animation              ; 8578 20 0C A1
wood_finish_prepare:
        jsr     wood_update                     ; 857B 20 36 86
        rts                                     ; 857E 60

wood_leaf_x:
        .byte   $40,$70,$A0,$D0                 ; 857F 40 70 A0 D0

; State 3. On frame 2 send the shield forward at four pixels per update.
wood_throw_shield:
        lda     boss_frame                      ; 8583 AD A1 06
        cmp     #$02                            ; 8586 C9 02
        bcc     wood_finish_throw               ; 8588 90 2D
        bne     wood_start_jump                 ; 858A D0 24
        lda     boss_frame_tick                 ; 858C AD 81 06
        bne     wood_finish_throw               ; 858F D0 26
        lda     #OBJ_LEAF_SHIELD                ; 8591 A9 61
        jsr     find_attack                     ; 8593 20 2D A2
        bcs     wood_finish_throw               ; 8596 B0 1F
        lda     #$04                            ; 8598 A9 04
        sta     enemy_vx,y                      ; 859A 99 10 06
        lda     enemy_flags,y                   ; 859D B9 30 04
        and     #$BF                            ; 85A0 29 BF
        sta     $00                             ; 85A2 85 00
        lda     boss_flags                      ; 85A4 AD 21 04
        and     #$40                            ; 85A7 29 40
        ora     $00                             ; 85A9 05 00
        sta     enemy_flags,y                   ; 85AB 99 30 04
        bne     wood_finish_throw               ; 85AE D0 07
wood_start_jump:
        lda     #$6E                            ; 85B0 A9 6E
        jsr     set_boss_animation              ; 85B2 20 0C A1
        inc     boss_state                      ; 85B5 E6 B1
wood_finish_throw:
        jsr     wood_update                     ; 85B7 20 36 86
        rts                                     ; 85BA 60

; State 4. Wait for the takeoff frame, then hold it until landing.
wood_jump:
        jsr     wood_update                     ; 85BB 20 36 86
        lda     boss_frame                      ; 85BE AD A1 06
        cmp     #$02                            ; 85C1 C9 02
        bcc     wood_jump_done                  ; 85C3 90 70
        bne     wood_wait_for_landing_pose      ; 85C5 D0 52
        lda     boss_frame_tick                 ; 85C7 AD 81 06
        bne     wood_jump_collision             ; 85CA D0 12
        lda     #$04                            ; 85CC A9 04
        sta     boss_vy                         ; 85CE 8D 41 06
        lda     #$01                            ; 85D1 A9 01
        sta     boss_vx                         ; 85D3 8D 01 06
        lda     boss_flags                      ; 85D6 AD 21 04
        ora     #$04                            ; 85D9 09 04
        sta     boss_flags                      ; 85DB 8D 21 04
wood_jump_collision:
        lda     #$01                            ; 85DE A9 01
        sta     boss_frame_tick                 ; 85E0 8D 81 06

; Preserve the sign of the vertical speed across the terrain check.
        lda     boss_vy                         ; 85E3 AD 41 06
        php                                     ; 85E6 08
        lda     #$0F                            ; 85E7 A9 0F
        sta     $01                             ; 85E9 85 01
        lda     #$10                            ; 85EB A9 10
        sta     $02                             ; 85ED 85 02
        jsr     check_boss_terrain              ; 85EF 20 D4 A2
        plp                                     ; 85F2 28
        bpl     wood_jump_done                  ; 85F3 10 40
        lda     $00                             ; 85F5 A5 00
        beq     wood_jump_done                  ; 85F7 F0 3C
        lda     #$03                            ; 85F9 A9 03
        sta     boss_frame                      ; 85FB 8D A1 06
        lda     #$00                            ; 85FE A9 00
        sta     boss_vy                         ; 8600 8D 41 06
        sta     boss_vy_fraction                ; 8603 8D 61 06
        sta     boss_vx                         ; 8606 8D 01 06
        sta     boss_frame_tick                 ; 8609 8D 81 06
        sta     boss_phase                      ; 860C 8D E1 04
        sta     boss_counter                    ; 860F 85 B2
        lda     boss_flags                      ; 8611 AD 21 04
        and     #$FB                            ; 8614 29 FB
        sta     boss_flags                      ; 8616 8D 21 04

; Restart only after both the landing pose and the last falling leaf.
wood_wait_for_landing_pose:
        lda     boss_frame                      ; 8619 AD A1 06
        cmp     #$04                            ; 861C C9 04
        bne     wood_jump_done                  ; 861E D0 15
        lda     #$00                            ; 8620 A9 00
        sta     boss_frame_tick                 ; 8622 8D 81 06
        lda     #OBJ_WOOD_LEAF                  ; 8625 A9 62
        jsr     find_attack                     ; 8627 20 2D A2
        bcc     wood_jump_done                  ; 862A 90 09
        lda     #$02                            ; 862C A9 02
        sta     boss_state                      ; 862E 85 B1
        lda     #$6D                            ; 8630 A9 6D
        jsr     set_boss_animation              ; 8632 20 0C A1
wood_jump_done:
        rts                                     ; 8635 60

wood_update:
        lda     boss_hit_timer                  ; 8636 AD A8 05
        beq     wood_check_hit                  ; 8639 F0 04
        jsr     move_boss                       ; 863B 20 4F A1
        rts                                     ; 863E 60

wood_check_hit:
        jsr     check_hits_and_move             ; 863F 20 46 A1
        lda     $02                             ; 8642 A5 02
        cmp     #$01                            ; 8644 C9 01
        bne     wood_done                       ; 8646 D0 05
        lda     #$12                            ; 8648 A9 12
        sta     boss_hit_timer                  ; 864A 8D A8 05
wood_done:
        rts                                     ; 864D 60

wood_states_lo:
        .lobytes boss_intro, wood_prepare_shield, wood_throw_shield, wood_jump ; 864E D3 09 83 BB

wood_states_hi:
        .hibytes boss_intro, wood_prepare_shield, wood_throw_shield, wood_jump ; 8652 80 85 85 85
