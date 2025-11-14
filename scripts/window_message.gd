extends Control

@onready var label: Label = $WindowMessage/MarginContainer/Label
@onready var timer: Timer = $WindowMessage/Timer
@onready var v_menu: VBoxContainer = $VMenu
@onready var inventory: GridContainer = $MarginContainer/Inventory
@onready var window_message: MarginContainer = $WindowMessage
@onready var line_edit_submit: Button = $LineEditContainer/LineEditSubmit
@onready var line_edit: LineEdit = $LineEditContainer/LineEdit
@onready var line_edit_container: HBoxContainer = $LineEditContainer
@onready var advance_button: Button = $AdvanceButton

signal closed
signal finished_displaying_text
signal option_selected
signal confirmation

var text := ""
var finished := false
var active := true
var typing_player: AudioStreamPlayer
var typing_sfx_stream: AudioStream

func show_text(_text: String):
    text = _text
    label.text = _text
    label.visible_characters = label.get_total_character_count()
    visible = true
    finished = true
    typing_sfx_stream = null

func scroll_text(_text: String, typing_sfx: AudioStream = null):
    text = _text
    label.text = _text
    label.visible_characters = 0
    visible = true
    finished = false
    typing_sfx_stream = typing_sfx if typing_sfx else SFX.SFX_TYPER
    if typing_player:
        typing_player.stop()
    timer.start()

func prompt(_text: String, scrolling := true):
    if scrolling:
        scroll_text(_text)
    else:
        show_text(_text)
    await finished_displaying_text
    active = false
    advance_button.visible = false

    line_edit_container.visible = true
    line_edit.grab_focus()
    await line_edit.text_submitted
    active = true
    advance_button.visible = true

    line_edit_container.visible = false
    return line_edit.text

func show_menu(_text: String, options: Array, scrolling := true):
    if scrolling:
        scroll_text(_text)
    else:
        show_text(_text)
    await finished_displaying_text
    active = false
    advance_button.visible = false

    v_menu.visible = true
    v_menu.show_options(options)
    var option_idx = await v_menu.option_selected
    active = true
    advance_button.visible = true

    option_selected.emit(option_idx)

func confirm(_text: String, scrolling := true):
    show_menu(_text, ["YES", "NO"])
    var idx = await option_selected
    confirmation.emit(idx == 0)

func show_inventory():
    label.text = ""
    window_message.visible = false
    active = false

    inventory.visible = true
    inventory.show_options(CTX.inventory.map(func(x): return x.name))
    var idx = await inventory.option_selected
    window_message.visible = true
    active = true
    option_selected.emit(idx)

func _ready() -> void:
    visible = false
    label.anchor_left = 0
    label.anchor_right = 1
    label.autowrap_mode = TextServer.AUTOWRAP_WORD
    timer.timeout.connect(_on_timer_timeout)
    line_edit_submit.button_down.connect(_on_line_edit_submit)
    advance_button.button_down.connect(_on_advance_button_down)
    typing_player = AudioStreamPlayer.new()
    add_child(typing_player)

func advance_text():
    if finished:
        visible = false
        emit_signal("closed")
    else:
        label.visible_characters = label.get_total_character_count()

func _process(_delta: float) -> void:
    if visible and active:
        if Input.is_action_just_pressed("ui_accept"):
            advance_text()

func _on_timer_timeout() -> void:
    if visible and not finished:
        label.visible_characters += 1
        _handle_typing_audio()
        if label.visible_characters >= label.get_total_character_count():
            finished = true
            finished_displaying_text.emit()
            timer.stop()

func _on_line_edit_submit():
    line_edit.text_submitted.emit()
    closed.emit()

func _on_advance_button_down():
    if inventory.visible:
        window_message.visible = true
        active = true
        inventory.visible = false
        option_selected.emit(-1)
    else:
        advance_text()

func _handle_typing_audio():
    if typing_sfx_stream == null or typing_player == null:
        return
    if typing_player.playing:
        return
    var char_idx := label.visible_characters - 1
    if char_idx < 0 or char_idx >= text.length():
        return
    var character := text.substr(char_idx, 1)
    if not _is_playable_character(character):
        return
    typing_player.stream = typing_sfx_stream
    typing_player.play()

func _is_playable_character(character: String) -> bool:
    if character.is_empty():
        return false
    var codepoint := character.unicode_at(0)
    var is_number := codepoint >= 48 and codepoint <= 57
    var is_uppercase := codepoint >= 65 and codepoint <= 90
    var is_lowercase := codepoint >= 97 and codepoint <= 122
    return is_number or is_uppercase or is_lowercase
