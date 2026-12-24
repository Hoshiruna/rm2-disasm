; Boss attack updates in bank $0E. X is the absolute object slot.

; $58. Discard a flame on wall contact. Floor contact starts a pillar.
heat_flame:
        lda     attack_step,x                   ; B641 BD 10 01
        bne     heat_pillar_rise                ; B644 D0 5B
        lda     #$03                            ; B646 A9 03
        sta     $01                             ; B648 85 01
        lda     #$04                            ; B64A A9 04
        sta     $02                             ; B64C 85 02
        jsr     check_object_terrain            ; B64E 20 AD F0
        lda     $03                             ; B651 A5 03
        beq     heat_check_floor                ; B653 F0 04
        lsr     object_flags,x                  ; B655 5E 20 04
        rts                                     ; B658 60

heat_check_floor:
        lda     $00                             ; B659 A5 00
        beq     heat_move_flame                 ; B65B F0 78
        lda     #$04                            ; B65D A9 04
        sta     $01                             ; B65F 85 01

; The original flame forms the base. Four children rise at different speeds.
heat_spawn_pillar:
        lda     #OBJ_HEAT_FLAME                 ; B661 A9 58
        jsr     spawn_child_object              ; B663 20 37 F1
        bcs     heat_anchor_flame               ; B666 B0 1E
        ldx     $01                             ; B668 A6 01
        lda     heat_pillar_vy_fraction,x       ; B66A BD D9 B6
        sta     enemy_vy_fraction,y             ; B66D 99 70 06
        lda     heat_pillar_vy,x                ; B670 BD DE B6
        sta     enemy_vy,y                      ; B673 99 50 06
        lda     #$01                            ; B676 A9 01
        sta     child_step,y                    ; B678 99 20 01
        lda     #$1F                            ; B67B A9 1F
        sta     enemy_phase,y                   ; B67D 99 F0 04
        ldx     object_slot                     ; B680 A6 2B
        dec     $01                             ; B682 C6 01
        bne     heat_spawn_pillar               ; B684 D0 DB
heat_anchor_flame:
        lda     #$81                            ; B686 A9 81
        sta     object_flags,x                  ; B688 9D 20 04
        lda     #$00                            ; B68B A9 00
        sta     object_vy_fraction,x            ; B68D 9D 60 06
        sta     object_vy,x                     ; B690 9D 40 06
        sta     object_vx_fraction,x            ; B693 9D 20 06
        sta     object_vx,x                     ; B696 9D 00 06
        lda     #$1F                            ; B699 A9 1F
        sta     object_phase,x                  ; B69B 9D E0 04
        inc     attack_step,x                   ; B69E FE 10 01

; Reverse the vertical speed after 31 ticks, then remove the flame after 31 more.
heat_pillar_rise:
        lda     attack_step,x                   ; B6A1 BD 10 01
        cmp     #$01                            ; B6A4 C9 01
        bne     heat_pillar_fall                ; B6A6 D0 24
        dec     object_phase,x                  ; B6A8 DE E0 04
        bne     heat_move_flame                 ; B6AB D0 28
        clc                                     ; B6AD 18
        lda     object_vy_fraction,x            ; B6AE BD 60 06
        eor     #$FF                            ; B6B1 49 FF
        adc     #$01                            ; B6B3 69 01
        sta     object_vy_fraction,x            ; B6B5 9D 60 06
        lda     object_vy,x                     ; B6B8 BD 40 06
        eor     #$FF                            ; B6BB 49 FF
        adc     #$00                            ; B6BD 69 00
        sta     object_vy,x                     ; B6BF 9D 40 06
        inc     attack_step,x                   ; B6C2 FE 10 01
        lda     #$1F                            ; B6C5 A9 1F
        sta     object_phase,x                  ; B6C7 9D E0 04
        bne     heat_move_flame                 ; B6CA D0 09
heat_pillar_fall:
        dec     object_phase,x                  ; B6CC DE E0 04
        bne     heat_move_flame                 ; B6CF D0 04
        lsr     object_flags,x                  ; B6D1 5E 20 04
        rts                                     ; B6D4 60

heat_move_flame:
        jsr     update_enemy_object             ; B6D5 20 98 EE
        rts                                     ; B6D8 60

heat_pillar_vy_fraction:
        .byte   $00,$41,$82,$C4,$06             ; B6D9 00 41 82 C4 06

heat_pillar_vy:
        .byte   $00,$00,$00,$00,$01             ; B6DE 00 00 00 00 01

