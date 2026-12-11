extends CharacterBody2D

const SPEED := 210.0
const JUMP := -430.0
const GRAVITY := 980.0
const CLIMB_SPEED := 175.0
const ArrowScript := preload("res://scripts/Arrow.gd")
const MineCartScript := preload("res://scripts/MineCart.gd")
const RideableScript := preload("res://scripts/Rideable.gd")

var facing := 1
var attack_cd := 0.0
var invuln := 0.0
var interact_area: Area2D
var slash: Area2D
var anim_slash := 0.0
var weapon_blade: Polygon2D
var weapon_guard: ColorRect
var weapon_handle: ColorRect
var weapon_bow: Line2D
var weapon_bowstring: Line2D
var weapon_root: Node2D
var slash_fx: Line2D
var slash_shape: RectangleShape2D
var slash_collision: CollisionShape2D
var held_item_visual: Node2D
var held_item_body: Polygon2D
var held_item_detail: Polygon2D
var left_leg: Node2D
var right_leg: Node2D
var walk_time := 0.0
var coyote_time := 0.0
var jump_buffer := 0.0
var blocked_move_time := 0.0
var unstick_cooldown := 0.0
var climbing := false
var climb_ladder: CaveLadder
var mounted_vehicle: Node2D
var vehicle_kind := ""
var flight_mode := false
var landing_mode := false
var dust_particles: CPUParticles2D
var camera_tween: Tween
var armor_body: ColorRect
var armor_shoulder: ColorRect

@onready var vis: Node2D = $Visual
@onready var cam: Camera2D = $Camera2D


func _ready() -> void:
	add_to_group("player")
	collision_layer = 2
	collision_mask = 1
	_build_visual()
	_build_areas()
	_build_movement_fx()
	Game.stats_changed.connect(_refresh_equipment_visual)
	Game.inventory_changed.connect(_refresh_equipment_visual)
	armor_body = vis.get_node_or_null("Body") as ColorRect
	armor_shoulder = vis.get_node_or_null("Shoulder") as ColorRect
	_refresh_equipment_visual()
	floor_snap_length = 20
	floor_max_angle = deg_to_rad(55.0)


