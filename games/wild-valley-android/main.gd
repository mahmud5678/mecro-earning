extends Node3D

class WorldMapView extends Control:
    var player_position: Vector3 = Vector3.ZERO
    const MAP_SIZE := 2600.0

    func _map_point(world_x: float, world_z: float, center: Vector2, map_scale: float) -> Vector2:
        return center + Vector2(world_x, -world_z) * map_scale

    func _draw() -> void:
        var side := minf(size.x - 34.0, size.y - 34.0)
        var map_scale := side / MAP_SIZE
        var center := size * 0.5
        var map_rect := Rect2(center - Vector2(MAP_SIZE, MAP_SIZE) * map_scale * 0.5, Vector2(MAP_SIZE, MAP_SIZE) * map_scale)
        var font := ThemeDB.fallback_font

        # Premium atlas-style background and map frame
        draw_rect(Rect2(Vector2.ZERO, size), Color(0.035, 0.055, 0.052, 1.0))
        draw_rect(map_rect.grow(7.0), Color(0.10, 0.15, 0.13, 1.0))
        draw_rect(map_rect, Color(0.24, 0.34, 0.22, 1.0))
        draw_rect(map_rect, Color(0.69, 0.75, 0.59, 1.0), false, 2.0)

        # Fine coordinate grid
        for i in range(-1200, 1201, 200):
            var gx1 := _map_point(float(i), -1300.0, center, map_scale)
            var gx2 := _map_point(float(i), 1300.0, center, map_scale)
            var gz1 := _map_point(-1300.0, float(i), center, map_scale)
            var gz2 := _map_point(1300.0, float(i), center, map_scale)
            draw_line(gx1, gx2, Color(0.78, 0.84, 0.68, 0.10), 1.0)
            draw_line(gz1, gz2, Color(0.78, 0.84, 0.68, 0.10), 1.0)

        # Soft terrain zones
        var forest_centers := [Vector2(-650, 420), Vector2(-720, -420), Vector2(700, 360), Vector2(650, -350), Vector2(-80, 850)]
        for forest in forest_centers:
            var fp := _map_point(forest.x, forest.y, center, map_scale)
            draw_circle(fp, 58.0 * map_scale, Color(0.12, 0.27, 0.15, 0.42))
            for tree_i in 9:
                var offset := Vector2(cos(tree_i * 2.4), sin(tree_i * 2.4)) * (18.0 + float(tree_i % 3) * 10.0) * map_scale
                draw_circle(fp + offset, maxf(1.4, 5.0 * map_scale), Color(0.30, 0.43, 0.25, 0.9))

        # Mountain ranges with contour rings and peak symbols
        for i in 44:
            var angle := TAU * float(i) / 44.0
            var radius := 850.0 + float(i % 3) * 42.0
            var mountain_pos := _map_point(cos(angle) * radius, sin(angle) * radius, center, map_scale)
            var peak_radius := maxf(3.0, 24.0 * map_scale)
            draw_circle(mountain_pos, peak_radius * 1.55, Color(0.29, 0.36, 0.30, 0.34))
            draw_arc(mountain_pos, peak_radius * 1.55, 0.0, TAU, 24, Color(0.72, 0.77, 0.64, 0.32), 1.0)
            draw_colored_polygon(PackedVector2Array([mountain_pos + Vector2(0, -peak_radius), mountain_pos + Vector2(peak_radius, peak_radius * 0.65), mountain_pos + Vector2(-peak_radius, peak_radius * 0.65)]), Color(0.52, 0.58, 0.49, 1.0))
            draw_line(mountain_pos + Vector2(0, -peak_radius), mountain_pos + Vector2(0, peak_radius * 0.65), Color(0.84, 0.86, 0.72, 0.75), 1.0)

        # Curving river with dark banks and bright water
        var river_points := PackedVector2Array()
        for i in 101:
            var z := -850.0 + float(i) * 17.0
            var x := sin(z * 0.004) * 72.0
            river_points.append(_map_point(x, z, center, map_scale))
        for i in range(1, river_points.size()):
            draw_line(river_points[i - 1], river_points[i], Color(0.055, 0.23, 0.29, 1.0), maxf(4.0, 17.0 * map_scale), true)
            draw_line(river_points[i - 1], river_points[i], Color(0.13, 0.56, 0.75, 1.0), maxf(2.0, 10.0 * map_scale), true)
            draw_line(river_points[i - 1] + Vector2(0, -1), river_points[i] + Vector2(0, -1), Color(0.54, 0.82, 0.88, 0.55), 1.0, true)

        # Main roads: dark casing, pale surface, center dashes
        var road_pairs := [
            [Vector2(-900, 0), Vector2(900, 0)],
            [Vector2(-260, -210), Vector2(340, 260)],
            [Vector2(340, 260), Vector2(760, 430)],
            [Vector2(520, -440), Vector2(500, -680)],
            [Vector2(-570, 470), Vector2(-820, -500)]
        ]
        for pair in road_pairs:
            var a := _map_point(pair[0].x, pair[0].y, center, map_scale)
            var b := _map_point(pair[1].x, pair[1].y, center, map_scale)
            draw_line(a, b, Color(0.12, 0.14, 0.12, 1.0), maxf(4.0, 12.0 * map_scale), true)
            draw_line(a, b, Color(0.72, 0.67, 0.52, 1.0), maxf(2.0, 7.0 * map_scale), true)
            var segments := 16
            for dash_i in range(0, segments, 2):
                var p1 := a.lerp(b, float(dash_i) / segments)
                var p2 := a.lerp(b, float(dash_i + 1) / segments)
                draw_line(p1, p2, Color(0.96, 0.88, 0.66, 0.8), 1.0, true)

        # Airport runway and harbor basin
        var runway_a := _map_point(285, -720, center, map_scale)
        var runway_b := _map_point(755, -720, center, map_scale)
        draw_line(runway_a, runway_b, Color(0.13, 0.15, 0.15, 1.0), maxf(5.0, 25.0 * map_scale), true)
        draw_line(runway_a, runway_b, Color(0.77, 0.80, 0.77, 1.0), maxf(3.0, 19.0 * map_scale), true)
        for runway_i in 9:
            var mark_pos := runway_a.lerp(runway_b, float(runway_i + 1) / 10.0)
            draw_line(mark_pos + Vector2(0, -3), mark_pos + Vector2(0, 3), Color(0.97, 0.97, 0.88, 0.9), 1.0)
        var harbor := _map_point(-850, 760, center, map_scale)
        draw_circle(harbor, maxf(7.0, 57.0 * map_scale), Color(0.07, 0.32, 0.43, 1.0))
        draw_arc(harbor, maxf(7.0, 57.0 * map_scale), 0.0, TAU, 32, Color(0.38, 0.70, 0.76, 0.8), 1.5)

        # Settlement areas and premium location pins
        var locations := [
            {"pos": Vector2(-260, -210), "name": "GREENFIELD", "sub": "VILLAGE"},
            {"pos": Vector2(340, 260), "name": "RIVER TOWN", "sub": "MARKET"},
            {"pos": Vector2(520, -680), "name": "AIRPORT", "sub": "RUNWAY"},
            {"pos": Vector2(-850, 760), "name": "SOUTH HARBOR", "sub": "DOCK"},
            {"pos": Vector2(760, 430), "name": "EAST SETTLEMENT", "sub": "HOMES"},
            {"pos": Vector2(-820, -500), "name": "HIGHLAND", "sub": "OUTPOST"}
        ]
        for place in locations:
            var p: Vector2 = place["pos"]
            var marker := _map_point(p.x, p.y, center, map_scale)
            draw_circle(marker, 10.0, Color(0.08, 0.12, 0.09, 0.9))
            draw_circle(marker, 7.0, Color(0.96, 0.72, 0.28, 1.0))
            draw_circle(marker, 3.0, Color(1.0, 0.94, 0.70, 1.0))
            var label_pos := marker + Vector2(12, -7)
            var label_text: String = place["name"]
            draw_string(font, label_pos + Vector2(1, 1), label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.04, 0.07, 0.05, 0.9))
            draw_string(font, label_pos, label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1.0, 0.94, 0.75, 1.0))

        # North compass
        var compass := Vector2(size.x - 38.0, 38.0)
        draw_circle(compass, 20.0, Color(0.07, 0.11, 0.10, 0.88))
        draw_arc(compass, 16.0, 0.0, TAU, 24, Color(0.75, 0.82, 0.68, 0.9), 1.2)
        draw_colored_polygon(PackedVector2Array([compass + Vector2(0, -13), compass + Vector2(-5, 5), compass + Vector2(0, 2), compass + Vector2(5, 5)]), Color(0.95, 0.36, 0.25, 1.0))
        draw_string(font, compass + Vector2(-5, -24), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)

        # Live player position and subtle locator ring
        var player_dot := _map_point(player_position.x, player_position.z, center, map_scale)
        draw_arc(player_dot, 15.0, 0.0, TAU, 32, Color(1.0, 0.94, 0.78, 0.9), 2.0)
        draw_circle(player_dot, 9.0, Color(1.0, 1.0, 1.0, 1.0))
        draw_circle(player_dot, 5.5, Color(0.92, 0.16, 0.13, 1.0))
        draw_string(font, player_dot + Vector2(12, 5), "YOU", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)

        # Scale and coordinate footer
        var scale_y := size.y - 18.0
        draw_line(Vector2(18, scale_y), Vector2(78, scale_y), Color(0.93, 0.90, 0.74, 1.0), 2.0)
        draw_line(Vector2(18, scale_y - 4), Vector2(18, scale_y + 4), Color(0.93, 0.90, 0.74, 1.0), 2.0)
        draw_line(Vector2(78, scale_y - 4), Vector2(78, scale_y + 4), Color(0.93, 0.90, 0.74, 1.0), 2.0)
        draw_string(font, Vector2(86, scale_y + 5), "500 m", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.86, 0.91, 0.78, 1.0))
        draw_string(font, Vector2(size.x - 165, scale_y + 5), "WORLD ATLAS  /  01", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.66, 0.76, 0.65, 1.0))

