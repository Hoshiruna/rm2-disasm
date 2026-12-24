; $03 Bubble Man. Fire bouncing bubbles, swim up and sink while shooting.

bubble_man:
        dex                                     ; 8656 CA
        lda     bubble_states_lo,x              ; 8657 BD 96 87
        sta     $08                             ; 865A 85 08
        lda     bubble_states_hi,x              ; 865C BD 9A 87
        sta     $09                             ; 865F 85 09
        jmp     ($08)                           ; 8661 6C 08 00

; State 2. Start a volley when the two Y coordinates differ by at most 2.
bubble_fire_lead:
        lda     #$83                            ; 8664 A9 83
        sta     boss_flags                      ; 8666 8D 21 04
        jsr     face_player                     ; 8669 20 09 A2
        lda     object_frame,x                  ; 866C BD A0 06
        bne     bubble_check_volley             ; 866F D0 03
        sta     boss_frame_tick                 ; 8671 8D 81 06
bubble_check_volley:
        lda     boss_phase                      ; 8674 AD E1 04
        bne     bubble_tick_lead                ; 8677 D0 27
        sec                                     ; 8679 38
        lda     boss_y                          ; 867A AD A1 04
        sbc     player_y_pixels                 ; 867D ED A0 04
        bcs     bubble_check_ground_height      ; 8680 B0 04
        eor     #$FF                            ; 8682 49 FF
        adc     #$01                            ; 8684 69 01
bubble_check_ground_height:
        cmp     #$03                            ; 8686 C9 03
        bcs     bubble_finish_lead              ; 8688 B0 5C

; Remainder plus one selects one to three bouncing bubbles.
        lda     random_byte                     ; 868A A5 4A
        sta     $01                             ; 868C 85 01
        lda     #$03                            ; 868E A9 03
        sta     $02                             ; 8690 85 02
        jsr     divide_u8                       ; 8692 20 4B C8
        inc     $04                             ; 8695 E6 04
        lda     $04                             ; 8697 A5 04
        sta     boss_phase                      ; 8699 8D E1 04
        lda     #$01                            ; 869C A9 01
        sta     boss_counter                    ; 869E 85 B2
bubble_tick_lead:
        dec     boss_counter                    ; 86A0 C6 B2
        bne     bubble_finish_lead              ; 86A2 D0 42
        lda     #$1F                            ; 86A4 A9 1F
        sta     boss_counter                    ; 86A6 85 B2
        lda     #OBJ_BUBBLE_LEAD                ; 86A8 A9 5B
        ldx     #$01                            ; 86AA A2 01
        jsr     spawn_boss_attack               ; 86AC 20 52 A3
        lda     #$01                            ; 86AF A9 01
        sta     boss_frame                      ; 86B1 8D A1 06
        dec     boss_phase                      ; 86B4 CE E1 04
        bne     bubble_finish_lead              ; 86B7 D0 2D

; Temporarily aim the boss himself at (player X, $50), then restore player Y.
        lda     player_y_pixels                 ; 86B9 AD A0 04
        pha                                     ; 86BC 48
        lda     #$50                            ; 86BD A9 50
        sta     player_y_pixels                 ; 86BF 8D A0 04
        lda     #$01                            ; 86C2 A9 01
        sta     $09                             ; 86C4 85 09
        lda     #$60                            ; 86C6 A9 60
        sta     $08                             ; 86C8 85 08
        ldx     #$01                            ; 86CA A2 01
        stx     object_slot                     ; 86CC 86 2B
        jsr     aim_at_player                   ; 86CE 20 8C A3
        pla                                     ; 86D1 68
        sta     player_y_pixels                 ; 86D2 8D A0 04
        lda     #$00                            ; 86D5 A9 00
        sta     boss_counter                    ; 86D7 85 B2
        lda     boss_flags                      ; 86D9 AD 21 04
        sta     boss_phase                      ; 86DC 8D E1 04
        inc     boss_state                      ; 86DF E6 B1
        lda     #$62                            ; 86E1 A9 62
        jsr     set_boss_animation              ; 86E3 20 0C A1
bubble_finish_lead:
        jsr     bubble_update                   ; 86E6 20 71 87
        rts                                     ; 86E9 60

; State 3. Move along the saved heading even when the sprite turns to fire.
bubble_rise:
        lda     boss_phase                      ; 86EA AD E1 04
        sta     boss_flags                      ; 86ED 8D 21 04
        jsr     bubble_update                   ; 86F0 20 71 87