func _build_visual() -> void:
	var shadow := Polygon2D.new()
	shadow.polygon = PackedVector2Array([
		Vector2(-10, -1), Vector2(-7, -3), Vector2(0, -4),
		Vector2(7, -3), Vector2(10, -1), Vector2(6, 0), Vector2(-7, 0),
	])
	shadow.color = Color(0.04, 0.06, 0.08, 0.32)
	vis.add_child(shadow)
	var head := ColorRect.new()
	head.size = Vector2(14, 14)
	head.position = Vector2(-7, -36)
	head.color = Color(0.95, 0.78, 0.62)
	vis.add_child(head)
	var hair := ColorRect.new()
	hair.size = Vector2(16, 6)
	hair.position = Vector2(-8, -40)
	hair.color = Color(0.35, 0.18, 0.08)
	vis.add_child(hair)
	var hair_lock := Polygon2D.new()
	hair_lock.polygon = PackedVector2Array([Vector2(-7, -39), Vector2(7, -39), Vector2(3, -34), Vector2(-5, -34)])
	hair_lock.color = Color(0.45, 0.24, 0.11)
	vis.add_child(hair_lock)
	var body := ColorRect.new()
	body.name = "Body"
	body.size = Vector2(16, 16)
	body.position = Vector2(-8, -22)
	body.color = Color(0.2, 0.55, 0.35)
	vis.add_child(body)
	var shoulder := ColorRect.new()
	shoulder.name = "Shoulder"
	shoulder.size = Vector2(18, 5)
	shoulder.position = Vector2(-9, -22)
	shoulder.color = Color(0.25, 0.64, 0.4)
	vis.add_child(shoulder)
	left_leg = _make_leg("LeftLeg", -3.0)
	right_leg = _make_leg("RightLeg", 3.0)
	vis.add_child(left_leg)
	vis.add_child(right_leg)
	var tunic_trim := ColorRect.new()
	tunic_trim.size = Vector2(12, 2)
	tunic_trim.position = Vector2(-6, -9)
	tunic_trim.color = Color(0.83, 0.69, 0.35)
	vis.add_child(tunic_trim)
	var face_shadow := ColorRect.new()
	face_shadow.size = Vector2(7, 2)
	face_shadow.position = Vector2(1, -30)
	face_shadow.color = Color(0.43, 0.25, 0.19)
	vis.add_child(face_shadow)
	var eye := ColorRect.new()
	eye.size = Vector2(2, 2)
	eye.position = Vector2(3, -34)
	eye.color = Color(0.12, 0.13, 0.15)
	vis.add_child(eye)
	var belt := ColorRect.new()
	belt.size = Vector2(15, 3)
	belt.position = Vector2(-7, -8)
	belt.color = Color(0.24, 0.17, 0.12)
	vis.add_child(belt)
	var belt_buckle := ColorRect.new()
	belt_buckle.size = Vector2(3, 3)
	belt_buckle.position = Vector2(2, -8)
	belt_buckle.color = Color(0.95, 0.72, 0.3)
	vis.add_child(belt_buckle)
	weapon_root = Node2D.new()
	weapon_root.name = "Weapon"
	weapon_root.position = Vector2(9, -17)
	vis.add_child(weapon_root)
	var arm := ColorRect.new()
	arm.size = Vector2(6, 11)
	arm.position = Vector2(-4, -7)
	arm.color = Color(0.83, 0.62, 0.48)
	weapon_root.add_child(arm)
	weapon_blade = Polygon2D.new()
	weapon_blade.polygon = PackedVector2Array([Vector2(-2, 0), Vector2(2, 0), Vector2(3, -19), Vector2(0, -26), Vector2(-3, -19)])
	weapon_root.add_child(weapon_blade)
	weapon_guard = ColorRect.new()
	weapon_guard.size = Vector2(12, 3)
	weapon_guard.position = Vector2(-6, -1)
	weapon_guard.color = Color(0.85, 0.68, 0.3)
	weapon_root.add_child(weapon_guard)
	weapon_handle = ColorRect.new()
	weapon_handle.size = Vector2(3, 8)
	weapon_handle.position = Vector2(-1.5, 2)
	weapon_handle.color = Color(0.3, 0.19, 0.11)
	weapon_root.add_child(weapon_handle)
	weapon_bow = Line2D.new()
	weapon_bow.points = PackedVector2Array([Vector2(0, -15), Vector2(6, -11), Vector2(9, -5), Vector2(9, 0), Vector2(9, 5), Vector2(6, 11), Vector2(0, 15)])
	weapon_bow.position = Vector2(-1, -1)
	weapon_bow.width = 3.0
	weapon_bow.default_color = Color(0.63, 0.37, 0.16)
	weapon_root.add_child(weapon_bow)
	weapon_bowstring = Line2D.new()
	weapon_bowstring.points = PackedVector2Array([Vector2(0, -15), Vector2(8, 0), Vector2(0, 15)])
	weapon_bowstring.position = Vector2(-1, -1)
	weapon_bowstring.width = 1.0
	weapon_bowstring.default_color = Color(0.88, 0.82, 0.65)
	weapon_root.add_child(weapon_bowstring)
	slash_fx = Line2D.new()
	slash_fx.points = PackedVector2Array([
		Vector2(0, -17), Vector2(9, -29), Vector2(23, -32),
		Vector2(36, -24), Vector2(42, -12), Vector2(39, -2),
	])
	slash_fx.position = Vector2(10, -14)
	slash_fx.width = 3.0
	slash_fx.default_color = Color(0.95, 0.86, 0.62, 0.9)
	slash_fx.visible = false
	vis.add_child(slash_fx)
	held_item_visual = Node2D.new()
	held_item_visual.position = Vector2(12, -17)
	vis.add_child(held_item_visual)
	held_item_body = Polygon2D.new()
	held_item_visual.add_child(held_item_body)
	held_item_detail = Polygon2D.new()
	held_item_visual.add_child(held_item_detail)


