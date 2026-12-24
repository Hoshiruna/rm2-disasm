; Initial positions, velocities, animations and state.

; Use boss_id for both stage fights and rematches.
init_boss:
        ldx     boss_id                         ; A451 A6 B3
        lda     scroll_page                     ; A453 A5 20
        sta     boss_page                       ; A455 8D 41 04
        lda     boss_start_flags,x              ; A458 BD AF A4
        sta     boss_flags                      ; A45B 8D 21 04
        lda     boss_start_x,x                  ; A45E BD BD A4
        sta     boss_x                          ; A461 8D 61 04
        lda     boss_start_y,x                  ; A464 BD CB A4
        sta     boss_y                          ; A467 8D A1 04
        lda     boss_start_animation,x          ; A46A BD D9 A4
        sta     boss_animation                  ; A46D 8D 01 04
        lda     boss_start_hitbox,x             ; A470 BD E7 A4
        sta     boss_hitbox                     ; A473 8D E1 06
        lda     boss_start_vx_fraction,x        ; A476 BD F5 A4
        sta     boss_vx_fraction                ; A479 8D 21 06
        lda     boss_start_vx,x                 ; A47C BD 03 A5
        sta     boss_vx                         ; A47F 8D 01 06
        lda     boss_start_vy_fraction,x        ; A482 BD 11 A5
        sta     boss_vy_fraction                ; A485 8D 61 06
        lda     boss_start_vy,x                 ; A488 BD 1F A5
        sta     boss_vy                         ; A48B 8D 41 06
        lda     #$00                            ; A48E A9 00
        sta     boss_y_fraction                 ; A490 8D C1 04
        sta     boss_x_fraction                 ; A493 8D 81 04
        sta     boss_frame_tick                 ; A496 8D 81 06
        sta     boss_frame                      ; A499 8D A1 06
        sta     boss_phase                      ; A49C 8D E1 04
        sta     boss_hp                         ; A49F 8D C1 06
        sta     boss_hit_timer                  ; A4A2 8D A8 05
        sta     boss_defeated                   ; A4A5 8D AA 05
        sta     boss_counter                    ; A4A8 85 B2
        lda     #$01                            ; A4AA A9 01
        sta     boss_state                      ; A4AC 85 B1
        rts                                     ; A4AE 60

; Columns follow the same order as boss_handler_lo.
boss_start_flags:
        .byte   $83,$83,$83,$83,$83,$83,$83,$83 ; A4AF 83 83 83 83 83 83 83 83
        .byte   $8B,$00,$00,$00,$83,$00         ; A4B7 8B 00 00 00 83 00

boss_start_x:
        .byte   $C8,$C8,$C8,$C8,$C8,$C8,$C8,$C8 ; A4BD C8 C8 C8 C8 C8 C8 C8 C8
        .byte   $70,$C8,$FF,$C8,$78,$B4         ; A4C5 70 C8 FF C8 78 B4

boss_start_y:
        .byte   $28,$28,$30,$28,$28,$28,$28,$28 ; A4CB 28 28 30 28 28 28 28 28
        .byte   $6B,$10,$4B,$10,$77,$7C         ; A4D3 6B 10 4B 10 77 7C

boss_start_animation:
        .byte   $50,$66,$6C,$60,$54,$5A,$63,$69 ; A4D9 50 66 6C 60 54 5A 63 69
        .byte   $70,$50,$71,$50,$72,$75         ; A4E1 70 50 71 50 72 75

boss_start_hitbox:
        .byte   $01,$09,$09,$01,$01,$01,$01,$01 ; A4E7 01 09 09 01 01 01 01 01
        .byte   $0D,$01,$01,$01,$00,$01         ; A4EF 0D 01 01 01 00 01

boss_start_vx_fraction:
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; A4F5 00 00 00 00 00 00 00 00
        .byte   $00,$00,$60,$00,$C4,$00         ; A4FD 00 00 60 00 C4 00

boss_start_vx:
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; A503 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00         ; A50B 00 00 00 00 00 00

boss_start_vy_fraction:
        .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; A511 00 00 00 00 00 00 00 00
        .byte   $00,$00,$00,$00,$00,$00         ; A519 00 00 00 00 00 00

boss_start_vy:
        .byte   $F8,$F8,$F8,$F8,$F8,$F8,$F8,$F8 ; A51F F8 F8 F8 F8 F8 F8 F8 F8
        .byte   $00,$00,$00,$00,$00,$00         ; A527 00 00 00 00 00 00
