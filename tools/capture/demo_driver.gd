extends Node

# Scripted demo for the preview video and a quick smoke check.
# Run it with: blazium --path . res://tools/capture/capture.tscn
# It plays the real opener, feeds input over time, prints what the rules
# report, and quits. Opening it in the editor does nothing on its own.

const OPENER := "res://scenes/opener.tscn"
const DRIVER_DEVICE := 77

var opener: Node
var caption: Label
var faults := 0

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Unbind real keys, buttons, and pads so a stray click cannot change the
	# scripted run. The driver presses actions by name, which still works.
	for action in InputMap.get_actions():
		InputMap.action_erase_events(action)
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	caption = Label.new()
	# DEMO_NO_CAPTIONS=1 hides captions for a clean header frame.
	caption.visible = OS.get_environment("DEMO_NO_CAPTIONS") == ""
	caption.add_theme_font_override("font", load("res://assets/font_m5x7/m5x7.ttf"))
	caption.add_theme_font_size_override("font_size", 40)
	caption.add_theme_color_override("font_outline_color", Color(0.137, 0.11, 0.216))
	caption.add_theme_constant_override("outline_size", 8)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	caption.offset_left = -600.0
	caption.offset_right = 600.0
	caption.offset_top = -80.0
	caption.offset_bottom = -30.0
	layer.add_child(caption)
	# The opener becomes the current scene so its own scene change works and
	# this driver, a sibling under /root, keeps going after it.
	opener = load(OPENER).instantiate()
	get_tree().root.add_child.call_deferred(opener)
	_play.call_deferred()

func _play() -> void:
	await get_tree().process_frame
	get_tree().current_scene = opener
	await _wait(0.8)

	_say("WASD strides")
	await _hold("stride_east", 0.5)
	await _hold("stride_west", 0.5)
	await _hold("stride_north", 0.6)

	_say("Mouse looks. Pitch stops at 80 degrees")
	await _turn(Vector2(120, 0), 10)
	await _turn(Vector2(-120, 0), 10)
	await _turn(Vector2(0, -900), 8)
	var pivot: Node3D = opener.get_node("Walker/GazePivot")
	_check(is_equal_approx(opener.tilt, deg_to_rad(80.0)), "pitch clamps at 80")
	_check(absf(pivot.rotation.y) < 0.01 and absf(pivot.rotation.z) < 0.01, "pitch does not flip")
	await _turn(Vector2(0, opener.tilt / (opener.gaze * 0.01)), 8)
	_check(absf(opener.tilt) < 0.01, "pitch back level")

	_say("Primary fires at the red mark: hit")
	await _tap("primary")
	_check(opener.rules.rounds == 5 and opener.rules.mark_points == 3, "first shot hits")
	await _wait(0.6)

	_say("Leap with rounds left: reload rejected (and a jump)")
	await _tap("leap")
	_check(opener.rules.rounds == 5, "reload rejected while rounds remain")
	await _wait(0.9)

	_say("Look away and spend the magazine: misses")
	await _turn(Vector2(600, 0), 10)
	for i in 5:
		await _tap("primary")
		await _wait(0.2)
	_check(opener.rules.rounds == 0 and opener.rules.mark_points == 3, "five misses")
	_say("Primary at zero rounds: empty")
	await _tap("primary")
	_check(opener.rules.rounds == 0, "empty shot spends nothing")
	await _wait(0.7)

	_say("Esc pauses and frees the mouse")
	await _tap("halt")
	_check(get_tree().paused and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, "paused")
	await _wait(0.6)
	await _tap("halt")
	_check(not get_tree().paused and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED, "resumed")

	_say("Leap at zero rounds: refilled")
	await _turn(Vector2(-600, 0), 10)
	await _tap("leap")
	_check(opener.rules.rounds == 6, "refilled at zero")
	await _wait(0.9)

	_say("Three more hits clear the mark")
	for i in 3:
		await _tap("primary")
		await _wait(0.4)
	await _wait(0.3)
	var now := get_tree().current_scene
	_check(now != null and now.scene_file_path == "res://scenes/second_mark.tscn", "second mark opened")
	_say("Follow-on scene: scenes/second_mark.tscn")
	await _wait(2.0)
	print("demo_driver done: faults=%d" % faults)
	get_tree().quit(faults)

# Real mouse motion would bend the scripted view, so only the driver's own
# motion events (tagged with DRIVER_DEVICE) reach the opener.
func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and event.device != DRIVER_DEVICE:
		get_viewport().set_input_as_handled()

func _say(text: String) -> void:
	caption.text = text
	print("demo: ", text)

func _check(ok: bool, what: String) -> void:
	if not ok:
		faults += 1
	var line := "check %s: %s" % ["ok" if ok else "FAIL", what]
	if is_instance_valid(opener) and "rules" in opener:
		line += " (rounds=%d mark=%d)" % [opener.rules.rounds, opener.rules.mark_points]
	print(line)

func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true).timeout

func _hold(action: String, seconds: float) -> void:
	Input.action_press(action)
	await _wait(seconds)
	Input.action_release(action)

func _tap(action: String) -> void:
	if action == "halt":
		# BootGuard listens for the input event, not the polled action state.
		for down in [true, false]:
			var press := InputEventAction.new()
			press.action = action
			press.pressed = down
			Input.parse_input_event(press)
			await get_tree().process_frame
		return
	await get_tree().physics_frame
	Input.action_press(action)
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release(action)
	await get_tree().process_frame

func _turn(total: Vector2, frames: int) -> void:
	for i in frames:
		var motion := InputEventMouseMotion.new()
		motion.relative = total / frames
		motion.device = DRIVER_DEVICE
		Input.parse_input_event(motion)
		await get_tree().process_frame
