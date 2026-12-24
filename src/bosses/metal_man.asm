; $06 Metal Man. React to the fire button, a timeout or a nearby player.

metal_man:
        dex                                     ; 8B20 CA
        lda     metal_states_lo,x               ; 8B21 BD BB 8C
        sta     $08                             ; 8B24 85 08
        lda     metal_states_hi,x               ; 8B26 BD BF 8C
        sta     $09                             ; 8B29 85 09
        jmp     ($08)                           ; 8B2B 6C 08 00

; State 2. A fresh B press or counter $BB takes priority over proximity.
metal_wait:
        lda     #$87                            ; 8B2E A9 87
        sta     boss_flags                      ; 8B30 8D 21 04
        jsr     face_player                     ; 8B33 20 09 A2
        lda     buttons_pressed                 ; 8B36 A5 27
        and     #BUTTON_B                       ; 8B38 29 02
        bne     metal_choose_jump               ; 8B3A D0 06
        lda     boss_counter                    ; 8B3C A5 B2
        cmp     #$BB                            ; 8B3E C9 BB
        bne     metal_check_distance            ; 8B40 D0 13

; Use one of three vertical jumps.
metal_choose_jump:
        lda     random_byte                     ; 8B42 A5 4A
        sta     $01                             ; 8B44 85 01
        lda     #$03                            ; 8B46 A9 03
        sta     $02                             ; 8B48 85 02
        jsr     divide_u8                       ; 8B4A 20 4B C8
        ldx     $04                             ; 8B4D A6 04
        jsr     metal_start_jump                ; 8B4F 20 74 8B
        jmp     metal_tick_wait                 ; 8B52 4C 6E 8B

; Within 72 pixels, jump towards the opposite side of the room instead.
metal_check_distance:
        lda     $00                             ; 8B55 A5 00
        cmp     #$48                            ; 8B57 C9 48
        bcs     metal_tick_wait                 ; 8B59 B0 13
        lda     #$87                            ; 8B5B A9 87
        ldy     boss_x                          ; 8B5D AC 61 04
        cpy     #$80                            ; 8B60 C0 80
        bcs     metal_cross_arena               ; 8B62 B0 02
        ora     #$40                            ; 8B64 09 40
metal_cross_arena:
        sta     boss_flags                      ; 8B66 8D 21 04
        ldx     #$03                            ; 8B69 A2 03
        jsr     metal_start_jump                ; 8B6B 20 74 8B
metal_tick_wait:
        inc     boss_counter                    ; 8B6E E6 B2
        jsr     metal_update                    ; 8B70 20 3E 8C
        rts                                     ; 8B73 60

; Columns 0-2 select the three vertical jumps. Column 3 changes sides.
metal_start_jump:
        lda     #$65                            ; 8B74 A9 65
        jsr     set_boss_animation              ; 8B76 20 0C A1
        lda     #$01                            ; 8B79 A9 01
        sta     boss_counter                    ; 8B7B 85 B2
        lda     metal_jump_vy_fraction,x        ; 8B7D BD A1 8B
        sta     boss_vy_fraction                ; 8B80 8D 61 06
        lda     metal_jump_vy,x                 ; 8B83 BD A5 8B
        sta     boss_vy                         ; 8B86 8D 41 06
        lda     metal_jump_vx_fraction,x        ; 8B89 BD A9 8B
        sta     boss_vx_fraction                ; 8B8C 8D 21 06
        lda     metal_jump_vx,x                 ; 8B8F BD AD 8B
        sta     boss_vx                         ; 8B92 8D 01 06
        lda     metal_jump_state,x              ; 8B95 BD B1 8B
        sta     boss_state                      ; 8B98 85 B1
        lda     boss_flags                      ; 8B9A AD 21 04
        sta     boss_phase                      ; 8B9D 8D E1 04
        rts                                     ; 8BA0 60

metal_jump_vy_fraction:
        .byte   $ED,$A8,$00,$00                 ; 8BA1 ED A8 00 00

metal_jump_vy:
        .byte   $06,$05,$04,$08                 ; 8BA5 06 05 04 08

