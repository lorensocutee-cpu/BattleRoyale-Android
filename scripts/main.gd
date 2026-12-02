extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const BOT_SCRIPT = preload("res://scripts/rival_runner.gd")
const TOKEN_SCRIPT = preload("res://scripts/collectible.gd")

var player: CharacterBody3D
var tokens_collected := 0
var total_tokens := 8
var hud_label: Label
var message_label: Label
var beacon: MeshInstance3D
var storm_ring: MeshInstance3D
var storm_radius := 58.0
var elapsed := 0.0
var won := false

func _ready() -> void:
    randomize()
    _setup_input()
    _make_world()
    _make_player()
    _make_rivals()
    _make_tokens()
    _make_beacon()
    _make_hud()
    _make_storm()
    _show_message("Collect 8 energy tokens, then reach the beacon!")

func _setup_input() -> void:
    _add_key_action("move_forward", KEY_W)
    _add_key_action("move_back", KEY_S)
    _add_key_action("move_left", KEY_A)
    _add_key_action("move_right", KEY_D)
    _add_key_action("jump", KEY_SPACE)

func _add_key_action(action_name: String, keycode: Key) -> void:
    if not InputMap.has_action(action_name):
        InputMap.add_action(action_name)
    var event := InputEventKey.new()
    event.physical_keycode = keycode
    InputMap.action_add_event(action_name, event)

func _process(delta: float) -> void:
    if won:
        return
    elapsed += delta
    storm_radius = maxf(18.0, 58.0 - elapsed * 0.22)
    if is_instance_valid(storm_ring):
        storm_ring.scale = Vector3(storm_radius, 1.0, storm_radius)
    if is_instance_valid(player):
        var flat_pos := Vector2(player.global_position.x, player.global_position.z)
        if flat_pos.length() > storm_radius:
            player.global_position = Vector3(player.global_position.x * 0.985, player.global_position.y, player.global_position.z * 0.985)
        if hud_label:
            hud_label.text = "TOKENS  %d / %d     MIST RADIUS  %d m" % [tokens_collected, total_tokens, int(storm_radius)]
        if tokens_collected >= total_tokens and player.global_position.distance_to(beacon.global_position) < 4.0:
            won = true
            _show_message("ISLAND CLEARED! You reached the beacon.")

func _make_world() -> void:
    var world := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.sky.sky_material = ProceduralSkyMaterial.new()
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.55, 0.66, 0.78)
    env.ambient_light_energy = 0.7
    world.environment = env
    add_child(world)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-52, -28, 0)
    sun.light_energy = 1.25
    sun.shadow_enabled = true
    add_child(sun)

    var ground_body := StaticBody3D.new()
    var ground_mesh := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(130, 130)
    ground_mesh.mesh = plane
    var ground_mat := StandardMaterial3D.new()
    ground_mat.albedo_color = Color(0.22, 0.48, 0.28)
    ground_mesh.material_override = ground_mat
    ground_body.add_child(ground_mesh)
    var ground_collision := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = Vector3(130, 1, 130)
    ground_collision.shape = box
    ground_collision.position.y = -0.5
    ground_body.add_child(ground_collision)
    add_child(ground_body)

    for i in range(38):
        var x := randf_range(-55, 55)
        var z := randf_range(-55, 55)
        if Vector2(x, z).length() < 10:
            continue
        _make_tree(Vector3(x, 0, z))

    for i in range(12):
        var rock := MeshInstance3D.new()
        var rock_mesh := SphereMesh.new()
        rock_mesh.radius = randf_range(0.7, 1.8)
        rock_mesh.height = rock_mesh.radius * 1.1
        rock.mesh = rock_mesh
        rock.position = Vector3(randf_range(-48, 48), rock_mesh.radius * 0.35, randf_range(-48, 48))
        var rm := StandardMaterial3D.new()
        rm.albedo_color = Color(0.34, 0.38, 0.39)
        rock.material_override = rm
        add_child(rock)

