extends Node3D

const WORLD_SIZE := 1800.0
const TREE_COUNT := 520
var player: CharacterBody3D
var pivot: Node3D
var camera: Camera3D
var sun: DirectionalLight3D
var sky_mat: ProceduralSkyMaterial
var elapsed := 0.0
var yaw := 0.0
var pitch := -0.18
var move_input := Vector2.ZERO
var joy_touch := -1
var look_touch := -1
var joy_origin := Vector2.ZERO
var joy_vector := Vector2.ZERO
var running := false
var jumping := false
var touch_ui: Control
var joy_base: ColorRect
var joy_knob: ColorRect
var hint: Label
var limbs: Array[Node3D] = []

func _ready() -> void:
    _build_environment()
    _build_world()
    _build_player()
    _build_ui()
    Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _build_environment() -> void:
    var env := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    sky_mat = ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = Color(0.12, 0.30, 0.48)
    sky_mat.sky_horizon_color = Color(0.62, 0.75, 0.78)
    sky_mat.ground_bottom_color = Color(0.12, 0.16, 0.12)
    sky_mat.ground_horizon_color = Color(0.48, 0.55, 0.43)
    sky.sky_material = sky_mat
    e.sky = sky
    e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    e.tonemap_exposure = 1.0
    e.fog_enabled = true
    e.fog_light_color = Color(0.62, 0.72, 0.68)
    e.fog_density = 0.0015
    env.environment = e
    add_child(env)
    sun = DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 1.25
    sun.shadow_enabled = true
    sun.directional_shadow_max_distance = 90.0
    add_child(sun)

func _ground_height(x: float, z: float) -> float:
    return sin(x * 0.009) * 2.4 + cos(z * 0.011) * 2.0 + sin((x + z) * 0.004) * 3.2

func _make_mat(color: Color, roughness := 0.92) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = roughness
    return m

func _build_world() -> void:
    var ground_body := StaticBody3D.new()
    ground_body.name = "GroundCollision"
    var ground_shape := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = Vector3(WORLD_SIZE, 2.0, WORLD_SIZE)
    ground_shape.shape = box
    ground_shape.position.y = -1.0
    ground_body.add_child(ground_shape)
    add_child(ground_body)

    var ground := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(WORLD_SIZE, WORLD_SIZE)
    plane.subdivide_width = 120
    plane.subdivide_depth = 120
    ground.mesh = plane
    var grass := _make_mat(Color(0.24, 0.34, 0.19))
    grass.vertex_color_use_as_albedo = false
    ground.material_override = grass
    ground.position.y = -0.05
    add_child(ground)

    var rng := RandomNumberGenerator.new()
    rng.seed = 87421
    for i in TREE_COUNT:
        var x := rng.randf_range(-WORLD_SIZE * 0.47, WORLD_SIZE * 0.47)
        var z := rng.randf_range(-WORLD_SIZE * 0.47, WORLD_SIZE * 0.47)
        if Vector2(x, z).length() < 38.0 or abs(x - sin(z * 0.004) * 70.0) < 24.0:
            continue
        _add_tree(Vector3(x, _ground_height(x, z), z), rng.randf_range(0.75, 1.5), rng)

    _add_river()
    _add_mountains()
    _add_settlement(Vector3(-260, 0, -210), 28, 1.0, rng)
    _add_settlement(Vector3(340, 0, 260), 34, 0.85, rng)
    _add_settlement(Vector3(520, 0, -440), 18, 0.75, rng)
    _add_settlement(Vector3(-570, 0, 470), 16, 0.7, rng)

