extends Node

const Progress := preload("res://scripts/progress.gd")
const Catalog := preload("res://scripts/catalog.gd")
const World := preload("res://scripts/world.gd")
const Audio := preload("res://scripts/audio.gd")
const Backdrop := preload("res://scripts/backdrop.gd")
const Cutscene := preload("res://scenes/cutscene.tscn")
const BOAT_INTRO_CLASS := preload("res://assets/boat_intro_class.jpg")
const BOAT_INTRO_NERVOUS := preload("res://assets/boat_intro_nervous.jpg")
const BOAT_INTRO_DRIVING := preload("res://assets/boat_intro_driving.jpeg")
const BOAT_SUCCESS := preload("res://assets/boat_success.jpg")
const JELLY_INTRO_HOME := preload("res://assets/jelly_intro_home.jpg")
const JELLY_INTRO_PATRICK := preload("res://assets/jelly_intro_patrick.jpg")
const JELLY_INTRO_RACE := preload("res://assets/jelly_intro_race.jpg")
const JELLY_SUCCESS := preload("res://assets/jelly_success.jpg")
const SERVICE_INTRO_KRABS := preload("res://assets/service_intro_krabs.jpg")
const SERVICE_INTRO_CLEAN := preload("res://assets/service_intro_clean.jpg")
const SERVICE_INSPECTOR := preload("res://assets/service_inspector.jpg")
const SERVICE_SUCCESS := preload("res://assets/service_success.jpg")
const FORMULA_INTRO_KAREN := preload("res://assets/formula_intro_karen.jpg")
const FORMULA_INTRO_LAUNCH := preload("res://assets/formula_intro_launch.jpeg")
const FORMULA_INTRO_BREAKIN := preload("res://assets/formula_intro_breakin.jpeg")
const FORMULA_SUCCESS := preload("res://assets/formula_success.jpeg")

var progress := Progress.new()
var world := World.new()
var audio := Audio.new()
var backdrop := Backdrop.new()
var layer := CanvasLayer.new()
var ui := Control.new()
var theme_ui := Theme.new()
var current: Dictionary = {}
var opening_cutscene_pending := false
var page := ""
var count_label: Label
var subtitle: Label
var speed_label: Label
var revival_label: Label
var preview_unlock := false
var revived := false
var revives_left := 3
const MAX_REVIVES := 3
var axes := {}
var frame_sample_time := 0.0
var frame_sample_count := 0
var performance_reduced := false

const INK := Color("#e6f4ec")
const MUTED := Color("#9fc5c6")
const ACCENT := Color("#74d5bc")
const PANEL := Color("#183e50")

func _ready() -> void:
	progress.load_data()
	add_child(backdrop)
	add_child(world)
	add_child(audio)
	add_child(layer)
	layer.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Keep authored screen coordinates stable while shaping each Persian label RTL.
	ui.layout_direction = Control.LAYOUT_DIRECTION_LTR
	theme_ui.default_font = preload("res://assets/fonts/Vazirmatn-Regular.ttf")
	theme_ui.default_font_size = 18
	ui.theme = theme_ui
	world.finished.connect(on_finished)
	world.failed.connect(on_failed)
	world.progress_changed.connect(on_progress)
	world.service_runner.pre_last_customer.connect(on_service_pre_last_customer)
	world.sound.connect(audio.play_effect)
	world.message.connect(func(txt: String):
		if is_instance_valid(subtitle): subtitle.text = txt
	)
	audio.configure(progress.settings)
	show_home()

func style(color: Color, radius: int = 14) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(radius)
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	return s

func clear_ui(new_page: String) -> void:
	page = new_page
	for child in ui.get_children():
		ui.remove_child(child)
		child.queue_free()
	axes.clear()
	world.virtual_axis = Vector2.ZERO
	count_label = null
	subtitle = null
	speed_label = null
	revival_label = null

func panel_at(rect: Rect2, color: Color = PANEL) -> void:
	var panel := Panel.new()
	panel.position = rect.position
	panel.size = rect.size
	panel.add_theme_stylebox_override("panel", style(color))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(panel)

func label_at(txt: String, rect: Rect2, font_size: int = 18, color: Color = INK, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_RIGHT) -> Label:
	var l := Label.new()
	l.text = txt
	l.text_direction = Control.TEXT_DIRECTION_RTL
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.position = rect.position
	l.size = rect.size
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(l)
	return l

