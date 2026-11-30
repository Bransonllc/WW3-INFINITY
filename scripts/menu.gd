
extends Control

func _ready() -> void:
    var background := ColorRect.new()
    background.color = Color(0.008, 0.015, 0.04)
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(background)

    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(center)

    var layout := VBoxContainer.new()
    layout.custom_minimum_size = Vector2(320, 300)
    layout.add_theme_constant_override("separation", 18)
    center.add_child(layout)

    var title := Label.new()
    title.text = "WW3: INFINITY"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 38)
    title.add_theme_color_override("font_color", Color(0.2, 0.85, 1.0))
    layout.add_child(title)

    var subtitle := Label.new()
    subtitle.text = "ENTER THE INFINITE UNIVERSE"
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_font_size_override("font_size", 14)
    subtitle.add_theme_color_override("font_color", Color(0.8, 0.82, 0.9))
    layout.add_child(subtitle)

    var play_button := Button.new()
    play_button.text = "PLAY"
    play_button.custom_minimum_size = Vector2(280, 58)
    play_button.pressed.connect(_on_play_pressed)
    layout.add_child(play_button)

    var coming_soon := Label.new()
    coming_soon.text = "MULTIPLAYER  |  COMING SOON"
    coming_soon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    coming_soon.add_theme_font_size_override("font_size", 13)
    layout.add_child(coming_soon)

    var exit_button := Button.new()
    exit_button.text = "EXIT GAME"
    exit_button.custom_minimum_size = Vector2(280, 48)
    exit_button.pressed.connect(_on_exit_pressed)
    layout.add_child(exit_button)

func _on_play_pressed() -> void:
    get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_exit_pressed() -> void:
    get_tree().quit()
