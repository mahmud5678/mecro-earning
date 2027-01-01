extends Node3D

class WorldMapView extends Control:
    var player_position: Vector3 = Vector3.ZERO
    const MAP_SIZE := 50000.0
    var map_zoom := 1.0
    var map_pan := Vector2.ZERO
    var waypoint := Vector3.ZERO
    var has_waypoint := false
    var _dragging := false
    var _last_pointer := Vector2.ZERO

    func _gui_input(event: InputEvent) -> void:
        if event is InputEventScreenTouch:
            if event.pressed:
                _dragging = true
                _last_pointer = event.position
            else:
                _dragging = false
        elif event is InputEventScreenDrag and _dragging:
            map_pan += event.relative
            map_pan.x = clampf(map_pan.x, -size.x * 0.8, size.x * 0.8)
            map_pan.y = clampf(map_pan.y, -size.y * 0.8, size.y * 0.8)
            _last_pointer = event.position
            queue_redraw()
        elif event is InputEventMouseButton:
            if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
                map_zoom = minf(5.0, map_zoom * 1.18)
                queue_redraw()
            elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
                map_zoom = maxf(0.65, map_zoom / 1.18)
                queue_redraw()
            elif event.button_index == MOUSE_BUTTON_LEFT:
                _dragging = event.pressed
                _last_pointer = event.position
                if not event.pressed:
                    var side := minf(size.x - 34.0, size.y - 34.0)
                    var scale := side / MAP_SIZE * map_zoom
                    var center := size * 0.5 + map_pan
                    var world_x: float = (event.position.x - center.x) / scale
                    var world_z: float = -(event.position.y - center.y) / scale
                    waypoint = Vector3(world_x, 0.0, world_z)
                    has_waypoint = true
                    queue_redraw()
        elif event is InputEventMouseMotion and _dragging and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
            map_pan += event.relative
            map_pan.x = clampf(map_pan.x, -size.x * 0.8, size.x * 0.8)
            map_pan.y = clampf(map_pan.y, -size.y * 0.8, size.y * 0.8)
            queue_redraw()

    func _map_point(x: float, z: float, center: Vector2, scale: float) -> Vector2:
        return center + Vector2(x, -z) * scale

    func _ellipse(center: Vector2, rx: float, ry: float, rotation: float, color: Color) -> void:
        var points := PackedVector2Array()
        for i in 48:
            var angle := TAU * float(i) / 48.0
            var p := Vector2(cos(angle) * rx, sin(angle) * ry).rotated(rotation)
            points.append(center + p)
        draw_colored_polygon(points, color)

    func _draw() -> void:
        var side := minf(size.x - 34.0, size.y - 34.0)
        var scale := side / MAP_SIZE * map_zoom
        var center := size * 0.5 + map_pan
        var font := ThemeDB.fallback_font

        # Deep ocean, bathymetric rings and subtle nautical grid.
        draw_rect(Rect2(Vector2.ZERO, size), Color(0.012, 0.035, 0.065, 1.0))
        for ring in 9:
            var radius := side * (0.18 + ring * 0.075)
            draw_arc(center, radius, 0.0, TAU, 128, Color(0.12, 0.34, 0.43, 0.12), 1.0)
        for gx in range(0, int(size.x), 42):
            draw_line(Vector2(gx, 0), Vector2(gx, size.y), Color(0.28, 0.48, 0.54, 0.075), 1.0)
        for gy in range(0, int(size.y), 42):
            draw_line(Vector2(0, gy), Vector2(size.x, gy), Color(0.28, 0.48, 0.54, 0.075), 1.0)
        for i in 34:
            var y := fposmod(float(i) * 67.0, size.y)
            var x := fposmod(float(i) * 113.0, size.x)
            draw_arc(Vector2(x, y), 8.0 + float(i % 5) * 3.0, 0.2, 2.7, 20, Color(0.40, 0.67, 0.72, 0.18), 1.0)

        # Regional topographic map: the view is zoomed into the populated inland district.
        draw_rect(Rect2(Vector2(0, 0), size), Color(0.25, 0.36, 0.23, 1.0))
        for band in 18:
            var contour_y := float(band) * size.y / 18.0
            draw_line(Vector2(0, contour_y), Vector2(size.x, contour_y), Color(0.73, 0.72, 0.49, 0.045), 1.0)

        # Layered regional terrain: forest belts, farmland, wetlands and mountain foothills.
        _ellipse(_map_point(-5200, 4200, center, scale), 1800.0 * scale, 2600.0 * scale, -0.55, Color(0.10, 0.25, 0.14, 0.88))
        _ellipse(_map_point(6100, 3000, center, scale), 2100.0 * scale, 3000.0 * scale, 0.55, Color(0.12, 0.29, 0.16, 0.88))
        _ellipse(_map_point(-4800, -4200, center, scale), 2400.0 * scale, 1900.0 * scale, 0.62, Color(0.13, 0.28, 0.17, 0.86))
        _ellipse(_map_point(4800, -3900, center, scale), 2500.0 * scale, 2100.0 * scale, -0.42, Color(0.39, 0.36, 0.22, 0.82))
        _ellipse(_map_point(0, 6200, center, scale), 4300.0 * scale, 1700.0 * scale, 0.0, Color(0.40, 0.39, 0.22, 0.80))
        _ellipse(_map_point(-900, -400, center, scale), 5200.0 * scale, 3900.0 * scale, -0.2, Color(0.39, 0.48, 0.27, 0.34))
        _ellipse(_map_point(2500, 1500, center, scale), 2200.0 * scale, 1500.0 * scale, 0.2, Color(0.62, 0.55, 0.31, 0.22))
        _ellipse(_map_point(-6800, 500, center, scale), 1800.0 * scale, 1200.0 * scale, -0.4, Color(0.08, 0.28, 0.20, 0.72))
        _ellipse(_map_point(1280, 980, center, scale), 120.0 * scale, 590.0 * scale, 0.55, Color(0.13, 0.30, 0.17, 0.86))
        _ellipse(_map_point(-1450, -850, center, scale), 125.0 * scale, 480.0 * scale, 0.62, Color(0.12, 0.26, 0.17, 0.82))
        _ellipse(_map_point(1450, -1100, center, scale), 140.0 * scale, 420.0 * scale, -0.42, Color(0.37, 0.34, 0.22, 0.76))
        _ellipse(_map_point(0, 1500, center, scale), 420.0 * scale, 160.0 * scale, 0.0, Color(0.39, 0.39, 0.22, 0.78))
        _ellipse(_map_point(-300, -100, center, scale), 640.0 * scale, 390.0 * scale, -0.2, Color(0.39, 0.48, 0.27, 0.32))

        # Dense forest canopy symbols and terrain texture.
        for i in 780:
            var x := sin(float(i) * 91.7) * 8200.0
            var z := cos(float(i) * 47.3) * 8200.0
            var p := _map_point(x, z, center, scale)
            var forest := (Vector2(x + 1120, z - 1120).length() < 650.0 or Vector2(x - 1280, z - 980).length() < 700.0 or Vector2(x + 1450, z + 850).length() < 570.0)
            if forest:
                var r := maxf(1.2, 5.0 * scale)
                draw_circle(p, r * 1.6, Color(0.06, 0.16, 0.10, 0.36))
                draw_circle(p + Vector2(-r * 0.25, -r * 0.25), r, Color(0.20, 0.39, 0.20, 0.82))
            else:
                draw_circle(p, maxf(0.7, 1.8 * scale), Color(0.77, 0.72, 0.48, 0.18))

        # Mountain chains, rocky shadows and topographic contour rings.
        for i in 86:
            var angle := -2.85 + float(i) / 86.0 * 2.35
            var radius := 6900.0 + float(i % 5) * 310.0
            var wx := cos(angle) * radius
            var wz := sin(angle) * radius
            var peak := _map_point(wx, wz, center, scale)
            var pr := maxf(3.0, 34.0 * scale)
            draw_circle(peak + Vector2(2, 3), pr * 1.7, Color(0.10, 0.16, 0.14, 0.55))
            draw_colored_polygon(PackedVector2Array([peak + Vector2(0, -pr), peak + Vector2(pr * 1.15, pr * 0.72), peak + Vector2(-pr * 1.15, pr * 0.72)]), Color(0.55, 0.60, 0.51, 0.95))
            draw_polyline(PackedVector2Array([peak + Vector2(0, -pr), peak + Vector2(pr * 1.15, pr * 0.72), peak + Vector2(-pr * 1.15, pr * 0.72), peak + Vector2(0, -pr)]), Color(0.82, 0.83, 0.68, 0.65), 1.0, true)
            for ring in 3:
                draw_arc(peak + Vector2(0, pr * 0.15), pr * (1.15 + ring * 0.48), 0.0, TAU, 28, Color(0.83, 0.83, 0.68, 0.24), 1.0)

        # Main river and tributaries.
        var river := PackedVector2Array()
        var tributary := PackedVector2Array()
        for i in 241:
            var z := -10500.0 + float(i) * 87.5
            river.append(_map_point(sin(z * 0.00028) * 2100.0 + sin(z * 0.0006) * 450.0, z, center, scale))
        for i in 150:
            var z := 7200.0 - float(i) * 96.0
            tributary.append(_map_point(-4800.0 + float(i) * 62.0 + sin(float(i) * 0.12) * 450.0, z, center, scale))
        for i in range(1, river.size()):
            draw_line(river[i - 1], river[i], Color(0.025, 0.17, 0.23, 1.0), maxf(5.0, 42.0 * scale), true)
            draw_line(river[i - 1], river[i], Color(0.10, 0.48, 0.61, 1.0), maxf(3.0, 29.0 * scale), true)
            draw_line(river[i - 1] + Vector2(0, -1), river[i] + Vector2(0, -1), Color(0.48, 0.76, 0.76, 0.35), maxf(1.0, 3.0 * scale), true)
        for i in range(1, tributary.size()):
            draw_line(tributary[i - 1], tributary[i], Color(0.025, 0.17, 0.23, 1.0), maxf(3.0, 20.0 * scale), true)
            draw_line(tributary[i - 1], tributary[i], Color(0.13, 0.50, 0.62, 1.0), maxf(2.0, 12.0 * scale), true)

        # Main highways and smaller connecting roads.
        var roads := [
            [Vector2(-8500, -900), Vector2(-5200, -450), Vector2(-1800, -250), Vector2(1800, 250), Vector2(5200, 1400), Vector2(8500, 2600)],
            [Vector2(-260, -210), Vector2(340, 260), Vector2(760, 430), Vector2(4200, 3600), Vector2(5600, 4300)],
            [Vector2(520, -440), Vector2(500, -680), Vector2(650, -1120), Vector2(1800, -3600), Vector2(4300, -5200)],
            [Vector2(-570, 470), Vector2(-820, -500), Vector2(-1080, -1320), Vector2(-3600, -4200), Vector2(-6200, -6100)],
            [Vector2(-850, 760), Vector2(-570, 470), Vector2(100, 650), Vector2(3000, 3600)],
            [Vector2(-1450, 1350), Vector2(-850, 760), Vector2(-260, -210), Vector2(4200, 3600)],
            [Vector2(760, 430), Vector2(1280, 980), Vector2(1720, 1550), Vector2(5600, 4300), Vector2(7800, 6800)],
            [Vector2(-820, -500), Vector2(-1450, -850), Vector2(-1780, -1500), Vector2(-5000, -5200)]
        ]
        for road in roads:
            for j in range(1, road.size()):
                var p0 := _map_point(road[j - 1].x, road[j - 1].y, center, scale)
                var p1 := _map_point(road[j].x, road[j].y, center, scale)
                draw_line(p0, p1, Color(0.10, 0.12, 0.10, 1.0), maxf(4.0, 20.0 * scale), true)
                draw_line(p0, p1, Color(0.72, 0.66, 0.49, 1.0), maxf(2.0, 10.0 * scale), true)
                draw_line(p0, p1, Color(0.94, 0.86, 0.65, 0.48), maxf(0.8, 1.5 * scale), true)

        # Airport runway, terminal apron and harbor basin.
        var runway_a := _map_point(285, -720, center, scale)
        var runway_b := _map_point(755, -720, center, scale)
        draw_line(runway_a, runway_b, Color(0.08, 0.10, 0.11, 1.0), maxf(6.0, 34.0 * scale), true)
        draw_line(runway_a, runway_b, Color(0.74, 0.78, 0.75, 1.0), maxf(2.0, 23.0 * scale), true)
        for i in 13:
            var mark := runway_a.lerp(runway_b, float(i + 1) / 14.0)
            draw_line(mark + Vector2(0, -3), mark + Vector2(0, 3), Color.WHITE, maxf(1.0, 2.0 * scale))
        var terminal := _map_point(520, -620, center, scale)
        _ellipse(terminal, 75.0 * scale, 34.0 * scale, 0.0, Color(0.55, 0.59, 0.54, 0.95))
        var harbor := _map_point(-850, 760, center, scale)
        _ellipse(harbor, 120.0 * scale, 75.0 * scale, -0.3, Color(0.05, 0.26, 0.35, 1.0))
        draw_arc(harbor, maxf(7.0, 70.0 * scale), 0.0, TAU, 48, Color(0.70, 0.82, 0.75, 0.9), 2.0)
        draw_line(harbor + Vector2(-42, -8), harbor + Vector2(40, -8), Color(0.56, 0.39, 0.22, 1.0), maxf(2.0, 10.0 * scale), true)

        # Settlement clusters and building footprints.
        var settlements := [[Vector2(-10500, -10500), 1500.0], [Vector2(-3500, -10500), 1500.0], [Vector2(3500, -10500), 1500.0], [Vector2(10500, -10500), 1500.0], [Vector2(-10500, -3500), 1500.0], [Vector2(-3500, -3500), 1500.0], [Vector2(3500, -3500), 1500.0], [Vector2(10500, -3500), 1500.0], [Vector2(-10500, 3500), 1500.0], [Vector2(-3500, 3500), 1500.0], [Vector2(3500, 3500), 1500.0], [Vector2(10500, 3500), 1500.0], [Vector2(-10500, 10500), 1500.0], [Vector2(-3500, 10500), 1500.0], [Vector2(3500, 10500), 1500.0], [Vector2(10500, 10500), 1500.0]]
        for settlement in settlements:
            var sp := _map_point(settlement[0].x, settlement[0].y, center, scale)
            draw_circle(sp, settlement[1] * scale, Color(0.79, 0.69, 0.45, 0.17))
            for j in 22:
                var ha := float(j) * 2.399
                var hp: Vector2 = sp + Vector2(cos(ha), sin(ha)) * float(settlement[1]) * scale * (0.28 + float(j % 4) * 0.16)
                var footprint := Vector2(maxf(1.5, 4.0 * scale), maxf(1.2, 3.0 * scale))
                draw_rect(Rect2(hp - footprint * 0.5, footprint), Color(0.88, 0.81, 0.64, 0.95))
                draw_rect(Rect2(hp - footprint * 0.5 + Vector2(0.5, 0.5), footprint * 0.45), Color(0.36, 0.25, 0.17, 0.85))

        var places := [[Vector2(0, 0), "WILD VALLEY CITY", "30 KM MEGACITY"], [Vector2(520, -680), "INTERNATIONAL AIRPORT", "RUNWAY + TERMINAL"], [Vector2(-7200, -6800), "CENTRAL HOSPITAL", "MEDICAL DISTRICT"], [Vector2(7200, -6800), "POLICE HQ", "CITY SAFETY"], [Vector2(-7200, 6800), "UNIVERSITY", "EDUCATION"], [Vector2(7200, 6800), "SHOPPING MALL", "RETAIL"], [Vector2(0, 10500), "CITY STADIUM", "SPORTS"], [Vector2(0, -10500), "FIRE AND RESCUE", "EMERGENCY"], [Vector2(-850, 760), "SOUTH HARBOR", "DOCK"], [Vector2(0, 19000), "WILD REGION", "MOUNTAINS + FOREST"]]
        for place in places:
            var p: Vector2 = place[0]
            var marker := _map_point(p.x, p.y, center, scale)
            draw_circle(marker, 10.0, Color(0.025, 0.055, 0.05, 0.96))
            draw_circle(marker, 7.0, Color(1.0, 0.70, 0.20, 1.0))
            draw_circle(marker, 3.0, Color(1.0, 0.96, 0.78, 1.0))
            var label_pos := marker + Vector2(12, -7)
            draw_string(font, label_pos + Vector2(1, 2), place[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.02, 0.04, 0.04, 1.0))
            draw_string(font, label_pos, place[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1.0, 0.95, 0.78, 1.0))
            draw_string(font, label_pos + Vector2(0, 13), place[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.78, 0.87, 0.78, 1.0))

        # Compass, player location, map scale and atlas frame.
        var compass := Vector2(size.x - 42.0, 43.0)
        draw_circle(compass, 23.0, Color(0.02, 0.055, 0.06, 0.94))
        draw_arc(compass, 18.0, 0.0, TAU, 32, Color(0.78, 0.86, 0.76, 0.95), 1.3)
        draw_colored_polygon(PackedVector2Array([compass + Vector2(0, -16), compass + Vector2(-5, 5), compass + Vector2(0, 2), compass + Vector2(5, 5)]), Color(1.0, 0.30, 0.20, 1.0))
        draw_string(font, compass + Vector2(-5, -27), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
        var dot := _map_point(player_position.x, player_position.z, center, scale)
        draw_circle(dot, 18.0, Color(0.10, 0.72, 0.98, 0.20))
        draw_arc(dot, 16.0, 0.0, TAU, 36, Color(0.42, 0.88, 1.0, 1.0), 2.0)
        draw_colored_polygon(PackedVector2Array([dot + Vector2(0, -13), dot + Vector2(9, 9), dot + Vector2(-9, 9)]), Color(1.0, 0.22, 0.16, 1.0))
        draw_string(font, dot + Vector2(13, 5), "YOU", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
        if has_waypoint:
            var target := _map_point(waypoint.x, waypoint.z, center, scale)
            draw_line(dot, target, Color(1.0, 0.78, 0.20, 0.82), 2.0, true)
            draw_circle(target, 13.0, Color(0.96, 0.25, 0.12, 0.95))
            draw_arc(target, 19.0, 0.0, TAU, 36, Color(1.0, 0.91, 0.58, 1.0), 2.0)
            draw_string(font, target + Vector2(17, -10), "DESTINATION", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)
        draw_rect(Rect2(Vector2(8, 8), size - Vector2(16, 16)), Color(0.72, 0.84, 0.75, 0.65), false, 1.5)
        var sy := size.y - 20.0
        draw_string(font, Vector2(20, sy - 16), "FULL WORLD 50 KM  |  CITY 30 KM  |  WILD REGION 20 KM", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.94, 0.89, 0.70, 1.0))
        draw_line(Vector2(20, sy), Vector2(170, sy), Color(0.94, 0.89, 0.70, 1.0), 2.0)
        draw_line(Vector2(20, sy - 5), Vector2(20, sy + 5), Color(0.94, 0.89, 0.70, 1.0), 2.0)
        draw_line(Vector2(170, sy - 5), Vector2(170, sy + 5), Color(0.94, 0.89, 0.70, 1.0), 2.0)
        draw_string(font, Vector2(178, sy + 5), "500 m", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.91, 0.94, 0.83, 1.0))
        draw_string(font, Vector2(size.x - 185, sy + 5), "WILD VALLEY  •  WORLD ATLAS", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.79, 0.88, 0.80, 1.0))