func _build_areas() -> void:
	interact_area = Area2D.new()
	interact_area.collision_layer = 0
	interact_area.collision_mask = 8
	var ishape := CollisionShape2D.new()
	var irect := RectangleShape2D.new()
	irect.size = Vector2(36, 40)
	ishape.shape = irect
	ishape.position = Vector2(0, -16)
	interact_area.add_child(ishape)
	add_child(interact_area)

	slash = Area2D.new()
	slash.collision_layer = 0
	slash.collision_mask = 4
	slash.monitoring = false
	slash_collision = CollisionShape2D.new()
	slash_shape = RectangleShape2D.new()
	slash_shape.size = Vector2(38, 28)
	slash_collision.shape = slash_shape
	slash_collision.position = Vector2(24, -16)
	slash.add_child(slash_collision)
	add_child(slash)

	var hurt := Area2D.new()
	hurt.collision_layer = 0
	hurt.collision_mask = 16
	var hshape := CollisionShape2D.new()
	var hrect := RectangleShape2D.new()
	hrect.size = Vector2(18, 32)
	hshape.shape = hrect
	hshape.position = Vector2(0, -16)
	hurt.add_child(hshape)
	hurt.area_entered.connect(_on_hurt_area)
	add_child(hurt)


func _build_movement_fx() -> void:
	dust_particles = CPUParticles2D.new()
	dust_particles.position = Vector2(0, -2)
	dust_particles.amount = 10
	dust_particles.lifetime = 0.32
	dust_particles.one_shot = true
	dust_particles.explosiveness = 0.95
	dust_particles.direction = Vector2(0, -1)
	dust_particles.spread = 68.0
	dust_particles.initial_velocity_min = 24.0
	dust_particles.initial_velocity_max = 72.0
	dust_particles.gravity = Vector2(0, 110)
	dust_particles.scale_amount_min = 1.0
	dust_particles.scale_amount_max = 2.2
	dust_particles.color = Color(0.75, 0.68, 0.53, 0.72)
	add_child(dust_particles)


func _make_leg(leg_name: String, x: float) -> Node2D:
	var leg := Node2D.new()
	leg.name = leg_name
	leg.position = Vector2(x, -7.0)
	var pants := ColorRect.new()
	pants.size = Vector2(6, 8)
	pants.position = Vector2(-3, 0)
	pants.color = Color(0.22, 0.22, 0.38)
	leg.add_child(pants)
	var boot := ColorRect.new()
	boot.size = Vector2(8, 4)
	boot.position = Vector2(-4, 6)
	boot.color = Color(0.27, 0.17, 0.11)
	leg.add_child(boot)
	return leg


