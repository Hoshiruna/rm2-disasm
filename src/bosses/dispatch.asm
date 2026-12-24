; Bank $0B entry points, boss selection and the player weapon freeze.

; $0F:$C80E enters here with boss_id set for the stage or rematch.
boss_init_entry:
        jmp     init_boss                       ; 8000 4C 51 A4

; $0F:$C5B2 calls once per update while boss_state is nonzero.
boss_update_entry:
        lda     #$01                            ; 8003 A9 01
        sta     object_slot                     ; 8005 85 2B
        ldy     boss_id                         ; 8007 A4 B3
        lda     time_stop_flags                 ; 8009 A5 AA
        and     #$01                            ; 800B 29 01
        beq     check_boss_state                ; 800D F0 08
        lda     time_stop_period,y              ; 800F B9 2B 80
        beq     check_boss_state                ; 8012 F0 03
        jmp     update_frozen_boss              ; 8014 4C 63 80

; Negative states run the defeat sequence. Otherwise X is a one-based state.
check_boss_state:
        ldx     boss_state                      ; 8017 A6 B1
        bpl     dispatch_boss                   ; 8019 10 03
        jmp     boss_defeat_dispatch            ; 801B 4C D3 9F

; The selected handler uses DEX to turn X into its state table index.
dispatch_boss:
        lda     boss_handler_lo,y               ; 801E B9 47 80
        sta     $08                             ; 8021 85 08
        lda     boss_handler_hi,y               ; 8023 B9 55 80
        sta     $09                             ; 8026 85 09
        jmp     ($08)                           ; 8028 6C 08 00

; Columns $00-$07 are the Robot Masters. $08-$0D belong to the Wily stages.
time_stop_period:
        .byte   $0F,$0F,$0F,$0F,$1E,$0F,$0F,$0F ; 802B 0F 0F 0F 0F 1E 0F 0F 0F
        .byte   $0F,$0F,$0F,$0F,$0F,$0F         ; 8033 0F 0F 0F 0F 0F 0F

time_stop_damage:
        .byte   $00,$00,$00,$00,$01,$00,$00,$00 ; 8039 00 00 00 00 01 00 00 00
        .byte   $00,$00,$00,$00,$00,$00         ; 8041 00 00 00 00 00 00

boss_handler_lo:
        .lobytes heat_man, air_man, wood_man, bubble_man ; 8047 C5 E3 FB 56
        .lobytes quick_man, flash_man, metal_man, crash_man ; 804B 9E 56 20 C3
        .byte   $10,$13,$9B,$6E,$C0,$2A         ; 804F 10 13 9B 6E C0 2A

boss_handler_hi:
        .hibytes heat_man, air_man, wood_man, bubble_man ; 8055 80 82 84 86
        .hibytes quick_man, flash_man, metal_man, crash_man ; 8059 87 89 8B 8C
        .byte   $8E,$92,$93,$96,$96,$9B         ; 805D 8E 92 93 96 96 9B

; The player's Time Stopper holds the animation but keeps contact damage active.
update_frozen_boss:
        lda     #$00                            ; 8063 A9 00
        sta     boss_frame_tick                 ; 8065 8D 81 06
        jsr     check_boss_contact              ; 8068 20 2D A5
        lda     player_weapon                   ; 806B A5 A9
        cmp     #$06                            ; 806D C9 06
        bne     frozen_boss_done                ; 806F D0 53
        lda     player_shot_flags               ; 8071 AD 22 04
        bpl     frozen_boss_done                ; 8074 10 4E
        lda     boss_state                      ; 8076 A5 B1
        cmp     #$02                            ; 8078 C9 02
        bcc     frozen_boss_done                ; 807A 90 48
        lda     boss_id                         ; 807C A5 B3
        cmp     #$05                            ; 807E C9 05
        beq     restore_frozen_boss_hp          ; 8080 F0 04
        cmp     #$0D                            ; 8082 C9 0D
        bne     tick_time_stop_damage           ; 8084 D0 07

; Flash Man and boss $0D recover full HP on this path.
restore_frozen_boss_hp:
        lda     #$1C                            ; 8086 A9 1C
        sta     boss_hp                         ; 8088 8D C1 06
        bne     frozen_boss_done                ; 808B D0 37

; Only Quick Man has nonzero damage in the table above.
tick_time_stop_damage:
        inc     time_stop_ticks                 ; 808D EE A6 05
        ldx     boss_id                         ; 8090 A6 B3
        lda     time_stop_ticks                 ; 8092 AD A6 05
        cmp     time_stop_period,x              ; 8095 DD 2B 80
        bne     frozen_boss_done                ; 8098 D0 2A
        lda     #$00                            ; 809A A9 00
        sta     time_stop_ticks                 ; 809C 8D A6 05
        lda     time_stop_damage,x              ; 809F BD 39 80
        beq     frozen_boss_done                ; 80A2 F0 20
        sec                                     ; 80A4 38
        lda     boss_hp                         ; 80A5 AD C1 06
        sbc     time_stop_damage,x              ; 80A8 FD 39 80
        beq     time_stop_defeat                ; 80AB F0 02
        bcs     store_frozen_hp                 ; 80AD B0 12
time_stop_defeat:
        lda     #$00                            ; 80AF A9 00
        lsr     player_shot_flags               ; 80B1 4E 22 04
        lda     #$00                            ; 80B4 A9 00
        sta     time_stop_flags                 ; 80B6 85 AA
        lda     #$01                            ; 80B8 A9 01
        sta     push_speed                      ; 80BA 85 50
        inc     boss_defeated                   ; 80BC EE AA 05
        lda     #$00                            ; 80BF A9 00
store_frozen_hp:
        sta     boss_hp                         ; 80C1 8D C1 06
frozen_boss_done:
        rts                                     ; 80C4 60