const WORLD_SIZE := 2600.0
const TREE_COUNT := 760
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
var drive_target: Node3D
var driving := false
var vehicle_speed := 0.0
var vehicle_label: Label
var world_environment: WorldEnvironment
var game_environment: Environment
var mission_label: Label
var talk_label: Label
var npcs: Array[Node3D] = []
var mission_active := false
var mission_index := -1
var mission_target := Vector3.ZERO
var mission_completed := 0
var weather_rain := false
var weather_time := 0.0
var map_overlay: Control
var map_view: WorldMapView

func _ready() -> void:
    _build_environment()
    _build_world()
    _build_player()
    _build_ui()
    Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _build_environment() -> void:
    var env := WorldEnvironment.new()
    var e := Environment.new()
    world_environment = env
    game_environment = e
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
    _add_settlement(Vector3(760, 0, 430), 24, 0.82, rng)
    _add_settlement(Vector3(-820, 0, -500), 22, 0.78, rng)
    _add_roads()
    _add_airport()
    _add_harbor()
    _add_showcase_vehicles()
    _add_npcs()
    _add_landmark_signs()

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
    var drive_btn := _make_button("DRIVE", Vector2(-132, -270))
    drive_btn.pressed.connect(_toggle_driving)
    var weather_btn := _make_button("WEATHER", Vector2(-252, -270))
    weather_btn.pressed.connect(_toggle_weather)
    var talk_btn := _make_button("TALK", Vector2(-252, -184))
    talk_btn.pressed.connect(_talk_to_nearest_npc)
    mission_label = Label.new()
    mission_label.text = "MISSION: Find a person in a town and talk to them"
    mission_label.position = Vector2(20, 76)
    mission_label.add_theme_font_size_override("font_size", 15)
    mission_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.36))
    touch_ui.add_child(mission_label)
    talk_label = Label.new()
    talk_label.text = "Explore the valley to find people"
    talk_label.position = Vector2(20, 104)
    talk_label.add_theme_font_size_override("font_size", 14)
    talk_label.add_theme_color_override("font_color", Color.WHITE)
    touch_ui.add_child(talk_label)
    vehicle_label = Label.new()
    vehicle_label.text = "Walk near the red car and tap DRIVE"
    vehicle_label.position = Vector2(20, 48)
    vehicle_label.add_theme_font_size_override("font_size", 15)
    vehicle_label.add_theme_color_override("font_color", Color.WHITE)
    touch_ui.add_child(vehicle_label)
    hint = Label.new()
    hint.text = "DRAG RIGHT SIDE TO LOOK AROUND"
    hint.position = Vector2(20, 18)
    hint.add_theme_font_size_override("font_size", 17)
    hint.add_theme_color_override("font_color", Color.WHITE)
    touch_ui.add_child(hint)

    var map_btn := _make_button("MAP", Vector2(-252, -92))
    map_btn.pressed.connect(_toggle_map)
    _build_map_overlay(layer)