# 50 km open-world layout with imported, textured CC0 environment assets.
const WORLD_SIZE := 50000.0
const TREE_COUNT := 560
var player: CharacterBody3D
var pivot: Node3D
var camera: Camera3D
var sun: DirectionalLight3D
var sky_mat: ProceduralSkyMaterial
var elapsed := 0.0
var gait_phase := 0.0
var yaw := 0.0
var pitch := -0.48
var move_input := Vector2.ZERO
var joy_touch := -1
var look_touch := -1
var joy_origin := Vector2.ZERO
var joy_vector := Vector2.ZERO
var running := false
var jumping := false
var touch_ui: Control
var joy_base: Panel
var joy_knob: Panel
var hint: Label
var limbs: Array[Node3D] = []
var player_asset: Node3D
var player_animation_player: AnimationPlayer
var current_character_animation := ""
var drive_target: Node3D
var _car_model_index := 0
var driving := false
var fly_mode := false
var fly_vertical := 0.0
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
var weather_interval := 105.0
var weather_rng := RandomNumberGenerator.new()
var weather_state := 0
var rain_particles: GPUParticles3D
var snow_particles: GPUParticles3D
var map_overlay: Control
var map_view: WorldMapView
var fly_up_button: Button
var fly_down_button: Button

var _loading_layer: CanvasLayer
var _loading_label: Label

func _ready() -> void:
    # Show a visible boot screen before creating any 3D resources.
    _show_loading_screen()
    _set_loading_message("Starting game...")
    print("MECRO_BOOT: _ready entered")
    await get_tree().process_frame
    call_deferred("_start_game")

func _start_game() -> void:
    _set_loading_message("Preparing graphics...")
    print("MECRO_BOOT: building environment")
    _build_environment()
    await get_tree().process_frame
    _set_loading_message("Building the open world...")
    print("MECRO_BOOT: building world")
    await _build_world()
    _set_loading_message("Preparing character and controls...")
    await get_tree().process_frame
    _build_player()
    _build_ui()
    Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
    print("MECRO_BOOT: game ready")
    if _loading_layer != null:
        _loading_layer.queue_free()
        _loading_layer = null

func _show_loading_screen() -> void:
    # Prefer the scene-authored boot UI. It renders even if game startup code fails.
    if has_node("BootLayer/BootBackground/BootMessage"):
        _loading_layer = get_node("BootLayer") as CanvasLayer
        _loading_label = get_node("BootLayer/BootBackground/BootMessage") as Label
        return
    _loading_layer = CanvasLayer.new()
    _loading_layer.layer = 100
    add_child(_loading_layer)
    var panel := ColorRect.new()
    panel.color = Color(0.025, 0.045, 0.055, 1.0)
    panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _loading_layer.add_child(panel)
    var title := Label.new()
    title.text = "MECRO WILD VALLEY"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    title.position = Vector2(-300, -70)
    title.size = Vector2(600, 58)
    title.add_theme_font_size_override("font_size",  thirty_two())
    title.add_theme_color_override("font_color", Color(0.82, 0.91, 0.76))
    panel.add_child(title)
    _loading_label = Label.new()
    _loading_label.text = "Loading open world..."
    _loading_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _loading_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    _loading_label.position = Vector2(-300, 8)
    _loading_label.size = Vector2(600, 40)
    _loading_label.add_theme_font_size_override("font_size", 20)
    _loading_label.add_theme_color_override("font_color", Color(0.78, 0.85, 0.88))
    panel.add_child(_loading_label)

func thirty_two() -> int:
    return 32

func _set_loading_message(message: String) -> void:
    if _loading_label != null:
        _loading_label.text = message

func _build_environment() -> void:
    var env := WorldEnvironment.new()
    var e := Environment.new()
    world_environment = env
    game_environment = e
    e.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    sky_mat = ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = Color(0.10, 0.23, 0.38)
    sky_mat.sky_horizon_color = Color(0.53, 0.65, 0.68)
    sky_mat.ground_bottom_color = Color(0.09, 0.12, 0.10)
    sky_mat.ground_horizon_color = Color(0.38, 0.44, 0.36)
    sky.sky_material = sky_mat
    e.sky = sky
    # Keep the world readable at night on mobile screens without removing the night mood.
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color(0.48, 0.56, 0.70)
    e.ambient_light_energy = 0.72
    e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    e.tonemap_exposure = 1.0
    e.fog_enabled = false
    e.fog_light_color = Color(0.62, 0.72, 0.68)
    e.fog_density = 0.0
    env.environment = e
    add_child(env)
    sun = DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 1.35
    # Short-range directional shadows keep the mobile renderer affordable.
    sun.shadow_enabled = true
    sun.directional_shadow_max_distance = 88.0
    sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
    sun.shadow_bias = 0.055
    add_child(sun)
    weather_rng.seed = 902102
    _build_weather_particles()

func _river_center_x(z: float) -> float:
    return sin(z * 0.00028) * 2050.0 + sin(z * 0.0006) * 450.0


func _tributary_center_x(z: float) -> float:
    var index := clampf((10000.0 - z) / 240.0, 0.0, 75.0)
    return -9800.0 + index * 110.0 + sin(index * 0.12) * 450.0


func _terrain_base_height(x: float, z: float) -> float:
    var broad := sin(x * 0.0009) * 34.0 + cos(z * 0.0011) * 29.0 + sin((x + z) * 0.0004) * 39.0
    var rolling := sin(x * 0.0027 + z * 0.0008) * 15.0 + cos(z * 0.0031 - x * 0.0006) * 13.0
    var ridge := sin((x - z) * 0.0019) * 9.0
    return broad + rolling + ridge

func _ground_height(x: float, z: float) -> float:
    # Carve both waterways into the shared terrain surface.
    var river_distance := absf(x - _river_center_x(z))
    var river_t := clampf((river_distance - 220.0) / 300.0, 0.0, 1.0)
    var river_curve := river_t * river_t * (3.0 - 2.0 * river_t)
    var main_channel := 34.0 * (1.0 - river_curve)
    var tributary_distance := absf(x - _tributary_center_x(z))
    var tributary_t := clampf((tributary_distance - 90.0) / 190.0, 0.0, 1.0)
    var tributary_curve := tributary_t * tributary_t * (3.0 - 2.0 * tributary_t)
    var tributary_channel := 19.0 * (1.0 - tributary_curve)
    return _terrain_base_height(x, z) - maxf(main_channel, tributary_channel)

func _terrain_surface_height(x: float, z: float) -> float:
    # Match the actual 256x256 terrain collision triangles, not the continuous
    # height function. Roads and the player otherwise drift through the coarse mesh.
    const GRID := 256.0
    var half := WORLD_SIZE * 0.5
    var step := WORLD_SIZE / GRID
    var gx := clampf((x + half) / step, 0.0, GRID - 0.0001)
    var gz := clampf((z + half) / step, 0.0, GRID - 0.0001)
    var ix := int(floor(gx))
    var iz := int(floor(gz))
    var fx := gx - float(ix)
    var fz := gz - float(iz)
    var x0 := -half + float(ix) * step
    var z0 := -half + float(iz) * step
    var h00 := _ground_height(x0, z0)
    var h10 := _ground_height(x0 + step, z0)
    var h01 := _ground_height(x0, z0 + step)
    var h11 := _ground_height(x0 + step, z0 + step)
    if fx + fz <= 1.0:
        return h00 + fx * (h10 - h00) + fz * (h01 - h00)
    return h10 * (1.0 - fz) + h11 * (fx + fz - 1.0) + h01 * (1.0 - fx)

func _road_height(x: float, z: float) -> float:
    # Follow the rendered/collidable terrain triangles exactly. The bridge
    # ramp lifts the road smoothly to the raised deck across the river.
    var river_distance := absf(x - _river_center_x(z))
    var bridge_ramp := 1.0 - smoothstep(56.0, 310.0, river_distance)
    return _terrain_surface_height(x, z) + 34.0 * bridge_ramp

func _make_mat(color: Color, roughness := 0.92) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = roughness
    return m

var _surface_shader_cache: Shader

func _make_surface_mat(base: Color, detail_scale: float, roughness := 0.88) -> ShaderMaterial:
    if _surface_shader_cache == null:
        _surface_shader_cache = Shader.new()
        _surface_shader_cache.code = """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec4 base_color : source_color = vec4(0.2, 0.3, 0.15, 1.0);
uniform float detail_scale = 0.08;
uniform float roughness_value = 0.88;
varying vec3 world_pos;
varying vec3 world_normal;
float hash21(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}
float noise21(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
               mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}
void vertex() {
    world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}
void fragment() {
    vec2 p = world_pos.xz * detail_scale;
    float macro = noise21(p * 0.055);
    float broad = noise21(p * 0.22);
    float medium = noise21(p * 1.7);
    float fine = noise21(p * 9.0);
    float grain = noise21(p * 27.0);
    float grit = noise21(p * 61.0);
    float slope = 1.0 - clamp(world_normal.y, 0.0, 1.0);
    float moisture = noise21(p * 0.13 + vec2(41.0, 9.0));
    float dry_patch = smoothstep(0.48, 0.77, noise21(p * 0.16 + vec2(17.0, 31.0)));
    float stone_pattern = noise21(p * 4.2 + vec2(7.0, 19.0));
    float rock_mask = smoothstep(0.30, 0.72, slope + (stone_pattern - 0.5) * 0.38);
    rock_mask = max(rock_mask, smoothstep(0.73, 0.91, noise21(p * 0.31 + vec2(5.0, 22.0))) * 0.34);
    vec3 grass_dark = base_color.rgb * vec3(0.58, 0.78, 0.43);
    vec3 grass_light = base_color.rgb * vec3(1.10, 1.18, 0.78);
    vec3 soil_tint = base_color.rgb * vec3(0.76, 0.57, 0.38);
    vec3 rock_tint = base_color.rgb * vec3(0.72, 0.75, 0.77);
    vec3 grass_tint = mix(grass_dark, grass_light, broad * 0.62 + medium * 0.18);
    grass_tint = mix(grass_tint, soil_tint, dry_patch * 0.48);
    grass_tint *= 0.88 + macro * 0.22 + (fine - 0.5) * 0.12;
    vec3 rock_color = rock_tint * (0.70 + stone_pattern * 0.38 + grain * 0.12);
    rock_color *= 1.0 - smoothstep(0.55, 0.95, grit) * 0.12;
    vec3 natural_tint = mix(grass_tint, rock_color, rock_mask);
    float damp = (1.0 - dry_patch) * smoothstep(0.58, 0.9, moisture);
    natural_tint = mix(natural_tint, natural_tint * vec3(0.78, 0.91, 0.84), damp * 0.22);
    float fine_grain = (grain - 0.5) * 0.07 + (grit - 0.5) * 0.035;
    natural_tint *= 1.0 + fine_grain;
    ALBEDO = clamp(natural_tint, vec3(0.018), vec3(0.92));
    ROUGHNESS = clamp(mix(roughness_value, 0.99, rock_mask * 0.55) + (fine - 0.5) * 0.08, 0.2, 1.0);
    AO = 0.88 + broad * 0.10;
}
"""
    var material := ShaderMaterial.new()
    material.shader = _surface_shader_cache
    material.set_shader_parameter("base_color", base)
    material.set_shader_parameter("detail_scale", detail_scale)
    material.set_shader_parameter("roughness_value", roughness)
    return material


func _make_water_material() -> ShaderMaterial:
    var shader := Shader.new()
    shader.code = """
shader_type spatial;
render_mode depth_draw_opaque, diffuse_burley, specular_schlick_ggx;
uniform vec3 deep_color : source_color = vec3(0.018, 0.13, 0.22);
uniform vec3 shallow_color : source_color = vec3(0.075, 0.39, 0.48);
varying vec3 world_position;
void vertex() {
    vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    float wave_a = sin(p.x * 0.105 + p.z * 0.075 + TIME * 0.82);
    float wave_b = cos(p.z * 0.17 - p.x * 0.045 - TIME * 1.12);
    float wave_c = sin((p.x + p.z) * 0.24 + TIME * 1.55);
    VERTEX.y += wave_a * 0.075 + wave_b * 0.038 + wave_c * 0.012;
    world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
    vec2 p = world_position.xz;
    float long_wave = sin(p.x * 0.12 + p.y * 0.07 + TIME * 0.8);
    float cross_wave = cos(p.y * 0.19 - p.x * 0.055 - TIME * 1.05);
    float fine_wave = sin((p.x - p.y) * 0.34 + TIME * 1.65);
    float ripple = 0.5 + long_wave * 0.23 + cross_wave * 0.19 + fine_wave * 0.08;
    float crest = smoothstep(0.72, 0.94, ripple);
    float shore_shimmer = smoothstep(0.82, 0.99, sin(p.x * 0.31 + p.y * 0.23 + TIME * 0.72) * 0.5 + 0.5);
    vec3 water_color = mix(deep_color, shallow_color, clamp(ripple * 0.86, 0.0, 1.0));
    water_color = mix(water_color, vec3(0.48, 0.72, 0.72), crest * 0.13);
    water_color = mix(water_color, vec3(0.72, 0.84, 0.80), shore_shimmer * 0.08);
    float facing = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
    float fresnel = pow(1.0 - facing, 3.0);
    ALBEDO = water_color + vec3(0.025, 0.055, 0.065) * fresnel;
    NORMAL_MAP = normalize(vec3(
        cos(p.x * 0.12 + TIME * 0.8) * 0.18 + sin((p.x - p.y) * 0.34 + TIME) * 0.07,
        1.0,
        sin(p.y * 0.19 - TIME) * 0.16 + cos((p.x + p.y) * 0.22) * 0.06
    ));
    ROUGHNESS = mix(0.26, 0.12, fresnel);
    METALLIC = 0.08;
    SPECULAR = 0.92;
}
"""
    var material := ShaderMaterial.new()
    material.shader = shader
    return material


