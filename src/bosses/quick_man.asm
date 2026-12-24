; $04 Quick Man. Jump three times, fire on the second jump, then run.

quick_man:
        dex                                     ; 879E CA
        lda     quick_states_lo,x               ; 879F BD 4C 89
        sta     $08                             ; 87A2 85 08
        lda     quick_states_hi,x               ; 87A4 BD 51 89
        sta     $09                             ; 87A7 85 09
        jmp     ($08)                           ; 87A9 6C 08 00

; State 2. Choose the jump height, range and flight divisor together.
quick_jump:
        lda     boss_phase                      ; 87AC AD E1 04
        bne     quick_check_landing             ; 87AF D0 51
        lda     #$87                            ; 87B1 A9 87
        sta     boss_flags                      ; 87B3 8D 21 04
        jsr     face_player                     ; 87B6 20 09 A2
        lda     random_byte                     ; 87B9 A5 4A
        sta     $01                             ; 87BB 85 01
        lda     #$03                            ; 87BD A9 03
        sta     $02                             ; 87BF 85 02
        jsr     divide_u8                       ; 87C1 20 4B C8
        ldx     $04                             ; 87C4 A6 04
        lda     $00                             ; 87C6 A5 00
        clc                                     ; 87C8 18
        adc     #$20                            ; 87C9 69 20
        sta     $01                             ; 87CB 85 01
        sec                                     ; 87CD 38
        sbc     #$40                            ; 87CE E9 40
        bcs     quick_set_velocity              ; 87D0 B0 02
        lda     #$00                            ; 87D2 A9 00
quick_set_velocity:
        sta     $02                             ; 87D4 85 02
        lda     #$00                            ; 87D6 A9 00
        sta     boss_vy_fraction                ; 87D8 8D 61 06
        lda     quick_jump_vy,x                 ; 87DB BD 93 88
        sta     boss_vy                         ; 87DE 8D 41 06
        lda     $00,x                           ; 87E1 B5 00
        sta     $0B                             ; 87E3 85 0B
        lda     quick_flight_divisor,x          ; 87E5 BD 96 88
        sta     $0D                             ; 87E8 85 0D
        lda     #$00                            ; 87EA A9 00
        sta     $0A                             ; 87EC 85 0A
        sta     $0C                             ; 87EE 85 0C
        jsr     divide_fixed                    ; 87F0 20 71 C8
        lda     $0F                             ; 87F3 A5 0F
        sta     boss_vx                         ; 87F5 8D 01 06
        lda     $0E                             ; 87F8 A5 0E
        sta     boss_vx_fraction                ; 87FA 8D 21 06
        inc     boss_phase                      ; 87FD EE E1 04
        inc     boss_counter                    ; 8800 E6 B2

; Count the landing only when the vertical speed was already negative.
quick_check_landing:
        lda     #$08                            ; 8802 A9 08
        sta     $01                             ; 8804 85 01
        lda     #$0C                            ; 8806 A9 0C
        sta     $02                             ; 8808 85 02
        lda     boss_vy                         ; 880A AD 41 06
        php                                     ; 880D 08
        jsr     check_boss_terrain              ; 880E 20 D4 A2
        plp                                     ; 8811 28
        bpl     quick_check_frame               ; 8812 10 12
        lda     $00                             ; 8814 A5 00
        beq     quick_check_frame               ; 8816 F0 0E
        dec     boss_phase                      ; 8818 CE E1 04
        lda     boss_counter                    ; 881B A5 B2
        cmp     #$03                            ; 881D C9 03
        bne     quick_check_frame               ; 881F D0 05
        ldx     #$01                            ; 8821 A2 01
        jmp     quick_select_pattern            ; 8823 4C 9E 88

quick_check_frame:
        lda     boss_frame                      ; 8826 AD A1 06
        bne     quick_check_apex                ; 8829 D0 03
        sta     boss_frame_tick                 ; 882B 8D 81 06

