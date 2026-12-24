; $00 Heat Man. Throw flames and charge across the room after a hit.

heat_man:
        dex                                     ; 80C5 CA
        lda     heat_states_lo,x                ; 80C6 BD D9 82
        sta     $08                             ; 80C9 85 08
        lda     heat_states_hi,x                ; 80CB BD DE 82
        sta     $09                             ; 80CE 85 09
        jmp     ($08)                           ; 80D0 6C 08 00

; The shared state 1 lies between Heat Man's dispatch and his first attack.
        .include "intro.asm"

; State 2. Hold the first pose while a flame is still active.
heat_throw:
        lda     #OBJ_HEAT_FLAME                 ; 815E A9 58
        jsr     find_attack                     ; 8160 20 2D A2
        bcs     heat_check_throw_frame          ; 8163 B0 0A
        lda     boss_frame                      ; 8165 AD A1 06
        bne     heat_update                     ; 8168 D0 69
        sta     boss_frame_tick                 ; 816A 8D 81 06
        beq     heat_update                     ; 816D F0 64

; Throw once on the first tick of frame 2.
heat_check_throw_frame:
        lda     boss_frame_tick                 ; 816F AD 81 06
        bne     heat_update                     ; 8172 D0 5F
        lda     boss_frame                      ; 8174 AD A1 06
        cmp     #$02                            ; 8177 C9 02
        bne     heat_update                     ; 8179 D0 58

; Build three ranges in $02-$04 from the horizontal distance in $00.
        jsr     face_player                     ; 817B 20 09 A2
        lda     $00                             ; 817E A5 00
        sta     $03                             ; 8180 85 03
        clc                                     ; 8182 18
        adc     #$20                            ; 8183 69 20
        sta     $02                             ; 8185 85 02
        sec                                     ; 8187 38
        sbc     #$40                            ; 8188 E9 40
        bcs     heat_set_targets                ; 818A B0 02
        lda     #$00                            ; 818C A9 00
heat_set_targets:
        sta     $04                             ; 818E 85 04
        lda     #$02                            ; 8190 A9 02
        sta     $01                             ; 8192 85 01

; Loop from the short throw to the long throw. Each has its own vertical speed.
heat_spawn_flame:
        ldx     $01                             ; 8194 A6 01
        lda     #$00                            ; 8196 A9 00
        sta     $0A                             ; 8198 85 0A
        sta     $0C                             ; 819A 85 0C
        lda     $02,x                           ; 819C B5 02
        sta     $0B                             ; 819E 85 0B
        lda     heat_flight_divisor,x           ; 81A0 BD FA 81
        sta     $0D                             ; 81A3 85 0D
        jsr     divide_fixed                    ; 81A5 20 71 C8
        ldx     #$01                            ; 81A8 A2 01
        lda     #OBJ_HEAT_FLAME                 ; 81AA A9 58
        jsr     spawn_boss_attack               ; 81AC 20 52 A3
        ldx     $01                             ; 81AF A6 01
        lda     heat_flame_vy_fraction,x        ; 81B1 BD F4 81
        sta     enemy_vy_fraction,y             ; 81B4 99 70 06
        lda     heat_flame_vy,x                 ; 81B7 BD F7 81
        sta     enemy_vy,y                      ; 81BA 99 50 06
        lda     $0E                             ; 81BD A5 0E
        sta     enemy_vx_fraction,y             ; 81BF 99 30 06
        lda     $0F                             ; 81C2 A5 0F
        sta     enemy_vx,y                      ; 81C4 99 10 06
        lda     enemy_flags,y                   ; 81C7 B9 30 04
        ora     #$04                            ; 81CA 09 04
        sta     enemy_flags,y                   ; 81CC 99 30 04
        dec     $01                             ; 81CF C6 01
        bpl     heat_spawn_flame                ; 81D1 10 C1