func _physics_process(delta: float) -> void:
	var was_on_floor := is_on_floor()
	unstick_cooldown = maxf(0.0, unstick_cooldown - delta)
	var dir := Input.get_axis("move_left", "move_right")
	var jump_pressed := Input.is_action_just_pressed("jump")
	var moved_on_ladder := false
	if climbing:
		if not is_instance_valid(climb_ladder):
			climbing = false
		elif jump_pressed:
			climbing = false
			climb_ladder = null
			velocity = Vector2(dir * SPEED, JUMP)
		elif dir != 0.0:
			climbing = false
			climb_ladder = null
			velocity = Vector2(dir * SPEED, 0.0)
		else:
			var climb_dir := Input.get_axis("climb_up", "climb_down")
			velocity = Vector2(0.0, climb_dir * CLIMB_SPEED)
			move_and_slide()
			moved_on_ladder = true
			if global_position.y <= climb_ladder.top_y:
				climb_ladder.exit_to_surface(self)
				climb_ladder = null
				climbing = false
				velocity = Vector2.ZERO
			elif global_position.y >= climb_ladder.bottom_y:
				global_position.y = climb_ladder.bottom_y
				climb_ladder = null
				climbing = false
				velocity = Vector2.ZERO
	if not moved_on_ladder:
		if flight_mode:
			_physics_flight(delta, dir)
		else:
			if is_on_floor():
				coyote_time = 0.13
			else:
				coyote_time = maxf(0.0, coyote_time - delta)
			if jump_pressed:
				jump_buffer = 0.13
			else:
				jump_buffer = maxf(0.0, jump_buffer - delta)
			if not is_on_floor():
				velocity.y += GRAVITY * delta
			if jump_buffer > 0.0 and coyote_time > 0.0:
				velocity.y = JUMP
				jump_buffer = 0.0
				coyote_time = 0.0
				_emit_dust(0.35)
				Game.play_tone(520.0, 0.07)
			if dir != 0.0:
				facing = 1 if dir > 0.0 else -1
				var movement_speed := SPEED * 1.55 if mounted_vehicle != null else SPEED
				velocity.x = dir * movement_speed
				vis.scale.x = float(facing)
			else:
				var braking_speed := SPEED * 1.55 if mounted_vehicle != null else SPEED
				velocity.x = move_toward(velocity.x, 0.0, braking_speed * 6.0 * delta)
			var previous_x := global_position.x
			move_and_slide()
			if dir != 0.0 and is_on_floor() and absf(global_position.x - previous_x) < 0.5:
				blocked_move_time += delta
				if blocked_move_time >= 0.16 and unstick_cooldown <= 0.0:
					if not _try_step_up(dir):
						velocity.y = JUMP * 0.65
					blocked_move_time = 0.0
					unstick_cooldown = 0.45
			else:
				blocked_move_time = 0.0
			var landed := not was_on_floor and is_on_floor()
			if landed:
				_emit_dust(0.95)
				Game.play_tone(290.0, 0.09)
	walk_time += delta * absf(velocity.x) * 0.045
	var body := armor_body
	if climbing:
		left_leg.rotation = sin(Time.get_ticks_msec() * 0.012) * 0.28
		right_leg.rotation = -left_leg.rotation
	elif absf(velocity.x) > 5.0 and is_on_floor():
		if body:
			body.position.y = -22.0 + absf(sin(walk_time)) * 1.5
			body.scale.y = lerpf(body.scale.y, 0.96, delta * 10.0)
		left_leg.rotation = sin(walk_time) * 0.42
		right_leg.rotation = -sin(walk_time) * 0.42
	else:
		if body:
			body.position.y = -22.0 + (-1.5 if velocity.y < -20.0 else 1.4 if velocity.y > 30.0 else 0.0)
			body.scale.y = lerpf(body.scale.y, 0.9 if velocity.y < -20.0 else 1.08 if velocity.y > 30.0 else 1.0, delta * 9.0)
		left_leg.rotation = 0.0
		right_leg.rotation = 0.0
	var camera_lead := signf(velocity.x) * 34.0 if absf(velocity.x) > 8.0 else 0.0
	cam.position.x = move_toward(cam.position.x, camera_lead, delta * 95.0)
	attack_cd = maxf(0.0, attack_cd - delta)
	invuln = maxf(0.0, invuln - delta)
	anim_slash = maxf(0.0, anim_slash - delta)
	if anim_slash <= 0.0:
		slash.monitoring = false
	if global_position.y > 1600.0:
		Game.take_damage(999)


func _unhandled_input(event: InputEvent) -> void:
	if flight_mode:
		if event.is_action_pressed("interact"):
			_begin_landing()
		return
	if event.is_action_pressed("attack"):
		_try_attack()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_try_attack()
	elif event.is_action_pressed("shoot"):
		_try_shoot()
	elif event.is_action_pressed("interact"):
		_try_interact()
	elif event.is_action_pressed("use_item"):
		Game.use_selected()
	elif event.is_action_pressed("build"):
		_try_build()
	elif event.is_action_pressed("inventory"):
		Game.ui_inventory_open = not Game.ui_inventory_open
		if Game.ui_inventory_open:
			Game.ui_craft_open = false
		Game.inventory_changed.emit()
	elif event.is_action_pressed("craft"):
		Game.ui_craft_open = not Game.ui_craft_open
		if Game.ui_craft_open:
			Game.ui_inventory_open = false
		Game.inventory_changed.emit()
	elif event is InputEventKey and event.pressed and not event.echo:
		var k: int = event.physical_keycode
		if k >= KEY_1 and k <= KEY_8:
			Game.select_item_at(k - KEY_1)