; $59. Stop after the initial flight, pause, then aim again at the player.
quick_boomerang:
        lda     attack_step,x                   ; B6E3 BD 10 01
        bne     quick_boomerang_wait            ; B6E6 D0 1D
        dec     object_phase,x                  ; B6E8 DE E0 04
        bne     quick_move_boomerang            ; B6EB D0 2F
        inc     attack_step,x                   ; B6ED FE 10 01
        lda     #$1F                            ; B6F0 A9 1F
        sta     object_phase,x                  ; B6F2 9D E0 04
        lda     #$00                            ; B6F5 A9 00
        sta     object_vx,x                     ; B6F7 9D 00 06
        sta     object_vx_fraction,x            ; B6FA 9D 20 06
        sta     object_vy,x                     ; B6FD 9D 40 06
        sta     object_vy_fraction,x            ; B700 9D 60 06
        beq     quick_move_boomerang            ; B703 F0 17
quick_boomerang_wait:
        cmp     #$01                            ; B705 C9 01
        bne     quick_move_boomerang            ; B707 D0 13
        dec     object_phase,x                  ; B709 DE E0 04
        bne     quick_move_boomerang            ; B70C D0 0E
        inc     attack_step,x                   ; B70E FE 10 01
        lda     #$00                            ; B711 A9 00
        sta     $08                             ; B713 85 08
        lda     #$04                            ; B715 A9 04
        sta     $09                             ; B717 85 09
        jsr     aim_object_at_player            ; B719 20 75 F1
quick_move_boomerang:
        jsr     update_enemy_object             ; B71C 20 98 EE
        rts                                     ; B71F 60

; $5B. Bounce on the floor and disappear on wall contact.
bubble_lead:
        lda     object_vy,x                     ; B720 BD 40 06
        php                                     ; B723 08

; The original stores 7 in $00 although $F0AD reads the width from $01.
        lda     #$07                            ; B724 A9 07
        sta     $00                             ; B726 85 00
        lda     #$08                            ; B728 A9 08
        sta     $02                             ; B72A 85 02
        jsr     check_object_terrain            ; B72C 20 AD F0
        plp                                     ; B72F 28
        bpl     bubble_lead_wall                ; B730 10 0E
        lda     $00                             ; B732 A5 00
        beq     bubble_lead_wall                ; B734 F0 0A
        lda     #$03                            ; B736 A9 03
        sta     object_vy,x                     ; B738 9D 40 06
        lda     #$76                            ; B73B A9 76
        sta     object_vy_fraction,x            ; B73D 9D 60 06
bubble_lead_wall:
        lda     $03                             ; B740 A5 03
        beq     bubble_move_lead                ; B742 F0 03
        lsr     object_flags,x                  ; B744 5E 20 04
bubble_move_lead:
        jsr     update_enemy_object             ; B747 20 98 EE
        rts                                     ; B74A 60

; $5D. Stop at the end of the formation timer. Air Man later supplies wind speed.
air_tornado:
        lda     object_phase,x                  ; B74B BD E0 04
        beq     air_move_tornado                ; B74E F0 13
        dec     object_phase,x                  ; B750 DE E0 04
        bne     air_move_tornado                ; B753 D0 0E
        lda     #$00                            ; B755 A9 00
        sta     object_vx,x                     ; B757 9D 00 06
        sta     object_vx_fraction,x            ; B75A 9D 20 06
        sta     object_vy_fraction,x            ; B75D 9D 60 06
        sta     object_vy,x                     ; B760 9D 40 06
air_move_tornado:
        jsr     update_enemy_object             ; B763 20 98 EE
        rts                                     ; B766 60

; $5E. Fly until the terrain probe hits, then wait for the fuse.
crash_bomb:
        lda     object_phase,x                  ; B767 BD E0 04
        bne     crash_bomb_fuse                 ; B76A D0 3A
        lda     #$00                            ; B76C A9 00
        sta     object_frame,x                  ; B76E 9D A0 06
        sta     object_frame_tick,x             ; B771 9D 80 06
        lda     #$07                            ; B774 A9 07
        sta     $01                             ; B776 85 01
        lda     #$08                            ; B778 A9 08
        sta     $02                             ; B77A 85 02
        jsr     check_object_vertical           ; B77C 20 0A F0
        lda     $00                             ; B77F A5 00
        bne     crash_attach_bomb               ; B781 D0 03
        jmp     crash_bomb_animation            ; B783 4C 08 B8

crash_attach_bomb:
        lda     #$00                            ; B786 A9 00
        sta     object_vx_fraction,x            ; B788 9D 20 06
        sta     object_vx,x                     ; B78B 9D 00 06
        sta     object_vy_fraction,x            ; B78E 9D 60 06
        sta     object_vy,x                     ; B791 9D 40 06
        inc     object_frame,x                  ; B794 FE A0 06
        lda     #$2E                            ; B797 A9 2E
        jsr     enqueue_audio_command           ; B799 20 51 C0
        lda     #$1F                            ; B79C A9 1F
        sta     attack_step,x                   ; B79E 9D 10 01
        inc     object_phase,x                  ; B7A1 FE E0 04
        bne     crash_bomb_animation            ; B7A4 D0 62