func _build_map_overlay(layer: CanvasLayer) -> void:
    map_overlay = Control.new()
    map_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    map_overlay.visible = false
    map_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
    layer.add_child(map_overlay)

    var backdrop := ColorRect.new()
    backdrop.color = Color(0.015, 0.025, 0.025, 0.96)
    backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    map_overlay.add_child(backdrop)

    var title := Label.new()
    title.text = "WILD VALLEY  •  FULL WORLD MAP"
    title.position = Vector2(22, 12)
    title.add_theme_font_size_override("font_size", 20)
    title.add_theme_color_override("font_color", Color(0.95, 0.88, 0.56))
    map_overlay.add_child(title)

    var close_btn := Button.new()
    close_btn.text = "CLOSE  X"
    close_btn.size = Vector2(112, 48)
    close_btn.position = Vector2(-130, 8)
    close_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
    close_btn.pressed.connect(_toggle_map)
    map_overlay.add_child(close_btn)

    map_view = WorldMapView.new()
    map_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    map_view.offset_left = 14
    map_view.offset_top = 66
    map_view.offset_right = -14
    map_view.offset_bottom = -58
    map_overlay.add_child(map_view)

    var legend := Label.new()
    legend.text = "RED = YOU     GOLD = TOWNS     BLUE = RIVER / HARBOR     GREY = MOUNTAINS"
    legend.position = Vector2(18, -48)
    legend.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    legend.add_theme_font_size_override("font_size", 12)
    legend.add_theme_color_override("font_color", Color(0.88, 0.93, 0.86))
    map_overlay.add_child(legend)

