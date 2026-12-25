extends Control

signal finished

var frames: Array[Dictionary] = []
var frame_index := 0
var picture: TextureRect
var dialogue: Label
var advance_button: Button

func configure(scene_frames: Array[Dictionary]) -> void:
	frames = scene_frames
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

	picture = TextureRect.new()
	picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(picture)

	var shade := ColorRect.new()
	shade.color = Color(0.025, 0.09, 0.13, 0.88)
	shade.position = Vector2(24, 384)
	shade.size = Vector2(912, 132)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	dialogue = Label.new()
	dialogue.position = Vector2(54, 397)
	dialogue.size = Vector2(850, 76)
	dialogue.text_direction = Control.TEXT_DIRECTION_RTL
	dialogue.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dialogue.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	dialogue.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue.add_theme_font_size_override("font_size", 23)
	dialogue.add_theme_color_override("font_color", Color.WHITE)
	dialogue.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dialogue)

	advance_button = Button.new()
	advance_button.position = Vector2(390, 477)
	advance_button.size = Vector2(180, 34)
	advance_button.text_direction = Control.TEXT_DIRECTION_RTL
	advance_button.add_theme_font_size_override("font_size", 16)
	advance_button.pressed.connect(advance)
	add_child(advance_button)
	show_frame()

func show_frame() -> void:
	if frame_index >= frames.size():
		finished.emit()
		queue_free()
		return
	var frame: Dictionary = frames[frame_index]
	picture.texture = frame["texture"] as Texture2D
	dialogue.text = str(frame["text"])
	if bool(frame.get("ending", false)):
		advance_button.text = "بازگشت به نتیجه"
	else:
		advance_button.text = "شروع رانندگی" if frame_index == frames.size() - 1 else "ادامه"

func advance() -> void:
	frame_index += 1
	show_frame()

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ENTER, KEY_SPACE]:
		advance()
