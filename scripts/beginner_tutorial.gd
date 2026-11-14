extends RefCounted
## A separate practice run using real blade, speed and projectile rules.

enum Lesson { LIGHT, HELD, REFLECT, BOOST, DRAIN, DRILL, COMPLETE }
enum Drill { REFLECT, BOOST, HELD }

const LESSON_COUNT := 6
const TARGET_RETRY_SECONDS := 0.68
const SHOT_CHARGE_SECONDS := 0.95
const BREATH_OBSERVE_SECONDS := 0.72
const REFLECT_OBSERVE_SECONDS := 0.64

var active := false
var completed := false
var _game
var _lesson := Lesson.LIGHT
var _drill := Drill.REFLECT
var _target: Node3D
var _shot: Node3D
var _light_press := -1
var _light_contact := false
var _light_released := false
var _held_hits := 0
var _last_held_swing := -1
var _reflected_total := 0
var _reflected_age := 0.0
var _reflect_baseline := 0
var _charge_age := 0.0
var _retry_age := 0.0
var _boost_age := 0.0
var _breath_age := 0.0
var _shot_fired := false
var _warning_seen := false


func begin(game: Node) -> void:
	stop()
	_game = game
	active = true
	_game.training = false
	_game.practice = false
	if _game.campaign != null:
		_game.campaign.suspend()
	if _game.series_scenery != null:
		_game.series_scenery.force_series(1)
	_game.start_game()
	_game.message_timer = 0.0
	_begin_lesson(Lesson.LIGHT)


func stop() -> void:
	_clear_target()
	_shot = null
	active = false
	completed = false
	_game = null


func observe_light_press(serial: int) -> void:
	if _lesson != Lesson.LIGHT or _breath_age < BREATH_OBSERVE_SECONDS:
		return
	_light_press = serial
	_light_contact = false
	_light_released = bool(_game.touch_mode)


func observe_light_release(hold_time: float) -> void:
	if _lesson == Lesson.LIGHT and _light_press == _game.quick_slash_index:
		_light_released = hold_time < _game.LONG_PRESS


func observe_cut(enemy: Node3D, cut: Dictionary) -> void:
	if enemy != _target:
		return
	if _lesson == Lesson.LIGHT and not cut.continuous:
		if int(cut.get("tutorial_light",0)) == _light_press:
			_light_contact = true
	elif cut.continuous and (_lesson == Lesson.HELD or (_lesson == Lesson.DRILL and _drill == Drill.HELD)):
		var session := int(cut.slash_session)
		if session <= 0 or session != _game._slash_session or int(cut.serial) == _last_held_swing:
			return
		_last_held_swing = int(cut.serial)
		_held_hits += 1


func update(real_delta: float, world_delta: float) -> void:
	if not active or completed:
		return
	if is_instance_valid(_target):
		_target.set_meta("simulation_scale",world_delta/maxf(real_delta,0.00001))
		_target.set_meta("root_motion_velocity",Vector3.ZERO)
		_target.set_meta("flythrough_enabled",false)
		_target.set_meta("runner_speed",_game.speed)
		_target.set_meta("aim_target",_game.camera.global_position)
	match _lesson:
		Lesson.LIGHT:
			_update_light(world_delta)
		Lesson.HELD:
			if _held_hits >= 2 and not _game.slashing and not _game.left_down:
				_begin_lesson(Lesson.REFLECT)
			elif _held_hits < 2:
				_retry_target(world_delta,"tank",-9.5)
		Lesson.REFLECT:
			if _update_reflect(real_delta,world_delta,2):
				_begin_lesson(Lesson.BOOST)
		Lesson.BOOST:
			if _update_boost(real_delta,3):
				_begin_lesson(Lesson.DRAIN)
		Lesson.DRAIN:
			if _game.left_down and _game.slash_lock and is_equal_approx(float(_game.speed),float(_game.MIN_SPEED)):
				_begin_lesson(Lesson.DRILL)
		Lesson.DRILL:
			match _drill:
				Drill.REFLECT:
					if _update_reflect(real_delta,world_delta,1):
						_clear_target()
						_drill = Drill.BOOST
				Drill.BOOST:
					if _update_boost(real_delta,2):
						_drill = Drill.HELD
						_spawn_target("tank",-9.5)
				Drill.HELD:
					if _held_hits > 0 and not _game.slashing and not _game.left_down:
						_begin_lesson(Lesson.COMPLETE)
					elif _held_hits == 0:
						_retry_target(world_delta,"tank",-9.5)