func _toggle_map() -> void:
    if map_overlay == null:
        return
    map_overlay.visible = not map_overlay.visible
    joy_vector = Vector2.ZERO
    joy_touch = -1
    look_touch = -1
    if map_overlay.visible:
        map_view.player_position = player.global_position
        map_view.queue_redraw()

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
    if map_overlay != null and map_overlay.visible:
        return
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

func _set_player_model_visible(show_model: bool) -> void:
    for child in player.get_children():
        if child is MeshInstance3D:
            child.visible = show_model
    for limb in limbs:
        limb.visible = show_model

func _toggle_weather() -> void:
    weather_rain = not weather_rain
    if weather_rain:
        game_environment.fog_density = 0.0032
        game_environment.fog_light_color = Color(0.30, 0.38, 0.43)
        sun.light_energy = 0.48
        vehicle_label.text = "WEATHER: CLOUDY / RAIN MODE"
    else:
        game_environment.fog_density = 0.0015
        game_environment.fog_light_color = Color(0.62, 0.72, 0.68)
        vehicle_label.text = "WEATHER: CLEAR"

func _add_npcs() -> void:
    _create_npc(Vector3(0, 0, 18), "Guide")
    _create_npc(Vector3(-260, 0, -175), "Farmer")
    _create_npc(Vector3(340, 0, 295), "Fisher")
    _create_npc(Vector3(520, 0, -625), "Pilot")
    _create_npc(Vector3(-850, 0, 640), "Harbor Master")

