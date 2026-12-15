extends CharacterBody3D
## Jogador em primeira pessoa: WASD, Shift corre, Espaço pula, mouse olha.

const VEL := 6.0
const CORRER := 10.5
const PULO := 6.0
const GRAV := 20.0
const LIMITE := 44.0

var cam: Camera3D
var yaw := 0.0
var pitch := 0.0
var sens := 0.0024
var ativo := false


func _init() -> void:
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.4
	cap.height = 1.75
	cs.shape = cap
	cs.position.y = 0.875
	add_child(cs)
	cam = Camera3D.new()
	cam.position.y = 1.62
	cam.fov = 75.0
	cam.near = 0.05
	cam.far = 700.0
	add_child(cam)
	collision_layer = 4
	collision_mask = 1
	floor_snap_length = 0.3


func olhar(rel: Vector2) -> void:
	yaw -= rel.x * sens
	pitch = clampf(pitch - rel.y * sens, -1.45, 1.45)
	aplicar_rot()


func aplicar_rot() -> void:
	rotation = Vector3(0, yaw, 0)
	cam.rotation = Vector3(pitch, 0, 0)


func _physics_process(dt: float) -> void:
	if not ativo:
		return
	var inp := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		inp.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		inp.y += 1.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		inp.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		inp.x += 1.0
	var dir := transform.basis * Vector3(inp.x, 0, inp.y)
	dir.y = 0.0
	if dir.length() > 0.01:
		dir = dir.normalized()
	var v := CORRER if Input.is_physical_key_pressed(KEY_SHIFT) else VEL
	var k := minf(1.0, dt * 12.0)
	velocity.x = lerpf(velocity.x, dir.x * v, k)
	velocity.z = lerpf(velocity.z, dir.z * v, k)
	if not is_on_floor():
		velocity.y -= GRAV * dt
	elif Input.is_physical_key_pressed(KEY_SPACE):
		velocity.y = PULO
	move_and_slide()
	var h := Vector2(position.x, position.z)
	if h.length() > LIMITE:
		h = h.normalized() * LIMITE
		position.x = h.x
		position.z = h.y