; Above Y=$50, stop horizontal motion and sink at one pixel per update.
        lda     boss_y                          ; 86F3 AD A1 04
        cmp     #$50                            ; 86F6 C9 50
        bcs     bubble_check_burst              ; 86F8 B0 14
        lda     #$FF                            ; 86FA A9 FF
        sta     boss_vy                         ; 86FC 8D 41 06
        lda     #$00                            ; 86FF A9 00
        sta     boss_vy_fraction                ; 8701 8D 61 06
        sta     boss_vx                         ; 8704 8D 01 06
        sta     boss_vx_fraction                ; 8707 8D 21 06
        lda     #$04                            ; 870A A9 04
        sta     boss_state                      ; 870C 85 B1

; Rising and sinking share this height check and the four-shot burst.
bubble_check_burst:
        jsr     face_player                     ; 870E 20 09 A2
        lda     boss_counter                    ; 8711 A5 B2
        bne     bubble_tick_burst               ; 8713 D0 1A
        sec                                     ; 8715 38
        lda     boss_y                          ; 8716 AD A1 04
        sbc     player_y_pixels                 ; 8719 ED A0 04
        bcs     bubble_check_swim_height        ; 871C B0 04
        eor     #$FF                            ; 871E 49 FF
        adc     #$01                            ; 8720 69 01
bubble_check_swim_height:
        cmp     #$03                            ; 8722 C9 03
        bcs     bubble_loop_animation           ; 8724 B0 21
        lda     #$01                            ; 8726 A9 01
        sta     boss_aux1                       ; 8728 8D A7 05
        lda     #$04                            ; 872B A9 04
        sta     boss_counter                    ; 872D 85 B2

; Fire immediately, then every 18 ticks until the counter runs out.
bubble_tick_burst:
        dec     boss_aux1                       ; 872F CE A7 05
        bne     bubble_loop_animation           ; 8732 D0 13
        lda     #$12                            ; 8734 A9 12
        sta     boss_aux1                       ; 8736 8D A7 05
        lda     #$03                            ; 8739 A9 03
        sta     boss_frame                      ; 873B 8D A1 06
        lda     #OBJ_BUBBLE_SHOT                ; 873E A9 5A
        ldx     #$01                            ; 8740 A2 01
        jsr     spawn_boss_attack               ; 8742 20 52 A3
        dec     boss_counter                    ; 8745 C6 B2
bubble_loop_animation:
        lda     boss_frame                      ; 8747 AD A1 06
        cmp     #$02                            ; 874A C9 02
        bne     bubble_burst_done               ; 874C D0 05
        lda     #$00                            ; 874E A9 00
        sta     boss_frame                      ; 8750 8D A1 06
bubble_burst_done:
        rts                                     ; 8753 60

; State 4. On contact, return to the ground volley.
bubble_sink:
        jsr     bubble_update                   ; 8754 20 71 87
        lda     $00                             ; 8757 A5 00
        beq     bubble_check_burst              ; 8759 F0 B3
        lda     #$02                            ; 875B A9 02
        sta     boss_state                      ; 875D 85 B1
        lda     #$00                            ; 875F A9 00
        sta     boss_vy                         ; 8761 8D 41 06
        sta     boss_phase                      ; 8764 8D E1 04
        sta     boss_counter                    ; 8767 85 B2
        lda     #$61                            ; 8769 A9 61
        jsr     set_boss_animation              ; 876B 20 0C A1
        jmp     bubble_loop_animation           ; 876E 4C 47 87

bubble_update:
        lda     boss_hit_timer                  ; 8771 AD A8 05
        beq     bubble_check_hit                ; 8774 F0 06
        jsr     move_boss                       ; 8776 20 4F A1
        jmp     bubble_collision                ; 8779 4C 8A 87

bubble_check_hit:
        jsr     check_hits_and_move             ; 877C 20 46 A1
        lda     $02                             ; 877F A5 02
        cmp     #$01                            ; 8781 C9 01
        bne     bubble_collision                ; 8783 D0 05
        lda     #$12                            ; 8785 A9 12
        sta     boss_hit_timer                  ; 8787 8D A8 05
bubble_collision:
        lda     #$09                            ; 878A A9 09
        sta     $01                             ; 878C 85 01
        lda     #$0C                            ; 878E A9 0C
        sta     $02                             ; 8790 85 02
        jsr     check_boss_terrain              ; 8792 20 D4 A2
        rts                                     ; 8795 60

bubble_states_lo:
        .lobytes boss_intro, bubble_fire_lead, bubble_rise, bubble_sink ; 8796 D3 64 EA 54

bubble_states_hi:
        .hibytes boss_intro, bubble_fire_lead, bubble_rise, bubble_sink ; 879A 80 86 86 87