func _create_npc(pos: Vector3, role: String) -> void:
    var npc := Node3D.new()
    npc.name = role.replace(" ", "") + "NPC"
    npc.position = Vector3(pos.x, _ground_height(pos.x, pos.z), pos.z)
    add_child(npc)
    var shirt := MeshInstance3D.new()
    var torso_mesh := CapsuleMesh.new()
    torso_mesh.radius = 0.42
    torso_mesh.height = 1.15
    shirt.mesh = torso_mesh
    shirt.material_override = _make_mat(Color(0.18, 0.38, 0.68))
    shirt.position.y = 1.1
    npc.add_child(shirt)
    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.27
    head.mesh = head_mesh
    head.material_override = _make_mat(Color(0.72, 0.53, 0.39))
    head.position.y = 1.95
    npc.add_child(head)
    var marker := Label3D.new()
    marker.text = role + "  •  TALK"
    marker.font_size = 28
    marker.position.y = 2.65
    marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    marker.modulate = Color(1.0, 0.92, 0.55)
    npc.add_child(marker)
    npcs.append(npc)

func _talk_to_nearest_npc() -> void:
    if driving:
        talk_label.text = "Exit the car before talking"
        return
    var npc := _nearest_npc()
    if npc == null:
        talk_label.text = "No one nearby. Find an NPC in a town."
        return
    if mission_active:
        talk_label.text = "Finish your current mission first."
        return
    mission_index = (mission_completed % 4)
    mission_active = true
    match mission_index:
        0:
            mission_target = Vector3(-260, 0, -210)
            mission_label.text = "MISSION: Visit Greenfield Village"
            talk_label.text = "Guide: Go to Greenfield Village and report back."
        1:
            mission_target = Vector3(340, 0, 260)
            mission_label.text = "MISSION: Reach River Town"
            talk_label.text = "Farmer: Take the road and reach River Town."
        2:
            mission_target = Vector3(520, 0, -720)
            mission_label.text = "MISSION: Visit Wild Valley Airport"
            talk_label.text = "Pilot: Visit the airport runway."
        _:
            mission_target = Vector3(-850, 0, 760)
            mission_label.text = "MISSION: Reach South Harbor"
            talk_label.text = "Harbor Master: Head to South Harbor."
    talk_label.text += "  Mission started!"

func _nearest_npc() -> Node3D:
    var nearest: Node3D = null
    var nearest_distance := 14.0
    for npc in npcs:
        var d := player.global_position.distance_to(npc.global_position)
        if d < nearest_distance:
            nearest_distance = d
            nearest = npc
    return nearest

func _check_mission_progress() -> void:
    if not mission_active or driving:
        return
    if player.global_position.distance_to(mission_target) < 28.0:
        mission_active = false
        mission_completed += 1
        mission_label.text = "MISSION COMPLETE! Completed: %d" % mission_completed
        talk_label.text = "Return to an NPC to receive your next mission."

func _add_landmark_signs() -> void:
    _add_sign(Vector3(-260, 0, -155), "GREENFIELD VILLAGE")
    _add_sign(Vector3(340, 0, 310), "RIVER TOWN")
    _add_sign(Vector3(520, 0, -610), "WILD VALLEY AIRPORT")
    _add_sign(Vector3(-850, 0, 630), "SOUTH HARBOR")

