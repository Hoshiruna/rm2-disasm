; Animation, movement and terrain checks for the boss in slot 1.

; Select an animation and clear both its frame and subframe.
set_boss_animation:
        sta     boss_animation                  ; A10C 8D 01 04
        lda     #$00                            ; A10F A9 00
        sta     boss_frame_tick                 ; A111 8D 81 06
        sta     boss_frame                      ; A114 8D A1 06
        rts                                     ; A117 60

; The Wily fights use this alternate HP refill.
refill_boss_hp:
        lda     frame_counter                   ; A118 A5 1C
        and     #$03                            ; A11A 29 03
        bne     refill_done                     ; A11C D0 0F
        lda     boss_hp                         ; A11E AD C1 06
        cmp     #$1C                            ; A121 C9 1C
        beq     refill_done                     ; A123 F0 08
        inc     boss_hp                         ; A125 EE C1 06
        lda     #$28                            ; A128 A9 28
        jsr     enqueue_audio_command           ; A12A 20 51 C0
refill_done:
        rts                                     ; A12D 60

; Quick Man's recovery checks terrain and moves opposite to his facing.
move_boss_backwards:
        lda     boss_flags                      ; A12E AD 21 04
        eor     #$40                            ; A131 49 40
        sta     boss_flags                      ; A133 8D 21 04
        jsr     check_boss_terrain              ; A136 20 D4 A2
        lda     boss_flags                      ; A139 AD 21 04
        sta     $03                             ; A13C 85 03
        eor     #$40                            ; A13E 49 40
        sta     boss_flags                      ; A140 8D 21 04
        jmp     move_with_direction             ; A143 4C 54 A1

; A lethal weapon hit sets the flag read by $0F:$C5BA.
check_hits_and_move:
        jsr     check_player_shots              ; A146 20 9D A5
        bcc     move_boss                       ; A149 90 04
        inc     boss_defeated                   ; A14B EE AA 05
        rts                                     ; A14E 60

; Move without checking for another weapon hit. Contact can still hurt the player.
move_boss:
        lda     boss_flags                      ; A14F AD 21 04
        sta     $03                             ; A152 85 03

; $03 holds the direction used for this step. Positive Y speed moves up.
move_with_direction:
        jsr     check_boss_contact              ; A154 20 2D A5
        sec                                     ; A157 38
        lda     boss_y_fraction                 ; A158 AD C1 04
        sbc     boss_vy_fraction                ; A15B ED 61 06
        sta     boss_y_fraction                 ; A15E 8D C1 04
        lda     boss_y                          ; A161 AD A1 04
        sbc     boss_vy                         ; A164 ED 41 06
        sta     boss_y                          ; A167 8D A1 04
        cmp     #$F0                            ; A16A C9 F0
        bcc     apply_boss_gravity              ; A16C 90 05
        lda     #$F0                            ; A16E A9 F0
        sta     boss_y                          ; A170 8D A1 04

; Bit 2 enables gravity. CLC before SBC subtracts one extra fractional unit.
apply_boss_gravity:
        lda     boss_flags                      ; A173 AD 21 04
        and     #$04                            ; A176 29 04
        beq     move_boss_x                     ; A178 F0 11
        clc                                     ; A17A 18
        lda     boss_vy_fraction                ; A17B AD 61 06
        sbc     gravity_fraction                ; A17E E5 30
        sta     boss_vy_fraction                ; A180 8D 61 06
        lda     boss_vy                         ; A183 AD 41 06
        sbc     gravity_pixels                  ; A186 E5 31
        sta     boss_vy                         ; A188 8D 41 06
move_boss_x:
        lda     $03                             ; A18B A5 03
        and     #$40                            ; A18D 29 40
        bne     move_boss_right                 ; A18F D0 3C
        sec                                     ; A191 38
        lda     boss_x_fraction                 ; A192 AD 81 04
        sbc     boss_vx_fraction                ; A195 ED 21 06
        sta     boss_x_fraction                 ; A198 8D 81 04
        lda     boss_x                          ; A19B AD 61 04
        sbc     boss_vx                         ; A19E ED 01 06
        sta     boss_x                          ; A1A1 8D 61 04
        lda     boss_page                       ; A1A4 AD 41 04
        sbc     #$00                            ; A1A7 E9 00
        sta     boss_page                       ; A1A9 8D 41 04
        sec                                     ; A1AC 38
        lda     boss_x                          ; A1AD AD 61 04
        sbc     scroll_x                        ; A1B0 E5 1F
        sta     $08                             ; A1B2 85 08
        lda     boss_page                       ; A1B4 AD 41 04
        sbc     scroll_page                     ; A1B7 E5 20
        bne     clamp_boss_left                 ; A1B9 D0 06
        lda     $08                             ; A1BB A5 08
        cmp     #$08                            ; A1BD C9 08
        bcs     boss_move_done                  ; A1BF B0 46

; Preserve the write to player_page ($0440) in this left-edge case.
clamp_boss_left:
        lda     scroll_page                     ; A1C1 A5 20
        sta     player_page                     ; A1C3 8D 40 04
        lda     #$08                            ; A1C6 A9 08
        sta     boss_x                          ; A1C8 8D 61 04
        bne     boss_move_done                  ; A1CB D0 3A