func _make_tree(pos: Vector3) -> void:
    var trunk := MeshInstance3D.new()
    var cylinder := CylinderMesh.new()
    cylinder.top_radius = 0.18
    cylinder.bottom_radius = 0.28
    cylinder.height = 2.5
    trunk.mesh = cylinder
    trunk.position = pos + Vector3(0, 1.25, 0)
    var bark := StandardMaterial3D.new()
    bark.albedo_color = Color(0.32, 0.2, 0.11)
    trunk.material_override = bark
    add_child(trunk)

    var crown := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = randf_range(1.1, 1.7)
    crown.mesh = sphere
    crown.position = pos + Vector3(0, 3.0, 0)
    var leaves := StandardMaterial3D.new()
    leaves.albedo_color = Color(0.12, randf_range(0.32, 0.48), 0.2)
    crown.material_override = leaves
    add_child(crown)

func _make_player() -> void:
    player = CharacterBody3D.new()
    player.set_script(PLAYER_SCRIPT)
    player.position = Vector3(0, 0.2, 0)
    add_child(player)

func _make_rivals() -> void:
    for i in range(5):
        var rival := CharacterBody3D.new()
        rival.set_script(BOT_SCRIPT)
        rival.position = Vector3(randf_range(-32, 32), 0.2, randf_range(-32, 32))
        add_child(rival)

func _make_tokens() -> void:
    for i in range(total_tokens):
        var token := Area3D.new()
        token.set_script(TOKEN_SCRIPT)
        token.position = Vector3(randf_range(-42, 42), 0.9, randf_range(-42, 42))
        token.collected.connect(_on_token_collected)
        add_child(token)

func _on_token_collected() -> void:
    tokens_collected += 1
    if tokens_collected >= total_tokens:
        _show_message("All tokens found! Reach the glowing beacon.")

func _make_beacon() -> void:
    beacon = MeshInstance3D.new()
    var mesh := CylinderMesh.new()
    mesh.top_radius = 1.0
    mesh.bottom_radius = 1.0
    mesh.height = 3.5
    beacon.mesh = mesh
    beacon.position = Vector3(0, 1.75, -48)
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.95, 0.78, 0.2)
    mat.emission_enabled = true
    mat.emission = Color(0.7, 0.42, 0.05)
    beacon.material_override = mat
    add_child(beacon)

func _make_storm() -> void:
    storm_ring = MeshInstance3D.new()
    var torus := TorusMesh.new()
    torus.inner_radius = 0.985
    torus.outer_radius = 1.0
    storm_ring.mesh = torus
    storm_ring.position.y = 0.12
    storm_ring.scale = Vector3(storm_radius, 1, storm_radius)
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.25, 0.75, 0.95, 0.7)
    mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    storm_ring.material_override = mat
    add_child(storm_ring)

func _make_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(18, 16)
    panel.size = Vector2(570, 54)
    layer.add_child(panel)
    hud_label = Label.new()
    hud_label.text = "TOKENS  0 / %d" % total_tokens
    hud_label.add_theme_font_size_override("font_size", 22)
    panel.add_child(hud_label)

    message_label = Label.new()
    message_label.position = Vector2(20, 82)
    message_label.size = Vector2(800, 54)
    message_label.add_theme_font_size_override("font_size", 22)
    message_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.56))
    layer.add_child(message_label)

    var jump_button := Button.new()
    jump_button.text = "JUMP"
    jump_button.size = Vector2(120, 64)
    jump_button.anchor_left = 1.0
    jump_button.anchor_right = 1.0
    jump_button.anchor_top = 1.0
    jump_button.anchor_bottom = 1.0
    jump_button.offset_left = -150
    jump_button.offset_right = -24
    jump_button.offset_top = -98
    jump_button.offset_bottom = -24
    jump_button.add_theme_font_size_override("font_size", 20)
    jump_button.button_down.connect(func(): Input.action_press("jump"))
    jump_button.button_up.connect(func(): Input.action_release("jump"))
    layer.add_child(jump_button)

func _show_message(value: String) -> void:
    if message_label:
        message_label.text = value