func _create_terrain_mesh() -> ArrayMesh:
    # Chunked 257 x 257 terrain grid: yields during generation so Android can keep rendering boot progress.
    const GRID := 256
    var vertices := PackedVector3Array()
    var normals := PackedVector3Array()
    var uvs := PackedVector2Array()
    var colors := PackedColorArray()
    var indices := PackedInt32Array()
    var half := WORLD_SIZE * 0.5
    var step := WORLD_SIZE / float(GRID)
    for z_index in range(GRID + 1):
        for x_index in range(GRID + 1):
            var x := -half + float(x_index) * step
            var z := -half + float(z_index) * step
            var y := _ground_height(x, z)
            vertices.append(Vector3(x, y, z))
            var dx := _ground_height(x - 2.0, z) - _ground_height(x + 2.0, z)
            var dz := _ground_height(x, z - 2.0) - _ground_height(x, z + 2.0)
            var normal := Vector3(dx, 4.0, dz).normalized()
            normals.append(normal)
            uvs.append(Vector2(float(x_index) / GRID * 18.0, float(z_index) / GRID * 18.0))
            # Low-cost vertex colour variation gives the large terrain readable
            # grass, soil and exposed-rock regions without fragile mobile shaders.
            # Multi-scale colour breakup prevents the island reading as one flat neon-green plane.
            var broad_detail := sin(x * 0.0031 + z * 0.0017) * 0.5 + cos(z * 0.0043 - x * 0.0012) * 0.5
            var medium_detail := sin(x * 0.021) * 0.34 + cos(z * 0.018) * 0.30 + sin((x + z) * 0.009) * 0.22
            var fine_detail := sin(x * 0.083 + z * 0.047) * 0.07 + cos(z * 0.11 - x * 0.06) * 0.07
            var detail := broad_detail * 0.58 + medium_detail * 0.34 + fine_detail
            var grass := Color(0.16, 0.27, 0.12, 1.0).lerp(Color(0.29, 0.36, 0.17, 1.0), clampf(detail * 0.72 + 0.5, 0.0, 1.0))
            var soil := Color(0.31, 0.27, 0.17, 1.0)
            var rock := Color(0.34, 0.35, 0.32, 1.0)
            var soil_mix := clampf((detail - 0.22) * 0.34, 0.0, 0.28)
            var rock_mix := clampf((1.0 - normal.y) * 1.9, 0.0, 0.55)
            var terrain_color := grass.lerp(soil, soil_mix).lerp(rock, rock_mix)
            colors.append(terrain_color)
        if z_index % 8 == 0:
            _set_loading_message("Generating terrain... %d%%" % int(float(z_index) / float(GRID) * 55.0))
            await get_tree().process_frame
    for z_index in GRID:
        for x_index in GRID:
            var a := z_index * (GRID + 1) + x_index
            var b := a + 1
            var c := a + GRID + 1
            var d := c + 1
            indices.append_array(PackedInt32Array([a, b, c, b, d, c]))
        if z_index % 16 == 0:
            _set_loading_message("Building terrain collision mesh... %d%%" % (55 + int(float(z_index) / float(GRID) * 45.0)))
            await get_tree().process_frame
    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX] = vertices
    arrays[Mesh.ARRAY_NORMAL] = normals
    arrays[Mesh.ARRAY_TEX_UV] = uvs
    arrays[Mesh.ARRAY_COLOR] = colors
    arrays[Mesh.ARRAY_INDEX] = indices
    var terrain := ArrayMesh.new()
    terrain.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
    return terrain

func _build_world() -> void:
    var ground := MeshInstance3D.new()
    ground.name = "HeightMappedTerrain"
    _set_loading_message("Generating terrain mesh...")
    ground.mesh = await _create_terrain_mesh()
    print("MECRO_BOOT: terrain mesh ready")
    # Use a native mobile-safe material for the main terrain.
    # The procedural detail shader can fail on some GLES3/Adreno driver combinations,
    # which leaves the entire island invisible while the sky and HUD still render.
    var terrain_material := StandardMaterial3D.new()
    terrain_material.albedo_color = Color.WHITE
    terrain_material.roughness = 1.0
    terrain_material.cull_mode = BaseMaterial3D.CULL_DISABLED
    terrain_material.vertex_color_use_as_albedo = true
    ground.material_override = terrain_material
    ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(ground)

    var ground_body := StaticBody3D.new()
    ground_body.name = "GroundCollision"
    var ground_shape := CollisionShape3D.new()
    ground_shape.shape = ground.mesh.create_trimesh_shape()
    ground_body.add_child(ground_shape)
    add_child(ground_body)
    _set_loading_message("Growing forests and vegetation...")
    await get_tree().process_frame

    var rng := RandomNumberGenerator.new()
    rng.seed = 87421
    await _add_tree_forest(rng)
    await _add_asset_library_vegetation(rng)
    _set_loading_message("Forest canopy ready...")
    await get_tree().process_frame

    _set_loading_message("Building rivers and mountain ranges...")
    await get_tree().process_frame
    _add_river()
    await _add_mountains()
    _set_loading_message("Building villages, roads and airport...")
    await get_tree().process_frame
    # Replace scattered villages with one connected 30 km metropolitan region.
    await _add_megacity(rng)
    _add_roads()
    _add_farm_fields()
    _add_airport()
    _add_harbor()
    _add_showcase_vehicles()
    _add_npcs()
    _add_landmark_signs()

    _set_loading_message("Adding vehicles, people and world details...")
    await get_tree().process_frame
    _add_world_details()
    _add_ground_cover()
    _set_loading_message("Finishing world...")
    await get_tree().process_frame

func _add_tree_forest(rng: RandomNumberGenerator) -> void:
    # Render hundreds of trees in two batched draw calls instead of thousands
    # of individual nodes. This improves Android startup and frame stability.
    var trunk_mesh := CylinderMesh.new()
    trunk_mesh.top_radius = 0.16
    trunk_mesh.bottom_radius = 0.42
    trunk_mesh.height = 4.8
    trunk_mesh.radial_segments = 9
    var trunk_mat := StandardMaterial3D.new()
    trunk_mat.albedo_color = Color(0.22, 0.13, 0.075)
    trunk_mat.roughness = 1.0
    trunk_mesh.material = trunk_mat

    var crown_mesh := SphereMesh.new()
    crown_mesh.radius = 1.75
    crown_mesh.height = 3.5
    crown_mesh.radial_segments = 9
    crown_mesh.rings = 6
    var crown_mat := StandardMaterial3D.new()
    crown_mat.albedo_color = Color(0.16, 0.31, 0.13)
    crown_mat.roughness = 1.0
    crown_mat.vertex_color_use_as_albedo = true
    crown_mesh.material = crown_mat

    var trunk_batch := MultiMesh.new()
    trunk_batch.transform_format = MultiMesh.TRANSFORM_3D
    trunk_batch.mesh = trunk_mesh
    trunk_batch.instance_count = TREE_COUNT
    var crown_batch := MultiMesh.new()
    crown_batch.transform_format = MultiMesh.TRANSFORM_3D
    crown_batch.use_colors = true
    crown_batch.mesh = crown_mesh
    crown_batch.instance_count = TREE_COUNT * 3

    var placed := 0
    var attempts := 0
    while placed < TREE_COUNT and attempts < TREE_COUNT * 5:
        attempts += 1
        var x := rng.randf_range(-WORLD_SIZE * 0.47, WORLD_SIZE * 0.47)
        var z := rng.randf_range(-WORLD_SIZE * 0.47, WORLD_SIZE * 0.47)
        # Keep the 30 km city clear and reserve the outer 20 km wilderness
        # belt for continuous forest, foothills and mountain approaches.
        if Vector2(x, z).length() < 15000.0:
            continue
        var river_x := _river_center_x(z)
        var blocked := absf(x - river_x) < 42.0
        blocked = blocked or absf(x - _tributary_center_x(z)) < 28.0
        blocked = blocked or absf(z) < 22.0
        blocked = blocked or (absf(x - 520.0) < 280.0 and absf(z + 720.0) < 90.0)
        blocked = blocked or Vector2(x + 850.0, z - 760.0).length() < 145.0
        for center in [Vector2(-260, -210), Vector2(340, 260), Vector2(520, -440), Vector2(-570, 470), Vector2(760, 430), Vector2(-820, -500), Vector2(-1450, 1350), Vector2(1280, 980)]:
            if Vector2(x, z).distance_to(center) < 115.0:
                blocked = true
                break
        if blocked:
            continue

        var scale_factor := rng.randf_range(0.78, 1.48)
        var ground := _ground_height(x, z)
        var trunk_basis := Basis.IDENTITY.scaled(Vector3(scale_factor, scale_factor, scale_factor))
        trunk_batch.set_instance_transform(placed, Transform3D(trunk_basis, Vector3(x, ground + 2.4 * scale_factor, z)))
        for crown_index in 3:
            var angle := TAU * float(crown_index) / 3.0 + rng.randf_range(-0.35, 0.35)
            var offset := Vector3(cos(angle) * 0.68, 4.1 + rng.randf_range(-0.35, 0.55), sin(angle) * 0.68) * scale_factor
            var crown_scale := rng.randf_range(0.78, 1.18) * scale_factor
            var crown_basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(crown_scale, crown_scale * rng.randf_range(0.95, 1.25), crown_scale))
            var crown_color: Color = [Color(0.075, 0.20, 0.075), Color(0.12, 0.29, 0.105), Color(0.20, 0.36, 0.13), Color(0.10, 0.25, 0.12)][rng.randi_range(0, 3)]
            var crown_index_global := placed * 3 + crown_index
            crown_batch.set_instance_transform(crown_index_global, Transform3D(crown_basis, Vector3(x, ground, z) + offset))
            crown_batch.set_instance_color(crown_index_global, crown_color)
        placed += 1
        if placed % 80 == 0:
            _set_loading_message("Growing forest... %d / %d" % [placed, TREE_COUNT])
            await get_tree().process_frame

    trunk_batch.instance_count = placed
    crown_batch.instance_count = placed * 3
    var trunks := MultiMeshInstance3D.new()
    trunks.name = "ForestTreeTrunks"
    trunks.multimesh = trunk_batch
    add_child(trunks)
    var crowns := MultiMeshInstance3D.new()
    crowns.name = "ForestTreeCanopies"
    crowns.multimesh = crown_batch
    add_child(crowns)
    await _add_imported_environment_trees(rng)
    await _add_imported_bush_assets(rng)


func _collect_glb_assets(folder_path: String, output: Array) -> void:
    var directory := DirAccess.open(folder_path)
    if directory == null:
        return
    directory.list_dir_begin()
    var entry := directory.get_next()
    while entry != "":
        if directory.current_is_dir():
            if not entry.begins_with("."):
                _collect_glb_assets(folder_path.path_join(entry), output)
        elif entry.to_lower().ends_with(".glb"):
            output.append(folder_path.path_join(entry))
        entry = directory.get_next()
    directory.list_dir_end()


func _add_asset_library_vegetation(rng: RandomNumberGenerator) -> void:
    # Bring varied CC0 bushes, grasses, rocks, ferns and additional tree silhouettes
    # into the outer wilderness; keep placements sparse and separate from the road grid.
    var asset_paths: Array = []
    _collect_glb_assets("res://assets/library/environment/vegetation", asset_paths)
    if asset_paths.is_empty():
        push_warning("MECRO_ASSET: optional CC0 vegetation library not found")
        return
    var scenes: Array[PackedScene] = []
    for asset_path in asset_paths:
        var resource = load(asset_path)
        if resource is PackedScene:
            scenes.append(resource as PackedScene)
    var placed := 0
    for scene_index in range(scenes.size()):
        var scene: PackedScene = scenes[scene_index]
        for copy_index in 3:
            var x := rng.randf_range(-22500.0, 22500.0)
            var z := rng.randf_range(-22500.0, 22500.0)
            var attempts := 0
            while Vector2(x, z).length() < 14500.0 and attempts < 24:
                x = rng.randf_range(-22500.0, 22500.0)
                z = rng.randf_range(-22500.0, 22500.0)
                attempts += 1
            if absf(x - _river_center_x(z)) < 65.0 or absf(x - _tributary_center_x(z)) < 48.0:
                continue
            var instance := scene.instantiate()
            if not instance is Node3D:
                instance.queue_free()
                continue
            var prop := instance as Node3D
            prop.position = Vector3(x, _ground_height(x, z), z)
            prop.rotation.y = rng.randf_range(0.0, TAU)
            prop.scale = Vector3.ONE * rng.randf_range(0.72, 1.65)
            add_child(prop)
            placed += 1
        if scene_index % 8 == 0:
            _set_loading_message("Adding CC0 nature assets... %d / %d" % [scene_index + 1, scenes.size()])
            await get_tree().process_frame
    print("MECRO_ASSET: CC0 vegetation library instances=", placed, " source_models=", scenes.size())


func _collect_tree_mesh_parts(node: Node, parent_transform: Transform3D, parts: Array) -> void:
    var accumulated := parent_transform
    if node is Node3D:
        accumulated = parent_transform * (node as Node3D).transform
    if node is MeshInstance3D:
        var mesh_instance := node as MeshInstance3D
        if mesh_instance.mesh != null:
            parts.append({
                "mesh": mesh_instance.mesh,
                "local_transform": accumulated,
                "material_override": mesh_instance.material_override
            })
    for child in node.get_children():
        _collect_tree_mesh_parts(child, accumulated, parts)


func _add_imported_environment_trees(rng: RandomNumberGenerator) -> void:
    # Six distinct CC0 GLB tree species are mixed into batched forest instances.
    # Each source model keeps its own silhouette and embedded PBR textures.
    var asset_paths := [
        "res://assets/trees/pine-tree.glb",
        "res://assets/trees/oak-tree.glb",
        "res://assets/trees/banyan-tree.glb",
        "res://assets/trees/kapok-tree.glb",
        "res://assets/trees/savanna-acacia-tree.glb",
        "res://assets/trees/jungle-rainforest-tree.glb"
    ]
    var variant_parts: Array = []
    var variant_batches: Array = []
    var variant_counts: Array = []
    for asset_path in asset_paths:
        var resource := load(asset_path)
        if not resource is PackedScene:
            continue
        var source_tree := (resource as PackedScene).instantiate()
        var parts: Array = []
        _collect_tree_mesh_parts(source_tree, Transform3D.IDENTITY, parts)
        source_tree.free()
        if parts.is_empty():
            continue
        var batches: Array = []
        var counts: Array = []
        for part in parts:
            var batch := MultiMesh.new()
            batch.transform_format = MultiMesh.TRANSFORM_3D
            batch.mesh = part["mesh"] as Mesh
            batch.instance_count = 2400
            batches.append(batch)
            counts.append(0)
        variant_parts.append(parts)
        variant_batches.append(batches)
        variant_counts.append(counts)

    if variant_batches.is_empty():
        push_warning("MECRO_ASSET: imported CC0 tree meshes unavailable; keeping batched fallback forest")
        return

    var placed := 0
    var attempts := 0
    while placed < 2400 and attempts < 12000:
        attempts += 1
        var x := rng.randf_range(-WORLD_SIZE * 0.46, WORLD_SIZE * 0.46)
        var z := rng.randf_range(-WORLD_SIZE * 0.46, WORLD_SIZE * 0.46)
        # Most imported trees belong to the outer wilderness, not the city core.
        # A smaller share is reserved for urban parks and roadside green spaces.
        if rng.randf() < 0.18:
            x = rng.randf_range(-14000.0, 14000.0)
            z = rng.randf_range(-14000.0, 14000.0)
        else:
            var region_attempts := 0
            while Vector2(x, z).length() < 15000.0 and region_attempts < 40:
                x = rng.randf_range(-WORLD_SIZE * 0.46, WORLD_SIZE * 0.46)
                z = rng.randf_range(-WORLD_SIZE * 0.46, WORLD_SIZE * 0.46)
                region_attempts += 1
        var blocked := absf(x - _river_center_x(z)) < 48.0
        blocked = blocked or absf(x - _tributary_center_x(z)) < 34.0
        blocked = blocked or absf(z) < 28.0
        blocked = blocked or (absf(x - 520.0) < 330.0 and absf(z + 720.0) < 120.0)
        for center in [Vector2(-260, -210), Vector2(340, 260), Vector2(520, -440), Vector2(-570, 470), Vector2(760, 430), Vector2(-820, -500), Vector2(-1450, 1350), Vector2(1280, 980)]:
            if Vector2(x, z).distance_to(center) < 150.0:
                blocked = true
                break
        if blocked:
            continue

        var variant_index := rng.randi_range(0, variant_batches.size() - 1)
        var tree_scale := rng.randf_range(2.5, 5.2)
        if rng.randf() < 0.08:
            tree_scale *= 1.18
        var tree_basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3.ONE * tree_scale)
        var tree_transform := Transform3D(tree_basis, Vector3(x, _ground_height(x, z), z))
        var parts: Array = variant_parts[variant_index]
        var batches: Array = variant_batches[variant_index]
        var counts: Array = variant_counts[variant_index]
        for part_index in parts.size():
            var part_transform: Transform3D = tree_transform * parts[part_index]["local_transform"]
            var batch := batches[part_index] as MultiMesh
            batch.set_instance_transform(counts[part_index], part_transform)
            counts[part_index] += 1
        variant_counts[variant_index] = counts
        placed += 1
        if placed % 100 == 0:
            _set_loading_message("Mixing 6 CC0 tree species... %d / 2400" % placed)
            await get_tree().process_frame

    for variant_index in variant_batches.size():
        var parts: Array = variant_parts[variant_index]
        var batches: Array = variant_batches[variant_index]
        var counts: Array = variant_counts[variant_index]
        for part_index in batches.size():
            var batch := batches[part_index] as MultiMesh
            batch.visible_instance_count = counts[part_index]
            if counts[part_index] <= 0:
                continue
            var model_batch := MultiMeshInstance3D.new()
            model_batch.name = "ImportedCC0TreeVariant%dPart%d" % [variant_index + 1, part_index + 1]
            model_batch.multimesh = batch
            var override_material = parts[part_index]["material_override"]
            if override_material is Material:
                model_batch.material_override = override_material
            add_child(model_batch)
    print("MECRO_ASSET: joined %d placements across %d distinct imported CC0 tree species" % [placed, variant_batches.size()])


