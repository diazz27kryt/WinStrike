extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")

var player: CharacterBody3D
var score := 0
var score_label: Label

func _ready() -> void:
    _setup_world()
    _build_arena()
    _spawn_player()
    _spawn_collectibles()
    _build_hud()

func _setup_world() -> void:
    var world_env := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.sky.sky_material = ProceduralSkyMaterial.new()
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.55, 0.62, 0.78)
    env.ambient_light_energy = 0.65
    world_env.environment = env
    add_child(world_env)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-52.0, -28.0, 0.0)
    sun.light_energy = 1.15
    sun.shadow_enabled = true
    add_child(sun)

func _build_arena() -> void:
    _add_box("ArenaFloor", Vector3(0, -0.5, 0), Vector3(42, 1, 42), Color(0.10, 0.14, 0.20))
    # Perimeter walls
    _add_box("NorthWall", Vector3(0, 1.4, -21), Vector3(42, 3.8, 0.8), Color(0.16, 0.23, 0.31))
    _add_box("SouthWall", Vector3(0, 1.4, 21), Vector3(42, 3.8, 0.8), Color(0.16, 0.23, 0.31))
    _add_box("EastWall", Vector3(21, 1.4, 0), Vector3(0.8, 3.8, 42), Color(0.16, 0.23, 0.31))
    _add_box("WestWall", Vector3(-21, 1.4, 0), Vector3(0.8, 3.8, 42), Color(0.16, 0.23, 0.31))

    # Cover blocks and raised platforms
    _add_box("CoverA", Vector3(-8, 0.8, -5), Vector3(5, 1.6, 2), Color(0.20, 0.31, 0.40))
    _add_box("CoverB", Vector3(8, 0.8, 5), Vector3(5, 1.6, 2), Color(0.20, 0.31, 0.40))
    _add_box("CenterPlatform", Vector3(0, 0.35, 0), Vector3(8, 0.7, 8), Color(0.13, 0.29, 0.34))
    _add_box("RampLeft", Vector3(-12, 0.45, 8), Vector3(5, 0.7, 3), Color(0.22, 0.28, 0.37), Vector3(0, 0, -12))
    _add_box("RampRight", Vector3(12, 0.45, -8), Vector3(5, 0.7, 3), Color(0.22, 0.28, 0.37), Vector3(0, 0, 12))

    # Decorative pillars
    for p in [Vector3(-15, 1.5, -14), Vector3(15, 1.5, -14), Vector3(-15, 1.5, 14), Vector3(15, 1.5, 14)]:
        _add_box("NeonPillar", p, Vector3(1.2, 3, 1.2), Color(0.10, 0.55, 0.68))

func _add_box(label: String, pos: Vector3, size: Vector3, tint: Color, rot_deg: Vector3 = Vector3.ZERO) -> void:
    var body := StaticBody3D.new()
    body.name = label
    body.position = pos
    body.rotation_degrees = rot_deg
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh.mesh = box
    var mat := StandardMaterial3D.new()
    mat.albedo_color = tint
    mat.metallic = 0.18
    mat.roughness = 0.62
    mesh.material_override = mat
    body.add_child(mesh)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    body.add_child(collision)
    add_child(body)

func _spawn_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.set_script(PLAYER_SCRIPT)
    player.position = Vector3(0, 1.5, 13)
    add_child(player)

func _spawn_collectibles() -> void:
    var points := [Vector3(-12, 1.0, -10), Vector3(12, 1.0, 10), Vector3(0, 1.4, 0), Vector3(-14, 1.0, 5), Vector3(14, 1.0, -5)]
    for point in points:
        var orb := Area3D.new()
        orb.position = point
        orb.add_to_group("collectible")
        var mesh := MeshInstance3D.new()
        var sphere := SphereMesh.new()
        sphere.radius = 0.38
        sphere.height = 0.76
        mesh.mesh = sphere
        var mat := StandardMaterial3D.new()
        mat.albedo_color = Color(0.15, 0.95, 0.85)
        mat.emission_enabled = true
        mat.emission = Color(0.05, 0.8, 0.72)
        mesh.material_override = mat
        orb.add_child(mesh)
        var collision := CollisionShape3D.new()
        var shape := SphereShape3D.new()
        shape.radius = 0.8
        collision.shape = shape
        orb.add_child(collision)
        orb.body_entered.connect(_on_orb_body_entered.bind(orb))
        add_child(orb)

func _on_orb_body_entered(body: Node3D, orb: Area3D) -> void:
    if body == player:
        score += 1
        if is_instance_valid(score_label):
            score_label.text = "ENERGY  %02d" % score
        orb.queue_free()

func _build_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    score_label = Label.new()
    score_label.text = "ENERGY  00"
    score_label.position = Vector2(28, 22)
    score_label.add_theme_font_size_override("font_size", 26)
    score_label.add_theme_color_override("font_color", Color(0.45, 1.0, 0.9))
    layer.add_child(score_label)

    var hint := Label.new()
    hint.text = "WINSTRIKE  •  ARENA PROTOTYPE"
    hint.anchor_left = 1.0
    hint.anchor_right = 1.0
    hint.position = Vector2(-330, 26)
    hint.add_theme_font_size_override("font_size", 16)
    hint.add_theme_color_override("font_color", Color(0.72, 0.82, 0.92))
    layer.add_child(hint)