func button_at(txt: String, rect: Rect2, callback: Callable, primary: bool = false) -> Button:
	var b := Button.new()
	b.text = txt
	b.text_direction = Control.TEXT_DIRECTION_RTL
	b.position = rect.position
	b.size = rect.size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_stylebox_override("normal", style(Color("#287e79") if primary else Color("#245369")))
	b.add_theme_stylebox_override("hover", style(Color("#35978d") if primary else Color("#306a80")))
	b.add_theme_stylebox_override("pressed", style(Color("#1c625e") if primary else Color("#193f52")))
	b.add_theme_color_override("font_color", INK)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.pressed.connect(func(): audio.play_effect("tap"); callback.call())
	ui.add_child(b)
	return b

func menu_background() -> void:
	world.stop()
	backdrop.visible = true

func show_home() -> void:
	menu_background()
	clear_ui("home")
	label_at("ماجراهای شهر زیر آب", Rect2(62, 52, 420, 52), 30, INK, HORIZONTAL_ALIGNMENT_CENTER)
	label_at("دو فصل، شش ماجرا", Rect2(75, 104, 390, 35), 17, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	panel_at(Rect2(520, 48, 390, 440))
	label_at("مرکز بازی", Rect2(548, 66, 330, 48), 27)
	label_at("یک ماجرا را انتخاب کن", Rect2(548, 112, 330, 32), 16, MUTED)
	button_at("ادامه بازی", Rect2(552, 155, 326, 50), continue_game, true)
	button_at("انتخاب فصل و قسمت", Rect2(552, 215, 326, 50), func(): show_chapters())
	button_at("تنظیمات", Rect2(552, 275, 326, 50), show_settings)
	button_at("آموزش کوتاه", Rect2(552, 335, 326, 50), show_tutorial)
	label_at("پیشرفت پس از پایان هر قسمت ذخیره می‌شود", Rect2(548, 405, 330, 48), 14, MUTED, HORIZONTAL_ALIGNMENT_CENTER)

func continue_game() -> void:
	if OS.is_debug_build() and progress.chapter_one_done(): preview_unlock = true
	for ep in Catalog.EPISODES:
		if not progress.is_finished(ep["id"]) and (ep["chapter"] == 0 or progress.chapter_one_done()):
			if ep["chapter"] == 1 and not preview_unlock:
				show_chapters()
			else:
				show_intro(ep)
			return
	show_chapters()

func show_chapters() -> void:
	if OS.is_debug_build() and progress.chapter_one_done(): preview_unlock = true
	menu_background()
	clear_ui("chapters")
	panel_at(Rect2(70, 42, 820, 456))
	label_at("انتخاب فصل و قسمت", Rect2(160, 58, 570, 45), 26)
	button_at("بازگشت", Rect2(90, 62, 115, 40), show_home)
	label_at("فصل اول  |  باب‌اسفنجی", Rect2(490, 114, 370, 36), 19, ACCENT)
	label_at("فصل دوم  |  پلانگتون", Rect2(100, 114, 350, 36), 19, ACCENT)
	for i in range(6):
		var ep: Dictionary = Catalog.EPISODES[i]
		var col_x := 490 if i < 3 else 100
		var row := i % 3
		var done := " ✓" if progress.is_finished(ep["id"]) else ""
		var b := button_at(str(row+1) + "  ·  " + str(ep["title"]) + done, Rect2(col_x, 160+row*58, 350, 48), func(): show_intro(ep))
		if i >= 3 and not (progress.chapter_one_done() and preview_unlock):
			b.disabled = true
	if not progress.chapter_one_done():
		label_at("پس از پایان فصل اول باز می‌شود", Rect2(100, 345, 350, 38), 15, MUTED)
	elif not preview_unlock:
		label_at("بازکردن با تبلیغ در نسخه نهایی", Rect2(100, 342, 350, 32), 15, MUTED)
		if OS.is_debug_build():
			button_at("پیش‌نمایش آزمایشی فصل دوم", Rect2(100, 380, 350, 42), func(): preview_unlock = true; show_chapters())

func show_intro(ep: Dictionary) -> void:
	current = ep
	opening_cutscene_pending = str(ep["id"]) in ["boat", "jelly", "kitchen", "escape1"]
	menu_background()
	clear_ui("intro")
	panel_at(Rect2(190, 85, 580, 365))
	label_at(str(ep["title"]), Rect2(225, 105, 510, 52), 27, ACCENT, HORIZONTAL_ALIGNMENT_CENTER)
	var desc := label_at("", Rect2(235, 169, 490, 95), 20, INK, HORIZONTAL_ALIGNMENT_CENTER)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.size = Vector2(490, 95)
	desc.text = str(ep["intro"])
	button_at("شروع قسمت", Rect2(365, 288, 230, 52), start_episode, true)
	button_at("بازگشت", Rect2(405, 355, 150, 43), show_chapters)

func start_episode() -> void:
	if opening_cutscene_pending:
		opening_cutscene_pending = false
		if str(current["id"]) == "boat":
			show_boat_opening()
		elif str(current["id"]) == "jelly":
			show_jelly_opening()
		elif str(current["id"]) == "kitchen":
			show_service_opening()
		elif str(current["id"]) == "escape1":
			show_formula_opening()
		return
	begin_episode()

func begin_episode() -> void:
	clear_ui("game")
	backdrop.visible = false
	revived = false
	revives_left = MAX_REVIVES
	frame_sample_time = 0
	frame_sample_count = 0
	world.low_quality = int(progress.settings["quality"]) == 0 or performance_reduced
	world.start(str(current["mode"]), str(current["id"]))
	show_game_hud()

func show_cutscene(frames: Array[Dictionary], on_done: Callable) -> void:
	clear_ui("cutscene")
	var scene := Cutscene.instantiate()
	ui.add_child(scene)
	scene.finished.connect(on_done)
	scene.configure(frames)

func show_boat_opening() -> void:
	show_cutscene([
		{"texture":BOAT_INTRO_CLASS, "text":"خانم پاف: خب، امروز وقت آزمون رانندگیه. خب باب‌اسفنجی، از تو شروع می‌شه."},
		{"texture":BOAT_INTRO_NERVOUS, "text":"باب‌اسفنجی: وایییی، خانم پاف! من خیلی استرس دارم.\nخانم پاف: نگران نباش."},
		{"texture":BOAT_INTRO_DRIVING, "text":"خانم پاف: خب باب‌اسفنجی، توی آزمون باید از مانع‌های لنگر، صدف و ... جاخالی بدی؛ اگه بهشون بخوری، مردودی."}
	], begin_episode)

func show_jelly_opening() -> void:
	show_cutscene([
		{"texture":JELLY_INTRO_HOME, "text":"باب‌اسفنجی: آهههه، خسته شدم. باید یه کاری کنم... آها! می‌رم پیش پاتریک."},
		{"texture":JELLY_INTRO_PATRICK, "text":"پاتریک: باب‌اسفنجی، بیا بریم سرزمین عروس‌های دریایی!\nباب‌اسفنجی: باشه، بریم!"},
		{"texture":JELLY_INTRO_RACE, "text":"باب‌اسفنجی: بیا یه مسابقه بذاریم؛ هرکی عروس دریایی بیشتری بگیره، برنده‌ست!\nپاتریک: باشه، بریم!"}
	], begin_episode)

func show_service_opening() -> void:
	show_cutscene([
		{"texture":SERVICE_INTRO_KRABS, "text":"آقای خرچنگ: بابببب اسسسسففنججیییییی!\nباب‌اسفنجی: بعلههه!"},
		{"texture":SERVICE_INTRO_CLEAN, "text":"آقای خرچنگ: الان یک بازرس می‌خواد بیاد. اختاپوس رفته و نمی‌تونه همبرگرها رو به مشتری‌ها بده؛ تو هم اینجا رو تمیز کن و هم همبرگرها رو به مشتری‌ها بده.\nباب‌اسفنجی: رستوران رو تمیز کردم، پس می‌رم غذاها رو به مشتری‌ها بدم!"}
	], begin_episode)

func show_formula_opening() -> void:
	show_cutscene([
		{"texture":FORMULA_INTRO_KAREN, "text":"پلانکتون: کارن، این دفعه یه نقشهٔ خوب دارم برای سرقت فرمول!\nکارن: هه، مثل همیشه گند می‌زنی."},
		{"texture":FORMULA_INTRO_LAUNCH, "text":"پلانکتون: خب، شروع کنیم!"},
		{"texture":FORMULA_INTRO_BREAKIN, "text":"پلانکتون: آه، اومدم تو!"},
		{"texture":FORMULA_SUCCESS, "text":"پلانکتون: بالاخره فرمول رو به‌دست آوردم!\nآقای خرچنگ: واستااا، پلانکتوننن!"}
	], begin_episode)

func show_game_hud() -> void:
	panel_at(Rect2(0, 0, 960, 52), Color("#143748"))
	button_at("توقف", Rect2(18, 7, 86, 38), pause_game)
	count_label = label_at("", Rect2(110, 6, 200, 40), 17, ACCENT, HORIZONTAL_ALIGNMENT_CENTER)
	count_label.text_direction = Control.TEXT_DIRECTION_LTR
	if current["mode"] == "boat":
		speed_label = label_at("", Rect2(235, 6, 135, 40), 16, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	if current["mode"] in ["jelly", "service"]:
		speed_label = label_at("", Rect2(310, 6, 140, 40), 16, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	label_at(str(current["title"]), Rect2(460 if current["mode"] in ["jelly", "service"] else 380, 6, 470 if current["mode"] in ["jelly", "service"] else 550, 40), 21)
	on_progress(0, 100 if current["mode"] in ["chase", "boat", "jelly", "service", "formula", "prison", "sandy"] else world.goals.size()+1)
	var hint := "به نشان‌های مسیر برس و سپس وارد دایره خروج شو."
	if current["mode"] == "jelly": hint = "انگشتت را به چپ یا راست بکش، ۹ عروس را جمع کن و از نیش دوری کن."
	if current["mode"] == "service": hint = "با سوایپ به مشتری‌ها برس و از بشکه و سس دوری کن."
	if current["mode"] == "formula": hint = "فرمول را نگه دار. انگشتت را به چپ یا راست بکش و جاخالی بده."
	if current["mode"] == "prison": hint = "چند لحظه صبر کن. بعد از باز شدن در، به چپ و راست سوایپ کن."
	if current["mode"] == "sandy": hint = "سندی: این دستگاه تازه را امروز امتحان می‌کنم، پلانکتون!"
	if current["mode"] == "kitchen": hint = "به ایستگاه‌ها به ترتیب برس و کمی صبر کن."
	if current["mode"] == "boat": hint = "مسیر خودکار است. برای جاخالی به چپ و راست سوایپ کن."
	if current["mode"] == "chase": hint = "انگشتت را به چپ و راست بکش تا مسیر عوض شود. برای پرش به بالا و برای سر خوردن به پایین بکش."
	var subtitle_rect := Rect2(115, 56, 730, 44) if current["mode"] in ["formula", "prison", "sandy"] else (Rect2(115, 58, 730, 92) if current["mode"] == "service" else (Rect2(160, 60, 640, 52) if current["mode"] in ["chase", "boat", "jelly"] else Rect2(110, 478, 740, 52)))
	subtitle = label_at(hint, subtitle_rect, 23 if progress.settings["large_text"] else 18, INK, HORIZONTAL_ALIGNMENT_CENTER)
	if current["mode"] in ["service", "formula", "prison", "sandy"]:
		subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		subtitle.size = subtitle_rect.size
	subtitle.add_theme_stylebox_override("normal", style(Color(0.04, 0.16, 0.22, 0.92), 10))
	if progress.settings["buttons"]:
		add_controls()
	revival_label = label_at("", Rect2(385, 180, 190, 130), 68, INK, HORIZONTAL_ALIGNMENT_CENTER)
	revival_label.add_theme_stylebox_override("normal", style(Color(0.04, 0.16, 0.22, 0.94), 20))
	revival_label.visible = false

func _process(_delta: float) -> void:
	if page != "game": return
	if is_instance_valid(revival_label):
		revival_label.visible = world.revive_countdown > 0
		if revival_label.visible:
			revival_label.text = str(ceili(world.revive_countdown))
	# Reduce decoration automatically when the device cannot sustain normal quality.
	if not world.low_quality and _delta > 0 and _delta < 0.5:
		frame_sample_time += _delta
		frame_sample_count += 1
		if frame_sample_time >= 2.0:
			if frame_sample_count / frame_sample_time < 44.0:
				performance_reduced = true
				world.low_quality = true
				world.boat_runner.low_quality = true
				world.jelly_runner.low_quality = true
				world.service_runner.low_quality = true
				world.formula_runner.low_quality = true
				world.prison_runner.low_quality = true
				world.sandy_runner.low_quality = true
				Engine.max_fps = 30
			frame_sample_time = 0
			frame_sample_count = 0
	if current.get("mode", "") == "sandy":
		if is_instance_valid(subtitle):
			var caption: String = world.sandy_runner.caption
			if subtitle.text != caption: subtitle.text = caption
			subtitle.visible = not caption.is_empty()
		return
	if current.get("mode", "") == "prison":
		if is_instance_valid(subtitle):
			var caption: String = world.prison_runner.caption
			if subtitle.text != caption: subtitle.text = caption
			subtitle.visible = not caption.is_empty()
		return
	if current.get("mode", "") == "formula":
		if is_instance_valid(subtitle):
			var caption: String = world.formula_runner.caption
			if not caption.is_empty():
				if subtitle.text != caption: subtitle.text = caption
				subtitle.visible = true
			elif world.elapsed > 6:
				subtitle.visible = false
		return
	if current.get("mode", "") == "service":
		var service = world.service_runner
		var seconds := int(service.elapsed)
		var timer := "زمان %d:%02d" % [floori(seconds/60.0), seconds%60]
		if is_instance_valid(speed_label) and speed_label.text != timer: speed_label.text = timer
		if is_instance_valid(subtitle):
			if service.speech_left > 0:
				if subtitle.text != service.speech: subtitle.text = service.speech
				subtitle.visible = true
			elif world.elapsed > 6:
				subtitle.visible = false
		return
	if current.get("mode", "") == "jelly":
		var seconds := int(world.jelly_runner.elapsed)
		var timer := "زمان %d:%02d" % [floori(seconds/60.0), seconds%60]
		if is_instance_valid(speed_label) and speed_label.text != timer: speed_label.text = timer
		if is_instance_valid(subtitle) and world.elapsed > 6: subtitle.visible = false
		return
	if current.get("mode", "") != "boat":
		return
	if is_instance_valid(speed_label):
		var speed_text := "سرعت " + str(int(world.boat_runner.speed))
		if speed_label.text != speed_text:
			speed_label.text = speed_text
	if is_instance_valid(subtitle) and world.elapsed > 6:
		subtitle.visible = false

func add_controls() -> void:
	var names := ["left", "right", "up", "down"]
	var glyphs := ["←", "→", "↑", "↓"]
	for i in range(4):
		if current["mode"] in ["boat", "jelly", "service", "formula", "prison", "sandy"] and i >= 2: continue
		var dir: String = names[i]
		var b := button_at(glyphs[i], Rect2(18+i*52, 405, 46, 46), func(): pass)
		if current["mode"] in ["chase", "boat", "jelly", "service", "formula", "prison", "sandy"]:
			b.pressed.connect(func(): world.action(dir))
		else:
			b.button_down.connect(func(): set_axis(dir, true))
			b.button_up.connect(func(): set_axis(dir, false))

func set_axis(dir: String, down: bool) -> void:
	axes[dir] = down
	world.virtual_axis = Vector2(int(axes.get("right", false))-int(axes.get("left", false)), int(axes.get("down", false))-int(axes.get("up", false)))

func on_progress(n: int, total: int) -> void:
	if is_instance_valid(count_label):
		var txt := str(n) + " / " + str(total)
		if current.get("mode", "") == "jelly":
			txt = "%d/9  |  %d%%" % [world.jelly_runner.count_collected(), n]
		elif current.get("mode", "") == "service":
			txt = "%d/10  |  %d%%" % [world.service_runner.served_count(), n]
		if count_label.text != txt: count_label.text = txt

func pause_game() -> void:
	world.active = false
	clear_ui("pause")
	panel_at(Rect2(280, 110, 400, 310))
	label_at("بازی متوقف شد", Rect2(300, 127, 360, 48), 25, INK, HORIZONTAL_ALIGNMENT_CENTER)
	button_at("ادامه", Rect2(350, 190, 260, 48), resume_game, true)
	button_at("شروع دوباره قسمت", Rect2(350, 247, 260, 48), start_episode)
	button_at("خروج به منو", Rect2(350, 304, 260, 48), show_home)

func resume_game() -> void:
	var saved_mode := world.mode
	clear_ui("game")
	world.active = true
	show_game_hud()
	if saved_mode == "boat":
		on_progress(int(world.boat_runner.distance / world.boat_runner.COURSE * 100), 100)
	elif saved_mode == "jelly":
		on_progress(mini(99, int(world.jelly_runner.elapsed / world.jelly_runner.DURATION * 100)), 100)
	elif saved_mode == "service":
		on_progress(mini(99, int(world.service_runner.elapsed / world.service_runner.DURATION * 100)), 100)
	elif saved_mode == "formula":
		on_progress(mini(99, int(world.formula_runner.elapsed / world.formula_runner.DURATION * 100)), 100)
	elif saved_mode == "prison":
		on_progress(mini(99, int(world.prison_runner.elapsed / world.prison_runner.DURATION * 100)), 100)
	elif saved_mode == "sandy":
		on_progress(mini(99, int(world.sandy_runner.elapsed / world.sandy_runner.DURATION * 100)), 100)
	else:
		on_progress(int(world.distance / world.finish_distance * 100) if saved_mode == "chase" else (world.collected.size() if saved_mode == "jelly" else world.goal_index), 100 if saved_mode == "chase" else world.goals.size()+1)

func on_finished() -> void:
	progress.finish_episode(str(current["id"]))
	audio.play_effect("good")
	var episode_id := str(current.get("id", ""))
	if episode_id == "boat":
		show_cutscene([{"texture":BOAT_SUCCESS, "text":"خانم پاف: آه باب‌اسفنجی، تو بالاخره قبول شدیییی!", "ending":true}], show_result)
		return
	if episode_id == "jelly":
		show_cutscene([{"texture":JELLY_SUCCESS, "text":"باب‌اسفنجی: اووو، پاتریک! چطوری اون کارو کردی؟ به منم یاد بده!\nپاتریک: باشه.", "ending":true}], show_result)
		return
	if episode_id == "kitchen":
		show_cutscene([{"texture":SERVICE_SUCCESS, "text":"بازرس: از همه‌چی راضی بودم.\nباب‌اسفنجی: هورااااا!", "ending":true}], show_result)
		return
	show_result()

func on_service_pre_last_customer() -> void:
	if str(current.get("id", "")) != "kitchen": return
	show_cutscene([
		{"texture":SERVICE_INSPECTOR, "text":"آقای خرچنگ: باب‌اسفنجی اومد، زود باش!\nباب‌اسفنجی: باشه."}
	], resume_service_after_inspector)

func resume_service_after_inspector() -> void:
	world.service_runner.resume_after_cutscene()

func show_result() -> void:
	clear_ui("result")
	panel_at(Rect2(240, 110, 480, 320))
	label_at("قسمت کامل شد", Rect2(260, 130, 440, 50), 27, ACCENT, HORIZONTAL_ALIGNMENT_CENTER)
	label_at("پیشرفت ذخیره شد.", Rect2(260, 180, 440, 40), 18, INK, HORIZONTAL_ALIGNMENT_CENTER)
	button_at("انتخاب قسمت", Rect2(335, 236, 290, 49), show_chapters, true)
	button_at("تکرار قسمت", Rect2(335, 295, 290, 49), start_episode)
	button_at("منوی اصلی", Rect2(335, 354, 290, 45), show_home)

func on_failed() -> void:
	clear_ui("failed")
	panel_at(Rect2(245, 105, 470, 330))
	label_at("تلاش دوباره", Rect2(260, 118, 440, 44), 26, INK, HORIZONTAL_ALIGNMENT_CENTER)
	label_at("قسمت را از ابتدا شروع کن، یا با تبلیغ زنده شو.", Rect2(260, 162, 440, 34), 16, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	button_at("شروع دوباره", Rect2(335, 202, 290, 48), start_episode, true)
	if revives_left > 0:
		button_at("احیای دوباره با تبلیغ", Rect2(335, 260, 290, 48), preview_revive)
		label_at("%d بار احیا باقی مانده" % revives_left, Rect2(260, 312, 440, 30), 15, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	else:
		label_at("تعداد احیا این قسمت تمام شد.", Rect2(260, 272, 440, 34), 15, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	button_at("منوی اصلی", Rect2(335, 354, 290, 44), show_home)

func preview_revive() -> void:
	# Replace this entry point with a rewarded-ad callback later.
	if revives_left <= 0: return
	revives_left -= 1
	revived = revives_left < MAX_REVIVES
	if world.mode == "boat":
		world.boat_runner.revive()
	elif world.mode == "jelly":
		world.jelly_runner.revive()
	elif world.mode == "service":
		world.service_runner.revive()
	elif world.mode == "formula":
		world.formula_runner.revive()
	elif world.mode == "prison":
		world.prison_runner.revive()
	elif world.mode == "sandy":
		world.sandy_runner.revive()
	elif world.mode == "chase":
		world.distance = maxf(0, world.distance - 100)
		world.jump = 0
		world.slide = 0
	else:
		world.hits = 0
		world.hit_cooldown = 1.1
	world.begin_revival()
	resume_game()

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if page == "game": pause_game()
		elif page == "pause": resume_game()
		elif page != "home": show_home()

func show_settings() -> void:
	menu_background()
	clear_ui("settings")
	panel_at(Rect2(165, 28, 630, 484))
	label_at("تنظیمات", Rect2(350, 42, 410, 42), 25)
	button_at("بازگشت", Rect2(190, 44, 115, 38), show_home)
	label_at("کیفیت گرافیک", Rect2(460, 103, 290, 34), 18)
	button_at("کم", Rect2(220, 105, 100, 36), func(): set_quality(0), int(progress.settings["quality"]) == 0)
	button_at("عادی", Rect2(330, 105, 105, 36), func(): set_quality(1), int(progress.settings["quality"]) == 1)
	slider_setting("موسیقی", "music", 155)
	slider_setting("افکت صدا", "effects", 210)
	toggle_setting("نمایش دکمه‌های کنترل", "buttons", 269)
	toggle_setting("زیرنویس بزرگ", "large_text", 324)
	toggle_setting("کاهش حرکت‌های اضافی", "reduced_motion", 379)

func set_quality(value: int) -> void:
	progress.settings["quality"] = value
	performance_reduced = false
	audio.configure(progress.settings)
	progress.save_data()
	show_settings()

func slider_setting(txt: String, key: String, y: int) -> void:
	label_at(txt, Rect2(510, y, 240, 35), 17)
	var slider := HSlider.new()
	slider.position = Vector2(220, y+5)
	slider.size = Vector2(275, 30)
	slider.min_value = 0
	slider.max_value = 1
	slider.step = 0.05
	slider.value = float(progress.settings[key])
	slider.value_changed.connect(func(v: float): progress.settings[key] = v; audio.configure(progress.settings); progress.save_data())
	ui.add_child(slider)

func toggle_setting(txt: String, key: String, y: int) -> void:
	label_at(txt, Rect2(395, y, 355, 40), 17)
	button_at("روشن" if progress.settings[key] else "خاموش", Rect2(220, y, 130, 38), func(): progress.settings[key] = not progress.settings[key]; progress.save_data(); show_settings(), bool(progress.settings[key]))

func show_tutorial() -> void:
	menu_background()
	clear_ui("tutorial")
	panel_at(Rect2(155, 40, 650, 460))
	label_at("آموزش کوتاه", Rect2(345, 55, 420, 45), 26, ACCENT)
	button_at("بازگشت", Rect2(180, 58, 115, 38), show_home)
	var tips := [
		"قایق و شخصیت خودکار جلو می‌روند.",
		"با سوایپ چپ و راست، مسیر را عوض کن.",
		"از بشکه، لنگر و پلیس دوری کن.",
		"در دشت ۹ عروس و در رستوران ۱۰ سفارش جمع کن.",
		"دکمه‌های اختیاری را از تنظیمات روشن کن.",
		"پس از شکست، قسمت از ابتدا شروع می‌شود."
	]
	for i in range(tips.size()):
		label_at(str(i+1) + "  ·  " + tips[i], Rect2(185, 115+i*62, 585, 52), 18)