func _add_sign(pos: Vector3, caption: String) -> void:
    var post := MeshInstance3D.new()
    var post_mesh := BoxMesh.new()
    post_mesh.size = Vector3(0.35, 3.2, 0.35)
    post.mesh = post_mesh
    post.material_override = _make_mat(Color(0.22, 0.16, 0.10))
    post.position = Vector3(pos.x, 1.6, pos.z)
    add_child(post)
    var board := MeshInstance3D.new()
    var board_mesh := BoxMesh.new()
    board_mesh.size = Vector3(8.5, 1.5, 0.35)
    board.mesh = board_mesh
    board.material_override = _make_mat(Color(0.08, 0.25, 0.18))
    board.position = post.position + Vector3(0, 1.6, 0)
    add_child(board)
    var label := Label3D.new()
    label.text = caption
    label.font_size = 30
    label.position = board.position + Vector3(0, 0, 0.22)
    label.modulate = Color(1.0, 0.94, 0.72)
    label.pixel_size = 0.012
    add_child(label)

func _toggle_driving() -> void:
    if not driving:
        if player.global_position.distance_to(drive_target.global_position) < 18.0:
            driving = true
            _set_player_model_visible(false)
            vehicle_label.text = "DRIVING • DRIVE to exit"
        else:
            vehicle_label.text = "Go closer to the red car first"
    else:
        driving = false
        _set_player_model_visible(true)
        player.global_position = drive_target.global_position + Vector3(0, 0, 4)
        vehicle_speed = 0.0
        vehicle_label.text = "Walk near the red car and tap DRIVE"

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
    _check_mission_progress()
    if map_view != null and map_overlay.visible:
        map_view.player_position = player.global_position
        map_view.queue_redraw()

func _physics_process(delta: float) -> void:
    var keyboard := Vector2(
        Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"),
        Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
    )
    var input_vec := joy_vector if joy_vector.length() > 0.05 else keyboard
    if driving:
        var steer := input_vec.x
        var throttle := -input_vec.y
        vehicle_speed = move_toward(vehicle_speed, throttle * 24.0, 16.0 * delta)
        drive_target.rotation.y -= steer * delta * (0.8 + absf(vehicle_speed) * 0.035)
        drive_target.position += -drive_target.global_basis.z * vehicle_speed * delta
        drive_target.position.y = _ground_height(drive_target.position.x, drive_target.position.z)
        player.global_position = drive_target.global_position
        return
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


func _add_road_segment(start: Vector3, finish: Vector3, width: float, color: Color) -> void:
    var mid := (start + finish) * 0.5
    var length := Vector2(finish.x - start.x, finish.z - start.z).length()
    var road := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = Vector3(width, 0.22, length)
    road.mesh = mesh
    road.material_override = _make_mat(color, 0.98)
    road.position = Vector3(mid.x, _ground_height(mid.x, mid.z) + 0.08, mid.z)
    road.rotation.y = atan2(finish.x - start.x, finish.z - start.z)
    add_child(road)
    var stripe := MeshInstance3D.new()
    var stripe_mesh := BoxMesh.new()
    stripe_mesh.size = Vector3(0.32, 0.025, maxf(2.0, length - 8.0))
    stripe.mesh = stripe_mesh
    stripe.material_override = _make_mat(Color(0.88, 0.82, 0.57))
    stripe.position = road.position + Vector3(0, 0.13, 0)
    stripe.rotation.y = road.rotation.y
    add_child(stripe)

func _add_roads() -> void:
    var asphalt := Color(0.105, 0.12, 0.115)
    _add_road_segment(Vector3(-900, 0, 0), Vector3(900, 0, 0), 15.0, asphalt)
    _add_road_segment(Vector3(-260, 0, -210), Vector3(340, 0, 260), 11.0, asphalt)
    _add_road_segment(Vector3(340, 0, 260), Vector3(760, 0, 430), 10.0, asphalt)
    _add_road_segment(Vector3(520, 0, -440), Vector3(500, 0, -680), 10.0, asphalt)
    _add_road_segment(Vector3(-570, 0, 470), Vector3(-820, 0, -500), 9.0, asphalt)