move_boss_right:
        clc                                     ; A1CD 18
        lda     boss_x_fraction                 ; A1CE AD 81 04
        adc     boss_vx_fraction                ; A1D1 6D 21 06
        sta     boss_x_fraction                 ; A1D4 8D 81 04
        lda     boss_x                          ; A1D7 AD 61 04
        adc     boss_vx                         ; A1DA 6D 01 06
        sta     boss_x                          ; A1DD 8D 61 04
        lda     boss_page                       ; A1E0 AD 41 04
        adc     #$00                            ; A1E3 69 00
        sta     boss_page                       ; A1E5 8D 41 04
        sec                                     ; A1E8 38
        lda     boss_x                          ; A1E9 AD 61 04
        sbc     scroll_x                        ; A1EC E5 1F
        sta     $08                             ; A1EE 85 08
        lda     boss_page                       ; A1F0 AD 41 04
        sbc     scroll_page                     ; A1F3 E5 20
        bne     clamp_boss_right                ; A1F5 D0 06
        lda     $08                             ; A1F7 A5 08
        cmp     #$F8                            ; A1F9 C9 F8
        bcc     boss_move_done                  ; A1FB 90 0A
clamp_boss_right:
        lda     scroll_page                     ; A1FD A5 20
        sta     boss_page                       ; A1FF 8D 41 04
        lda     #$F8                            ; A202 A9 F8
        sta     boss_x                          ; A204 8D 61 04
boss_move_done:
        clc                                     ; A207 18
        rts                                     ; A208 60

; Face the player and return the absolute horizontal distance in $00.
face_player:
        lda     boss_flags                      ; A209 AD 21 04
        and     #$BF                            ; A20C 29 BF
        sta     boss_flags                      ; A20E 8D 21 04
        sec                                     ; A211 38
        lda     boss_x                          ; A212 AD 61 04
        sbc     player_x_pixels                 ; A215 ED 60 04
        sta     $00                             ; A218 85 00
        bcs     face_player_done                ; A21A B0 10
        lda     $00                             ; A21C A5 00
        eor     #$FF                            ; A21E 49 FF
        adc     #$01                            ; A220 69 01
        sta     $00                             ; A222 85 00
        lda     #$40                            ; A224 A9 40
        ora     boss_flags                      ; A226 0D 21 04
        sta     boss_flags                      ; A229 8D 21 04
face_player_done:
        rts                                     ; A22C 60

; A is the attack type. C clear returns a live slot in Y, C set means none.
find_attack:
        sta     $00                             ; A22D 85 00
        ldy     #$0F                            ; A22F A0 0F
find_attack_from_y:
        lda     $00                             ; A231 A5 00
compare_attack_type:
        cmp     enemy_type,y                    ; A233 D9 10 04
        beq     check_attack_active             ; A236 F0 05
        dey                                     ; A238 88
        bpl     compare_attack_type             ; A239 10 F8
        sec                                     ; A23B 38
        rts                                     ; A23C 60

check_attack_active:
        lda     enemy_flags,y                   ; A23D B9 30 04
        bmi     attack_found                    ; A240 30 05
        dey                                     ; A242 88
        bpl     find_attack_from_y              ; A243 10 EC
        sec                                     ; A245 38
        rts                                     ; A246 60

attack_found:
        clc                                     ; A247 18
        rts                                     ; A248 60

; $01/$02 are half extents. Return vertical contact in $00.
check_boss_vertical:
        lda     #$00                            ; A249 A9 00
        sta     $0B                             ; A24B 85 0B
        lda     boss_vy                         ; A24D AD 41 06
        php                                     ; A250 08
        bpl     probe_boss_top                  ; A251 10 09
        clc                                     ; A253 18
        lda     boss_y                          ; A254 AD A1 04
        adc     $02                             ; A257 65 02
        jmp     probe_boss_corners              ; A259 4C 62 A2

probe_boss_top:
        sec                                     ; A25C 38
        lda     boss_y                          ; A25D AD A1 04
        sbc     $02                             ; A260 E5 02
probe_boss_corners:
        sta     $0A                             ; A262 85 0A
        clc                                     ; A264 18
        lda     boss_x                          ; A265 AD 61 04
        adc     $01                             ; A268 65 01
        sta     $08                             ; A26A 85 08
        lda     boss_page                       ; A26C AD 41 04
        adc     #$00                            ; A26F 69 00
        sta     $09                             ; A271 85 09
        jsr     read_boss_tile                  ; A273 20 60 CC
        ldy     $00                             ; A276 A4 00
        lda     solid_tile_types,y              ; A278 B9 49 A3
        sta     $02                             ; A27B 85 02
        sec                                     ; A27D 38
        lda     boss_x                          ; A27E AD 61 04
        sbc     $01                             ; A281 E5 01
        sta     $08                             ; A283 85 08
        lda     boss_page                       ; A285 AD 41 04
        sbc     #$00                            ; A288 E9 00
        sta     $09                             ; A28A 85 09
        jsr     read_boss_tile                  ; A28C 20 60 CC
        ldy     $00                             ; A28F A4 00
        lda     solid_tile_types,y              ; A291 B9 49 A3
        ora     $02                             ; A294 05 02
        sta     $00                             ; A296 85 00
        beq     no_vertical_contact             ; A298 F0 38
        plp                                     ; A29A 28
        bmi     align_boss_to_floor             ; A29B 30 0D
        lda     $0A                             ; A29D A5 0A
        and     #$0F                            ; A29F 29 0F
        eor     #$0F                            ; A2A1 49 0F
        sec                                     ; A2A3 38
        adc     boss_y                          ; A2A4 6D A1 04
        jmp     set_boss_y                      ; A2A7 4C B8 A2