func _try_attack() -> void:
	if attack_cd > 0.0:
		return
	if Game.weapon_is_ranged():
		_try_shoot()
		return
	attack_cd = Game.player_attack_cooldown()
	anim_slash = 0.16
	_animate_slash()
	var weapon_definition: Dictionary = Game.item_def(Game.equipped_weapon)
	var weapon_tint: Color = weapon_definition.get("color", Color.WHITE)
	slash_fx.default_color = Color(weapon_tint.r, weapon_tint.g, weapon_tint.b, 0.92) if Game.player_attack_element() != "" else Color(0.95, 0.86, 0.62, 0.9)
	slash_shape.size.x = Game.player_attack_range()
	slash_collision.position.x = slash_shape.size.x * 0.5
	slash.position.x = 0.0
	slash_fx.scale.x = slash_shape.size.x / 42.0
	weapon_root.rotation = -0.9
	var swing := create_tween()
	swing.tween_property(weapon_root, "rotation", 0.65, 0.11 if Game.player_attack_cooldown() < 0.4 else 0.15)
	swing.tween_property(weapon_root, "rotation", 0.0, 0.12)
	slash.scale.x = float(facing)
	slash.monitoring = true
	await get_tree().physics_frame
	await get_tree().physics_frame
	var hit_nodes: Dictionary = {}
	for a in slash.get_overlapping_bodies():
		if a.has_method("hit"):
			a.hit(Game.player_damage(), Game.player_power(), Game.player_attack_element())
			hit_nodes[a] = true
	for a in slash.get_overlapping_areas():
		var p: Node = a.get_parent()
		if p and p.has_method("hit") and not hit_nodes.has(p):
			p.hit(Game.player_damage(), Game.player_power(), Game.player_attack_element())
			hit_nodes[p] = true


func _try_build() -> void:
	if Game.selected_hotbar < 0 or Game.selected_hotbar >= Game.INV_SIZE:
		return
	var slot = Game.inventory[Game.selected_hotbar]
	if slot == null:
		Game.log_message.emit("Wybierz drewniany lub kamienny blok.")
		return
	var item_id := str(slot.id)
	if str(Game.item_def(item_id).get("type", "")) != "building":
		Game.log_message.emit("Wybierz materiał budowlany na hotbarze.")
		return
	var tile_x := int(floor((global_position.x + facing * 32.0) / Game.TILE))
	var tile_y := int(floor((global_position.y - 28.0) / Game.TILE))
	var world := get_parent()
	if world.has_method("place_block"):
		world.place_block(tile_x, tile_y, item_id)


func _animate_slash() -> void:
	slash_fx.visible = true
	slash_fx.rotation = -0.75
	slash_fx.modulate.a = 1.0
	var tween := create_tween()
	tween.tween_property(slash_fx, "rotation", 0.8, 0.18)
	tween.parallel().tween_property(slash_fx, "modulate:a", 0.0, 0.18)
	tween.finished.connect(func() -> void:
		slash_fx.visible = false
	)


func _try_shoot() -> void:
	if attack_cd > 0.0:
		return
	if not Game.weapon_is_ranged():
		Game.log_message.emit("Załóż łuk (Q na łuku w hotbarze).")
		return
	attack_cd = 0.55
	var p: Area2D = ArrowScript.new()
	p.setup(facing, Game.player_damage(), Game.player_power())
	p.global_position = global_position + Vector2(18 * facing, -20)
	get_parent().add_child(p)
	weapon_bowstring.set_point_position(1, Vector2(5, 0))
	var release := create_tween()
	release.tween_property(weapon_root, "rotation", 0.12 * facing, 0.06)
	release.tween_property(weapon_root, "rotation", 0.0, 0.1)
	release.finished.connect(func() -> void:
		weapon_bowstring.set_point_position(1, Vector2(8, 0))
	)


func _try_interact() -> void:
	if mounted_vehicle != null:
		if flight_mode:
			_begin_landing()
		else:
			dismount_vehicle()
		return
	if climbing and is_instance_valid(climb_ladder):
		climb_ladder.exit_to_surface(self)
		finish_cave_exit()
		Game.save_current_game()
		return
	for a in interact_area.get_overlapping_areas():
		var n: Node = a
		if n.has_method("interact"):
			n.interact()
			return
		if n.get_parent() and n.get_parent().has_method("interact"):
			n.get_parent().interact()
			return
	if global_position.y > Game.ground_height_at(global_position.x) + 80.0:
		var world := get_parent()
		if world.has_method("return_to_surface"):
			world.return_to_surface(self)