func _add_imported_bush_assets(rng: RandomNumberGenerator) -> void:
    # Join the downloaded CC0 bush GLB as real textured undergrowth, not
    # placeholder spheres. MultiMesh keeps 2,000 placements in compact batches.
    var resource := load("res://assets/environment/bush.glb")
    if not resource is PackedScene:
        push_warning("MECRO_ASSET: bush.glb unavailable; keeping procedural shrubs")
        return
    var source := (resource as PackedScene).instantiate()
    var parts: Array = []
    _collect_tree_mesh_parts(source, Transform3D.IDENTITY, parts)
    source.free()
    if parts.is_empty():
        push_warning("MECRO_ASSET: bush.glb has no mesh parts")
        return
    var batches: Array = []
    var counts: Array = []
    for part in parts:
        var batch := MultiMesh.new()
        batch.transform_format = MultiMesh.TRANSFORM_3D
        batch.mesh = part["mesh"] as Mesh
        batch.instance_count = 2000
        batches.append(batch)
        counts.append(0)

    var placed := 0
    var attempts := 0
    while placed < 2000 and attempts < 11000:
        attempts += 1
        # Put undergrowth in forest belts and around the wooded outskirts,
        # but leave roads, rivers, runway and settlement entrances clear.
        var x := rng.randf_range(-7600.0, 7600.0)
        var z := rng.randf_range(-7600.0, 7600.0)
        if rng.randf() < 0.72:
            var belt := rng.randi_range(0, 3)
            if belt == 0:
                x = rng.randf_range(-6500.0, -3600.0)
                z = rng.randf_range(-5200.0, 5200.0)
            elif belt == 1:
                x = rng.randf_range(3600.0, 6500.0)
                z = rng.randf_range(-5200.0, 5200.0)
            elif belt == 2:
                x = rng.randf_range(-3200.0, 3200.0)
                z = rng.randf_range(3600.0, 6800.0)
            else:
                x = rng.randf_range(-3200.0, 3200.0)
                z = rng.randf_range(-6800.0, -3600.0)
        var blocked := absf(x - _river_center_x(z)) < 58.0
        blocked = blocked or absf(x - _tributary_center_x(z)) < 42.0
        blocked = blocked or absf(z) < 35.0
        blocked = blocked or (absf(x - 520.0) < 360.0 and absf(z + 720.0) < 150.0)
        blocked = blocked or Vector2(x + 850.0, z - 760.0).length() < 175.0
        for center in [Vector2(-260, -210), Vector2(340, 260), Vector2(520, -440), Vector2(-570, 470), Vector2(760, 430), Vector2(-820, -500), Vector2(-1450, 1350), Vector2(1280, 980)]:
            if Vector2(x, z).distance_to(center) < 190.0:
                blocked = true
                break
        if blocked:
            continue
        var scale_factor := rng.randf_range(1.15, 2.8)
        var root_transform := Transform3D(
            Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3.ONE * scale_factor),
            Vector3(x, _ground_height(x, z), z)
        )
        for part_index in parts.size():
            var part_transform: Transform3D = root_transform * parts[part_index]["local_transform"]
            var batch := batches[part_index] as MultiMesh
            batch.set_instance_transform(counts[part_index], part_transform)
            counts[part_index] += 1
        placed += 1
        if placed % 150 == 0:
            _set_loading_message("Joining real 3D bush assets... %d / 2000" % placed)
            await get_tree().process_frame

    for part_index in batches.size():
        var batch := batches[part_index] as MultiMesh
        batch.visible_instance_count = counts[part_index]
        if counts[part_index] == 0:
            continue
        var instance := MultiMeshInstance3D.new()
        instance.name = "ImportedCC0BushBatchPart%d" % (part_index + 1)
        instance.multimesh = batch
        var material = parts[part_index]["material_override"]
        if material is Material:
            instance.material_override = material
        add_child(instance)
    print("MECRO_ASSET: joined %d real CC0 bush placements into MultiMesh batches" % placed)


func _add_tree(pos: Vector3, scale_factor: float, rng: RandomNumberGenerator) -> void:
    var trunk := MeshInstance3D.new()
    var cm := CylinderMesh.new()
    cm.top_radius = 0.12 * scale_factor
    cm.bottom_radius = 0.48 * scale_factor
    cm.height = 4.8 * scale_factor
    cm.radial_segments = 12
    trunk.mesh = cm
    trunk.material_override = _make_surface_mat(Color(0.20, 0.115, 0.065), 0.72, 0.99)
    trunk.position = pos + Vector3(0, 2.4 * scale_factor, 0)
    add_child(trunk)

    # Three angled limbs break the straight pole silhouette without excessive draw calls.
    for branch_index in 3:
        var branch := MeshInstance3D.new()
        var branch_mesh := CylinderMesh.new()
        branch_mesh.top_radius = 0.055 * scale_factor
        branch_mesh.bottom_radius = 0.14 * scale_factor
        branch_mesh.height = rng.randf_range(1.35, 1.9) * scale_factor
        branch_mesh.radial_segments = 7
        branch.mesh = branch_mesh
        branch.material_override = trunk.material_override
        var angle := TAU * float(branch_index) / 3.0 + rng.randf_range(-0.22, 0.22)
        branch.position = pos + Vector3(cos(angle) * 0.72, rng.randf_range(3.0, 3.8), sin(angle) * 0.72) * scale_factor
        branch.rotation = Vector3(cos(angle) * -0.72, 0.0, sin(angle) * 0.72)
        add_child(branch)

    var shades := [Color(0.045, 0.15, 0.065), Color(0.075, 0.22, 0.09), Color(0.12, 0.29, 0.11), Color(0.19, 0.35, 0.14)]
    # Layered, differently sized crowns create a broader natural canopy silhouette.
    for j in 6:
        var crown := MeshInstance3D.new()
        var sm := SphereMesh.new()
        sm.radius = rng.randf_range(1.15, 1.95) * scale_factor
        sm.height = sm.radius * rng.randf_range(1.25, 1.75)
        sm.radial_segments = 14
        sm.rings = 9
        crown.mesh = sm
        crown.material_override = _make_surface_mat(shades[rng.randi_range(0, shades.size() - 1)], 0.46, 0.98)
        crown.position = pos + Vector3(rng.randf_range(-1.25, 1.25), rng.randf_range(3.8, 5.9), rng.randf_range(-1.25, 1.25)) * scale_factor
        crown.scale = Vector3(rng.randf_range(0.82, 1.22), rng.randf_range(0.88, 1.3), rng.randf_range(0.82, 1.22))
        add_child(crown)

func _create_water_ribbon(centerline: PackedVector3Array, half_width: float, height_offset: float) -> ArrayMesh:
    # One continuous strip avoids visible seams between many overlapping water tiles.
    var vertices := PackedVector3Array()
    var normals := PackedVector3Array()
    var uvs := PackedVector2Array()
    var indices := PackedInt32Array()
    for i in centerline.size():
        var previous := centerline[maxi(0, i - 1)]
        var following := centerline[mini(centerline.size() - 1, i + 1)]
        var tangent := Vector2(following.x - previous.x, following.z - previous.z).normalized()
        var side := Vector2(-tangent.y, tangent.x)
        var center := centerline[i]
        for edge in [-1.0, 1.0]:
            var xz: Vector2 = Vector2(center.x, center.z) + side * half_width * edge
            vertices.append(Vector3(xz.x, _ground_height(xz.x, xz.y) + height_offset, xz.y))
            normals.append(Vector3.UP)
            uvs.append(Vector2(float(i) * 0.12, (edge + 1.0) * 0.5))
        if i < centerline.size() - 1:
            var a := i * 2
            var b := a + 1
            var c := a + 2
            var d := a + 3
            indices.append_array(PackedInt32Array([a, c, b, b, c, d]))
    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX] = vertices
    arrays[Mesh.ARRAY_NORMAL] = normals
    arrays[Mesh.ARRAY_TEX_UV] = uvs
    arrays[Mesh.ARRAY_INDEX] = indices
    var ribbon := ArrayMesh.new()
    ribbon.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
    return ribbon


func _add_river() -> void:
    # Dense centerline sampling creates smooth, continuous water through bends.
    var water_mat := _make_water_material()
    var main_line := PackedVector3Array()
    for i in range(411):
        var z := -20500.0 + float(i) * 100.0
        main_line.append(Vector3(_river_center_x(z), 0.0, z))
    var main_water := MeshInstance3D.new()
    main_water.name = "ContinuousMainRiver"
    # Raise the water surface from the carved riverbed to the surrounding bank
    # datum; otherwise the river looks like a thin blue trench.
    main_water.mesh = _create_water_ribbon(main_line, 34.0, 34.32)
    main_water.material_override = water_mat
    add_child(main_water)

    # The tributary uses the same continuous-ribbon method, without tile gaps.
    var tributary_line := PackedVector3Array()
    for i in range(181):
        var z := 10000.0 - float(i) * 100.0
        tributary_line.append(Vector3(_tributary_center_x(z), 0.0, z))
    var tributary_water := MeshInstance3D.new()
    tributary_water.name = "ContinuousTributary"
    tributary_water.mesh = _create_water_ribbon(tributary_line, 18.0, 19.22)
    tributary_water.material_override = water_mat
    add_child(tributary_water)


func _add_mountains() -> void:
    # Layered mountain ridge: shared materials keep shader compilation and draw overhead lower.
    var rng := RandomNumberGenerator.new()
    rng.seed = 122
    var cliff_material := _make_surface_mat(Color(0.30, 0.34, 0.31), 0.16, 0.99)
    var shoulder_material := _make_surface_mat(Color(0.34, 0.36, 0.34), 0.22, 0.99)
    var scree_material := _make_surface_mat(Color(0.27, 0.29, 0.28), 0.34, 1.0)
    var snow_material := _make_mat(Color(0.72, 0.78, 0.76), 0.94)

    for i in 46:
        var x := 14500.0 + float(i) * 210.0 + rng.randf_range(-90.0, 90.0)
        var z := 16500.0 + sin(float(i) * 0.31) * 1450.0 + rng.randf_range(-450.0, 450.0)
        var h := rng.randf_range(95.0, 225.0)
        var mountain := MeshInstance3D.new()
        var mesh := PrismMesh.new()
        mesh.size = Vector3(rng.randf_range(115.0, 205.0), h, rng.randf_range(130.0, 225.0))
        mountain.mesh = mesh
        mountain.material_override = cliff_material
        mountain.position = Vector3(x, _ground_height(x, z) + h * 0.5 - 8.0, z)
        mountain.rotation.y = rng.randf() * TAU
        add_child(mountain)

        # Offset rock masses soften the repeated triangular ridge silhouette.
        for rock_index in 5:
            var shoulder := MeshInstance3D.new()
            var rock_mesh := SphereMesh.new()
            rock_mesh.radius = rng.randf_range(12.0, 27.0)
            rock_mesh.height = rock_mesh.radius * rng.randf_range(1.0, 1.75)
            rock_mesh.radial_segments = 10
            rock_mesh.rings = 7
            shoulder.mesh = rock_mesh
            shoulder.material_override = shoulder_material if rock_index < 3 else scree_material
            var spread := rng.randf_range(24.0, 72.0)
            shoulder.position = Vector3(x + rng.randf_range(-spread, spread), _ground_height(x, z) + rock_mesh.radius * rng.randf_range(0.25, 0.65), z + rng.randf_range(-spread, spread))
            shoulder.rotation = Vector3(rng.randf_range(-0.35, 0.35), rng.randf() * TAU, rng.randf_range(-0.35, 0.35))
            shoulder.scale = Vector3(rng.randf_range(0.85, 1.45), rng.randf_range(0.65, 1.2), rng.randf_range(0.85, 1.4))
            add_child(shoulder)
        if i > 0 and i % 4 == 0:
            _set_loading_message("Building mountain range... %d%%" % int(float(i) / 46.0 * 100.0))
            await get_tree().process_frame

        # Pale exposed summit stone gives the tallest peaks a distinct high-altitude profile.
        if h > 185.0:
            var summit := MeshInstance3D.new()
            var summit_mesh := SphereMesh.new()
            summit_mesh.radius = rng.randf_range(13.0, 20.0)
            summit_mesh.height = summit_mesh.radius * 0.62
            summit_mesh.radial_segments = 10
            summit_mesh.rings = 6
            summit.mesh = summit_mesh
            summit.material_override = snow_material
            summit.position = mountain.position + Vector3(0.0, h * 0.43, 0.0)
            summit.scale = Vector3(1.35, 0.58, 1.1)
            add_child(summit)

    # A secondary highland chain behind Highland Outpost.
    for i in 13:
        var x := -20500.0 + float(i) * 125.0
        var z := 14500.0 + sin(float(i) * 0.42) * 1100.0
        var h := rng.randf_range(65.0, 125.0)
        var peak := MeshInstance3D.new()
        var peak_mesh := PrismMesh.new()
        peak_mesh.size = Vector3(rng.randf_range(75.0, 115.0), h, rng.randf_range(80.0, 130.0))
        peak.mesh = peak_mesh
        peak.material_override = cliff_material
        peak.position = Vector3(x, _ground_height(x, z) + h * 0.5 - 6.0, z)
        peak.rotation.y = rng.randf() * TAU
        add_child(peak)
        for flank in 2:
            var outcrop := MeshInstance3D.new()
            var outcrop_mesh := SphereMesh.new()
            outcrop_mesh.radius = rng.randf_range(10.0, 18.0)
            outcrop_mesh.height = outcrop_mesh.radius * 1.35
            outcrop_mesh.radial_segments = 9
            outcrop.mesh = outcrop_mesh
            outcrop.material_override = shoulder_material
            outcrop.position = Vector3(x + rng.randf_range(-34.0, 34.0), _ground_height(x, z) + outcrop_mesh.radius * 0.5, z + rng.randf_range(-34.0, 34.0))
            outcrop.rotation.y = rng.randf() * TAU
            add_child(outcrop)
        if i > 0 and i % 5 == 0:
            await get_tree().process_frame