metal_jump_vx_fraction:
        .byte   $00,$00,$00,$20                 ; 8BA9 00 00 00 20

metal_jump_vx:
        .byte   $00,$00,$00,$02                 ; 8BAD 00 00 00 02

metal_jump_state:
        .byte   $03,$03,$03,$04                 ; 8BB1 03 03 03 04

; States 3 and 4 share this routine. Restore the jump heading before moving.
metal_jump:
        lda     boss_phase                      ; 8BB5 AD E1 04
        sta     boss_flags                      ; 8BB8 8D 21 04
        jsr     metal_update                    ; 8BBB 20 3E 8C
        lda     $00                             ; 8BBE A5 00
        pha                                     ; 8BC0 48
        jsr     face_player                     ; 8BC1 20 09 A2
        pla                                     ; 8BC4 68
        sta     $00                             ; 8BC5 85 00
        lda     boss_vy                         ; 8BC7 AD 41 06
        bpl     metal_check_throw               ; 8BCA 10 3A

; While falling, reset vertical speed and start a throw at each timeout.
        dec     boss_counter                    ; 8BCC C6 B2
        bne     metal_check_landing             ; 8BCE D0 21
        ldy     #$12                            ; 8BD0 A0 12
        lda     boss_state                      ; 8BD2 A5 B1
        cmp     #$04                            ; 8BD4 C9 04
        bne     metal_reload_throw              ; 8BD6 D0 02
        ldy     #$40                            ; 8BD8 A0 40
metal_reload_throw:
        sty     boss_counter                    ; 8BDA 84 B2
        lda     #$00                            ; 8BDC A9 00
        sta     boss_vy                         ; 8BDE 8D 41 06
        sta     boss_vy_fraction                ; 8BE1 8D 61 06
        lda     boss_flags                      ; 8BE4 AD 21 04
        and     #$FB                            ; 8BE7 29 FB
        sta     boss_flags                      ; 8BE9 8D 21 04
        lda     #$01                            ; 8BEC A9 01
        sta     boss_frame                      ; 8BEE 8D A1 06

; State 4 steps through state 3 before returning to state 2.
metal_check_landing:
        lda     $00                             ; 8BF1 A5 00
        beq     metal_check_throw               ; 8BF3 F0 11
        lda     #$00                            ; 8BF5 A9 00
        sta     boss_counter                    ; 8BF7 85 B2
        dec     boss_state                      ; 8BF9 C6 B1
        sta     boss_vx                         ; 8BFB 8D 01 06
        sta     boss_vx_fraction                ; 8BFE 8D 21 06
        lda     #$64                            ; 8C01 A9 64
        jsr     set_boss_animation              ; 8C03 20 0C A1
metal_check_throw:
        lda     boss_frame                      ; 8C06 AD A1 06
        bne     metal_check_frame               ; 8C09 D0 03
        sta     boss_frame_tick                 ; 8C0B 8D 81 06

; Release one aimed blade on the first tick of frame 2.
metal_check_frame:
        cmp     #$02                            ; 8C0E C9 02
        bne     metal_done                      ; 8C10 D0 2B
        lda     boss_frame_tick                 ; 8C12 AD 81 06
        bne     metal_done                      ; 8C15 D0 26
        lda     #$23                            ; 8C17 A9 23
        jsr     enqueue_audio_command           ; 8C19 20 51 C0
        lda     #OBJ_METAL_BLADE                ; 8C1C A9 5C
        ldx     #$01                            ; 8C1E A2 01
        jsr     spawn_boss_attack               ; 8C20 20 52 A3
        clc                                     ; 8C23 18
        tya                                     ; 8C24 98
        adc     #$10                            ; 8C25 69 10
        tax                                     ; 8C27 AA
        stx     object_slot                     ; 8C28 86 2B
        lda     #$00                            ; 8C2A A9 00
        sta     $08                             ; 8C2C 85 08
        lda     #$04                            ; 8C2E A9 04
        sta     $09                             ; 8C30 85 09
        jsr     aim_at_player                   ; 8C32 20 8C A3
        lda     boss_flags                      ; 8C35 AD 21 04
        ora     #$04                            ; 8C38 09 04
        sta     boss_flags                      ; 8C3A 8D 21 04