func start_climbing(ladder: CaveLadder) -> void:
	climb_ladder = ladder
	climbing = true
	blocked_move_time = 0.0
	velocity = Vector2.ZERO


func finish_cave_exit() -> void:
	climb_ladder = null
	climbing = false
	blocked_move_time = 0.0
	velocity = Vector2.ZERO


func mount_mine_cart() -> bool:
	if mounted_vehicle != null:
		return false
	mounted_vehicle = MineCartScript.new()
	mounted_vehicle.name = "MineCart"
	mounted_vehicle.position = Vector2(0.0, -2.0)
	mounted_vehicle.z_index = -1
	vis.add_child(mounted_vehicle)
	vehicle_kind = "mine_cart"
	flight_mode = false
	left_leg.visible = false
	right_leg.visible = false
	Game.saved_vehicle_kind = vehicle_kind
	return true


func mount_dragon() -> bool:
	if mounted_vehicle != null or not Game.dragon_tamed:
		return false
	return _mount_flying_vehicle("dragon")


func mount_biplane() -> bool:
	if mounted_vehicle != null:
		return false
	return _mount_flying_vehicle("biplane")


func _mount_flying_vehicle(kind: String) -> bool:
	var mount: Node2D = RideableScript.new()
	mount.setup(kind)
	mount.name = "Mounted_%s" % kind.capitalize()
	mount.position = Vector2(0.0, -5.0)
	mount.z_index = -1
	mounted_vehicle = mount
	vis.add_child(mount)
	vehicle_kind = kind
	flight_mode = true
	landing_mode = false
	velocity = Vector2.ZERO
	left_leg.visible = false
	right_leg.visible = false
	cam.zoom = Vector2(0.82, 0.82)
	Game.saved_vehicle_kind = kind
	Game.play_tone(420.0, 0.12)
	return true


func restore_vehicle(kind: String) -> bool:
	_clear_mounted_vehicle()
	if kind == "":
		Game.saved_vehicle_kind = ""
		return true
	match kind:
		"mine_cart":
			return mount_mine_cart()
		"dragon":
			return mount_dragon()
		"biplane":
			return mount_biplane()
	return false


func dismount_vehicle() -> void:
	if mounted_vehicle == null:
		return
	var was_flying := flight_mode
	_clear_mounted_vehicle()
	Game.saved_vehicle_kind = ""
	Game.log_message.emit("Wylądowałeś i zsiadłeś z pojazdu." if was_flying else "Wysiadłeś z wózka.")
	Game.save_current_game()


func _clear_mounted_vehicle() -> void:
	if mounted_vehicle == null:
		return
	mounted_vehicle.queue_free()
	mounted_vehicle = null
	vehicle_kind = ""
	flight_mode = false
	landing_mode = false
	left_leg.visible = true
	right_leg.visible = true
	cam.zoom = Vector2.ONE
	velocity.y = 0.0


func _physics_flight(delta: float, horizontal: float) -> void:
	var vertical := 1.0 if landing_mode else Input.get_axis("climb_up", "climb_down")
	var speed := 300.0 if vehicle_kind == "dragon" else 350.0
	var acceleration := 680.0 if vehicle_kind == "dragon" else 520.0
	velocity.x = move_toward(velocity.x, horizontal * speed, acceleration * delta)
	velocity.y = move_toward(velocity.y, vertical * speed * 0.72, acceleration * delta)
	if horizontal != 0.0:
		facing = 1 if horizontal > 0.0 else -1
		vis.scale.x = float(facing)
	move_and_slide()
	var surface_y := Game.ground_height_at(global_position.x)
	if global_position.y < surface_y - 300.0:
		global_position.y = surface_y - 300.0
		velocity.y = maxf(0.0, velocity.y)
	if is_on_floor() and (vertical > 0.0 or landing_mode):
		_emit_dust(0.8)
		Game.play_tone(290.0, 0.09)
		dismount_vehicle()