func _add_tree(pos: Vector3, scale_factor: float, rng: RandomNumberGenerator) -> void:
    var trunk := MeshInstance3D.new()
    var cm := CylinderMesh.new()
    cm.top_radius = 0.22 * scale_factor
    cm.bottom_radius = 0.38 * scale_factor
    cm.height = 3.4 * scale_factor
    trunk.mesh = cm
    trunk.material_override = _make_mat(Color(0.25, 0.16, 0.09))
    trunk.position = pos + Vector3(0, 1.7 * scale_factor, 0)
    add_child(trunk)
    for j in 3:
        var crown := MeshInstance3D.new()
        var sm := SphereMesh.new()
        sm.radius = (1.7 - j * 0.25) * scale_factor
        sm.height = sm.radius * 1.8
        crown.mesh = sm
        var shades := [Color(0.10, 0.25, 0.12), Color(0.14, 0.32, 0.15), Color(0.20, 0.39, 0.18)]
        crown.material_override = _make_mat(shades[rng.randi_range(0, 2)])
        crown.position = pos + Vector3(rng.randf_range(-0.25, 0.25), (3.0 + j * 0.85) * scale_factor, rng.randf_range(-0.2, 0.2))
        crown.scale = Vector3(1.0, 1.15, 1.0)
        add_child(crown)

func _add_river() -> void:
    var water_mat := _make_mat(Color(0.08, 0.34, 0.48, 0.88), 0.22)
    water_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    water_mat.metallic = 0.12
    for i in 100:
        var z := -850.0 + i * 17.0
        var x := sin(z * 0.004) * 72.0
        var water := MeshInstance3D.new()
        var mesh := BoxMesh.new()
        mesh.size = Vector3(28, 0.18, 18)
        water.mesh = mesh
        water.material_override = water_mat
        water.position = Vector3(x, _ground_height(x, z) + 0.15, z)
        water.rotation.y = cos(z * 0.004) * 0.25
        add_child(water)

func _add_mountains() -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = 122
    for ring in 2:
        for i in 22:
            var a := TAU * float(i) / 22.0 + ring * 0.12
            var radius := 760.0 + ring * 95.0 + rng.randf_range(-30, 30)
            var h := rng.randf_range(75, 180)
            var mountain := MeshInstance3D.new()
            var mesh := PrismMesh.new()
            mesh.size = Vector3(rng.randf_range(80, 150), h, rng.randf_range(80, 150))
            mountain.mesh = mesh
            mountain.material_override = _make_mat(Color(0.29, 0.34, 0.30))
            var x := cos(a) * radius
            var z := sin(a) * radius
            mountain.position = Vector3(x, _ground_height(x, z) + h * 0.5 - 8, z)
            mountain.rotation.y = rng.randf() * TAU
            add_child(mountain)

func _add_settlement(center: Vector3, count: int, scale_factor: float, rng: RandomNumberGenerator) -> void:
    for i in count:
        var angle := float(i) * 2.399
        var radius := 18.0 + float(i % 6) * 13.0
        var x := center.x + cos(angle) * radius
        var z := center.z + sin(angle) * radius
        var w := rng.randf_range(8.0, 13.0) * scale_factor
        var h := rng.randf_range(5.0, 10.0) * scale_factor
        var d := rng.randf_range(8.0, 12.0) * scale_factor
        var house := MeshInstance3D.new()
        var body := BoxMesh.new()
        body.size = Vector3(w, h, d)
        house.mesh = body
        house.material_override = _make_mat([Color(0.55,0.48,0.36), Color(0.58,0.58,0.49), Color(0.43,0.51,0.48)][i % 3])
        house.position = Vector3(x, _ground_height(x, z) + h * 0.5, z)
        add_child(house)
        var roof := MeshInstance3D.new()
        var roof_mesh := PrismMesh.new()
        roof_mesh.size = Vector3(w * 1.2, h * 0.45, d * 1.2)
        roof.mesh = roof_mesh
        roof.material_override = _make_mat(Color(0.24, 0.20, 0.17))
        roof.position = house.position + Vector3(0, h * 0.62, 0)
        add_child(roof)

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.42
    capsule.height = 1.9
    collision.shape = capsule
    collision.position.y = 0.95
    player.add_child(collision)
    add_child(player)

    var torso := MeshInstance3D.new()
    var torso_mesh := CapsuleMesh.new()
    torso_mesh.radius = 0.42
    torso_mesh.height = 1.05
    torso.mesh = torso_mesh
    torso.material_override = _make_mat(Color(0.12, 0.34, 0.30))
    torso.position.y = 1.25
    player.add_child(torso)

    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.24
    head_mesh.height = 0.48
    head.mesh = head_mesh
    head.material_override = _make_mat(Color(0.76, 0.59, 0.44))
    head.position.y = 2.02
    player.add_child(head)

    var hair := MeshInstance3D.new()
    var hair_mesh := SphereMesh.new()
    hair_mesh.radius = 0.25
    hair_mesh.height = 0.24
    hair.mesh = hair_mesh
    hair.material_override = _make_mat(Color(0.12, 0.10, 0.08))
    hair.position = Vector3(0, 2.19, 0)
    player.add_child(hair)

    for side in [-1.0, 1.0]:
        var leg := _make_limb(0.15, 0.78, Color(0.16, 0.21, 0.24))
        leg.position = Vector3(side * 0.19, 0.48, 0)
        player.add_child(leg)
        limbs.append(leg)
        var arm := _make_limb(0.11, 0.65, Color(0.68, 0.53, 0.40))
        arm.position = Vector3(side * 0.48, 1.35, 0)
        player.add_child(arm)
        limbs.append(arm)

    pivot = Node3D.new()
    pivot.position = Vector3(0, 1.5, 0)
    player.add_child(pivot)
    camera = Camera3D.new()
    camera.position = Vector3(0, 3.3, 7.2)
    camera.current = true
    pivot.add_child(camera)
    player.position = Vector3(0, 0.2, 8)