func snapshot() -> Dictionary:
	if not active:
		return {}
	var row := {"active":true,"step":mini(int(_lesson)+1,LESSON_COUNT),
		"total":LESSON_COUNT,"completed":completed,"target":Vector2.INF}
	var touch: bool = _game.touch_mode
	var held_prompt := "按住「斩击」，拖过靶机" if touch else "按住左键，挥动鼠标切过靶机"
	var release_prompt := "松开「斩击」收刀" if touch else "松开左键收刀"
	var guard_prompt := "按住「振刀」，接住来弹" if touch else "按住鼠标右键，接住来弹"
	var boost_prompt := "按住「提速」，升到 II 档" if touch else "按住 Shift，升到 II 档"
	var sheath_kind := ""
	var mark_target := false
	match _lesson:
		Lesson.LIGHT:
			var within_range := _target_in_range()
			row.merge({"title":"轻击",
				"prompt":("对准靶机，点按「普攻」" if touch else "对准靶机，轻点鼠标左键") if _breath_age >= BREATH_OBSERVE_SECONDS else ("看到红灯呼吸" if within_range else "等待敌人进入斩击距离"),
				"detail":"红灯呼吸表示敌人已进入斩击范围。",
				"checks":["看到红灯呼吸","轻击命中靶机"],"check_count":int(within_range)+int(_light_contact and _light_released)})
			sheath_kind = "breath" if within_range else "watch"
			mark_target = true
		Lesson.HELD:
			row.merge({"title":"自由斩切","prompt":release_prompt if _held_hits >= 2 else held_prompt,
				"detail":"只切到刀刃实际扫过的位置。",
				"checks":["保持斩击模式，完成两次有效切割","松开攻击键"],
				"check_count":int(_held_hits >= 2),"progress":"%d / 2" % mini(_held_hits,2)})
			mark_target = _held_hits < 2
		Lesson.REFLECT:
			row.merge({"title":"振刀弹反","prompt":"弹反成功" if _reflected_age > 0.0 else guard_prompt,
				"detail":"红灯高亮时，下一发攻击就要命中。" if _reflected_total == 0 else "首次长按挡住来弹；第二发试着在命中前短按。",
				"checks":["看清红灯高亮","弹反两发来弹"],
				"check_count":int(_warning_seen or _reflected_total > 0)+int(_reflected_total >= 2),
				"progress":"%d / 2" % _reflected_total})
			sheath_kind = _reflect_signal()
		Lesson.BOOST:
			row.merge({"title":"加速升档","prompt":"按住「提速」，升到 III 档" if touch else "按住 Shift，升到 III 档",
				"detail":"24 / 36 / 48 m/s 依次升档。\n档位越高，切割越强，更容易切穿装甲。",
				"checks":["达到 III 档"],"progress":"%d / 36 m/s" % floori(_game.speed)})
		Lesson.DRAIN:
			row.merge({"title":"斩切耗速","prompt":"持续长斩，直到自动收刀",
				"detail":"长斩持续消耗速度，速度越高能斩越久。",
				"checks":["注意速度条","降到 4 m/s 时自动收刀"],"check_count":int(_game.slashing),
				"progress":"%d m/s" % floori(_game.speed)})
		Lesson.DRILL:
			var prompts := [guard_prompt,boost_prompt,release_prompt if _held_hits > 0 else held_prompt]
			row.merge({"title":"综合练习","prompt":prompts[_drill],
				"detail":"先弹反，再加速，最后用长斩命中靶机。",
				"checks":["弹反来弹","升到 II 档","长斩命中并收刀"],"check_count":int(_drill)})
			if _drill == Drill.REFLECT: sheath_kind = _reflect_signal()
			mark_target = _drill == Drill.HELD and _held_hits == 0
		Lesson.COMPLETE:
			row.merge({"title":"训练完成","prompt":"打开暂停菜单，返回标题" if touch else "按 Enter 返回标题",
				"detail":"用 Shift 升档，留足速度再长斩。\n刀鞘红灯呼吸时有敌人可斩，高亮时准备振刀。",
				"checks":["弹反来弹","升到 II 档","长斩命中并收刀"],"check_count":3})
	if not sheath_kind.is_empty():
		var sheath: Dictionary = _game.sword.sheath_signal_snapshot()
		sheath.kind = sheath_kind
		row.sheath_hint = true
		row.sheath = sheath
	if mark_target and is_instance_valid(_target) and not _target.get("dead"):
		var point: Vector3 = _target.call("get_aim_point")
		if not _game.camera.is_position_behind(point):
			row.target = _game.camera.unproject_position(point)
	return row