func _begin_landing() -> void:
	if not flight_mode or landing_mode:
		return
	landing_mode = true
	Game.log_message.emit("Schodzenie do lądowania. Steruj poziomo, aby wybrać miejsce.")


func _try_step_up(direction: float) -> bool:
	for step_height in [4.0, 8.0, 12.0]:
		var raised_transform := global_transform
		raised_transform.origin.y -= step_height
		if not test_move(raised_transform, Vector2(signf(direction) * 6.0, 0.0)):
			global_position.y -= step_height
			velocity.y = 0.0
			return true
	return false


func _on_hurt_area(area: Area2D) -> void:
	if invuln > 0.0:
		return
	if area.get("damage") != null:
		invuln = 0.7
		var tween := create_tween()
		tween.tween_property(vis, "modulate", Color(1.0, 0.35, 0.3), 0.06)
		tween.tween_property(vis, "modulate", Color.WHITE, 0.16)
		_camera_shake(4.0)
		Game.take_damage(float(area.damage))


func _emit_dust(intensity: float) -> void:
	if dust_particles == null:
		return
	dust_particles.amount = int(8.0 + intensity * 6.0)
	dust_particles.restart()


func _camera_shake(strength: float) -> void:
	if camera_tween and camera_tween.is_valid():
		camera_tween.kill()
	cam.offset = Vector2.ZERO
	camera_tween = create_tween()
	camera_tween.tween_property(cam, "offset", Vector2(randf_range(-strength, strength), randf_range(-strength, strength)), 0.045)
	camera_tween.tween_property(cam, "offset", Vector2.ZERO, 0.16)


func respawn_effect() -> void:
	invuln = 1.2
	vis.scale = Vector2(float(facing), 0.65)
	vis.modulate = Color(0.8, 0.9, 1.0, 0.55)
	_emit_dust(1.0)
	var tween := create_tween()
	tween.tween_property(vis, "scale:y", 1.0, 0.28)
	tween.parallel().tween_property(vis, "modulate", Color.WHITE, 0.3)
	_camera_shake(2.0)


func _update_armor_color() -> void:
	if armor_body == null:
		return
	if Game.equipped_armor == "":
		armor_body.color = Color(0.2, 0.55, 0.35)
	else:
		armor_body.color = Game.item_def(Game.equipped_armor).color
	if armor_shoulder:
		armor_shoulder.color = armor_body.color.lightened(0.16)


