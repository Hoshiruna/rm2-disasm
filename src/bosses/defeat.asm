; Shared defeat sequence for the eight Robot Masters.

; Negative states enter here. Only IDs $08-$0D have separate defeat handlers.
boss_defeat_dispatch:
        sec                                     ; 9FD3 38
        lda     boss_id                         ; 9FD4 A5 B3
        sbc     #$08                            ; 9FD6 E9 08
        bcc     robot_master_defeat             ; 9FD8 90 0E
        tax                                     ; 9FDA AA
        lda     wily_defeat_lo,x                ; 9FDB BD 00 A1
        sta     $08                             ; 9FDE 85 08
        lda     wily_defeat_hi,x                ; 9FE0 BD 06 A1
        sta     $09                             ; 9FE3 85 09
        jmp     ($08)                           ; 9FE5 6C 08 00

; Keep the current pose for the 16-tick burst.
robot_master_defeat:
        lda     #$00                            ; 9FE8 A9 00
        sta     boss_frame_tick                 ; 9FEA 8D 81 06
        lda     boss_aux1                       ; 9FED AD A7 05
        cmp     #$10                            ; 9FF0 C9 10
        bcc     defeat_check_sparks             ; 9FF2 90 03
        jmp     defeat_wait                     ; 9FF4 4C 8B A0

; Place two sparks on every even tick, then emit a ring of twelve.
defeat_check_sparks:
        and     #$01                            ; 9FF7 29 01
        bne     defeat_tick_sparks              ; 9FF9 D0 3C
        lda     boss_aux1                       ; 9FFB AD A7 05
        and     #$07                            ; 9FFE 29 07
        sta     $02                             ; A000 85 02
        ldx     #$01                            ; A002 A2 01
defeat_spawn_spark:
        stx     $01                             ; A004 86 01
        lda     #OBJ_DEFEAT_SPARK               ; A006 A9 60
        jsr     init_boss_attack                ; A008 20 59 A3
        ldx     $02                             ; A00B A6 02
        clc                                     ; A00D 18
        lda     boss_x                          ; A00E AD 61 04
        adc     spark_offset_x,x                ; A011 7D E0 C1
        sta     enemy_x,y                       ; A014 99 70 04
        lda     boss_page                       ; A017 AD 41 04
        adc     spark_offset_page,x             ; A01A 7D E8 C1
        sta     enemy_page,y                    ; A01D 99 50 04
        clc                                     ; A020 18
        lda     boss_y                          ; A021 AD A1 04
        adc     spark_offset_y,x                ; A024 7D D8 C1
        sta     enemy_y,y                       ; A027 99 B0 04
        lda     #$01                            ; A02A A9 01
        sta     enemy_frame,y                   ; A02C 99 B0 06
        inx                                     ; A02F E8
        stx     $02                             ; A030 86 02
        ldx     $01                             ; A032 A6 01
        dex                                     ; A034 CA
        bpl     defeat_spawn_spark              ; A035 10 CD
defeat_tick_sparks:
        inc     boss_aux1                       ; A037 EE A7 05
        lda     boss_aux1                       ; A03A AD A7 05
        cmp     #$10                            ; A03D C9 10
        bne     defeat_burst_done               ; A03F D0 49
        ldx     #$1B                            ; A041 A2 1B
        lda     boss_x                          ; A043 AD 61 04
        sta     $08                             ; A046 85 08
        lda     boss_page                       ; A048 AD 41 04
        sta     $09                             ; A04B 85 09
        lda     boss_y                          ; A04D AD A1 04
        sta     $0A                             ; A050 85 0A
        lda     #OBJ_DEFEAT_SPARK               ; A052 A9 60
        sta     $0B                             ; A054 85 0B
        jsr     spawn_explosion_ring            ; A056 20 A8 C3
        lda     #$41                            ; A059 A9 41
        jsr     enqueue_audio_command           ; A05B 20 51 C0
        lda     #$FF                            ; A05E A9 FF
        jsr     enqueue_audio_command           ; A060 20 51 C0

