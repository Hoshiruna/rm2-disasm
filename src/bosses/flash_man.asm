; $05 Flash Man. Walk, jump over obstacles and stop time for a burst.

flash_man:
        dex                                     ; 8956 CA
        lda     flash_states_lo,x               ; 8957 BD 16 8B
        sta     $08                             ; 895A 85 08
        lda     flash_states_hi,x               ; 895C BD 1B 8B
        sta     $09                             ; 895F 85 09
        jmp     ($08)                           ; 8961 6C 08 00

; State 2. Walk until the counter reaches $BB. A wall can interrupt the walk.
flash_walk:
        lda     boss_flags                      ; 8964 AD 21 04
        ora     #$04                            ; 8967 09 04
        sta     boss_flags                      ; 8969 8D 21 04
        lda     #$06                            ; 896C A9 06
        sta     boss_vx_fraction                ; 896E 8D 21 06
        lda     #$01                            ; 8971 A9 01
        sta     boss_vx                         ; 8973 8D 01 06
        inc     boss_counter                    ; 8976 E6 B2
        lda     boss_counter                    ; 8978 A5 B2
        cmp     #$BB                            ; 897A C9 BB
        bcc     flash_check_wall                ; 897C 90 1C
        lda     #$00                            ; 897E A9 00
        sta     boss_phase                      ; 8980 8D E1 04
        lda     #$03                            ; 8983 A9 03
        sta     boss_state                      ; 8985 85 B1
        lda     #$5A                            ; 8987 A9 5A
        jsr     set_boss_animation              ; 8989 20 0C A1
        lda     #$03                            ; 898C A9 03
        sta     boss_frame                      ; 898E 8D A1 06
        jsr     flash_update                    ; 8991 20 E4 8A
        lda     #$21                            ; 8994 A9 21
        jsr     enqueue_audio_command           ; 8996 20 51 C0
        rts                                     ; 8999 60

flash_check_wall:
        jsr     flash_update                    ; 899A 20 E4 8A
        lda     $03                             ; 899D A5 03
        beq     flash_walk_done                 ; 899F F0 14
        lda     boss_state                      ; 89A1 A5 B1
        cmp     #$06                            ; 89A3 C9 06
        beq     flash_walk_done                 ; 89A5 F0 0E
        lda     #$00                            ; 89A7 A9 00
        sta     boss_phase                      ; 89A9 8D E1 04
        lda     #$05                            ; 89AC A9 05
        sta     boss_state                      ; 89AE 85 B1
        lda     #$5D                            ; 89B0 A9 5D
        jsr     set_boss_animation              ; 89B2 20 0C A1
flash_walk_done:
        rts                                     ; 89B5 60

; State 3. Stop walking and wait for frame 7 of the windup.
flash_windup:
        lda     #$00                            ; 89B6 A9 00
        sta     boss_vx_fraction                ; 89B8 8D 21 06
        sta     boss_vx                         ; 89BB 8D 01 06
        lda     boss_frame                      ; 89BE AD A1 06
        cmp     #$07                            ; 89C1 C9 07
        bne     flash_finish_frame              ; 89C3 D0 43

; Set up the time-stop effect directly in object slot $0F.
        lda     #$5F                            ; 89C5 A9 5F
        sta     $040F                           ; 89C7 8D 0F 04
        lda     #$80                            ; 89CA A9 80
        sta     $042F                           ; 89CC 8D 2F 04
        sta     $046F                           ; 89CF 8D 6F 04
        sta     $04AF                           ; 89D2 8D AF 04
        lda     boss_page                       ; 89D5 AD 41 04
        sta     $044F                           ; 89D8 8D 4F 04
        lda     #$00                            ; 89DB A9 00
        sta     $066F                           ; 89DD 8D 6F 06
        sta     $064F                           ; 89E0 8D 4F 06
        sta     $060F                           ; 89E3 8D 0F 06
        sta     $062F                           ; 89E6 8D 2F 06
        sta     $068F                           ; 89E9 8D 8F 06
        sta     $06AF                           ; 89EC 8D AF 06