func _refresh_equipment_visual() -> void:
	if weapon_blade == null:
		return
	var active_slot: Variant = null
	if Game.selected_hotbar >= 0 and Game.selected_hotbar < Game.INV_SIZE:
		active_slot = Game.inventory[Game.selected_hotbar]
	var active_id := str(active_slot.id) if active_slot != null else ""
	var active_def: Dictionary = Game.item_def(active_id) if active_id != "" else {}
	var holding_item: bool = active_id != "" and str(active_def.get("type", "")) != "weapon"
	var equipped_id := Game.equipped_weapon
	var equipped_def: Dictionary = Game.item_def(equipped_id) if equipped_id != "" else {}
	var holding_weapon := equipped_id != ""
	var show_weapon := holding_weapon and not holding_item
	var ranged: bool = show_weapon and bool(equipped_def.get("ranged", false))
	weapon_root.visible = show_weapon
	weapon_blade.visible = show_weapon and not ranged
	weapon_guard.visible = show_weapon and not ranged and equipped_id != "iron_axe"
	weapon_handle.visible = show_weapon and not ranged
	weapon_handle.size = Vector2(3, 26) if equipped_id == "iron_axe" else Vector2(3, 8)
	weapon_handle.position.y = -22 if equipped_id == "iron_axe" else 2
	weapon_bow.visible = ranged
	weapon_bowstring.visible = ranged
	held_item_visual.visible = holding_item
	if show_weapon and not ranged:
		weapon_blade.color = equipped_def.color.lightened(0.25)
		weapon_guard.color = equipped_def.color.darkened(0.18)
		match equipped_id:
			"iron_axe":
				weapon_blade.polygon = PackedVector2Array([
					Vector2(-1, -18), Vector2(-8, -20), Vector2(-10, -26),
					Vector2(-6, -31), Vector2(7, -29), Vector2(9, -23),
					Vector2(4, -18),
				])
			"wood_sword":
				weapon_blade.polygon = PackedVector2Array([Vector2(-4, 0), Vector2(4, 0), Vector2(4, -18), Vector2(0, -25), Vector2(-4, -18)])
			"steel_sword":
				weapon_blade.polygon = PackedVector2Array([Vector2(-2, 0), Vector2(2, 0), Vector2(2, -22), Vector2(0, -30), Vector2(-2, -22)])
			"fire_sword", "ice_sword", "storm_sword", "venom_sword", "shadow_sword":
				weapon_blade.polygon = PackedVector2Array([
					Vector2(-3, 0), Vector2(3, 0), Vector2(4, -7),
					Vector2(2, -13), Vector2(6, -20), Vector2(2, -27),
					Vector2(0, -33), Vector2(-3, -26), Vector2(-5, -19),
					Vector2(-1, -12), Vector2(-5, -6),
				])
				weapon_guard.color = equipped_def.color.lightened(0.2)
			"sakura_katana":
				weapon_blade.polygon = PackedVector2Array([
					Vector2(-3, 0), Vector2(3, 0), Vector2(4, -7),
					Vector2(1, -13), Vector2(7, -22), Vector2(1, -32),
					Vector2(-4, -23), Vector2(0, -14), Vector2(-5, -7),
				])
			"boss_blade":
				weapon_blade.polygon = PackedVector2Array([Vector2(-4, 0), Vector2(4, 0), Vector2(2, -8), Vector2(5, -12), Vector2(2, -16), Vector2(4, -22), Vector2(0, -31), Vector2(-4, -23), Vector2(-2, -16), Vector2(-5, -12), Vector2(-2, -8)])
			_:
				weapon_blade.polygon = PackedVector2Array([Vector2(-2, 0), Vector2(2, 0), Vector2(3, -19), Vector2(0, -26), Vector2(-3, -19)])
	if ranged:
		weapon_bow.default_color = equipped_def.color
	if held_item_visual.visible:
		var item_type := str(active_def.get("type", "resource"))
		held_item_body.color = active_def.color.lightened(0.12)
		held_item_detail.color = Color(0.96, 0.82, 0.66) if item_type == "food" else Color(0.94, 0.91, 0.77)
		match item_type:
			"food":
				held_item_body.polygon = PackedVector2Array([Vector2(-7, -2), Vector2(-4, -7), Vector2(2, -6), Vector2(7, -2), Vector2(6, 4), Vector2(1, 7), Vector2(-6, 4)])
				held_item_detail.polygon = PackedVector2Array([Vector2(-2, -3), Vector2(2, -4), Vector2(4, -1), Vector2(1, 2), Vector2(-3, 1)])
			"drink":
				held_item_body.polygon = PackedVector2Array([Vector2(-3, -9), Vector2(3, -9), Vector2(3, -5), Vector2(6, -2), Vector2(6, 7), Vector2(-6, 7), Vector2(-6, -2), Vector2(-3, -5)])
				held_item_detail.polygon = PackedVector2Array([Vector2(-2, -2), Vector2(2, -2), Vector2(2, 4), Vector2(-2, 4)])
			"armor":
				held_item_body.polygon = PackedVector2Array([Vector2(-7, -7), Vector2(7, -7), Vector2(6, 2), Vector2(0, 8), Vector2(-6, 2)])
				held_item_detail.polygon = PackedVector2Array([Vector2(-1, -5), Vector2(1, -5), Vector2(1, 4), Vector2(-1, 4)])
			_:
				held_item_body.polygon = PackedVector2Array([Vector2(-6, -5), Vector2(0, -8), Vector2(6, -5), Vector2(6, 3), Vector2(0, 7), Vector2(-6, 3)])
				held_item_detail.polygon = PackedVector2Array([Vector2(-1, -5), Vector2(1, -5), Vector2(1, 4), Vector2(-1, 4)])
	_update_armor_color()