func _add_settlement(center: Vector3, count: int, scale_factor: float, rng: RandomNumberGenerator) -> void:
    # Use real Quaternius CC0 building GLBs for a portion of village homes.
    var imported_buildings: Array[PackedScene] = []
    for asset_path in [
        "res://assets/environment/b_small.glb",
        "res://assets/environment/b_medium.glb",
        "res://assets/environment/b_large.glb"
    ]:
        var resource := load(asset_path)
        if resource is PackedScene:
            imported_buildings.append(resource as PackedScene)

    for i in count:
        var angle := float(i) * 2.399
        var radius := (520.0 + float(i % 10) * 88.0) if scale_factor >= 2.0 else (18.0 + float(i % 6) * 13.0)
        var x := center.x + cos(angle) * radius
        var z := center.z + sin(angle) * radius

        # Replace three out of every four blockout houses with textured imported CC0 3D buildings.
        # Keep a small number of procedural homes for visual variety.
        if not imported_buildings.is_empty() and i % 4 != 3:
            var building := imported_buildings[rng.randi_range(0, imported_buildings.size() - 1)].instantiate()
            if building is Node3D:
                var building_node := building as Node3D
                building_node.name = "ImportedCC0Building_%d" % i
                building_node.position = Vector3(x, _ground_height(x, z), z)
                building_node.scale = Vector3.ONE * scale_factor
                building_node.rotation.y = rng.randf_range(0.0, TAU)
                add_child(building_node)
                if i > 0 and i % 20 == 0:
                    _set_loading_message("Joining real 3D buildings... %d%%" % int(float(i) / float(count) * 100.0))
                    await get_tree().process_frame
                continue

        var w := rng.randf_range(8.0, 13.0) * scale_factor
        var h := rng.randf_range(5.0, 10.0) * scale_factor
        var d := rng.randf_range(8.0, 12.0) * scale_factor
        var house := MeshInstance3D.new()
        var body := BoxMesh.new()
        body.size = Vector3(w, h, d)
        house.mesh = body
        house.material_override = _make_surface_mat([Color(0.55,0.48,0.36), Color(0.58,0.58,0.49), Color(0.43,0.51,0.48)][i % 3], 0.28, 0.92)
        house.position = Vector3(x, _ground_height(x, z) + h * 0.5, z)
        add_child(house)
        var foundation := MeshInstance3D.new()
        var foundation_mesh := BoxMesh.new()
        foundation_mesh.size = Vector3(w * 1.08, 0.42 * scale_factor, d * 1.08)
        foundation.mesh = foundation_mesh
        foundation.material_override = _make_surface_mat(Color(0.30, 0.29, 0.25), 0.38, 0.98)
        foundation.position = house.position + Vector3(0, -h * 0.48, 0)
        add_child(foundation)

        var roof := MeshInstance3D.new()
        var roof_mesh := PrismMesh.new()
        roof_mesh.size = Vector3(w * 1.28, h * 0.52, d * 1.28)
        roof.mesh = roof_mesh
        roof.material_override = _make_surface_mat([Color(0.25, 0.15, 0.11), Color(0.32, 0.20, 0.14), Color(0.20, 0.23, 0.22)][i % 3], 0.42, 0.96)
        roof.position = house.position + Vector3(0, h * 0.62, 0)
        add_child(roof)

        # A small chimney, fascia edge and wall trim add recognizable house detail.
        var chimney := MeshInstance3D.new()
        var chimney_mesh := BoxMesh.new()
        chimney_mesh.size = Vector3(maxf(0.8, w * 0.11), h * 0.48, maxf(0.8, d * 0.12))
        chimney.mesh = chimney_mesh
        chimney.material_override = _make_surface_mat(Color(0.31, 0.25, 0.21), 0.48, 0.97)
        chimney.position = house.position + Vector3(w * 0.30, h * 0.84, -d * 0.22)
        add_child(chimney)

        # Front entrance, frame and windows make each settlement feel less like blockout geometry.
        var door := MeshInstance3D.new()
        var door_mesh := BoxMesh.new()
        door_mesh.size = Vector3(maxf(0.9, w * 0.13), h * 0.52, 0.12)
        door.mesh = door_mesh
        door.material_override = _make_surface_mat(Color(0.22, 0.12, 0.07), 0.55, 0.9)
        door.position = house.position + Vector3(0, -h * 0.22, d * 0.505)
        add_child(door)

        for side in [-1.0, 1.0]:
            var window := MeshInstance3D.new()
            var window_mesh := BoxMesh.new()
            window_mesh.size = Vector3(w * 0.19, h * 0.22, 0.10)
            window.mesh = window_mesh
            var glass := StandardMaterial3D.new()
            glass.albedo_color = Color(0.12, 0.34, 0.43, 0.88)
            glass.metallic = 0.12
            glass.roughness = 0.22
            glass.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
            window.material_override = glass
            window.position = house.position + Vector3(side * w * 0.29, h * 0.12, d * 0.505)
            add_child(window)

            var sill := MeshInstance3D.new()
            var sill_mesh := BoxMesh.new()
            sill_mesh.size = Vector3(w * 0.23, 0.10, 0.22)
            sill.mesh = sill_mesh
            sill.material_override = _make_mat(Color(0.72, 0.66, 0.52))
            sill.position = window.position + Vector3(0, -h * 0.14, 0.02)
            add_child(sill)
        if i > 0 and i % 4 == 0:
            _set_loading_message("Building homes... %d%%" % int(float(i) / float(count) * 100.0))
            await get_tree().process_frame

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.floor_snap_length = 0.55
    player.floor_max_angle = deg_to_rad(50.0)
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.34
    capsule.height = 1.86
    collision.shape = capsule
    collision.position.y = 0.93
    player.add_child(collision)
    add_child(player)

    var skin := _make_mat(Color(0.57, 0.36, 0.25), 0.82)
    var skin_light := _make_mat(Color(0.68, 0.46, 0.33), 0.78)
    var shirt := _make_mat(Color(0.055, 0.16, 0.22), 0.84)
    var shirt_edge := _make_mat(Color(0.12, 0.29, 0.34), 0.78)
    var pants := _make_mat(Color(0.075, 0.095, 0.12), 0.94)
    var shoes := _make_mat(Color(0.025, 0.03, 0.035), 0.72)
    var hair_mat := _make_mat(Color(0.035, 0.024, 0.018), 0.96)
    var detail_mat := _make_mat(Color(0.025, 0.045, 0.052), 0.55)

    # Neck and shaped upper body, with a broader shoulder line and narrower waist.
    var neck := MeshInstance3D.new()
    var neck_mesh := CylinderMesh.new()
    neck_mesh.top_radius = 0.105
    neck_mesh.bottom_radius = 0.125
    neck_mesh.height = 0.20
    neck.mesh = neck_mesh
    neck.material_override = skin
    neck.position = Vector3(0, 1.79, 0)
    player.add_child(neck)

    var torso := MeshInstance3D.new()
    var torso_mesh := CapsuleMesh.new()
    torso_mesh.radius = 0.32
    torso_mesh.height = 0.94
    torso.mesh = torso_mesh
    torso.material_override = shirt
    torso.position = Vector3(0, 1.30, 0)
    torso.scale = Vector3(1.13, 1.0, 0.82)
    player.add_child(torso)

    var shoulder_line := MeshInstance3D.new()
    var shoulder_mesh := CapsuleMesh.new()
    shoulder_mesh.radius = 0.19
    shoulder_mesh.height = 0.92
    shoulder_line.mesh = shoulder_mesh
    shoulder_line.material_override = shirt
    shoulder_line.rotation.z = PI * 0.5
    shoulder_line.position = Vector3(0, 1.61, 0)
    player.add_child(shoulder_line)

    var waist := MeshInstance3D.new()
    var waist_mesh := CylinderMesh.new()
    waist_mesh.top_radius = 0.255
    waist_mesh.bottom_radius = 0.29
    waist_mesh.height = 0.28
    waist.mesh = waist_mesh
    waist.material_override = pants
    waist.position = Vector3(0, 0.86, 0)
    player.add_child(waist)

    # Jacket front, zipper and collar give the torso layered clothing detail.
    var jacket_front := MeshInstance3D.new()
    var jacket_mesh := BoxMesh.new()
    jacket_mesh.size = Vector3(0.075, 0.58, 0.035)
    jacket_front.mesh = jacket_mesh
    jacket_front.material_override = shirt_edge
    jacket_front.position = Vector3(0, 1.34, -0.265)
    player.add_child(jacket_front)

    var zipper := MeshInstance3D.new()
    var zipper_mesh := BoxMesh.new()
    zipper_mesh.size = Vector3(0.018, 0.43, 0.018)
    zipper.mesh = zipper_mesh
    zipper.material_override = _make_mat(Color(0.62, 0.59, 0.48), 0.42)
    zipper.position = Vector3(0, 1.31, -0.291)
    player.add_child(zipper)

    for side in [-1.0, 1.0]:
        var collar := MeshInstance3D.new()
        var collar_mesh := BoxMesh.new()
        collar_mesh.size = Vector3(0.16, 0.19, 0.07)
        collar.mesh = collar_mesh
        collar.material_override = shirt_edge
        collar.position = Vector3(side * 0.105, 1.72, -0.205)
        collar.rotation.z = side * -0.28
        player.add_child(collar)

    # Natural head shape, jaw, ears, short textured hair and a readable face.
    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.235
    head_mesh.height = 0.49
    head.mesh = head_mesh
    head.material_override = skin_light
    head.position = Vector3(0, 2.04, -0.015)
    head.scale = Vector3(0.91, 1.0, 0.88)
    player.add_child(head)

    var jaw := MeshInstance3D.new()
    var jaw_mesh := SphereMesh.new()
    jaw_mesh.radius = 0.17
    jaw_mesh.height = 0.22
    jaw.mesh = jaw_mesh
    jaw.material_override = skin
    jaw.position = Vector3(0, 1.91, -0.055)
    jaw.scale = Vector3(0.92, 0.72, 0.82)
    player.add_child(jaw)

    var hair := MeshInstance3D.new()
    var hair_mesh := SphereMesh.new()
    hair_mesh.radius = 0.245
    hair_mesh.height = 0.29
    hair.mesh = hair_mesh
    hair.material_override = hair_mat
    hair.position = Vector3(0, 2.205, 0.015)
    hair.scale = Vector3(1.02, 0.76, 1.0)
    player.add_child(hair)

    var fringe := MeshInstance3D.new()
    var fringe_mesh := BoxMesh.new()
    fringe_mesh.size = Vector3(0.31, 0.075, 0.13)
    fringe.mesh = fringe_mesh
    fringe.material_override = hair_mat
    fringe.position = Vector3(0, 2.17, -0.19)
    fringe.rotation.z = -0.08
    player.add_child(fringe)

    var eye_white := _make_mat(Color(0.86, 0.82, 0.72), 0.42)
    var eye_dark := _make_mat(Color(0.035, 0.025, 0.02), 0.38)
    for side in [-1.0, 1.0]:
        var ear := MeshInstance3D.new()
        var ear_mesh := SphereMesh.new()
        ear_mesh.radius = 0.043
        ear.mesh = ear_mesh
        ear.material_override = skin_light
        ear.position = Vector3(side * 0.207, 2.025, -0.005)
        ear.scale = Vector3(0.68, 0.92, 0.48)
        player.add_child(ear)

        var eye_base := MeshInstance3D.new()
        var eye_base_mesh := SphereMesh.new()
        eye_base_mesh.radius = 0.038
        eye_base_mesh.height = 0.045
        eye_base.mesh = eye_base_mesh
        eye_base.material_override = eye_white
        eye_base.position = Vector3(side * 0.083, 2.055, -0.209)
        eye_base.scale = Vector3(1.0, 0.72, 0.55)
        player.add_child(eye_base)

        var pupil := MeshInstance3D.new()
        var pupil_mesh := SphereMesh.new()
        pupil_mesh.radius = 0.019
        pupil.mesh = pupil_mesh
        pupil.material_override = eye_dark
        pupil.position = Vector3(side * 0.083, 2.052, -0.232)
        player.add_child(pupil)

        var brow := MeshInstance3D.new()
        var brow_mesh := BoxMesh.new()
        brow_mesh.size = Vector3(0.095, 0.025, 0.025)
        brow.mesh = brow_mesh
        brow.material_override = hair_mat
        brow.position = Vector3(side * 0.083, 2.105, -0.215)
        brow.rotation.z = side * 0.10
        player.add_child(brow)

    var nose := MeshInstance3D.new()
    var nose_mesh := SphereMesh.new()
    nose_mesh.radius = 0.043
    nose_mesh.height = 0.072
    nose.mesh = nose_mesh
    nose.material_override = skin_light
    nose.position = Vector3(0, 2.005, -0.235)
    nose.scale = Vector3(0.78, 1.0, 0.9)
    player.add_child(nose)

    var mouth := MeshInstance3D.new()
    var mouth_mesh := BoxMesh.new()
    mouth_mesh.size = Vector3(0.075, 0.012, 0.018)
    mouth.mesh = mouth_mesh
    mouth.material_override = detail_mat
    mouth.position = Vector3(0, 1.955, -0.218)
    player.add_child(mouth)

    # Hip-mounted leg pivots swing from the hips instead of rotating at mid-thigh.
    for side in [-1.0, 1.0]:
        var leg_pivot := Node3D.new()
        leg_pivot.position = Vector3(side * 0.16, 0.83, 0.0)
        player.add_child(leg_pivot)
        var upper_leg := MeshInstance3D.new()
        var upper_mesh := CapsuleMesh.new()
        upper_mesh.radius = 0.145
        upper_mesh.height = 0.62
        upper_leg.mesh = upper_mesh
        upper_leg.material_override = pants
        upper_leg.position = Vector3(0, -0.31, 0)
        leg_pivot.add_child(upper_leg)
        var knee := MeshInstance3D.new()
        var knee_mesh := SphereMesh.new()
        knee_mesh.radius = 0.14
        knee.mesh = knee_mesh
        knee.material_override = pants
        knee.position = Vector3(0, -0.59, 0)
        leg_pivot.add_child(knee)
        var lower_leg := MeshInstance3D.new()
        var lower_mesh := CapsuleMesh.new()
        lower_mesh.radius = 0.105
        lower_mesh.height = 0.53
        lower_leg.mesh = lower_mesh
        lower_leg.material_override = pants
        lower_leg.position = Vector3(0, -0.82, 0)
        leg_pivot.add_child(lower_leg)
        var boot := MeshInstance3D.new()
        var boot_mesh := BoxMesh.new()
        boot_mesh.size = Vector3(0.25, 0.16, 0.38)
        boot.mesh = boot_mesh
        boot.material_override = shoes
        boot.position = Vector3(0, -1.03, -0.075)
        leg_pivot.add_child(boot)
        limbs.append(leg_pivot)

        var arm_pivot := Node3D.new()
        arm_pivot.position = Vector3(side * 0.43, 1.61, 0.0)
        player.add_child(arm_pivot)
        var shoulder := MeshInstance3D.new()
        var shoulder_mesh2 := SphereMesh.new()
        shoulder_mesh2.radius = 0.16
        shoulder.mesh = shoulder_mesh2
        shoulder.material_override = shirt
        shoulder.position = Vector3(0, -0.05, 0)
        arm_pivot.add_child(shoulder)
        var upper_arm := MeshInstance3D.new()
        var upper_arm_mesh := CapsuleMesh.new()
        upper_arm_mesh.radius = 0.115
        upper_arm_mesh.height = 0.42
        upper_arm.mesh = upper_arm_mesh
        upper_arm.material_override = shirt
        upper_arm.position = Vector3(side * 0.015, -0.25, 0)
        arm_pivot.add_child(upper_arm)
        var elbow := MeshInstance3D.new()
        var elbow_mesh := SphereMesh.new()
        elbow_mesh.radius = 0.105
        elbow.mesh = elbow_mesh
        elbow.material_override = shirt
        elbow.position = Vector3(side * 0.015, -0.46, 0)
        arm_pivot.add_child(elbow)
        var forearm := MeshInstance3D.new()
        var forearm_mesh := CapsuleMesh.new()
        forearm_mesh.radius = 0.09
        forearm_mesh.height = 0.39
        forearm.mesh = forearm_mesh
        forearm.material_override = shirt_edge
        forearm.position = Vector3(side * 0.015, -0.66, -0.005)
        arm_pivot.add_child(forearm)
        var hand := MeshInstance3D.new()
        var hand_mesh := SphereMesh.new()
        hand_mesh.radius = 0.09
        hand.mesh = hand_mesh
        hand.material_override = skin_light
        hand.position = Vector3(side * 0.015, -0.91, -0.015)
        hand.scale = Vector3(0.85, 1.15, 0.72)
        arm_pivot.add_child(hand)
        limbs.append(arm_pivot)

    # Backpack remains visible from the third-person follow camera.
    var backpack := MeshInstance3D.new()
    var pack_mesh := BoxMesh.new()
    pack_mesh.size = Vector3(0.42, 0.48, 0.19)
    backpack.mesh = pack_mesh
    backpack.material_override = _make_mat(Color(0.09, 0.13, 0.10), 0.96)
    backpack.position = Vector3(0, 1.32, 0.29)
    player.add_child(backpack)
    var pack_strap := MeshInstance3D.new()
    var strap_mesh := BoxMesh.new()
    strap_mesh.size = Vector3(0.07, 0.55, 0.025)
    pack_strap.mesh = strap_mesh
    pack_strap.material_override = detail_mat
    pack_strap.position = Vector3(0.24, 1.32, -0.12)
    player.add_child(pack_strap)

    # Use the downloaded, textured CC0 anime-human GLB as the actual player
    # visual. Previously a valid static GLB was hidden, leaving only the crude
    # procedural mannequin visible; that was the main reason the player looked
    # like a robot. Prefer the animated pack, then the detailed static model.
    var character_resource: Resource = load("res://assets/characters/anime-man-character-animated.glb")
    if not character_resource is PackedScene:
        character_resource = load("res://assets/characters/anime-man-character.glb")
    if character_resource is PackedScene:
        var character_instance := (character_resource as PackedScene).instantiate()
        if character_instance is Node3D:
            player_asset = character_instance as Node3D
            player_asset.name = "ImportedAnimeRealisticCharacter"
            player_asset.position = Vector3.ZERO
            # Movement is already forward; rotate only the visual mesh to face that direction.
            # The imported GLB faces opposite to Godot's player forward (-Z).
            player_asset.rotation.y = PI
            player_asset.scale = Vector3.ONE * 1.12
            player.add_child(player_asset)
            player_animation_player = _find_character_animation_player(player_asset)
            # Never show the primitive capsule/boxes over the real model.
            for generated_part in player.get_children():
                if generated_part is MeshInstance3D:
                    generated_part.visible = false
            for generated_limb in limbs:
                generated_limb.visible = false
            if player_animation_player != null:
                print("MECRO_ASSET: animated 3D anime human active; clips=", player_animation_player.get_animation_list())
                _play_character_animation("idle")
            else:
                # Keep the real textured model visible even when its source has
                # no rigged clips. Root motion still follows physics and gait.
                print("MECRO_ASSET: detailed static 3D anime human active; procedural mannequin hidden")
    else:
        push_warning("MECRO_ASSET: character GLB download/import failed; procedural fallback remains visible")

    player.position = Vector3(0, _terrain_surface_height(0.0, 8.0) + 0.06, 8.0)
    pivot = Node3D.new()
    pivot.position = player.global_position + Vector3(0, 1.5, 0)
    add_child(pivot)
    camera = Camera3D.new()
    camera.position = Vector3(0, 2.25, 4.55)
    camera.rotation.x = -0.42
    camera.fov = 68.0
    camera.far = 6000.0
    camera.current = true
    pivot.add_child(camera)