; Detect the apex by comparing the velocity sign before and after movement.
quick_check_apex:
        lda     boss_vy                         ; 882E AD 41 06
        php                                     ; 8831 08
        jsr     quick_update                    ; 8832 20 0E 89
        plp                                     ; 8835 28
        bmi     quick_done                      ; 8836 30 5A
        lda     boss_vy                         ; 8838 AD 41 06
        bpl     quick_done                      ; 883B 10 55
        lda     boss_counter                    ; 883D A5 B2
        cmp     #$02                            ; 883F C9 02
        bne     quick_done                      ; 8841 D0 4F
        lda     boss_state                      ; 8843 A5 B1
        cmp     #$02                            ; 8845 C9 02
        bne     quick_done                      ; 8847 D0 49
        lda     #$00                            ; 8849 A9 00
        sta     boss_frame_tick                 ; 884B 8D 81 06
        lda     #$01                            ; 884E A9 01
        sta     boss_frame                      ; 8850 8D A1 06

; Aim the three boomerangs at player Y minus 24, player Y and player Y plus 24.
        lda     player_y_pixels                 ; 8853 AD A0 04
        pha                                     ; 8856 48
        sec                                     ; 8857 38
        sbc     #$18                            ; 8858 E9 18
        sta     player_y_pixels                 ; 885A 8D A0 04
        lda     #$03                            ; 885D A9 03
        sta     $02                             ; 885F 85 02
quick_spawn_boomerang:
        lda     #OBJ_QUICK_BOOMERANG            ; 8861 A9 59
        ldx     #$01                            ; 8863 A2 01
        jsr     spawn_boss_attack               ; 8865 20 52 A3
        bcs     quick_restore_player_y          ; 8868 B0 24
        tya                                     ; 886A 98
        clc                                     ; 886B 18
        adc     #$10                            ; 886C 69 10
        tax                                     ; 886E AA
        sta     object_slot                     ; 886F 85 2B
        lda     #$25                            ; 8871 A9 25
        sta     object_phase,x                  ; 8873 9D E0 04
        lda     #$04                            ; 8876 A9 04
        sta     $09                             ; 8878 85 09
        lda     #$00                            ; 887A A9 00
        sta     $08                             ; 887C 85 08
        jsr     aim_at_player                   ; 887E 20 8C A3
        clc                                     ; 8881 18
        lda     player_y_pixels                 ; 8882 AD A0 04
        adc     #$18                            ; 8885 69 18
        sta     player_y_pixels                 ; 8887 8D A0 04
        dec     $02                             ; 888A C6 02
        bne     quick_spawn_boomerang           ; 888C D0 D3
quick_restore_player_y:
        pla                                     ; 888E 68
        sta     player_y_pixels                 ; 888F 8D A0 04
quick_done:
        rts                                     ; 8892 60

quick_jump_vy:
        .byte   $07,$08,$04                     ; 8893 07 08 04

quick_flight_divisor:
        .byte   $38,$40,$20                     ; 8896 38 40 20

; State 3. Reacquire the player after the stun ends.
quick_resume:
        jsr     face_player                     ; 8899 20 09 A2
        ldx     #$00                            ; 889C A2 00

; X=0 restarts the jumps. X=1 starts the run after the third landing.
quick_select_pattern:
        lda     #$00                            ; 889E A9 00
        sta     boss_phase                      ; 88A0 8D E1 04
        sta     boss_counter                    ; 88A3 85 B2
        lda     quick_next_state,x              ; 88A5 BD B4 88
        sta     boss_state                      ; 88A8 85 B1
        lda     quick_next_animation,x          ; 88AA BD B6 88
        jsr     set_boss_animation              ; 88AD 20 0C A1
        jsr     quick_check_terrain             ; 88B0 20 03 89
        rts                                     ; 88B3 60

quick_next_state:
        .byte   $02,$05                         ; 88B4 02 05

quick_next_animation:
        .byte   $55,$58                         ; 88B6 55 58

; State 4. Count down the stun before moving backwards for one update.
quick_stunned:
        dec     boss_phase                      ; 88B8 CE E1 04
        beq     quick_end_stun                  ; 88BB F0 2A
        jsr     quick_check_terrain             ; 88BD 20 03 89
        rts                                     ; 88C0 60

