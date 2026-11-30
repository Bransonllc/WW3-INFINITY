
extends CharacterBody3D

const MOVE_SPEED := 8.0
const JUMP_SPEED := 5.0
const GRAVITY := 18.0

var hud_label: Label

var mobile_up := false
var mobile_down := false
var mobile_left := false
var mobile_right := false
var mobile_jump := false


func _ready() -> void:
    name = "Player"
    position = Vector3(0, 1.2, 0)

    create_player()
    create_world()
    create_camera()
    create_hud()
    create_mobile_controls()


func _physics_process(delta: float) -> void:
    var input_dir := Vector2.ZERO

    if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP) or mobile_up:
        input_dir.y -= 1

    if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN) or mobile_down:
        input_dir.y += 1

    if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT) or mobile_left:
        input_dir.x -= 1

    if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT) or mobile_right:
        input_dir.x += 1

    input_dir = input_dir.normalized()

    velocity.x = input_dir.x * MOVE_SPEED
    velocity.z = input_dir.y * MOVE_SPEED

    if not is_on_floor():
        velocity.y -= GRAVITY * delta
    elif Input.is_key_pressed(KEY_SPACE) or mobile_jump:
        velocity.y = JUMP_SPEED

    mobile_jump = false

    move_and_slide()

    if hud_label:
        hud_label.text = "WW3: INFINITY | INFINITY CITY"


func create_player() -> void:
    var body_mesh := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.45
    capsule.height = 1.8
    body_mesh.mesh = capsule
    body_mesh.position.y = 0.9

    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.05, 0.12, 0.22)
    material.metallic = 0.7
    body_mesh.material_override = material
    add_child(body_mesh)

    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.45
    shape.height = 1.8
    collision.shape = shape
    collision.position.y = 0.9
    add_child(collision)


func create_world() -> void:
    var environment := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.sky.sky_material = ProceduralSkyMaterial.new()
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.35, 0.4, 0.55)
    env.ambient_light_energy = 0.8
    environment.environment = env
    add_child(environment)

    var sunlight := DirectionalLight3D.new()
    sunlight.rotation_degrees = Vector3(-50, -30, 0)
    sunlight.light_energy = 1.2
    add_child(sunlight)

    var ground := StaticBody3D.new()
    ground.position.y = -0.5
    add_child(ground)

    var ground_mesh := MeshInstance3D.new()
    var floor_mesh := BoxMesh.new()
    floor_mesh.size = Vector3(120, 1, 120)
    ground_mesh.mesh = floor_mesh

    var floor_material := StandardMaterial3D.new()
    floor_material.albedo_color = Color(0.025, 0.035, 0.06)
    floor_material.metallic = 0.4
    ground_mesh.material_override = floor_material
    ground.add_child(ground_mesh)

    var ground_collision := CollisionShape3D.new()
    var floor_shape := BoxShape3D.new()
    floor_shape.size = Vector3(120, 1, 120)
    ground_collision.shape = floor_shape
    ground.add_child(ground_collision)

    create_city()


func create_city() -> void:
    for x in range(-3, 4):
        for z in range(-3, 4):
            if abs(x) < 2 and abs(z) < 2:
                continue

            var building := StaticBody3D.new()
            building.position = Vector3(x * 14.0, 0, z * 14.0)
            add_child(building)

            var height := float(10 + ((abs(x * 7 + z * 11)) % 20))

            var mesh_instance := MeshInstance3D.new()
            var building_mesh := BoxMesh.new()
            building_mesh.size = Vector3(7, height, 7)
            mesh_instance.mesh = building_mesh
            mesh_instance.position.y = height / 2.0

            var material := StandardMaterial3D.new()
            material.albedo_color = Color(0.025, 0.07, 0.14)
            material.metallic = 0.85
            material.roughness = 0.25
            mesh_instance.material_override = material
            building.add_child(mesh_instance)

            var collision := CollisionShape3D.new()
            var shape := BoxShape3D.new()
            shape.size = Vector3(7, height, 7)
            collision.shape = shape
            collision.position.y = height / 2.0
            building.add_child(collision)


func create_camera() -> void:
    var camera := Camera3D.new()
    camera.position = Vector3(0, 6, 10)
    camera.current = true
    add_child(camera)
    camera.look_at(Vector3(0, 1, 0), Vector3.UP)


func create_hud() -> void:
    var canvas := CanvasLayer.new()
    add_child(canvas)

    hud_label = Label.new()
    hud_label.position = Vector2(20, 20)
    hud_label.add_theme_font_size_override("font_size", 20)
    hud_label.add_theme_color_override("font_color", Color(0.2, 0.85, 1.0))
    hud_label.text = "WW3: INFINITY | INFINITY CITY"
    canvas.add_child(hud_label)


func create_mobile_controls() -> void:
    var canvas := CanvasLayer.new()
    add_child(canvas)

    var controls := Control.new()
    controls.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    canvas.add_child(controls)

    add_mobile_button(controls, "UP", Vector2(110, 460), "up")
    add_mobile_button(controls, "DOWN", Vector2(110, 580), "down")
    add_mobile_button(controls, "LEFT", Vector2(0, 520), "left")
    add_mobile_button(controls, "RIGHT", Vector2(220, 520), "right")
    add_mobile_button(controls, "JUMP", Vector2(1080, 520), "jump")


func add_mobile_button(parent: Control, button_text: String, button_position: Vector2, direction: String) -> void:
    var button := Button.new()
    button.text = button_text
    button.position = button_position
    button.size = Vector2(100, 90)
    button.add_theme_font_size_override("font_size", 20)
    parent.add_child(button)

    if direction == "jump":
        button.button_down.connect(press_mobile_jump)
    else:
        button.button_down.connect(set_mobile_direction.bind(direction, true))
        button.button_up.connect(set_mobile_direction.bind(direction, false))


func set_mobile_direction(direction: String, pressed: bool) -> void:
    if direction == "up":
        mobile_up = pressed
    elif direction == "down":
        mobile_down = pressed
    elif direction == "left":
        mobile_left = pressed
    elif direction == "right":
        mobile_right = pressed


func press_mobile_jump() -> void:
    mobile_jump = true