; Hit result 1 interrupts the current action and starts the ignition pose.
heat_update:
        ldx     #$01                            ; 81D3 A2 01
        jsr     check_hits_and_move             ; 81D5 20 46 A1
        lda     $02                             ; 81D8 A5 02
        cmp     #$01                            ; 81DA C9 01
        bne     heat_done                       ; 81DC D0 10

; The repeated BNE is present in the ROM.
        bne     heat_done                       ; 81DE D0 0E
        lda     #$04                            ; 81E0 A9 04
        sta     boss_state                      ; 81E2 85 B1
        lda     #$12                            ; 81E4 A9 12
        sta     boss_hit_timer                  ; 81E6 8D A8 05
        lda     #$53                            ; 81E9 A9 53
        jsr     set_boss_animation              ; 81EB 20 0C A1
heat_done:
        rts                                     ; 81EE 60

; Five bytes between the throw routine and the velocity tables.
        .byte   $0F,$15,$0F,$0F,$0F             ; 81EF 0F 15 0F 0F 0F

heat_flame_vy_fraction:
        .byte   $36,$A8,$76                     ; 81F4 36 A8 76

heat_flame_vy:
        .byte   $07,$05,$03                     ; 81F7 07 05 03

heat_flight_divisor:
        .byte   $3A,$2E,$1C                     ; 81FA 3A 2E 1C

; State 3. Loop the ignition poses while the randomly selected delay runs down.
heat_charge:
        lda     boss_phase                      ; 81FD AD E1 04
        bne     heat_dash                       ; 8200 D0 35
        lda     boss_frame                      ; 8202 AD A1 06
        cmp     #$02                            ; 8205 C9 02
        bne     heat_count_down                 ; 8207 D0 05
        lda     #$00                            ; 8209 A9 00
        sta     boss_frame                      ; 820B 8D A1 06
heat_count_down:
        dec     boss_counter                    ; 820E C6 B2
        bne     heat_update                     ; 8210 D0 C1
        lda     #$03                            ; 8212 A9 03
        sta     boss_frame                      ; 8214 8D A1 06
        lda     #$00                            ; 8217 A9 00
        sta     boss_frame_tick                 ; 8219 8D 81 06
        lda     #$11                            ; 821C A9 11
        sta     boss_hitbox                     ; 821E 8D E1 06

; Use one tick per four pixels plus ten ticks for the transformation.
        jsr     face_player                     ; 8221 20 09 A2
        lda     $00                             ; 8224 A5 00
        lsr     a                               ; 8226 4A
        lsr     a                               ; 8227 4A
        clc                                     ; 8228 18
        adc     #$0A                            ; 8229 69 0A
        sta     boss_counter                    ; 822B 85 B2
        lda     #$38                            ; 822D A9 38
        jsr     enqueue_audio_command           ; 822F 20 51 C0
        inc     boss_phase                      ; 8232 EE E1 04
        bne     heat_update                     ; 8235 D0 9C

; Start moving at frame 6. Loop frames 6-8 while dashing.
heat_dash:
        cmp     #$01                            ; 8237 C9 01
        bne     heat_reappear                   ; 8239 D0 34
        lda     boss_frame                      ; 823B AD A1 06
        cmp     #$06                            ; 823E C9 06
        bcc     heat_loop_dash                  ; 8240 90 05
        ldy     #$04                            ; 8242 A0 04
        sty     boss_vx                         ; 8244 8C 01 06
heat_loop_dash:
        cmp     #$09                            ; 8247 C9 09
        bne     heat_check_distance             ; 8249 D0 05
        lda     #$06                            ; 824B A9 06
        sta     boss_frame                      ; 824D 8D A1 06
heat_check_distance:
        lda     boss_counter                    ; 8250 A5 B2
        beq     heat_end_dash                   ; 8252 F0 04
        dec     boss_counter                    ; 8254 C6 B2
        bne     heat_check_hit                  ; 8256 D0 32