func _find_character_animation_player(root: Node) -> AnimationPlayer:
    if root is AnimationPlayer:
        return root as AnimationPlayer
    for child in root.get_children():
        var found := _find_character_animation_player(child)
        if found != null:
            return found
    return null


func _play_character_animation(state: String) -> void:
    if player_animation_player == null:
        return
    var wanted := state.to_lower()
    var selected := ""
    var fallback := ""
    for animation_name in player_animation_player.get_animation_list():
        var lowered := animation_name.to_lower()
        if lowered.contains(wanted):
            selected = animation_name
            break
        if wanted == "run" and (lowered.contains("run") or lowered.contains("sprint") or lowered.contains("jog") or lowered.contains("walk")):
            fallback = animation_name
        elif wanted == "walk" and (lowered.contains("walk") or lowered.contains("jog")):
            fallback = animation_name
        elif wanted == "jump" and (lowered.contains("jump") or lowered.contains("fall")):
            fallback = animation_name
        elif wanted == "idle" and (lowered.contains("idle") or lowered.contains("stand")):
            fallback = animation_name
    if selected.is_empty():
        selected = fallback
    if not selected.is_empty() and selected != current_character_animation:
        current_character_animation = selected
        player_animation_player.play(selected, 0.18)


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

    joy_base = Panel.new()
    joy_base.size = Vector2(150, 150)
    joy_base.position = Vector2(34, -184)
    joy_base.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    var joy_outer := StyleBoxFlat.new()
    joy_outer.bg_color = Color(0.08, 0.18, 0.16, 0.42)
    joy_outer.corner_radius_top_left = 75
    joy_outer.corner_radius_top_right = 75
    joy_outer.corner_radius_bottom_left = 75
    joy_outer.corner_radius_bottom_right = 75
    joy_outer.border_width_left = 2
    joy_outer.border_width_right = 2
    joy_outer.border_width_top = 2
    joy_outer.border_width_bottom = 2
    joy_outer.border_color = Color(0.72, 0.88, 0.76, 0.75)
    joy_base.add_theme_stylebox_override("panel", joy_outer)
    touch_ui.add_child(joy_base)
    joy_knob = Panel.new()
    joy_knob.size = Vector2(58, 58)
    joy_knob.position = Vector2(46, 46)
    var joy_inner := StyleBoxFlat.new()
    joy_inner.bg_color = Color(0.65, 0.9, 0.78, 0.88)
    joy_inner.corner_radius_top_left = 29
    joy_inner.corner_radius_top_right = 29
    joy_inner.corner_radius_bottom_left = 29
    joy_inner.corner_radius_bottom_right = 29
    joy_knob.add_theme_stylebox_override("panel", joy_inner)
    joy_base.add_child(joy_knob)

    var jump_btn := _make_button("JUMP", Vector2(-92, -98))
    jump_btn.pressed.connect(_jump)
    var run_btn := _make_button("RUN", Vector2(-92, -184))
    run_btn.button_down.connect(func(): running = true)
    run_btn.button_up.connect(func(): running = false)
    var drive_btn := _make_button("DRIVE", Vector2(-178, -184))
    drive_btn.pressed.connect(_toggle_driving)
    var talk_btn := _make_button("TALK", Vector2(-178, -98))
    talk_btn.pressed.connect(_talk_to_nearest_npc)
    var fly_btn := _make_button("FLY", Vector2(-264, -184))
    fly_btn.pressed.connect(_toggle_fly)
    fly_up_button = _make_button("UP", Vector2(-350, -184))
    fly_up_button.button_down.connect(func(): fly_vertical = 1.0)
    fly_up_button.button_up.connect(func(): fly_vertical = 0.0)
    fly_down_button = _make_button("DOWN", Vector2(-350, -98))
    fly_down_button.button_down.connect(func(): fly_vertical = -1.0)
    fly_down_button.button_up.connect(func(): fly_vertical = 0.0)
    fly_up_button.visible = false
    fly_down_button.visible = false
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

    var map_btn := _make_button("MAP", Vector2(-264, -270))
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
    title.text = "MECRO WILD VALLEY  •  WORLD ATLAS"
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
    legend.text = "DRAG: MOVE MAP  •  TAP: SET DESTINATION  •  WHEEL: ZOOM  •  YOU / CITY / RIVER / AIRPORT / HARBOR"
    legend.position = Vector2(18, -48)
    legend.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    legend.add_theme_font_size_override("font_size", 12)
    legend.add_theme_color_override("font_color", Color(0.88, 0.93, 0.86))
    map_overlay.add_child(legend)

func _toggle_fly() -> void:
    fly_mode = not fly_mode
    fly_vertical = 0.0
    if fly_up_button != null:
        fly_up_button.visible = fly_mode
        fly_down_button.visible = fly_mode
    if fly_mode:
        driving = false
        vehicle_speed = 0.0
        player.velocity = Vector3.ZERO
        vehicle_label.text = "FLY MODE ON  •  UP/DOWN buttons change altitude"
    else:
        vehicle_label.text = "FLY MODE OFF  •  Walk or use DRIVE"

func _toggle_map() -> void:
    if map_overlay == null:
        return
    map_overlay.visible = not map_overlay.visible
    joy_vector = Vector2.ZERO
    joy_touch = -1
    look_touch = -1
    if map_overlay.visible:
        map_view.player_position = player.position
        map_view.queue_redraw()

func _make_button(text_value: String, offset: Vector2) -> Button:
    var b := Button.new()
    b.text = text_value
    b.size = Vector2(76, 76)
    b.position = offset
    b.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    b.add_theme_font_size_override("font_size", 13)
    b.add_theme_color_override("font_color", Color.WHITE)
    b.add_theme_stylebox_override("normal", _button_style(Color(0.05, 0.34, 0.27, 0.92)))
    b.add_theme_stylebox_override("pressed", _button_style(Color(0.12, 0.52, 0.38, 1.0)))
    touch_ui.add_child(b)
    return b

func _button_style(color: Color) -> StyleBoxFlat:
    var st := StyleBoxFlat.new()
    st.bg_color = color
    st.corner_radius_top_left = 38
    st.corner_radius_top_right = 38
    st.corner_radius_bottom_left = 38
    st.corner_radius_bottom_right = 38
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
            pitch = clamp(pitch - event.relative.y * 0.004, -0.75, 0.65)
            pivot.rotation = Vector3(pitch, yaw, 0)
    elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
        yaw -= event.relative.x * 0.006
        pitch = clamp(pitch - event.relative.y * 0.004, -0.75, 0.65)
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
    if player_asset != null and is_instance_valid(player_asset):
        player_asset.visible = show_model

func _build_weather_particles() -> void:
    var rain_mesh := BoxMesh.new()
    rain_mesh.size = Vector3(0.035, 0.72, 0.035)
    var rain_mat := StandardMaterial3D.new()
    rain_mat.albedo_color = Color(0.58, 0.72, 0.82, 0.72)
    rain_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    rain_mesh.material = rain_mat
    rain_particles = GPUParticles3D.new()
    rain_particles.name = "AutomaticRain"
    rain_particles.amount = 420
    rain_particles.lifetime = 1.8
    rain_particles.visibility_aabb = AABB(Vector3(-28, -24, -28), Vector3(56, 48, 56))
    var rain_process := ParticleProcessMaterial.new()
    rain_process.direction = Vector3(0.0, -1.0, 0.0)
    rain_process.spread = 7.0
    rain_process.initial_velocity_min = 17.0
    rain_process.initial_velocity_max = 23.0
    rain_process.gravity = Vector3(0.0, -9.8, 0.0)
    rain_process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
    rain_process.emission_box_extents = Vector3(24.0, 12.0, 24.0)
    rain_particles.process_material = rain_process
    rain_particles.draw_pass_1 = rain_mesh
    rain_particles.emitting = false
    add_child(rain_particles)

    var snow_mesh := SphereMesh.new()
    snow_mesh.radius = 0.075
    snow_mesh.height = 0.15
    var snow_mat := StandardMaterial3D.new()
    snow_mat.albedo_color = Color(0.92, 0.97, 1.0, 0.94)
    snow_mat.roughness = 0.9
    snow_mesh.material = snow_mat
    snow_particles = GPUParticles3D.new()
    snow_particles.name = "AutomaticSnow"
    snow_particles.amount = 240
    snow_particles.lifetime = 5.5
    snow_particles.visibility_aabb = AABB(Vector3(-28, -24, -28), Vector3(56, 48, 56))
    var snow_process := ParticleProcessMaterial.new()
    snow_process.direction = Vector3(-0.12, -1.0, 0.08)
    snow_process.spread = 18.0
    snow_process.initial_velocity_min = 1.0
    snow_process.initial_velocity_max = 2.4
    snow_process.gravity = Vector3(0.0, -0.65, 0.0)
    snow_process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
    snow_process.emission_box_extents = Vector3(22.0, 12.0, 22.0)
    snow_particles.process_material = snow_process
    snow_particles.draw_pass_1 = snow_mesh
    snow_particles.emitting = false
    add_child(snow_particles)

func _set_automatic_weather(state: int) -> void:
    weather_state = state
    rain_particles.emitting = state == 1
    snow_particles.emitting = state == 2
    match state:
        0:
            game_environment.fog_enabled = false
            game_environment.fog_density = 0.0
            game_environment.fog_light_color = Color(0.62, 0.72, 0.68)
        1:
            game_environment.fog_enabled = false
            game_environment.fog_density = 0.0
            game_environment.fog_light_color = Color(0.34, 0.43, 0.50)
        2:
            game_environment.fog_enabled = false
            game_environment.fog_density = 0.0
            game_environment.fog_light_color = Color(0.70, 0.78, 0.86)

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

    # Reuse the imported detailed human character for town NPCs as well.
    # Hide the primitive blockout body only when the GLB loads successfully.
    var npc_resource: Resource = load("res://assets/characters/anime-man-character-animated.glb")
    if not npc_resource is PackedScene:
        npc_resource = load("res://assets/characters/anime-man-character.glb")
    if npc_resource is PackedScene:
        var npc_instance := (npc_resource as PackedScene).instantiate()
        if npc_instance is Node3D:
            var npc_model := npc_instance as Node3D
            npc_model.name = "ImportedTownHuman_" + role.replace(" ", "")
            npc_model.scale = Vector3.ONE * 0.88
            npc.add_child(npc_model)
            shirt.visible = false
            head.visible = false
            print("MECRO_ASSET: imported human NPC active for ", role)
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
        player.global_position = drive_target.global_position + drive_target.global_basis.x * 3.2 + Vector3(0, 1.0, 0)
        vehicle_speed = 0.0
        vehicle_label.text = "Walk near the red car and tap DRIVE"

func _jump() -> void:
    if player.is_on_floor():
        player.velocity.y = 6.5

func _process(delta: float) -> void:
    # World generation yields frames before the player and HUD exist.
    if player == null or not is_instance_valid(player):
        return
    elapsed += delta
    weather_time += delta
    if weather_time >= weather_interval:
        weather_time = 0.0
        var next_state := weather_rng.randi_range(0, 2)
        if next_state == weather_state:
            next_state = (next_state + 1 + weather_rng.randi_range(0, 1)) % 3
        _set_automatic_weather(next_state)
        weather_interval = weather_rng.randf_range(75.0, 145.0)

    # A complete automatic day/night cycle takes seven in-game minutes.
    var phase := fposmod(elapsed / 420.0, 1.0)
    var sun_angle := phase * TAU - PI * 0.5
    var daylight: float = clampf((sin(sun_angle) + 0.10) / 0.55, 0.0, 1.0)
    sun.rotation_degrees = Vector3(-sin(sun_angle) * 65.0, phase * 360.0, 0)
    var weather_light := 0.62 if weather_state == 1 else (0.82 if weather_state == 2 else 1.0)
    # Raise moonlit ambient visibility at night; keep daylight noticeably brighter.
    game_environment.ambient_light_energy = 0.62 + daylight * 0.34
    sun.light_energy = (0.28 + daylight * 1.20) * weather_light
    sun.light_color = Color(0.68, 0.76, 1.0).lerp(Color(1.0, 0.88, 0.68), daylight)
    var sky_top := Color(0.035, 0.055, 0.12).lerp(Color(0.12, 0.34, 0.58), daylight)
    var sky_horizon := Color(0.10, 0.14, 0.23).lerp(Color(0.68, 0.78, 0.77), daylight)
    if weather_state == 1:
        sky_top = sky_top.lerp(Color(0.22, 0.27, 0.32), 0.48)
        sky_horizon = sky_horizon.lerp(Color(0.40, 0.46, 0.49), 0.42)
    elif weather_state == 2:
        sky_top = sky_top.lerp(Color(0.58, 0.68, 0.78), 0.38)
        sky_horizon = sky_horizon.lerp(Color(0.78, 0.84, 0.90), 0.42)
    sky_mat.sky_top_color = sky_top
    sky_mat.sky_horizon_color = sky_horizon
    if rain_particles:
        rain_particles.global_position = player.global_position + Vector3(0, 12, 0)
    if snow_particles:
        snow_particles.global_position = player.global_position + Vector3(0, 12, 0)
    if hint:
        var time_text := "DAY ☀" if daylight > 0.5 else "NIGHT ☾"
        var weather_names: PackedStringArray = ["CLEAR", "RAIN", "SNOW"]
        var weather_text: String = weather_names[clampi(weather_state, 0, 2)]
        hint.text = time_text + "  •  " + weather_text
    _check_mission_progress()
    if map_view != null and map_overlay.visible:
        map_view.player_position = player.global_position
        map_view.queue_redraw()

