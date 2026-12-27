extends Node3D

const Rules = preload("res://scripts/rules.gd")
const ACCENT := Color(0.678, 0.255, 0.871)
const GOOD := Color(0.62, 1.0, 0.7)
const BAD := Color(1.0, 0.42, 0.42)
const DIM := Color(0.36, 0.32, 0.46)

var rules = Rules.new()
var gaze := 0.2
var tilt := 0.0
# Screen shake strength. Decays to zero in _process.
var shudder := 0.0
var leaving := false
var notice_tween: Tween
var caster_rest: Transform3D

@onready var walker: CharacterBody3D = $Walker
@onready var gaze_pivot: Node3D = $Walker/GazePivot
@onready var eye: Camera3D = $Walker/GazePivot/GazeEye
@onready var caster: Node3D = $Walker/GazePivot/GazeEye/Caster
@onready var tip: Node3D = $Walker/GazePivot/GazeEye/Caster/Tip
@onready var shot_mark: Node3D = $ShotMark
@onready var readout: Label = $Overlay/Hud/StatusBox/Lines/Readout
@onready var notice: Label = $Overlay/Hud/Notice
@onready var aim: Label = $Overlay/Aim

func _ready() -> void:
	if not OS.has_feature("web"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	caster_rest = caster.transform
	_build_pips($Overlay/Hud/StatusBox/Lines/MarkPips, 4)
	_build_pips($Overlay/Hud/AmmoBox/Rows/RoundPips, 6)
	_refresh()
	var banner: Label = $Overlay/Hud/Banner
	create_tween().tween_property(banner, "modulate:a", 0.0, 0.8).set_delay(2.5)

func _notification(what: int) -> void:
	# BootGuard pauses the tree. Show the veil while paused.
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_UNPAUSED:
		var veil := get_node_or_null("Overlay/Veil") as CanvasItem
		if veil != null:
			veil.visible = what == NOTIFICATION_PAUSED

func _input(event: InputEvent) -> void:
	# Browsers accept pointer lock only during a user gesture.
	if OS.has_feature("web") and not get_tree().paused and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		walker.rotate_y(-event.relative.x * gaze * 0.01)
		tilt = clampf(tilt - event.relative.y * gaze * 0.01, deg_to_rad(-80.0), deg_to_rad(80.0))
		gaze_pivot.rotation.x = tilt

func _process(delta: float) -> void:
	shudder = move_toward(shudder, 0.0, delta * 2.5)
	eye.h_offset = randf_range(-1.0, 1.0) * shudder * 0.05
	eye.v_offset = randf_range(-1.0, 1.0) * shudder * 0.05

func _physics_process(_delta: float) -> void:
	var wish := Vector2(
		Input.get_action_strength("stride_east") - Input.get_action_strength("stride_west"),
		Input.get_action_strength("stride_south") - Input.get_action_strength("stride_north")
	)
	var facing := walker.global_transform.basis
	var planar := facing * Vector3(wish.x, 0, wish.y) * 4.0
	walker.velocity.x = planar.x
	walker.velocity.z = planar.z
	if not walker.is_on_floor():
		walker.velocity.y -= 12.0 * _delta
	walker.move_and_slide()
	if leaving:
		return
	if Input.is_action_just_pressed("primary"):
		_pull_trigger()
	if Input.is_action_just_pressed("leap"):
		if walker.is_on_floor():
			walker.velocity.y = 4.5
			$Sounds/Hop.play()
		var refill_outcome := rules.refill_when_empty()
		if refill_outcome == "refilled":
			_show_mark()
			_spin_caster()
			$Sounds/Refill.play()
			_note("Refilled  6 / 6", GOOD)
		else:
			$Sounds/Dud.play()
			_note("Reload rejected: rounds left", BAD)

func _pull_trigger() -> void:
	var offset := shot_mark.global_position - eye.global_position
	var distance := offset.length()
	var facing_dot := 0.0
	if distance > 0.001:
		facing_dot = (-eye.global_transform.basis.z).dot(offset / distance)
	var outcome := rules.fire(rules.aim_hits(facing_dot, distance))
	if outcome == "empty":
		$Sounds/Dud.play()
		_dip_caster()
		_note("Empty! Leap to reload", BAD)
		return
	$Sounds/Cast.play()
	_recoil()
	if outcome == "hit":
		_cast_bolt(shot_mark.global_position + offset.normalized() * -0.1, true)
		_show_mark()
		_note("Hit!", GOOD)
	else:
		_cast_bolt(_aim_point(), false)
		_note("Miss", Color(0.85, 0.82, 0.95))
	if rules.may_second():
		_clear_and_go()

func _show_mark() -> void:
	var left := float(rules.mark_points) / 4.0
	shot_mark.scale = Vector3.ONE * maxf(left, 0.15)
	shot_mark.visible = rules.mark_points > 0

# Redraws the HUD and pops a notice line for the last outcome.
func _note(line: String, tint: Color) -> void:
	_refresh()
	notice.text = line
	notice.modulate = tint
	notice.scale = Vector2.ONE * 1.15
	notice.pivot_offset = notice.size * 0.5
	if notice_tween != null:
		notice_tween.kill()
	notice_tween = create_tween()
	notice_tween.tween_property(notice, "scale", Vector2.ONE, 0.12)
	notice_tween.tween_interval(0.9)
	notice_tween.tween_property(notice, "modulate:a", 0.0, 0.4)

func _refresh() -> void:
	readout.text = "Mark %d/4  Rounds %d/6" % [rules.mark_points, rules.rounds]
	var count: Label = $Overlay/Hud/AmmoBox/Rows/Count
	count.text = "%d / 6" % rules.rounds
	count.modulate = BAD if rules.rounds == 0 else Color.WHITE
	_paint_pips($Overlay/Hud/StatusBox/Lines/MarkPips, rules.mark_points, BAD)
	_paint_pips($Overlay/Hud/AmmoBox/Rows/RoundPips, rules.rounds, ACCENT.lightened(0.2))

func _build_pips(row: HBoxContainer, total: int) -> void:
	for i in total:
		var pip := ColorRect.new()
		pip.custom_minimum_size = Vector2(22, 22)
		row.add_child(pip)

func _paint_pips(row: HBoxContainer, lit: int, tint: Color) -> void:
	for i in row.get_child_count():
		(row.get_child(i) as ColorRect).color = tint if i < lit else DIM

# Where a miss lands: the first wall, prop, or floor along the view.
func _aim_point() -> Vector3:
	var from := eye.global_position
	var to := from - eye.global_transform.basis.z * 30.0
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [walker.get_rid()]
	var found := get_world_3d().direct_space_state.intersect_ray(query)
	return to if found.is_empty() else found["position"]

# A glowing bolt flies from the wand tip, then sparks where it lands.
func _cast_bolt(land: Vector3, struck: bool) -> void:
	var glow: MeshInstance3D = tip.get_node("FlareGlow")
	var bolt := glow.duplicate() as MeshInstance3D
	bolt.visible = true
	add_child(bolt)
	bolt.global_position = tip.global_position
	var tween := create_tween()
	tween.tween_property(bolt, "global_position", land, 0.08)
	tween.tween_callback(_spark_at.bind(land, struck))
	tween.tween_callback(bolt.queue_free)
	_flare()

func _flare() -> void:
	var light: OmniLight3D = tip.get_node("Flare")
	var glow: MeshInstance3D = tip.get_node("FlareGlow")
	light.light_energy = 4.0
	glow.visible = true
	glow.scale = Vector3.ONE * 1.4
	var tween := create_tween().set_parallel()
	tween.tween_property(light, "light_energy", 0.0, 0.12)
	tween.tween_property(glow, "scale", Vector3.ONE * 0.2, 0.1)
	tween.chain().tween_callback(glow.hide)

func _spark_at(spot: Vector3, struck: bool) -> void:
	var bit := BoxMesh.new()
	bit.size = Vector3.ONE * (0.09 if struck else 0.06)
	var shine := StandardMaterial3D.new()
	shine.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shine.albedo_color = Color(1.0, 0.85, 0.4) if struck else Color(0.85, 0.6, 1.0)
	bit.material = shine
	# A handful of small cubes fly out, fall a little, and shrink away.
	for i in (14 if struck else 6):
		var chip := MeshInstance3D.new()
		chip.mesh = bit
		chip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(chip)
		chip.global_position = spot
		var fling := Vector3(randf_range(-1, 1), randf_range(-0.2, 1.2), randf_range(-1, 1)).normalized()
		fling *= randf_range(0.5, 1.2) if struck else randf_range(0.2, 0.5)
		var tween := chip.create_tween().set_parallel()
		tween.tween_property(chip, "global_position", spot + fling + Vector3.DOWN * 0.3, 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(chip, "scale", Vector3.ONE * 0.05, 0.4).set_ease(Tween.EASE_IN)
		tween.chain().tween_callback(chip.queue_free)
	if struck:
		$Sounds/Strike.play()
		shudder = maxf(shudder, 0.6)
		_punch_mark()
		_pulse_aim()

func _punch_mark() -> void:
	var body: Node3D = shot_mark.get_node("MarkBody")
	body.scale = Vector3.ONE * 1.3
	body.rotation.z = randf_range(-0.4, 0.4)
	var tween := create_tween().set_parallel()
	tween.tween_property(body, "scale", Vector3.ONE, 0.18).set_trans(Tween.TRANS_BACK)
	tween.tween_property(body, "rotation:z", 0.0, 0.25)

func _pulse_aim() -> void:
	aim.modulate = GOOD
	aim.scale = Vector2.ONE * 1.6
	var tween := create_tween().set_parallel()
	tween.tween_property(aim, "scale", Vector2.ONE, 0.15)
	tween.tween_property(aim, "modulate", Color.WHITE, 0.25)

func _recoil() -> void:
	shudder = maxf(shudder, 0.25)
	caster.transform = caster_rest.translated_local(Vector3(0, -0.04, 0.0)).rotated_local(Vector3.RIGHT, -0.3)
	create_tween().tween_property(caster, "transform", caster_rest, 0.16).set_trans(Tween.TRANS_QUAD)

func _dip_caster() -> void:
	caster.transform = caster_rest.translated(Vector3(0, -0.05, 0))
	create_tween().tween_property(caster, "transform", caster_rest, 0.2)

func _spin_caster() -> void:
	var tween := create_tween()
	tween.tween_property(caster, "transform", caster_rest.translated(Vector3(0, -0.2, 0.05)), 0.12)
	tween.tween_property(caster, "transform", caster_rest, 0.2).set_trans(Tween.TRANS_BACK)

# Four hits clear the mark. Celebrate briefly, then open the second mark.
func _clear_and_go() -> void:
	leaving = true
	$Sounds/Cleared.play()
	_spark_at(shot_mark.global_position, true)
	notice.text = "Mark cleared!"
	await get_tree().create_timer(0.45, false).timeout
	_go("res://scenes/second_mark.tscn")

func _go(next_path: String) -> void:
	get_tree().change_scene_to_file(next_path)
