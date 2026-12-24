; Shared entrance and HP refill ($0B:$80D3-$815D).

; All eight state tables use this entry for state 1.
boss_intro:
        lda     boss_phase                      ; 80D3 AD E1 04
        bne     intro_wait_for_pose             ; 80D6 D0 2A
        ldy     boss_id                         ; 80D8 A4 B3
        lda     intro_half_width,y              ; 80DA B9 3E 81
        sta     $01                             ; 80DD 85 01
        lda     intro_half_height,y             ; 80DF B9 46 81
        sta     $02                             ; 80E2 85 02
        jsr     check_boss_vertical             ; 80E4 20 49 A2
        lda     $00                             ; 80E7 A5 00
        bne     intro_landed                    ; 80E9 D0 0C
        lda     #$00                            ; 80EB A9 00
        sta     boss_frame                      ; 80ED 8D A1 06
        sta     boss_frame_tick                 ; 80F0 8D 81 06
intro_move:
        jsr     move_boss                       ; 80F3 20 4F A1
        rts                                     ; 80F6 60

; Stop falling, then wait for the last intro pose before filling HP.
intro_landed:
        lda     #$00                            ; 80F7 A9 00
        sta     boss_vy                         ; 80F9 8D 41 06
        sta     boss_vy_fraction                ; 80FC 8D 61 06
        inc     boss_phase                      ; 80FF EE E1 04
intro_wait_for_pose:
        lda     boss_frame                      ; 8102 AD A1 06
        ldy     boss_id                         ; 8105 A4 B3
        cmp     intro_last_frame,y              ; 8107 D9 4E 81
        bne     intro_move                      ; 810A D0 E7
        sta     boss_frame                      ; 810C 8D A1 06
        lda     #$00                            ; 810F A9 00
        sta     boss_frame_tick                 ; 8111 8D 81 06
        lda     boss_hp                         ; 8114 AD C1 06
        cmp     #$1C                            ; 8117 C9 1C
        bne     intro_fill_hp                   ; 8119 D0 14

; Heat Man also returns here after cooling down.
begin_boss_pattern:
        lda     #$02                            ; 811B A9 02
        sta     boss_state                      ; 811D 85 B1
        lda     #$00                            ; 811F A9 00
        sta     boss_counter                    ; 8121 85 B2
        sta     boss_phase                      ; 8123 8D E1 04
        ldy     boss_id                         ; 8126 A4 B3
        lda     intro_fight_animation,y         ; 8128 B9 56 81
        jsr     set_boss_animation              ; 812B 20 0C A1
        rts                                     ; 812E 60

; Add one HP on every fourth frame until the gauge reaches $1C.
intro_fill_hp:
        lda     frame_counter                   ; 812F A5 1C
        and     #$03                            ; 8131 29 03
        bne     intro_done                      ; 8133 D0 08
        inc     boss_hp                         ; 8135 EE C1 06
        lda     #$28                            ; 8138 A9 28
        jsr     enqueue_audio_command           ; 813A 20 51 C0
intro_done:
        rts                                     ; 813D 60

; Heat, Air, Wood, Bubble, Quick, Flash, Metal, Crash.
intro_half_width:
        .byte   $09,$0C,$0F,$0A,$09,$09,$08,$08 ; 813E 09 0C 0F 0A 09 09 08 08

intro_half_height:
        .byte   $0C,$10,$10,$0C,$0C,$0C,$0C,$0C ; 8146 0C 10 10 0C 0C 0C 0C 0C

intro_last_frame:
        .byte   $0F,$0F,$0B,$05,$09,$07,$05,$03 ; 814E 0F 0F 0B 05 09 07 05 03

intro_fight_animation:
        .byte   $51,$67,$6D,$61,$55,$5C,$64,$6A ; 8156 51 67 6D 61 55 5C 64 6A