; Bit 2 makes bank $0E:$84EE skip the player's state handler.
        lda     #$04                            ; 89EF A9 04
        sta     time_stop_flags                 ; 89F1 85 AA
        lda     #$20                            ; 89F3 A9 20
        sta     palette_background              ; 89F5 8D 66 03
        lda     #$06                            ; 89F8 A9 06
        sta     boss_phase                      ; 89FA 8D E1 04
        lda     #$1F                            ; 89FD A9 1F
        sta     boss_counter                    ; 89FF 85 B2
        inc     boss_state                      ; 8A01 E6 B1
        lda     #$5B                            ; 8A03 A9 5B
        jsr     set_boss_animation              ; 8A05 20 0C A1
flash_finish_frame:
        jsr     flash_update                    ; 8A08 20 E4 8A
        rts                                     ; 8A0B 60

; State 4. The animation controls when the burst starts and ends.
flash_burst:
        lda     #$0F                            ; 8A0C A9 0F
        sta     palette_background              ; 8A0E 8D 66 03
        lda     boss_frame                      ; 8A11 AD A1 06
        beq     flash_finish_frame              ; 8A14 F0 F2
        cmp     #$02                            ; 8A16 C9 02
        bne     flash_tick_burst                ; 8A18 D0 1B

; Release the player, clear the effect and reset the walking timer.
        lda     #$02                            ; 8A1A A9 02
        sta     boss_state                      ; 8A1C 85 B1
        lda     #$00                            ; 8A1E A9 00
        sta     time_stop_flags                 ; 8A20 85 AA
        sta     boss_counter                    ; 8A22 85 B2
        sta     boss_phase                      ; 8A24 8D E1 04
        lsr     $042F                           ; 8A27 4E 2F 04
        lda     #$5C                            ; 8A2A A9 5C
        jsr     set_boss_animation              ; 8A2C 20 0C A1
        jsr     face_player                     ; 8A2F 20 09 A2
        jmp     flash_finish_frame              ; 8A32 4C 08 8A

; Hold the firing pose and wait 31 ticks for the first shot, then six each.
flash_tick_burst:
        jsr     face_player                     ; 8A35 20 09 A2
        lda     #$00                            ; 8A38 A9 00
        sta     boss_frame_tick                 ; 8A3A 8D 81 06
        dec     boss_counter                    ; 8A3D C6 B2
        bne     flash_finish_frame              ; 8A3F D0 C7
        lda     #$06                            ; 8A41 A9 06
        sta     boss_counter                    ; 8A43 85 B2
        lda     player_y_pixels                 ; 8A45 AD A0 04
        pha                                     ; 8A48 48

; Aim at a vertical offset from -40 to +39 relative to the boss.
        lda     random_byte                     ; 8A49 A5 4A
        sta     $01                             ; 8A4B 85 01
        lda     #$50                            ; 8A4D A9 50
        sta     $02                             ; 8A4F 85 02
        jsr     divide_u8                       ; 8A51 20 4B C8
        sec                                     ; 8A54 38
        lda     boss_y                          ; 8A55 AD A1 04
        sbc     #$28                            ; 8A58 E9 28
        clc                                     ; 8A5A 18
        adc     $04                             ; 8A5B 65 04
        sta     player_y_pixels                 ; 8A5D 8D A0 04
        lda     #OBJ_FLASH_SHOT                 ; 8A60 A9 35
        ldx     #$01                            ; 8A62 A2 01
        jsr     spawn_boss_attack               ; 8A64 20 52 A3
        bcs     flash_count_shot                ; 8A67 B0 31
        clc                                     ; 8A69 18
        tya                                     ; 8A6A 98
        adc     #$10                            ; 8A6B 69 10
        tax                                     ; 8A6D AA
        stx     object_slot                     ; 8A6E 86 2B
        lda     #$08                            ; 8A70 A9 08
        sta     $09                             ; 8A72 85 09
        lda     #$00                            ; 8A74 A9 00
        sta     $08                             ; 8A76 85 08
        ldy     #$00                            ; 8A78 A0 00
        lda     boss_flags                      ; 8A7A AD 21 04
        and     #$40                            ; 8A7D 29 40
        pha                                     ; 8A7F 48
        bne     flash_offset_shot               ; 8A80 D0 01
        iny                                     ; 8A82 C8
flash_offset_shot:
        clc                                     ; 8A83 18
        lda     object_x,x                      ; 8A84 BD 60 04
        adc     flash_muzzle_dx,y               ; 8A87 79 AB 8A
        sta     object_x,x                      ; 8A8A 9D 60 04
        pla                                     ; 8A8D 68