; Restore the normal hitbox and play the end of the dash.
heat_end_dash:
        lda     #$00                            ; 8258 A9 00
        sta     boss_vx                         ; 825A 8D 01 06
        sta     boss_frame_tick                 ; 825D 8D 81 06
        lda     #$01                            ; 8260 A9 01
        sta     boss_hitbox                     ; 8262 8D E1 06
        lda     #$0A                            ; 8265 A9 0A
        sta     boss_frame                      ; 8267 8D A1 06
        inc     boss_phase                      ; 826A EE E1 04
        bne     heat_check_hit                  ; 826D D0 1B
heat_reappear:
        lda     boss_frame                      ; 826F AD A1 06
        cmp     #$0D                            ; 8272 C9 0D
        bne     heat_check_hit                  ; 8274 D0 14
        lda     #$50                            ; 8276 A9 50
        jsr     set_boss_animation              ; 8278 20 0C A1
        lda     #$83                            ; 827B A9 83
        sta     boss_flags                      ; 827D 8D 21 04
        jsr     face_player                     ; 8280 20 09 A2
        inc     object_frame,x                  ; 8283 FE A0 06
        lda     #$05                            ; 8286 A9 05
        sta     boss_state                      ; 8288 85 B1
heat_check_hit:
        jmp     heat_update                     ; 828A 4C D3 81

heat_charge_delays:
        .byte   $1F,$3E,$5D                     ; 828D 1F 3E 5D

; State 4. Wait for the first hit pose, then face across the middle of the room.
heat_ignite:
        lda     boss_frame                      ; 8290 AD A1 06
        beq     heat_move                       ; 8293 F0 33
        dec     boss_state                      ; 8295 C6 B1
        lda     #$8B                            ; 8297 A9 8B
        ldx     boss_x                          ; 8299 AE 61 04
        cpx     #$80                            ; 829C E0 80
        bcs     heat_lock_direction             ; 829E B0 02
        lda     #$CB                            ; 82A0 A9 CB
heat_lock_direction:
        sta     boss_flags                      ; 82A2 8D 21 04
        lda     #$00                            ; 82A5 A9 00
        sta     boss_phase                      ; 82A7 8D E1 04
        sta     boss_hit_latch                  ; 82AA 85 B4

; Pick a delay of 31, 62 or 93 ticks using the remainder in $04.
        lda     random_byte                     ; 82AC A5 4A
        sta     $01                             ; 82AE 85 01
        lda     #$03                            ; 82B0 A9 03
        sta     $02                             ; 82B2 85 02
        jsr     divide_u8                       ; 82B4 20 4B C8
        ldx     $04                             ; 82B7 A6 04
        lda     heat_charge_delays,x            ; 82B9 BD 8D 82
        sta     boss_counter                    ; 82BC 85 B2
        lda     #$52                            ; 82BE A9 52
        jsr     set_boss_animation              ; 82C0 20 0C A1
        lda     #$38                            ; 82C3 A9 38
        jsr     enqueue_audio_command           ; 82C5 20 51 C0
heat_move:
        jsr     move_boss                       ; 82C8 20 4F A1
        rts                                     ; 82CB 60

; State 5. Resume throwing when the recovery animation reaches frame 4.
heat_recover:
        lda     boss_frame                      ; 82CC AD A1 06
        cmp     #$04                            ; 82CF C9 04
        beq     heat_restart                    ; 82D1 F0 03
        jmp     heat_update                     ; 82D3 4C D3 81

heat_restart:
        jmp     begin_boss_pattern              ; 82D6 4C 1B 81

heat_states_lo:
        .lobytes boss_intro, heat_throw, heat_charge, heat_ignite, heat_recover ; 82D9 D3 5E FD 90 CC

heat_states_hi:
        .hibytes boss_intro, heat_throw, heat_charge, heat_ignite, heat_recover ; 82DE 80 81 81 82 82