func _add_airport() -> void:
    var runway := MeshInstance3D.new()
    var runway_mesh := BoxMesh.new()
    runway_mesh.size = Vector3(470, 0.5, 58)
    runway.mesh = runway_mesh
    runway.material_override = _make_mat(Color(0.12, 0.13, 0.13))
    runway.position = Vector3(520, _ground_height(520, -720) + 0.25, -720)
    add_child(runway)
    for x_offset in [-220.0, 220.0]:
        var threshold := MeshInstance3D.new()
        var mark := BoxMesh.new()
        mark.size = Vector3(3, 0.04, 22)
        threshold.mesh = mark
        threshold.material_override = _make_mat(Color(0.92, 0.92, 0.86))
        threshold.position = runway.position + Vector3(x_offset, 0.28, 0)
        add_child(threshold)
    for i in 19:
        var dash := MeshInstance3D.new()
        var dm := BoxMesh.new()
        dm.size = Vector3(2.0, 0.04, 13.0)
        dash.mesh = dm
        dash.material_override = _make_mat(Color(0.95, 0.94, 0.82))
        dash.position = runway.position + Vector3(-175.0 + i * 19.0, 0.28, 0)
        add_child(dash)
    var terminal := MeshInstance3D.new()
    var terminal_mesh := BoxMesh.new()
    terminal_mesh.size = Vector3(92, 12, 28)
    terminal.mesh = terminal_mesh
    terminal.material_override = _make_mat(Color(0.48, 0.54, 0.55), 0.55)
    terminal.position = Vector3(520, runway.position.y + 6.0, -665)
    add_child(terminal)
    var glass := MeshInstance3D.new()
    var glass_mesh := BoxMesh.new()
    glass_mesh.size = Vector3(72, 5, 0.35)
    glass.mesh = glass_mesh
    glass.material_override = _make_mat(Color(0.10, 0.34, 0.43, 0.78), 0.2)
    glass.position = terminal.position + Vector3(0, 0.5, 14.2)
    add_child(glass)
    _add_airplane(Vector3(420, runway.position.y + 2.2, -720))

func _add_airplane(pos: Vector3) -> void:
    var plane_root := Node3D.new()
    plane_root.position = pos
    add_child(plane_root)
    var white := _make_mat(Color(0.83, 0.86, 0.85), 0.42)
    var dark := _make_mat(Color(0.12, 0.25, 0.34), 0.3)
    var fuselage := MeshInstance3D.new()
    var fm := CylinderMesh.new()
    fm.top_radius = 1.35
    fm.bottom_radius = 1.35
    fm.height = 23.0
    fuselage.mesh = fm
    fuselage.material_override = white
    fuselage.rotation.z = PI * 0.5
    plane_root.add_child(fuselage)
    var wing := MeshInstance3D.new()
    var wm := BoxMesh.new()
    wm.size = Vector3(3.0, 0.28, 31.0)
    wing.mesh = wm
    wing.material_override = white
    wing.position = Vector3(0, -0.2, 0)
    plane_root.add_child(wing)
    var tail := MeshInstance3D.new()
    var tm := BoxMesh.new()
    tm.size = Vector3(2.0, 0.22, 10.0)
    tail.mesh = tm
    tail.material_override = white
    tail.position = Vector3(9.5, 0.4, 0)
    plane_root.add_child(tail)
    var fin := MeshInstance3D.new()
    var finm := BoxMesh.new()
    finm.size = Vector3(5.0, 4.0, 0.35)
    fin.mesh = finm
    fin.material_override = dark
    fin.position = Vector3(9.5, 2.0, 0)
    plane_root.add_child(fin)

