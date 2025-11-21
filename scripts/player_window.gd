extends MarginContainer

@onready var name_label: Label = %CharacterName
@onready var hp_label: Label = %HpLabel

func _ready() -> void:
    visible = false
    update_status()

func show_for_battle() -> void:
    update_status()
    visible = true

func hide_for_battle() -> void:
    visible = false

func update_status() -> void:
    if not is_inside_tree():
        return

    var player_name := CTX.player_name if CTX.player_name else ""
    name_label.text = player_name
    hp_label.text = "HP: %d/%d" % [CTX.stats.hp, CTX.stats.max_hp]