; In a rematch, spawn the pickup and give control back to the room.
        lda     stage_id                        ; A063 A5 2A
        cmp     #$0C                            ; A065 C9 0C
        bne     defeat_burst_done               ; A067 D0 21
        lda     #$76                            ; A069 A9 76
        ldx     #$0E                            ; A06B A2 0E
        jsr     init_boss_attack                ; A06D 20 59 A3
        lda     #$02                            ; A070 A9 02
        sta     $065E                           ; A072 8D 5E 06
        lda     #$85                            ; A075 A9 85
        sta     $043E                           ; A077 8D 3E 04
        inc     $04FE                           ; A07A EE FE 04
        lda     rematch_flags                   ; A07D A5 BC
        cmp     #$FF                            ; A07F C9 FF
        beq     defeat_burst_done               ; A081 F0 07
        lsr     boss_flags                      ; A083 4E 21 04
        lda     #$00                            ; A086 A9 00
        sta     boss_state                      ; A088 85 B1
defeat_burst_done:
        rts                                     ; A08A 60

; The regular stage clear sequence waits for the player to teleport away.
defeat_wait:
        lsr     boss_flags                      ; A08B 4E 21 04
        lda     boss_aux1                       ; A08E AD A7 05
        cmp     #$FD                            ; A091 C9 FD
        bcs     defeat_clear                    ; A093 B0 04
        inc     boss_aux1                       ; A095 EE A7 05
        rts                                     ; A098 60

defeat_clear:
        bne     defeat_delay_exit               ; A099 D0 0E
        inc     boss_aux1                       ; A09B EE A7 05
        lda     #$FD                            ; A09E A9 FD
        sta     boss_aux2                       ; A0A0 8D A9 05
        lda     #$15                            ; A0A3 A9 15
        jsr     enqueue_audio_command           ; A0A5 20 51 C0
        rts                                     ; A0A8 60

defeat_delay_exit:
        cmp     #$FE                            ; A0A9 C9 FE
        bne     defeat_start_exit               ; A0AB D0 0D
        dec     boss_aux2                       ; A0AD CE A9 05
        bne     defeat_done                     ; A0B0 D0 4D
        inc     boss_aux1                       ; A0B2 EE A7 05
        lda     #$D0                            ; A0B5 A9 D0
        sta     boss_aux2                       ; A0B7 8D A9 05
defeat_start_exit:
        lda     boss_aux2                       ; A0BA AD A9 05
        cmp     #$40                            ; A0BD C9 40
        bcc     defeat_move_player              ; A0BF 90 1B
        bne     defeat_tick_exit                ; A0C1 D0 33
        dec     boss_aux2                       ; A0C3 CE A9 05
        lda     #$26                            ; A0C6 A9 26
        sta     player_animation                ; A0C8 8D 00 04
        lda     #$00                            ; A0CB A9 00
        sta     player_frame                    ; A0CD 8D A0 06
        sta     player_frame_tick               ; A0D0 8D 80 06
        lda     #$0B                            ; A0D3 A9 0B
        sta     player_state                    ; A0D5 85 2C
        lda     #$3A                            ; A0D7 A9 3A
        jsr     enqueue_audio_command           ; A0D9 20 51 C0
defeat_move_player:
        lda     player_frame                    ; A0DC AD A0 06
        cmp     #$03                            ; A0DF C9 03
        bne     defeat_done                     ; A0E1 D0 1C
        lda     player_flags                    ; A0E3 AD 20 04
        bpl     defeat_tick_exit                ; A0E6 10 0E
        sec                                     ; A0E8 38
        lda     player_y_pixels                 ; A0E9 AD A0 04
        sbc     #$08                            ; A0EC E9 08
        sta     player_y_pixels                 ; A0EE 8D A0 04
        bcs     defeat_done                     ; A0F1 B0 0C
        lsr     player_flags                    ; A0F3 4E 20 04
defeat_tick_exit:
        dec     boss_aux2                       ; A0F6 CE A9 05
        bne     defeat_done                     ; A0F9 D0 04

; Signal completion to the fixed bank at $C20F.
        lda     #$FF                            ; A0FB A9 FF
        sta     boss_state                      ; A0FD 85 B1
defeat_done:
        rts                                     ; A0FF 60

wily_defeat_lo:
        .byte   $22,$69,$22,$69,$7B,$0F         ; A100 22 69 22 69 7B 0F

wily_defeat_hi:
        .byte   $91,$93,$91,$93,$99,$9D         ; A106 91 93 91 93 99 9D