metal_done:
        rts                                     ; 8C3D 60

; Count $0177 updates in boss_aux2:boss_aux1 between belt reversals.
metal_update:
        lda     #$0F                            ; 8C3E A9 0F
        sta     palette_background              ; 8C40 8D 66 03
        clc                                     ; 8C43 18
        lda     boss_aux1                       ; 8C44 AD A7 05
        adc     #$01                            ; 8C47 69 01
        sta     boss_aux1                       ; 8C49 8D A7 05
        lda     boss_aux2                       ; 8C4C AD A9 05
        adc     #$00                            ; 8C4F 69 00
        sta     boss_aux2                       ; 8C51 8D A9 05
        beq     metal_move                      ; 8C54 F0 3A
        lda     boss_aux1                       ; 8C56 AD A7 05
        cmp     #$77                            ; 8C59 C9 77
        bne     metal_move                      ; 8C5B D0 33
        lda     #$00                            ; 8C5D A9 00
        sta     boss_aux1                       ; 8C5F 8D A7 05
        sta     boss_aux2                       ; 8C62 8D A9 05

; The rematch room has no conveyor.
        lda     stage_id                        ; 8C65 A5 2A
        cmp     #$0C                            ; 8C67 C9 0C
        beq     metal_move                      ; 8C69 F0 25
        lda     #$30                            ; 8C6B A9 30
        sta     palette_background              ; 8C6D 8D 66 03
        ldx     #$00                            ; 8C70 A2 00
        ldy     #$00                            ; 8C72 A0 00
        lda     belt_direction_1                ; 8C74 A5 45
        eor     #$40                            ; 8C76 49 40
        sta     belt_direction_1                ; 8C78 85 45
        lda     belt_direction_2                ; 8C7A A5 46
        eor     #$40                            ; 8C7C 49 40
        sta     belt_direction_2                ; 8C7E 85 46
        beq     metal_set_belt_colors           ; 8C80 F0 01
        inx                                     ; 8C82 E8
metal_set_belt_colors:
        lda     metal_belt_colors,x             ; 8C83 BD B5 8C
        sta     belt_colors,y                   ; 8C86 99 7B 03
        inx                                     ; 8C89 E8
        inx                                     ; 8C8A E8
        iny                                     ; 8C8B C8
        cpy     #$03                            ; 8C8C C0 03
        bne     metal_set_belt_colors           ; 8C8E D0 F3
metal_move:
        lda     boss_hit_timer                  ; 8C90 AD A8 05
        beq     metal_check_hit                 ; 8C93 F0 06
        jsr     move_boss                       ; 8C95 20 4F A1
        jmp     metal_collision                 ; 8C98 4C A9 8C

metal_check_hit:
        jsr     check_hits_and_move             ; 8C9B 20 46 A1
        lda     $02                             ; 8C9E A5 02
        cmp     #$01                            ; 8CA0 C9 01
        bne     metal_collision                 ; 8CA2 D0 05
        lda     #$12                            ; 8CA4 A9 12
        sta     boss_hit_timer                  ; 8CA6 8D A8 05
metal_collision:
        lda     #$07                            ; 8CA9 A9 07
        sta     $01                             ; 8CAB 85 01
        lda     #$0C                            ; 8CAD A9 0C
        sta     $02                             ; 8CAF 85 02
        jsr     check_boss_terrain              ; 8CB1 20 D4 A2
        rts                                     ; 8CB4 60

; Two interleaved palettes, three colors each.
metal_belt_colors:
        .byte   $10,$10,$10,$15,$15,$10         ; 8CB5 10 10 10 15 15 10

metal_states_lo:
        .lobytes boss_intro, metal_wait, metal_jump, metal_jump ; 8CBB D3 2E B5 B5

metal_states_hi:
        .hibytes boss_intro, metal_wait, metal_jump, metal_jump ; 8CBF 80 8B 8B 8B