func _physics_process(delta: float) -> void:
    # Physics callbacks run while the asynchronous world is still loading.
    if player == null or pivot == null or not is_instance_valid(player) or not is_instance_valid(pivot):
        return
    var keyboard := Vector2(
        Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"),
        Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
    )
    var input_vec := joy_vector if joy_vector.length() > 0.05 else keyboard
    if fly_mode:
        var fly_forward := Vector3(-sin(yaw), 0.0, -cos(yaw))
        var fly_right := Vector3(cos(yaw), 0.0, -sin(yaw))
        var fly_direction := (fly_right * input_vec.x + fly_forward * input_vec.y).normalized()
        var fly_speed := 32.0 if running else 18.0
        player.velocity = Vector3.ZERO
        player.global_position += (fly_direction * fly_speed + Vector3.UP * fly_vertical * fly_speed) * delta
        player.global_position.x = clamp(player.global_position.x, -WORLD_SIZE * 0.48, WORLD_SIZE * 0.48)
        player.global_position.z = clamp(player.global_position.z, -WORLD_SIZE * 0.48, WORLD_SIZE * 0.48)
        player.global_position.y = clamp(player.global_position.y, 2.0, 850.0)
        _play_character_animation("idle")
        pivot.global_position = player.global_position + Vector3(0, 1.5, 0)
        return
    if driving:
        var steer := input_vec.x
        var throttle := -input_vec.y
        var car_body := drive_target as VehicleBody3D
        if car_body != null:
            # Steering is applied to the front VehicleWheel3D pair. Engine and
            # brake forces are simulated by the native rigid-body vehicle solver.
            # Reduce steering at high speed to prevent twitchy arcade-like flips.
            var speed_ratio := clampf(car_body.linear_velocity.length() / 42.0, 0.0, 1.0)
            car_body.steering = steer * lerpf(0.48, 0.22, speed_ratio)
            # Ease engine torque as the car approaches its designed top speed.
            var forward_speed := absf(car_body.linear_velocity.dot(-car_body.global_basis.z))
            var torque_factor := clampf(1.0 - forward_speed / 48.0, 0.18, 1.0)
            car_body.engine_force = throttle * 2100.0 * torque_factor
            # Firm service braking when the player releases throttle.
            car_body.brake = 0.0 if absf(throttle) > 0.08 else 30.0
            vehicle_speed = car_body.linear_velocity.length()
            player.global_position = car_body.global_position + Vector3(0.0, 1.0, 0.0)
            pivot.global_position = player.global_position + Vector3(0, 1.5, 0)
        _play_character_animation("idle")
        return
    var forward := Vector3(-sin(yaw), 0.0, -cos(yaw))
    var right := Vector3(cos(yaw), 0.0, -sin(yaw))
    var direction := (right * input_vec.x + forward * input_vec.y).normalized()
    var speed := 11.5 if running else 6.2
    # Acceleration, braking and air control give the CharacterBody3D a less
    # mechanical response while keeping movement deterministic on Android.
    var target_velocity := direction * speed
    var acceleration := 38.0 if player.is_on_floor() else 6.5
    if direction.length() > 0.05:
        player.velocity.x = move_toward(player.velocity.x, target_velocity.x, acceleration * delta)
        player.velocity.z = move_toward(player.velocity.z, target_velocity.z, acceleration * delta)
        player.rotation.y = lerp_angle(player.rotation.y, atan2(-direction.x, -direction.z), delta * 9.0)
        # Alternating hip/shoulder motion with body lean and vertical gait response.
        gait_phase += delta * (13.0 if running else 8.2)
        var gait_amount := 0.88 if running else 0.58
        for i in limbs.size():
            var phase_offset := 0.0 if i == 0 or i == 3 else PI
            limbs[i].rotation.x = sin(gait_phase + phase_offset) * gait_amount
        player.rotation.z = lerpf(player.rotation.z, -input_vec.x * 0.10, delta * 5.0)
        # Whole-model weight shift keeps even a non-rigged imported character
        # from gliding like a rigid mannequin; rigged GLBs also play walk/run clips.
        if player_asset != null and player_animation_player == null:
            player_asset.rotation.z = sin(gait_phase) * (0.035 if running else 0.022)
            player_asset.rotation.x = cos(gait_phase * 2.0) * 0.018
    else:
        var ground_friction := 28.0 if player.is_on_floor() else 2.2
        player.velocity.x = move_toward(player.velocity.x, 0.0, ground_friction * delta)
        player.velocity.z = move_toward(player.velocity.z, 0.0, ground_friction * delta)
        gait_phase = 0.0
        player.rotation.z = lerpf(player.rotation.z, 0.0, delta * 5.0)
        if player_asset != null and player_animation_player == null:
            player_asset.rotation.z = lerpf(player_asset.rotation.z, 0.0, delta * 4.0)
            player_asset.rotation.x = lerpf(player_asset.rotation.x, 0.0, delta * 4.0)
        for limb in limbs:
            limb.rotation.x = move_toward(limb.rotation.x, 0.0, delta * 5.5)
    if not player.is_on_floor():
        player.velocity.y -= 24.0 * delta
    else:
        player.velocity.y = maxf(player.velocity.y, 0.0)
    player.move_and_slide()
    # Recover safely if a terrain seam or steep edge ever drops the capsule
    # below the sampled collision surface; normal movement remains physics-driven.
    var safe_floor_y := _terrain_surface_height(player.global_position.x, player.global_position.z)
    if player.global_position.y < safe_floor_y - 4.0:
        player.global_position.y = safe_floor_y + 0.08
        player.velocity.y = 0.0
    if not player.is_on_floor():
        _play_character_animation("jump")
    elif direction.length() > 0.05:
        _play_character_animation("run" if running else "walk")
    else:
        _play_character_animation("idle")
    pivot.global_position = player.global_position + Vector3(0, 1.5, 0)
    player.position.x = clamp(player.position.x, -WORLD_SIZE * 0.48, WORLD_SIZE * 0.48)
    player.position.z = clamp(player.position.z, -WORLD_SIZE * 0.48, WORLD_SIZE * 0.48)



func _add_world_details() -> void:
    # A raised bridge connects both banks where the main road crosses the river.
    var bridge_y := _terrain_base_height(0.0, 0.0) - 0.36
    var deck := MeshInstance3D.new()
    var deck_mesh := BoxMesh.new()
    deck_mesh.size = Vector3(112.0, 1.25, 26.0)
    deck.mesh = deck_mesh
    deck.material_override = _make_surface_mat(Color(0.22, 0.24, 0.23), 0.38, 0.82)
    deck.position = Vector3(0.0, bridge_y, 0.0)
    add_child(deck)
    var bridge_body := StaticBody3D.new()
    bridge_body.name = "RiverBridgeCollision"
    var bridge_collision := CollisionShape3D.new()
    var bridge_shape := BoxShape3D.new()
    bridge_shape.size = Vector3(112.0, 1.25, 26.0)
    bridge_collision.shape = bridge_shape
    bridge_body.add_child(bridge_collision)
    bridge_body.position = deck.position
    add_child(bridge_body)
    for side in [-1.0, 1.0]:
        var rail := MeshInstance3D.new()
        var rail_mesh := BoxMesh.new()
        rail_mesh.size = Vector3(112.0, 1.15, 0.32)
        rail.mesh = rail_mesh
        rail.material_override = _make_mat(Color(0.42, 0.45, 0.43), 0.62)
        rail.position = Vector3(0.0, bridge_y + 1.05, side * 12.6)
        add_child(rail)
        for x in range(-34, 35, 8):
            var post := MeshInstance3D.new()
            var post_mesh := BoxMesh.new()
            post_mesh.size = Vector3(0.38, 1.35, 0.38)
            post.mesh = post_mesh
            post.material_override = _make_mat(Color(0.28, 0.30, 0.29), 0.72)
            post.position = Vector3(float(x) * 1.45, bridge_y + 0.9, side * 12.6)
            add_child(post)
    for x in [-27.0, -9.0, 9.0, 27.0]:
        var pier := MeshInstance3D.new()
        var pier_mesh := BoxMesh.new()
        pier_mesh.size = Vector3(3.0, 5.0, 3.0)
        pier.mesh = pier_mesh
        pier.material_override = _make_mat(Color(0.35, 0.37, 0.34), 0.94)
        pier.position = Vector3(x, bridge_y - 3.0, 0.0)
        add_child(pier)

    # Low-poly-count roadside lamps add scale and night-time navigation.
    for x in range(-840, 841, 120):
        if absf(float(x)) < 100.0:
            continue
        var pole := MeshInstance3D.new()
        var pole_mesh := CylinderMesh.new()
        pole_mesh.top_radius = 0.12
        pole_mesh.bottom_radius = 0.17
        pole_mesh.height = 7.5
        pole.mesh = pole_mesh
        pole.material_override = _make_mat(Color(0.16, 0.18, 0.17), 0.7)
        pole.position = Vector3(float(x), _ground_height(float(x), 18.0) + 3.75, 18.0)
        add_child(pole)
        var arm := MeshInstance3D.new()
        var arm_mesh := BoxMesh.new()
        arm_mesh.size = Vector3(2.2, 0.16, 0.16)
        arm.mesh = arm_mesh
        arm.material_override = _make_mat(Color(0.18, 0.20, 0.19), 0.65)
        arm.position = pole.position + Vector3(0.85, 3.45, 0.0)
        add_child(arm)
        var lamp := MeshInstance3D.new()
        var lamp_mesh := BoxMesh.new()
        lamp_mesh.size = Vector3(0.9, 0.22, 0.55)
        lamp.mesh = lamp_mesh
        var lamp_mat := StandardMaterial3D.new()
        lamp_mat.albedo_color = Color(1.0, 0.82, 0.48)
        lamp_mat.emission_enabled = true
        lamp_mat.emission = Color(1.0, 0.58, 0.22)
        lamp_mat.emission_energy_multiplier = 1.4
        lamp.material_override = lamp_mat
        lamp.position = arm.position + Vector3(0.85, -0.12, 0.0)
        add_child(lamp)

    # Rock clusters break up the flat river banks and mountain approaches.
    var rng := RandomNumberGenerator.new()
    rng.seed = 42017
    for i in 110:
        var z := rng.randf_range(-820.0, 820.0)
        var bank_x := sin(z * 0.004) * 72.0
        var side := -1.0 if i % 2 == 0 else 1.0
        var x := bank_x + side * rng.randf_range(20.0, 42.0)
        var rock := MeshInstance3D.new()
        var rock_mesh := SphereMesh.new()
        rock_mesh.radius = rng.randf_range(0.7, 2.1)
        rock_mesh.height = rock_mesh.radius * rng.randf_range(0.65, 1.25)
        rock.mesh = rock_mesh
        rock.material_override = _make_mat([Color(0.34, 0.37, 0.34), Color(0.43, 0.42, 0.36), Color(0.27, 0.31, 0.30)][i % 3], 0.98)
        rock.position = Vector3(x, _ground_height(x, z) + rock_mesh.radius * 0.45, z)
        rock.scale = Vector3(rng.randf_range(0.8, 1.6), 0.65, rng.randf_range(0.8, 1.4))
        add_child(rock)


func _add_ground_cover() -> void:
    # Batched vegetation adds visual density with a small number of draw calls.
    var rng := RandomNumberGenerator.new()
    rng.seed = 735190

    var grass_mesh := BoxMesh.new()
    grass_mesh.size = Vector3(0.16, 0.82, 0.11)
    grass_mesh.material = _make_mat(Color(0.25, 0.39, 0.16), 0.96)
    var grass_batch := MultiMesh.new()
    grass_batch.transform_format = MultiMesh.TRANSFORM_3D
    grass_batch.mesh = grass_mesh
    grass_batch.instance_count = 2600
    var grass_count := 0
    for attempt in 2600:
        var x := rng.randf_range(-WORLD_SIZE * 0.47, WORLD_SIZE * 0.47)
        var z := rng.randf_range(-WORLD_SIZE * 0.47, WORLD_SIZE * 0.47)
        var river_x := sin(z * 0.004) * 72.0
        var blocked := absf(z) < 15.0 or absf(x - (z + 40.0)) < 13.0
        blocked = blocked or (absf(x - 520.0) < 250.0 and absf(z + 720.0) < 48.0)
        blocked = blocked or Vector2(x + 850.0, z - 760.0).length() < 115.0
        blocked = blocked or absf(x - river_x) < 27.0
        for center in [Vector2(-260, -210), Vector2(340, 260), Vector2(520, -440), Vector2(-570, 470), Vector2(760, 430), Vector2(-820, -500)]:
            if Vector2(x, z).distance_to(center) < 76.0:
                blocked = true
                break
        if blocked:
            continue
        var s := rng.randf_range(0.55, 1.35)
        var basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(s, s, s))
        grass_batch.set_instance_transform(grass_count, Transform3D(basis, Vector3(x, _ground_height(x, z) + 0.35 * s, z)))
        grass_count += 1
    grass_batch.visible_instance_count = grass_count
    var grass_instances := MultiMeshInstance3D.new()
    grass_instances.name = "BatchedGrassDetails"
    grass_instances.multimesh = grass_batch
    add_child(grass_instances)

    var shrub_mesh := SphereMesh.new()
    shrub_mesh.radius = 0.9
    shrub_mesh.height = 1.5
    shrub_mesh.material = _make_mat(Color(0.12, 0.27, 0.12), 0.98)
    var shrub_batch := MultiMesh.new()
    shrub_batch.transform_format = MultiMesh.TRANSFORM_3D
    shrub_batch.mesh = shrub_mesh
    shrub_batch.instance_count = 360
    var shrub_count := 0
    for attempt in 360:
        var x := rng.randf_range(-WORLD_SIZE * 0.46, WORLD_SIZE * 0.46)
        var z := rng.randf_range(-WORLD_SIZE * 0.46, WORLD_SIZE * 0.46)
        var river_x := sin(z * 0.004) * 72.0
        var blocked := absf(x - river_x) < 42.0 or absf(z) < 23.0
        blocked = blocked or (absf(x - 520.0) < 270.0 and absf(z + 720.0) < 65.0)
        blocked = blocked or Vector2(x + 850.0, z - 760.0).length() < 125.0
        for center in [Vector2(-260, -210), Vector2(340, 260), Vector2(520, -440), Vector2(-570, 470), Vector2(760, 430), Vector2(-820, -500)]:
            if Vector2(x, z).distance_to(center) < 95.0:
                blocked = true
                break
        if blocked:
            continue
        var s := rng.randf_range(0.65, 1.55)
        var shrub_basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(s, s * rng.randf_range(0.65, 1.0), s))
        shrub_batch.set_instance_transform(shrub_count, Transform3D(shrub_basis, Vector3(x, _ground_height(x, z) + 0.45 * s, z)))
        shrub_count += 1
    shrub_batch.visible_instance_count = shrub_count
    var shrub_instances := MultiMeshInstance3D.new()
    shrub_instances.name = "BatchedShrubDetails"
    shrub_instances.multimesh = shrub_batch
    add_child(shrub_instances)


func _add_road_segment(start: Vector3, finish: Vector3, width: float, color: Color) -> void:
    # Split long routes into short terrain-following sections so roads do not
    # float above ridges or disappear beneath valleys.
    var horizontal_length := Vector2(finish.x - start.x, finish.z - start.z).length()
    var segment_spacing := 60.0 if width >= 18.0 else 6.0
    var steps := maxi(1, int(ceil(horizontal_length / segment_spacing)))
    var road_material := _make_surface_mat(color, 0.22, 0.98)
    var stripe_material := _make_mat(Color(0.88, 0.82, 0.57))
    for i in range(steps):
        var t0 := float(i) / float(steps)
        var t1 := float(i + 1) / float(steps)
        var p0 := start.lerp(finish, t0)
        var p1 := start.lerp(finish, t1)
        p0.y = _road_height(p0.x, p0.z) + 0.16
        p1.y = _road_height(p1.x, p1.z) + 0.16
        var mid := (p0 + p1) * 0.5
        var delta := p1 - p0
        var flat_length := Vector2(delta.x, delta.z).length()
        var segment_length := delta.length() + 0.8
        var road := MeshInstance3D.new()
        var mesh := BoxMesh.new()
        mesh.size = Vector3(width, 0.20, segment_length)
        road.mesh = mesh
        road.material_override = road_material
        road.position = mid
        road.rotation = Vector3(-atan2(delta.y, maxf(flat_length, 0.001)), atan2(delta.x, delta.z), 0.0)
        add_child(road)
        var road_body := StaticBody3D.new()
        road_body.name = "RoadCollision"
        var road_collision := CollisionShape3D.new()
        var road_shape := BoxShape3D.new()
        road_shape.size = Vector3(width, 0.34, segment_length)
        road_collision.shape = road_shape
        road_body.add_child(road_collision)
        road_body.position = mid
        road_body.rotation = road.rotation
        add_child(road_body)
        var stripe := MeshInstance3D.new()
        var stripe_mesh := BoxMesh.new()
        stripe_mesh.size = Vector3(0.30, 0.025, maxf(1.0, segment_length - 2.0))
        stripe.mesh = stripe_mesh
        stripe.material_override = stripe_material
        var road_up := road.global_basis.y.normalized()
        stripe.position = mid + road_up * 0.13
        stripe.rotation = road.rotation
        add_child(stripe)

        # Raised sidewalks on urban streets, with matching physical collision.
        if width >= 11.5 and width <= 12.5:
            var road_right := road.global_basis.x.normalized()
            for side in [-1.0, 1.0]:
                var sidewalk := MeshInstance3D.new()
                var sidewalk_mesh := BoxMesh.new()
                sidewalk_mesh.size = Vector3(2.2, 0.32, segment_length)
                sidewalk.mesh = sidewalk_mesh
                sidewalk.material_override = _make_surface_mat(Color(0.43, 0.44, 0.41), 0.12, 0.96)
                sidewalk.position = mid + road_right * side * (width * 0.5 + 1.1) + road_up * 0.19
                sidewalk.rotation = road.rotation
                add_child(sidewalk)
                var walk_body := StaticBody3D.new()
                walk_body.name = "UrbanSidewalkCollision"
                var walk_collision := CollisionShape3D.new()
                var walk_shape := BoxShape3D.new()
                walk_shape.size = Vector3(2.2, 0.32, segment_length)
                walk_collision.shape = walk_shape
                walk_body.add_child(walk_collision)
                walk_body.position = sidewalk.position
                walk_body.rotation = sidewalk.rotation
                add_child(walk_body)

func _add_megacity(rng: RandomNumberGenerator) -> void:
    # A single connected metropolitan area: 4x4 urban districts spanning about
    # 30 km, with shared arterial roads and no separate village settlements.
    var district_axis := [-10500.0, -3500.0, 3500.0, 10500.0]
    var district_index := 0
    for z in district_axis:
        for x in district_axis:
            district_index += 1
            var center := Vector3(x, _ground_height(x, z), z)
            var building_count := 54 if district_index % 3 != 0 else 62
            await _add_settlement(center, building_count, 2.45 + float(district_index % 4) * 0.18, rng)
            _set_loading_message("Building connected megacity districts... %d / 16" % district_index)
            await get_tree().process_frame

    # Civic and public-service landmarks distributed through the same city.
    _add_city_service_hub(Vector3(-7200.0, 0.0, -6800.0), "CENTRAL HOSPITAL", Color(0.76, 0.82, 0.83), Vector3(150, 48, 105))
    _add_city_service_hub(Vector3(7200.0, 0.0, -6800.0), "POLICE HEADQUARTERS", Color(0.22, 0.34, 0.48), Vector3(125, 42, 95))
    _add_city_service_hub(Vector3(-7200.0, 0.0, 6800.0), "UNIVERSITY CAMPUS", Color(0.66, 0.57, 0.38), Vector3(190, 38, 140))
    _add_city_service_hub(Vector3(7200.0, 0.0, 6800.0), "SHOPPING MALL", Color(0.48, 0.56, 0.60), Vector3(210, 36, 155))
    _add_city_service_hub(Vector3(0.0, 0.0, 10500.0), "CITY STADIUM", Color(0.20, 0.34, 0.22), Vector3(230, 34, 175))
    _add_city_service_hub(Vector3(0.0, 0.0, -10500.0), "FIRE AND RESCUE", Color(0.62, 0.22, 0.16), Vector3(115, 32, 90))