; State 5. Lock the direction once and run for 62 ticks.
quick_run:
        lda     boss_phase                      ; 88C1 AD E1 04
        bne     quick_tick_run                  ; 88C4 D0 14
        lda     #$87                            ; 88C6 A9 87
        sta     boss_flags                      ; 88C8 8D 21 04
        jsr     face_player                     ; 88CB 20 09 A2
        lda     #$02                            ; 88CE A9 02
        sta     boss_vx                         ; 88D0 8D 01 06
        lda     #$3E                            ; 88D3 A9 3E
        sta     boss_counter                    ; 88D5 85 B2
        inc     boss_phase                      ; 88D7 EE E1 04
quick_tick_run:
        dec     boss_counter                    ; 88DA C6 B2
        bne     quick_finish_run                ; 88DC D0 05
        ldx     #$00                            ; 88DE A2 00
        jsr     quick_select_pattern            ; 88E0 20 9E 88
quick_finish_run:
        jsr     quick_check_terrain             ; 88E3 20 03 89
        rts                                     ; 88E6 60

quick_end_stun:
        lda     #$00                            ; 88E7 A9 00
        sta     boss_phase                      ; 88E9 8D E1 04
        sta     boss_counter                    ; 88EC 85 B2
        lda     #$03                            ; 88EE A9 03
        sta     boss_state                      ; 88F0 85 B1
        lda     #$56                            ; 88F2 A9 56
        jsr     set_boss_animation              ; 88F4 20 0C A1
        lda     #$0B                            ; 88F7 A9 0B
        sta     $01                             ; 88F9 85 01
        lda     #$0C                            ; 88FB A9 0C
        sta     $02                             ; 88FD 85 02
        jsr     move_boss_backwards             ; 88FF 20 2E A1
        rts                                     ; 8902 60

quick_check_terrain:
        lda     #$08                            ; 8903 A9 08
        sta     $01                             ; 8905 85 01
        lda     #$0C                            ; 8907 A9 0C
        sta     $02                             ; 8909 85 02
        jsr     check_boss_terrain              ; 890B 20 D4 A2

; The weapon handler returns its result in $02. Zero and one skip the stun.
quick_update:
        lda     boss_hit_timer                  ; 890E AD A8 05
        beq     quick_check_hit                 ; 8911 F0 06
        jsr     move_boss                       ; 8913 20 4F A1
        jmp     quick_update_done               ; 8916 4C 4B 89

quick_check_hit:
        jsr     check_hits_and_move             ; 8919 20 46 A1
        lda     $02                             ; 891C A5 02
        beq     quick_update_done               ; 891E F0 2B
        cmp     #$01                            ; 8920 C9 01
        bne     quick_stun                      ; 8922 D0 07
        lda     #$12                            ; 8924 A9 12
        sta     boss_hit_timer                  ; 8926 8D A8 05
        bne     quick_update_done               ; 8929 D0 20

; Other nonzero results interrupt the current action.
quick_stun:
        lda     #$00                            ; 892B A9 00
        sta     boss_vx                         ; 892D 8D 01 06
        sta     boss_vx_fraction                ; 8930 8D 21 06
        lda     #$FF                            ; 8933 A9 FF
        sta     boss_vy                         ; 8935 8D 41 06
        lda     #$C0                            ; 8938 A9 C0
        sta     boss_vy_fraction                ; 893A 8D 61 06
        lda     #$57                            ; 893D A9 57
        jsr     set_boss_animation              ; 893F 20 0C A1
        lda     #$04                            ; 8942 A9 04
        sta     boss_state                      ; 8944 85 B1
        lda     #$3E                            ; 8946 A9 3E
        sta     boss_phase                      ; 8948 8D E1 04
quick_update_done:
        rts                                     ; 894B 60

quick_states_lo:
        .lobytes boss_intro, quick_jump, quick_resume, quick_stunned, quick_run ; 894C D3 AC 99 B8 C1

quick_states_hi:
        .hibytes boss_intro, quick_jump, quick_resume, quick_stunned, quick_run ; 8951 80 87 88 88 88
