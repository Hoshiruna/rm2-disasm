; Contact damage and player shot detection. Weapon-specific handlers start at $A601.

; Compare the player with the current boss hitbox, then apply contact damage.
check_boss_contact:
        lda     #$00                            ; A52D A9 00
        sta     $01                             ; A52F 85 01
        lda     player_state                    ; A531 A5 2C
        beq     boss_contact_done               ; A533 F0 67
        lda     stage_end_lock                  ; A535 A5 BD
        bne     boss_contact_done               ; A537 D0 63
        lda     player_y_page                   ; A539 A5 F9
        bne     boss_contact_done               ; A53B D0 5F
        sec                                     ; A53D 38
        lda     player_x_pixels                 ; A53E AD 60 04
        sbc     boss_x                          ; A541 ED 61 04
        bcs     check_contact_width             ; A544 B0 04
        eor     #$FF                            ; A546 49 FF
        adc     #$01                            ; A548 69 01
check_contact_width:
        ldy     boss_hitbox                     ; A54A AC E1 06
        cmp     contact_width,y                 ; A54D D9 E1 D4
        bcs     boss_contact_done               ; A550 B0 4A
        sec                                     ; A552 38
        lda     player_y_pixels                 ; A553 AD A0 04
        sbc     boss_y                          ; A556 ED A1 04
        bcs     check_contact_height            ; A559 B0 04
        eor     #$FF                            ; A55B 49 FF
        adc     #$01                            ; A55D 69 01
check_contact_height:
        cmp     contact_height,y                ; A55F D9 81 D5
        bcs     boss_contact_done               ; A562 B0 38
        lda     player_hit_timer                ; A564 A5 4B
        bne     boss_contact_done               ; A566 D0 34
        ldy     boss_id                         ; A568 A4 B3
        sec                                     ; A56A 38
        lda     player_hp                       ; A56B AD C0 06
        sbc     boss_contact_damage,y           ; A56E F9 93 A9
        sta     player_hp                       ; A571 8D C0 06
        beq     boss_contact_kill               ; A574 F0 02
        bcs     boss_contact_knockback          ; A576 B0 0A
boss_contact_kill:
        lda     #$00                            ; A578 A9 00
        sta     player_state                    ; A57A 85 2C
        sta     player_hp                       ; A57C 8D C0 06
        jmp     player_death                    ; A57F 4C 0B C1

boss_contact_knockback:
        lda     player_flags                    ; A582 AD 20 04
        and     #$BF                            ; A585 29 BF
        sta     player_flags                    ; A587 8D 20 04
        lda     boss_flags                      ; A58A AD 21 04
        and     #$40                            ; A58D 29 40
        eor     #$40                            ; A58F 49 40
        ora     player_flags                    ; A591 0D 20 04
        sta     player_flags                    ; A594 8D 20 04
        jsr     hurt_player                     ; A597 20 2F D3
        inc     $01                             ; A59A E6 01
boss_contact_done:
        rts                                     ; A59C 60

; Check alternating sets of player shot slots, starting at 8 or 9.
check_player_shots:
        ldx     #$09                            ; A59D A2 09
        lda     frame_counter                   ; A59F A5 1C
        and     #$01                            ; A5A1 29 01
        bne     check_shot_slot                 ; A5A3 D0 01
        dex                                     ; A5A5 CA
check_shot_slot:
        lda     object_flags,x                  ; A5A6 BD 20 04
        bpl     next_shot_slot                  ; A5A9 10 33
        and     #$01                            ; A5AB 29 01
        beq     next_shot_slot                  ; A5AD F0 2F
        clc                                     ; A5AF 18
        ldy     shot_hitbox,x                   ; A5B0 BC 90 05
        lda     shot_hitbox_offset,y            ; A5B3 B9 DC D4
        adc     boss_hitbox                     ; A5B6 6D E1 06
        tay                                     ; A5B9 A8
        sec                                     ; A5BA 38
        lda     boss_x                          ; A5BB AD 61 04
        sbc     shot_screen_x,x                 ; A5BE FD E0 06
        bcs     check_shot_width                ; A5C1 B0 04
        eor     #$FF                            ; A5C3 49 FF
        adc     #$01                            ; A5C5 69 01
check_shot_width:
        cmp     contact_width,y                 ; A5C7 D9 E1 D4
        bcs     next_shot_slot                  ; A5CA B0 12
        sec                                     ; A5CC 38
        lda     boss_y                          ; A5CD AD A1 04
        sbc     object_y,x                      ; A5D0 FD A0 04
        bcs     check_shot_height               ; A5D3 B0 04
        eor     #$FF                            ; A5D5 49 FF
        adc     #$01                            ; A5D7 69 01
check_shot_height:
        cmp     contact_height,y                ; A5D9 D9 81 D5
        bcc     dispatch_weapon_hit             ; A5DC 90 10
next_shot_slot:
        dex                                     ; A5DE CA
        dex                                     ; A5DF CA
        cpx     #$02                            ; A5E0 E0 02
        bcs     check_shot_slot                 ; A5E2 B0 C2

; Clear the hit latch once all tested shots are outside the hitbox.
        ldx     object_slot                     ; A5E4 A6 2B
        lda     #$00                            ; A5E6 A9 00
        sta     boss_hit_latch                  ; A5E8 85 B4
        sta     $02                             ; A5EA 85 02
no_lethal_hit:
        clc                                     ; A5EC 18
        rts                                     ; A5ED 60

; Weapon handlers report hits in $02 and set carry on a lethal hit.
dispatch_weapon_hit:
        lda     boss_hit_latch                  ; A5EE A5 B4
        bne     no_lethal_hit                   ; A5F0 D0 FA
        ldy     player_weapon                   ; A5F2 A4 A9
        lda     weapon_hit_lo,y                 ; A5F4 B9 11 A9
        sta     $08                             ; A5F7 85 08
        lda     weapon_hit_hi,y                 ; A5F9 B9 1A A9
        sta     $09                             ; A5FC 85 09
        jmp     ($08)                           ; A5FE 6C 08 00