func _make_limb(radius: float, height: float, color: Color) -> MeshInstance3D:
    var limb := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = radius
    mesh.height = height
    limb.mesh = mesh
    limb.material_override = _make_mat(color)
    return limb

func _build_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    touch_ui = Control.new()
    touch_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    touch_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
    layer.add_child(touch_ui)

    joy_base = ColorRect.new()
    joy_base.color = Color(0.1, 0.2, 0.18, 0.42)
    joy_base.size = Vector2(150, 150)
    joy_base.position = Vector2(34, -184)
    joy_base.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    touch_ui.add_child(joy_base)
    joy_knob = ColorRect.new()
    joy_knob.color = Color(0.65, 0.9, 0.78, 0.9)
    joy_knob.size = Vector2(58, 58)
    joy_knob.position = Vector2(46, 46)
    joy_base.add_child(joy_knob)

    var jump_btn := _make_button("JUMP", Vector2(-132, -184))
    jump_btn.pressed.connect(_jump)
    var run_btn := _make_button("RUN", Vector2(-132, -92))
    run_btn.button_down.connect(func(): running = true)
    run_btn.button_up.connect(func(): running = false)
    hint = Label.new()
    hint.text = "DRAG RIGHT SIDE TO LOOK AROUND"
    hint.position = Vector2(20, 18)
    hint.add_theme_font_size_override("font_size", 17)
    hint.add_theme_color_override("font_color", Color.WHITE)
    touch_ui.add_child(hint)

func _make_button(text_value: String, offset: Vector2) -> Button:
    var b := Button.new()
    b.text = text_value
    b.size = Vector2(104, 72)
    b.position = offset
    b.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    b.add_theme_font_size_override("font_size", 20)
    b.add_theme_color_override("font_color", Color.WHITE)
    b.add_theme_stylebox_override("normal", _button_style(Color(0.05, 0.34, 0.27, 0.92)))
    b.add_theme_stylebox_override("pressed", _button_style(Color(0.12, 0.52, 0.38, 1.0)))
    touch_ui.add_child(b)
    return b

func _button_style(color: Color) -> StyleBoxFlat:
    var st := StyleBoxFlat.new()
    st.bg_color = color
    st.corner_radius_top_left = 18
    st.corner_radius_top_right = 18
    st.corner_radius_bottom_left = 18
    st.corner_radius_bottom_right = 18
    st.border_width_left = 2
    st.border_width_right = 2
    st.border_width_top = 2
    st.border_width_bottom = 2
    st.border_color = Color(0.55, 0.85, 0.72, 0.8)
    return st