func _add_city_service_hub(pos: Vector3, label_text: String, paint: Color, dimensions: Vector3) -> void:
    var root := Node3D.new()
    root.name = label_text.replace(" ", "_")
    root.position = Vector3(pos.x, _ground_height(pos.x, pos.z), pos.z)
    add_child(root)
    var building := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = dimensions
    building.mesh = mesh
    building.material_override = _make_surface_mat(paint, 0.32, 0.82)
    building.position.y = dimensions.y * 0.5
    root.add_child(building)
    var roof := MeshInstance3D.new()
    var roof_mesh := BoxMesh.new()
    roof_mesh.size = Vector3(dimensions.x * 0.96, 3.0, dimensions.z * 0.96)
    roof.mesh = roof_mesh
    roof.material_override = _make_mat(Color(0.16, 0.20, 0.22), 0.72)
    roof.position.y = dimensions.y + 1.5
    root.add_child(roof)
    var sign := Label3D.new()
    sign.text = label_text
    sign.font_size = 52
    sign.outline_size = 8
    sign.position = Vector3(0.0, dimensions.y + 15.0, 0.0)
    sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    root.add_child(sign)
    var body := StaticBody3D.new()
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = dimensions
    collision.shape = shape
    collision.position.y = dimensions.y * 0.5
    body.add_child(collision)
    root.add_child(body)

func _add_roads() -> void:
    var asphalt := Color(0.105, 0.12, 0.115)
    # Main cross-island highway and all branches match the atlas coordinates.
    var routes := [
        [Vector3(-2050, 0, 80), Vector3(-1250, 0, 10), Vector3(-500, 0, -40), Vector3(250, 0, 0), Vector3(1050, 0, 240), Vector3(1900, 0, 540)],
        [Vector3(-260, 0, -210), Vector3(340, 0, 260), Vector3(760, 0, 430)],
        [Vector3(520, 0, -440), Vector3(500, 0, -680), Vector3(650, 0, -1120)],
        [Vector3(-570, 0, 470), Vector3(-820, 0, -500), Vector3(-1080, 0, -1320)],
        [Vector3(-850, 0, 760), Vector3(-570, 0, 470), Vector3(100, 0, 650)],
        [Vector3(-1450, 0, 1350), Vector3(-850, 0, 760), Vector3(-260, 0, -210)],
        [Vector3(760, 0, 430), Vector3(1280, 0, 980), Vector3(1720, 0, 1550)],
        [Vector3(-820, 0, -500), Vector3(-1450, 0, -850), Vector3(-1780, 0, -1500)],
        # Six long, continuous avenues bind all 16 districts into one city.
        [Vector3(-14000, 0, -9000), Vector3(0, 0, -9000), Vector3(14000, 0, -9000)],
        [Vector3(-14000, 0, 0), Vector3(0, 0, 0), Vector3(14000, 0, 0)],
        [Vector3(-14000, 0, 9000), Vector3(0, 0, 9000), Vector3(14000, 0, 9000)],
        [Vector3(-9000, 0, -14000), Vector3(-9000, 0, 0), Vector3(-9000, 0, 14000)],
        [Vector3(0, 0, -14000), Vector3(0, 0, 0), Vector3(0, 0, 14000)],
        [Vector3(9000, 0, -14000), Vector3(9000, 0, 0), Vector3(9000, 0, 14000)],
        # Older small-city grid entries are removed; this is one metropolitan road system.
        # Connected urban street grids for the three metro districts.
        [Vector3(3850, 0, 3600), Vector3(4550, 0, 3600), Vector3(5250, 0, 3600), Vector3(5950, 0, 3600)],
        [Vector3(3850, 0, 4050), Vector3(4550, 0, 4050), Vector3(5250, 0, 4050), Vector3(5950, 0, 4050)],
        [Vector3(4200, 0, 3300), Vector3(4200, 0, 3850), Vector3(4200, 0, 4400)],
        [Vector3(4900, 0, 3300), Vector3(4900, 0, 3850), Vector3(4900, 0, 4400)],
        [Vector3(5600, 0, 3300), Vector3(5600, 0, 3850), Vector3(5600, 0, 4400)],
        [Vector3(5150, 0, 4300), Vector3(5750, 0, 4300), Vector3(6350, 0, 4300)],
        [Vector3(2800, 0, 5200), Vector3(3500, 0, 5200), Vector3(4200, 0, 5200)],
        [Vector3(3200, 0, 4750), Vector3(3200, 0, 5350), Vector3(3200, 0, 5900)],
        [Vector3(3900, 0, 4750), Vector3(3900, 0, 5350), Vector3(3900, 0, 5900)]
    ]
    for route in routes:
        for j in range(1, route.size()):
            var city_avenue: bool = route.size() == 3 and (absf(route[0].x) >= 9000.0 or absf(route[0].z) >= 9000.0)
            var width: float = 22.0 if city_avenue else (14.0 if route == routes[0] else (12.0 if route.size() >= 3 and route[0].x > 2500.0 else 9.0))
            _add_road_segment(route[j - 1], route[j], width, asphalt)

func _add_farm_fields() -> void:
    # Eastern Farms: long crop rows, field boundaries and a small farm cluster.
    var soil := _make_surface_mat(Color(0.39, 0.30, 0.16), 0.19, 0.98)
    var crop := _make_mat(Color(0.31, 0.43, 0.16), 0.96)
    for field in 5:
        var field_root := Node3D.new()
        field_root.position = Vector3(1280.0 + float(field % 2) * 115.0, 0.0, 980.0 + float(field / 2) * 105.0)
        add_child(field_root)
        var plot := MeshInstance3D.new()
        var plot_mesh := PlaneMesh.new()
        plot_mesh.size = Vector2(82.0, 64.0)
        plot.mesh = plot_mesh
        plot.material_override = soil
        plot.position.y = _ground_height(field_root.position.x, field_root.position.z) + 0.06
        field_root.add_child(plot)
        for row in 9:
            var crop_row := MeshInstance3D.new()
            var row_mesh := BoxMesh.new()
            row_mesh.size = Vector3(0.42, 0.24, 55.0)
            crop_row.mesh = row_mesh
            crop_row.material_override = crop
            crop_row.position = Vector3(-32.0 + float(row) * 8.0, plot.position.y + 0.18, 0.0)
            field_root.add_child(crop_row)
        for side in [-1.0, 1.0]:
            var boundary := MeshInstance3D.new()
            var boundary_mesh := BoxMesh.new()
            boundary_mesh.size = Vector3(88.0, 0.35, 1.0)
            boundary.mesh = boundary_mesh
            boundary.material_override = _make_mat(Color(0.25, 0.22, 0.14))
            boundary.position = Vector3(0.0, plot.position.y + 0.15, side * 33.0)
            field_root.add_child(boundary)

func _add_airport() -> void:
    var runway := MeshInstance3D.new()
    var runway_mesh := BoxMesh.new()
    runway_mesh.size = Vector3(2800, 1.0, 110)
    runway.mesh = runway_mesh
    runway.material_override = _make_mat(Color(0.12, 0.13, 0.13))
    runway.position = Vector3(520, _ground_height(520, -720) + 0.25, -720)
    add_child(runway)
    var runway_body := StaticBody3D.new()
    runway_body.name = "AirportRunwayCollision"
    var runway_collision := CollisionShape3D.new()
    var runway_shape := BoxShape3D.new()
    runway_shape.size = Vector3(2800.0, 1.0, 110.0)
    runway_collision.shape = runway_shape
    runway_body.add_child(runway_collision)
    runway_body.position = runway.position
    add_child(runway_body)
    for x_offset in [-1320.0, 1320.0]:
        var threshold := MeshInstance3D.new()
        var mark := BoxMesh.new()
        mark.size = Vector3(8, 0.06, 42)
        threshold.mesh = mark
        threshold.material_override = _make_mat(Color(0.92, 0.92, 0.86))
        threshold.position = runway.position + Vector3(x_offset, 0.28, 0)
        add_child(threshold)
    for i in 35:
        var dash := MeshInstance3D.new()
        var dm := BoxMesh.new()
        dm.size = Vector3(5.0, 0.06, 28.0)
        dash.mesh = dm
        dash.material_override = _make_mat(Color(0.95, 0.94, 0.82))
        dash.position = runway.position + Vector3(-1120.0 + i * 66.0, 0.55, 0)
        add_child(dash)
    # Full terminal with glass facade and built-in jet bridges; fallback remains if an asset fails.
    var terminal := _add_airport_model("res://assets/airport/airport-terminal-building.glb", "CC0AirportTerminal", Vector3(520, runway.position.y, -600), 75.0)
    if terminal == null:
        var terminal_block := MeshInstance3D.new()
        var terminal_mesh := BoxMesh.new()
        terminal_mesh.size = Vector3(420, 30, 115)
        terminal_block.mesh = terminal_mesh
        terminal_block.material_override = _make_mat(Color(0.48, 0.54, 0.55), 0.55)
        terminal_block.position = Vector3(520, runway.position.y + 15.0, -600)
        add_child(terminal_block)
    _add_airport_model("res://assets/airport/airport-control-tower.glb", "CC0AirportControlTower", Vector3(830, runway.position.y, -570), 30.0)
    _add_airport_model("res://assets/airport/airport-jet-bridge.glb", "CC0AirportJetBridge", Vector3(690, runway.position.y, -600), 18.0)
    _add_airport_model("res://assets/airport/aircraft-hangar.glb", "CC0AircraftHangar", Vector3(1040, runway.position.y, -600), 48.0)
    _add_airport_model("res://assets/airport/airport-shuttle-bus.glb", "CC0AirportShuttleBus", Vector3(300, runway.position.y, -545), 2.4)
    _add_airport_model("res://assets/airport/airport-passenger-stairs-truck.glb", "CC0AirportStairsTruck", Vector3(350, runway.position.y, -540), 2.4)
    _add_airplane(Vector3(420, runway.position.y + 2.2, -720))

func _add_airport_model(path: String, node_name: String, pos: Vector3, model_scale: float) -> Node3D:
    var model_resource := load(path)
    if not model_resource is PackedScene:
        return null
    var model_instance := (model_resource as PackedScene).instantiate()
    if not model_instance is Node3D:
        return null
    var model_node := model_instance as Node3D
    model_node.name = node_name
    model_node.position = pos
    model_node.scale = Vector3.ONE * model_scale
    add_child(model_node)
    return model_node

func _add_airplane(pos: Vector3) -> void:
    # Prefer the CC0 passenger airliner; retain the existing aircraft fallback.
    var plane_scene := load("res://assets/airport/commercial-passenger-airliner.glb")
    if plane_scene is PackedScene:
        var imported_plane := (plane_scene as PackedScene).instantiate()
        if imported_plane is Node3D:
            var plane_node := imported_plane as Node3D
            plane_node.name = "ImportedCC0AirportPlane"
            plane_node.position = pos
            plane_node.scale = Vector3.ONE * 32.0
            plane_node.rotation.y = PI * 0.5
            add_child(plane_node)
            return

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
    var wm := PlaneMesh.new()
    wm.size = Vector2(300, 180)
    wm.subdivide_width = 48
    wm.subdivide_depth = 32
    water.mesh = wm
    water.material_override = _make_water_material()
    water.position = Vector3(-850, -0.42, 760)
    add_child(water)
    var dock := MeshInstance3D.new()
    var dm := BoxMesh.new()
    dm.size = Vector3(105, 1.2, 13)
    dock.mesh = dm
    dock.material_override = _make_mat(Color(0.30, 0.22, 0.14))
    dock.position = Vector3(-850, 0.7, 665)
    add_child(dock)
    var dock_body := StaticBody3D.new()
    dock_body.name = "HarborDockCollision"
    var dock_collision := CollisionShape3D.new()
    var dock_shape := BoxShape3D.new()
    dock_shape.size = Vector3(105.0, 1.2, 13.0)
    dock_collision.shape = dock_shape
    dock_body.add_child(dock_collision)
    dock_body.position = dock.position
    add_child(dock_body)
    # Real CC0 boat GLB replaces the temporary box-boat blockout.
    var boat_resource := load("res://assets/vehicles/boat.glb")
    if boat_resource is PackedScene:
        var boat_instance := (boat_resource as PackedScene).instantiate()
        if boat_instance is Node3D:
            var boat_node := boat_instance as Node3D
            boat_node.name = "ImportedCC0HarborBoat"
            boat_node.position = Vector3(-850, 1.0, 750)
            boat_node.scale = Vector3.ONE * 2.2
            add_child(boat_node)
            return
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
    # A small showroom row: sports car, supercar, luxury sedan and SUV.
    drive_target = _add_car(Vector3(25, 0, 20), Color(0.62, 0.12, 0.08))
    _add_car(Vector3(42, 0, 20), Color(0.12, 0.22, 0.58))
    _add_car(Vector3(59, 0, 20), Color(0.08, 0.08, 0.09))
    _add_car(Vector3(76, 0, 20), Color(0.72, 0.72, 0.70))
    _add_car(Vector3(93, 0, 20), Color(0.08, 0.18, 0.42))
    _add_bike(Vector3(110, 0, 20))
    
func _add_car(pos: Vector3, paint: Color) -> Node3D:
    # Native VehicleBody3D uses four raycast suspension wheels, engine force,
    # steering and tyre friction instead of scripted CharacterBody translation.
    var root := VehicleBody3D.new()
    root.name = "FourWheelPhysicsCar"
    root.mass = 1250.0
    root.position = Vector3(pos.x, _ground_height(pos.x, pos.z) + 0.78, pos.z)
    root.linear_damp = 0.12
    root.angular_damp = 1.8
    root.can_sleep = false

    var hull := CollisionShape3D.new()
    var hull_shape := BoxShape3D.new()
    hull_shape.size = Vector3(2.45, 0.82, 4.9)
    hull.shape = hull_shape
    hull.position = Vector3(0.0, 0.05, 0.0)
    root.add_child(hull)

    for axle_z in [-1.62, 1.62]:
        for side_x in [-1.02, 1.02]:
            var wheel := VehicleWheel3D.new()
            wheel.name = ("Front" if axle_z < 0.0 else "Rear") + ("Left" if side_x < 0.0 else "Right") + "Suspension"
            wheel.position = Vector3(side_x, -0.28, axle_z)
            wheel.wheel_radius = 0.43
            wheel.wheel_rest_length = 0.24
            wheel.suspension_travel = 0.18
            wheel.suspension_stiffness = 28.0
            wheel.damping_compression = 4.2
            wheel.damping_relaxation = 5.0
            wheel.wheel_friction_slip = 3.2
            wheel.wheel_roll_influence = 0.08
            wheel.use_as_traction = true
            wheel.use_as_steering = axle_z < 0.0
            root.add_child(wheel)
    add_child(root)

    # Rotate through five imported CC0 vehicle models; the same physical chassis
    # and suspension are retained regardless of which visual asset is available.
    var vehicle_models := [
        "res://assets/vehicles/red-sports-car.glb",
        "res://assets/vehicles/supercar.glb",
        "res://assets/vehicles/black-luxury-car.glb",
        "res://assets/vehicles/silver-luxury-suv.glb",
        "res://assets/vehicles/navy-blue-luxury-sedan.glb"
    ]
    var vehicle_path: String = vehicle_models[_car_model_index % vehicle_models.size()]
    _car_model_index += 1
    var vehicle_resource := load(vehicle_path)
    if vehicle_resource is PackedScene:
        var vehicle_instance := (vehicle_resource as PackedScene).instantiate()
        if vehicle_instance is Node3D:
            var vehicle_node := vehicle_instance as Node3D
            vehicle_node.name = "ImportedCC0RealisticVehicle"
            vehicle_node.position = Vector3(0.0, -0.18, 0.0)
            vehicle_node.scale = Vector3.ONE * 2.5
            root.add_child(vehicle_node)
            return root

    var body := MeshInstance3D.new()
    var bm := BoxMesh.new()
    bm.size = Vector3(2.3, 0.75, 4.6)
    body.mesh = bm
    body.material_override = _make_mat(paint, 0.35)
    body.position.y = 0.25
    root.add_child(body)
    var cabin := MeshInstance3D.new()
    var cm := BoxMesh.new()
    cm.size = Vector3(1.65, 0.78, 2.05)
    cabin.mesh = cm
    cabin.material_override = _make_mat(Color(0.12, 0.22, 0.27, 0.82), 0.2)
    cabin.position = Vector3(0.0, 0.92, 0.0)
    root.add_child(cabin)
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
