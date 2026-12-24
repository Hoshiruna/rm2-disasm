; Object slot 0 is the player. Slot 1 is the active boss.
object_slot               = $2B
boss_state                = $B1
boss_counter              = $B2
boss_id                   = $B3
boss_hit_latch            = $B4
boss_animation            = $0401
boss_flags                = $0421
boss_page                 = $0441
boss_x                    = $0461
boss_x_fraction           = $0481
boss_y                    = $04A1
boss_y_fraction           = $04C1
boss_phase                = $04E1
time_stop_ticks           = $05A6
boss_aux1                 = $05A7
boss_hit_timer            = $05A8
boss_aux2                 = $05A9
boss_defeated             = $05AA
boss_vx                   = $0601
boss_vx_fraction          = $0621
boss_vy                   = $0641
boss_vy_fraction          = $0661
boss_frame_tick           = $0681
boss_frame                = $06A1
boss_hp                   = $06C1
boss_hitbox               = $06E1

; Indexed by absolute slot ($00-$1F).
object_flags              = $0420
object_x                  = $0460
object_y                  = $04A0
object_phase              = $04E0
object_vx                 = $0600
object_vx_fraction        = $0620
object_vy                 = $0640
object_vy_fraction        = $0660
object_frame_tick         = $0680
object_frame              = $06A0

; Indexed by enemy slot ($00-$0F), equivalent to absolute slots $10-$1F.
enemy_type                = $0410
enemy_flags               = $0430
enemy_page                = $0450
enemy_x                   = $0470
enemy_x_fraction          = $0490
enemy_y                   = $04B0
enemy_y_fraction          = $04D0
enemy_phase               = $04F0
enemy_vx                  = $0610
enemy_vx_fraction         = $0630
enemy_vy                  = $0650
enemy_vy_fraction         = $0670
enemy_frame               = $06B0

; Attack IDs in the enemy dispatch tables at $0E:$92F0 and $9370.
OBJ_FLASH_SHOT            = $35
OBJ_HEAT_FLAME            = $58
OBJ_QUICK_BOOMERANG       = $59
OBJ_BUBBLE_SHOT           = $5A
OBJ_BUBBLE_LEAD           = $5B
OBJ_METAL_BLADE           = $5C
OBJ_AIR_TORNADO           = $5D
OBJ_CRASH_BOMB            = $5E
OBJ_BLAST                 = $5F
OBJ_DEFEAT_SPARK          = $60
OBJ_LEAF_SHIELD           = $61
OBJ_WOOD_LEAF             = $62