func _add_harbor() -> void:
    var water := MeshInstance3D.new()
    var wm := BoxMesh.new()
    wm.size = Vector3(300, 0.5, 180)
    water.mesh = wm
    water.material_override = _make_mat(Color(0.035, 0.25, 0.36, 0.92), 0.18)
    water.position = Vector3(-850, -0.2, 760)
    add_child(water)
    var dock := MeshInstance3D.new()
    var dm := BoxMesh.new()
    dm.size = Vector3(105, 1.2, 13)
    dock.mesh = dm
    dock.material_override = _make_mat(Color(0.30, 0.22, 0.14))
    dock.position = Vector3(-850, 0.7, 665)
    add_child(dock)
    var boat := MeshInstance3D.new()
    var bm := BoxMesh.new()
    bm.size = Vector3(34, 4.5, 9)
    boat.mesh = bm
    boat.material_override = _make_mat(Color(0.82, 0.84, 0.80), 0.38)
    boat.position = Vector3(-850, 1.7, 750)
    add_child(boat)
    var cabin := MeshInstance3D.new()
    var cm := BoxMesh.new()
    cm.size = Vector3(11, 5, 7)
    cabin.mesh = cm
    cabin.material_override = _make_mat(Color(0.88, 0.88, 0.82))
    cabin.position = boat.position + Vector3(0, 4.5, 0)
    add_child(cabin)

func _add_showcase_vehicles() -> void:
    drive_target = _add_car(Vector3(25, 0, 20), Color(0.62, 0.12, 0.08))
    _add_car(Vector3(42, 0, 20), Color(0.12, 0.22, 0.58))
    _add_bike(Vector3(58, 0, 20))
    
func _add_car(pos: Vector3, paint: Color) -> Node3D:
    var root := Node3D.new()
    root.position = Vector3(pos.x, _ground_height(pos.x, pos.z), pos.z)
    add_child(root)
    var body := MeshInstance3D.new()
    var bm := BoxMesh.new()
    bm.size = Vector3(5.0, 1.35, 2.35)
    body.mesh = bm
    body.material_override = _make_mat(paint, 0.35)
    body.position.y = 1.0
    root.add_child(body)
    var cabin := MeshInstance3D.new()
    var cm := BoxMesh.new()
    cm.size = Vector3(2.6, 1.0, 2.0)
    cabin.mesh = cm
    cabin.material_override = _make_mat(Color(0.12, 0.22, 0.27, 0.82), 0.2)
    cabin.position = Vector3(-0.25, 2.05, 0)
    root.add_child(cabin)
    for x in [-1.6, 1.6]:
        for z in [-1.22, 1.22]:
            var wheel := MeshInstance3D.new()
            var w := CylinderMesh.new()
            w.top_radius = 0.48
            w.bottom_radius = 0.48
            w.height = 0.28
            wheel.mesh = w
            wheel.material_override = _make_mat(Color(0.035, 0.04, 0.04))
            wheel.rotation.x = PI * 0.5
            wheel.position = Vector3(x, 0.55, z)
            root.add_child(wheel)
    return root

func _add_bike(pos: Vector3) -> void:
    var root := Node3D.new()
    root.position = Vector3(pos.x, _ground_height(pos.x, pos.z), pos.z)
    add_child(root)
    var frame := MeshInstance3D.new()
    var fm := BoxMesh.new()
    fm.size = Vector3(2.5, 0.28, 0.35)
    frame.mesh = fm
    frame.material_override = _make_mat(Color(0.72, 0.16, 0.06), 0.35)
    frame.position.y = 1.0
    root.add_child(frame)
    for x in [-1.0, 1.0]:
        var wheel := MeshInstance3D.new()
        var wm := TorusMesh.new()
        wm.inner_radius = 0.32
        wm.outer_radius = 0.48
        wheel.mesh = wm
        wheel.material_override = _make_mat(Color(0.025, 0.03, 0.03))
        wheel.rotation.y = PI * 0.5
        wheel.position = Vector3(x, 0.55, 0)
        root.add_child(wheel)