; Use a fixed horizontal distance of 96 and the current facing direction.
        tay                                     ; 8A8E A8
        lda     #$60                            ; 8A8F A9 60
        sta     $00                             ; 8A91 85 00
        jsr     aim_with_horizontal_delta       ; 8A93 20 A3 A3
        lda     #$01                            ; 8A96 A9 01
        sta     object_slot                     ; 8A98 85 2B
flash_count_shot:
        pla                                     ; 8A9A 68
        sta     player_y_pixels                 ; 8A9B 8D A0 04
        ldx     #$01                            ; 8A9E A2 01
        dec     boss_phase                      ; 8AA0 CE E1 04
        bne     flash_finish_shot               ; 8AA3 D0 03
        inc     boss_frame                      ; 8AA5 EE A1 06
flash_finish_shot:
        jmp     flash_finish_frame              ; 8AA8 4C 08 8A

flash_muzzle_dx:
        .byte   $08,$F8                         ; 8AAB 08 F8

; State 5. Jump past an obstacle and resume walking when falling onto ground.
flash_jump:
        lda     boss_phase                      ; 8AAD AD E1 04
        bne     flash_check_landing             ; 8AB0 D0 18
        jsr     face_player                     ; 8AB2 20 09 A2
        lda     #$00                            ; 8AB5 A9 00
        sta     boss_vy_fraction                ; 8AB7 8D 61 06
        sta     boss_vx                         ; 8ABA 8D 01 06
        lda     #$04                            ; 8ABD A9 04
        sta     boss_vy                         ; 8ABF 8D 41 06
        lda     #$80                            ; 8AC2 A9 80
        sta     boss_vx_fraction                ; 8AC4 8D 21 06
        inc     boss_phase                      ; 8AC7 EE E1 04
flash_check_landing:
        jsr     flash_update                    ; 8ACA 20 E4 8A
        bne     flash_resume_walk               ; 8ACD D0 01
flash_jump_done:
        rts                                     ; 8ACF 60

flash_resume_walk:
        lda     boss_state                      ; 8AD0 A5 B1
        cmp     #$06                            ; 8AD2 C9 06
        beq     flash_jump_done                 ; 8AD4 F0 F9
        lda     #$00                            ; 8AD6 A9 00
        sta     boss_phase                      ; 8AD8 8D E1 04
        lda     #$02                            ; 8ADB A9 02
        sta     boss_state                      ; 8ADD 85 B1
        lda     #$5C                            ; 8ADF A9 5C
        jsr     set_boss_animation              ; 8AE1 20 0C A1
flash_update:
        lda     boss_hit_timer                  ; 8AE4 AD A8 05
        beq     flash_check_hit                 ; 8AE7 F0 06
        jsr     move_boss                       ; 8AE9 20 4F A1
        jmp     flash_collision                 ; 8AEC 4C FE 8A

flash_check_hit:
        jsr     check_hits_and_move             ; 8AEF 20 46 A1
        lda     $02                             ; 8AF2 A5 02
        cmp     #$01                            ; 8AF4 C9 01
        bne     flash_collision                 ; 8AF6 D0 06
        lda     #$12                            ; 8AF8 A9 12
        sta     boss_hit_timer                  ; 8AFA 8D A8 05
        rts                                     ; 8AFD 60

; Return a nonzero floor result only on the way down.
flash_collision:
        lda     #$08                            ; 8AFE A9 08
        sta     $01                             ; 8B00 85 01
        lda     #$0C                            ; 8B02 A9 0C
        sta     $02                             ; 8B04 85 02
        lda     boss_vy                         ; 8B06 AD 41 06
        php                                     ; 8B09 08
        jsr     check_boss_terrain              ; 8B0A 20 D4 A2
        plp                                     ; 8B0D 28
        bpl     flash_not_landed                ; 8B0E 10 03
        lda     $00                             ; 8B10 A5 00
        rts                                     ; 8B12 60

flash_not_landed:
        lda     #$00                            ; 8B13 A9 00
        rts                                     ; 8B15 60

flash_states_lo:
        .lobytes boss_intro, flash_walk, flash_windup, flash_burst, flash_jump ; 8B16 D3 64 B6 0C AD

flash_states_hi:
        .hibytes boss_intro, flash_walk, flash_windup, flash_burst, flash_jump ; 8B1B 80 89 89 8A 8A