func _input(event: InputEvent) -> void:
    var view_size := get_viewport().get_visible_rect().size
    if event is InputEventScreenTouch:
        if event.pressed:
            if event.position.x < view_size.x * 0.42 and event.position.y > view_size.y * 0.52:
                joy_touch = event.index
                joy_origin = event.position
                _update_joystick(event.position)
            elif event.position.x > view_size.x * 0.42:
                look_touch = event.index
        else:
            if event.index == joy_touch:
                joy_touch = -1
                joy_vector = Vector2.ZERO
                joy_knob.position = Vector2(46, 46)
            if event.index == look_touch:
                look_touch = -1
    elif event is InputEventScreenDrag:
        if event.index == joy_touch:
            _update_joystick(event.position)
        elif event.index == look_touch:
            yaw -= event.relative.x * 0.006
            pitch = clamp(pitch - event.relative.y * 0.004, -0.75, 0.22)
            pivot.rotation = Vector3(pitch, yaw, 0)
    elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
        yaw -= event.relative.x * 0.006
        pitch = clamp(pitch - event.relative.y * 0.004, -0.75, 0.22)
        pivot.rotation = Vector3(pitch, yaw, 0)

func _update_joystick(pos: Vector2) -> void:
    var delta := pos - (joy_origin if joy_touch >= 0 else joy_base.global_position + joy_base.size * 0.5)
    joy_vector = Vector2(delta.x, -delta.y).limit_length(55.0) / 55.0
    joy_knob.position = Vector2(46, 46) + delta.limit_length(55.0) / 55.0 * 48.0

func _jump() -> void:
    if player.is_on_floor():
        player.velocity.y = 6.5

func _process(delta: float) -> void:
    elapsed += delta
    var phase := fposmod(elapsed / 420.0, 1.0)
    var sun_angle := phase * TAU - PI * 0.5
    var daylight: float = clampf((sin(sun_angle) + 0.10) / 0.55, 0.0, 1.0)
    sun.rotation_degrees = Vector3(-sin(sun_angle) * 65.0, phase * 360.0, 0)
    sun.light_energy = 0.12 + daylight * 1.35
    sun.light_color = Color(1.0, 0.67 + daylight * 0.30, 0.48 + daylight * 0.50)
    sky_mat.sky_top_color = Color(0.015, 0.025, 0.07).lerp(Color(0.12, 0.34, 0.58), daylight)
    sky_mat.sky_horizon_color = Color(0.08, 0.10, 0.17).lerp(Color(0.68, 0.78, 0.77), daylight)
    if hint:
        hint.text = "DAY" if daylight > 0.5 else "NIGHT"

func _physics_process(delta: float) -> void:
    var keyboard := Vector2(
        Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"),
        Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
    )
    var input_vec := joy_vector if joy_vector.length() > 0.05 else keyboard
    var forward := -pivot.global_basis.z
    var right := pivot.global_basis.x
    var direction := (right * input_vec.x + forward * input_vec.y).normalized()
    var speed := 9.0 if running else 5.2
    if direction.length() > 0.05:
        player.velocity.x = direction.x * speed
        player.velocity.z = direction.z * speed
        player.rotation.y = lerp_angle(player.rotation.y, atan2(-direction.x, -direction.z), delta * 9.0)
        for i in limbs.size():
            limbs[i].rotation.x = sin(Time.get_ticks_msec() * 0.009 + (PI if i % 2 else 0.0)) * 0.48
    else:
        player.velocity.x = move_toward(player.velocity.x, 0.0, 18.0 * delta)
        player.velocity.z = move_toward(player.velocity.z, 0.0, 18.0 * delta)
        for limb in limbs:
            limb.rotation.x = move_toward(limb.rotation.x, 0.0, delta * 3.0)
    if not player.is_on_floor():
        player.velocity.y -= 19.0 * delta
    else:
        player.velocity.y = maxf(player.velocity.y, 0.0)
    player.move_and_slide()
    player.position.x = clamp(player.position.x, -WORLD_SIZE * 0.48, WORLD_SIZE * 0.48)
    player.position.z = clamp(player.position.z, -WORLD_SIZE * 0.48, WORLD_SIZE * 0.48)