crash_bomb_fuse:
        cmp     #$01                            ; B7A6 C9 01
        bne     crash_explode                   ; B7A8 D0 0D
        dec     attack_step,x                   ; B7AA DE 10 01
        bne     crash_bomb_animation            ; B7AD D0 59
        inc     object_phase,x                  ; B7AF FE E0 04
        lda     #$38                            ; B7B2 A9 38
        sta     attack_step,x                   ; B7B4 9D 10 01

; Emit blasts every eight ticks. $B7CD copies the offset index in A to $01.
crash_explode:
        lda     attack_step,x                   ; B7B7 BD 10 01
        and     #$07                            ; B7BA 29 07
        bne     crash_tick_blast                ; B7BC D0 3F
        lda     #$2B                            ; B7BE A9 2B
        jsr     enqueue_audio_command           ; B7C0 20 51 C0
        lda     attack_step,x                   ; B7C3 BD 10 01
        lsr     a                               ; B7C6 4A
        and     #$0C                            ; B7C7 29 0C
        sta     $02                             ; B7C9 85 02
        ldx     #$04                            ; B7CB A2 04
        sta     $01                             ; B7CD 85 01
crash_spawn_blast:
        lda     #OBJ_BLAST                      ; B7CF A9 5F
        jsr     spawn_child_object              ; B7D1 20 37 F1
        bcs     crash_tick_blast                ; B7D4 B0 27
        ldx     $02                             ; B7D6 A6 02
        clc                                     ; B7D8 18
        lda     enemy_y,y                       ; B7D9 B9 B0 04
        adc     blast_offset_y,x                ; B7DC 7D 1C E1
        sta     enemy_y,y                       ; B7DF 99 B0 04
        clc                                     ; B7E2 18
        lda     enemy_x,y                       ; B7E3 B9 70 04
        adc     blast_offset_x,x                ; B7E6 7D 2C E1
        sta     enemy_x,y                       ; B7E9 99 70 04
        lda     enemy_page,y                    ; B7EC B9 50 04
        adc     blast_offset_page,x             ; B7EF 7D 3C E1
        sta     enemy_page,y                    ; B7F2 99 50 04
        ldx     object_slot                     ; B7F5 A6 2B
        inc     $02                             ; B7F7 E6 02
        dec     $01                             ; B7F9 C6 01
        bne     crash_spawn_blast               ; B7FB D0 D2
crash_tick_blast:
        ldx     object_slot                     ; B7FD A6 2B
        dec     attack_step,x                   ; B7FF DE 10 01
        bpl     crash_bomb_animation            ; B802 10 04
        lsr     object_flags,x                  ; B804 5E 20 04
        rts                                     ; B807 60

crash_bomb_animation:
        lda     object_frame,x                  ; B808 BD A0 06
        cmp     #$04                            ; B80B C9 04
        bne     crash_move_bomb                 ; B80D D0 05
        lda     #$02                            ; B80F A9 02
        sta     object_frame,x                  ; B811 9D A0 06
crash_move_bomb:
        jsr     update_enemy_object             ; B814 20 98 EE
        rts                                     ; B817 60

; $62. The first three leaves rise. Phase 1 selects the falling pattern.
wood_leaf:
        lda     object_phase,x                  ; B818 BD E0 04
        bne     wood_falling_leaf               ; B81B D0 09
        lda     #$00                            ; B81D A9 00
        sta     object_frame_tick,x             ; B81F 9D 80 06
        jsr     update_enemy_object             ; B822 20 98 EE
        rts                                     ; B825 60

; Reverse direction and reset vertical speed at the start of each animation loop.
wood_falling_leaf:
        lda     object_frame,x                  ; B826 BD A0 06
        ora     object_frame_tick,x             ; B829 1D 80 06
        bne     wood_adjust_leaf_speed          ; B82C D0 12
        lda     object_flags,x                  ; B82E BD 20 04
        eor     #$40                            ; B831 49 40
        sta     object_flags,x                  ; B833 9D 20 04
        lda     #$FE                            ; B836 A9 FE
        sta     object_vy,x                     ; B838 9D 40 06
        lda     #$00                            ; B83B A9 00
        sta     object_vy_fraction,x            ; B83D 9D 60 06
wood_adjust_leaf_speed:
        clc                                     ; B840 18
        lda     object_vy_fraction,x            ; B841 BD 60 06
        adc     #$20                            ; B844 69 20
        sta     object_vy_fraction,x            ; B846 9D 60 06
        lda     object_vy,x                     ; B849 BD 40 06
        adc     #$00                            ; B84C 69 00
        sta     object_vy,x                     ; B84E 9D 40 06
        jsr     update_enemy_object             ; B851 20 98 EE
        rts                                     ; B854 60