align_boss_to_floor:
        lda     boss_y                          ; A2AA AD A1 04
        pha                                     ; A2AD 48
        lda     $0A                             ; A2AE A5 0A
        and     #$0F                            ; A2B0 29 0F
        sta     $02                             ; A2B2 85 02
        pla                                     ; A2B4 68
        sec                                     ; A2B5 38
        sbc     $02                             ; A2B6 E5 02
set_boss_y:
        sta     boss_y                          ; A2B8 8D A1 04
        lda     #$00                            ; A2BB A9 00
        sta     boss_y_fraction                 ; A2BD 8D C1 04
        lda     boss_flags                      ; A2C0 AD 21 04
        and     #$04                            ; A2C3 29 04
        beq     vertical_done                   ; A2C5 F0 0A
        lda     #$C0                            ; A2C7 A9 C0
        sta     boss_vy_fraction                ; A2C9 8D 61 06
        lda     #$FF                            ; A2CC A9 FF
        sta     boss_vy                         ; A2CE 8D 41 06
vertical_done:
        rts                                     ; A2D1 60

no_vertical_contact:
        plp                                     ; A2D2 28
        rts                                     ; A2D3 60

; Check the leading edge first. $03 is wall contact, $00 is vertical contact.
check_boss_terrain:
        lda     boss_y                          ; A2D4 AD A1 04
        sta     $0A                             ; A2D7 85 0A
        lda     #$00                            ; A2D9 A9 00
        sta     $0B                             ; A2DB 85 0B
        lda     boss_flags                      ; A2DD AD 21 04
        and     #$40                            ; A2E0 29 40
        php                                     ; A2E2 08
        beq     probe_boss_left                 ; A2E3 F0 10
        sec                                     ; A2E5 38
        lda     boss_x                          ; A2E6 AD 61 04
        adc     $01                             ; A2E9 65 01
        sta     $08                             ; A2EB 85 08
        lda     boss_page                       ; A2ED AD 41 04
        adc     #$00                            ; A2F0 69 00
        jmp     read_boss_wall                  ; A2F2 4C 02 A3

probe_boss_left:
        clc                                     ; A2F5 18
        lda     boss_x                          ; A2F6 AD 61 04
        sbc     $01                             ; A2F9 E5 01
        sta     $08                             ; A2FB 85 08
        lda     boss_page                       ; A2FD AD 41 04
        sbc     #$00                            ; A300 E9 00
read_boss_wall:
        sta     $09                             ; A302 85 09
        jsr     read_boss_tile                  ; A304 20 60 CC
        ldy     $00                             ; A307 A4 00
        lda     solid_tile_types,y              ; A309 B9 49 A3
        sta     $03                             ; A30C 85 03
        beq     no_wall_contact                 ; A30E F0 35
        plp                                     ; A310 28
        beq     align_boss_left                 ; A311 F0 1A
        lda     $08                             ; A313 A5 08
        and     #$0F                            ; A315 29 0F
        sta     $00                             ; A317 85 00
        sec                                     ; A319 38
        lda     boss_x                          ; A31A AD 61 04
        sbc     $00                             ; A31D E5 00
        sta     boss_x                          ; A31F 8D 61 04
        lda     boss_page                       ; A322 AD 41 04
        sbc     #$00                            ; A325 E9 00
        sta     boss_page                       ; A327 8D 41 04
        jmp     check_boss_vertical             ; A32A 4C 49 A2

align_boss_left:
        lda     $08                             ; A32D A5 08
        and     #$0F                            ; A32F 29 0F
        eor     #$0F                            ; A331 49 0F
        sec                                     ; A333 38
        adc     boss_x                          ; A334 6D 61 04
        sta     boss_x                          ; A337 8D 61 04
        lda     boss_page                       ; A33A AD 41 04
        adc     #$00                            ; A33D 69 00
        sta     boss_page                       ; A33F 8D 41 04
        jmp     check_boss_vertical             ; A342 4C 49 A2

no_wall_contact:
        plp                                     ; A345 28
        jmp     check_boss_vertical             ; A346 4C 49 A2

solid_tile_types:
        .byte   $00,$01,$00,$01,$00,$01,$01,$01 ; A349 00 01 00 01 00 01 01 01
        .byte   $01                             ; A351 01