func _begin_lesson(next: Lesson) -> void:
	_clear_target()
	_lesson = next
	_retry_age = 0.0
	_charge_age = 0.0
	_boost_age = 0.0
	_shot_fired = false
	_held_hits = 0
	_last_held_swing = -1
	match _lesson:
		Lesson.LIGHT:
			_breath_age = 0.0
			_light_press = -1
			_light_contact = false
			_light_released = false
			_spawn_target("normal",-42.0)
		Lesson.HELD:
			_spawn_target("tank",-9.5)
		Lesson.REFLECT, Lesson.DRILL:
			_drill = Drill.REFLECT
			_reflect_baseline = int(_game.combat_stats.get("projectiles_reflected",0))
			_reflected_total = 0
			_reflected_age = 0.0
			_warning_seen = false
			_spawn_target("ranged",-36.0)
		Lesson.COMPLETE:
			completed = true


func _spawn_target(kind: String, depth: float) -> void:
	_target = _game._spawn_enemy(kind,1,depth)
	_target.position.x = 0.0
	_target.set_meta("lane_x",0.0)
	_target.set_meta("flythrough_enabled",false)
	_target.set_meta("aim_target",_game.camera.global_position)


func _clear_target() -> void:
	if is_instance_valid(_target):
		_game.enemies.erase(_target)
		_target.hide()
		_target.queue_free()
	_target = null


func _target_in_range() -> bool:
	return is_instance_valid(_target) and _target.is_visible_in_tree() and not _target.get("dead") and (
		_target.position.z >= _game.PLAYER_CUT_MIN_Z and _target.position.z <= _game.PLAYER_CUT_MAX_Z and
		not _game.camera.is_position_behind(_target.call("get_aim_point")))


func _update_light(world_delta: float) -> void:
	if _light_contact and _light_released:
		_begin_lesson(Lesson.HELD)
		return
	if is_instance_valid(_target) and not _target.get("dead"):
		_target.position.z = move_toward(_target.position.z,-8.5,13.0*world_delta)
		if _target_in_range():
			_breath_age += world_delta
		return
	_retry_target(world_delta,"normal",-8.5)


func _retry_target(world_delta: float, kind: String, depth: float) -> void:
	if is_instance_valid(_target) and not _target.get("dead"):
		_retry_age = 0.0
		return
	_retry_age += world_delta
	if _retry_age >= TARGET_RETRY_SECONDS:
		_clear_target()
		_spawn_target(kind,depth)
		_retry_age = 0.0


func _reflect_signal() -> String:
	if _game._sheath_projectile_contact_time() <= _game.SHEATH_ALERT_PEAK_LEAD:
		return "parry"
	return "watch"


func _update_boost(real_delta: float, required_gear: int) -> bool:
	if _game.shift_down and not _game.slashing:
		_boost_age += real_delta
		return _boost_age >= 0.25 and _game.gear >= required_gear
	_boost_age = 0.0
	return false


func _update_reflect(real_delta: float, world_delta: float, required: int) -> bool:
	if _reflect_signal() == "parry":
		_warning_seen = true
	var actual_count := int(_game.combat_stats.get("projectiles_reflected",0))-_reflect_baseline
	if actual_count > _reflected_total:
		_reflected_total = actual_count
		_reflected_age = 0.00001
	if _reflected_age > 0.0:
		_reflected_age += real_delta
		if _reflected_age < REFLECT_OBSERVE_SECONDS:
			return false
		_game._clear_projectiles()
		_shot = null
		_reflected_age = 0.0
		if _reflected_total >= required:
			return true
	if is_instance_valid(_shot) and not _shot.is_queued_for_deletion():
		return false
	if not is_instance_valid(_target) or _target.get("dead"):
		_retry_target(world_delta,"ranged",-36.0)
		return false
	if _shot_fired:
		_shot_fired = false
		_charge_age = -0.6
	_charge_age += world_delta
	if _charge_age <= 0.0:
		return false
	if _charge_age <= world_delta:
		_game.audio.play_event("ranged_charge",0.8)
	_target.call("set_action","ranged_charge",clampf(_charge_age/SHOT_CHARGE_SECONDS,0.0,1.0))
	if _charge_age < SHOT_CHARGE_SECONDS:
		return false
	_target.call("set_action","ranged_fire",0.25)
	var origins: Array[Vector3] = _target.call("get_ranged_origins")
	if origins.is_empty():
		_clear_target()
		_retry_age = TARGET_RETRY_SECONDS
		return false
	_shot = _game._spawn_projectile(origins[0],"bolt",_target)
	_shot_fired = true
	_game.audio.play_event("ranged_fire",0.8)
	return false
