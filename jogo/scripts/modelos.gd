extends RefCounted
## Modelos 3D do jogo, montados com peças simples e as malhas de malhas.gd.
## Convenção: a frente (saída) de toda máquina é -Z; cada célula tem 2 m.

const D = preload("res://scripts/dados.gd")
const Malhas = preload("res://scripts/malhas.gd")


static func parte(pai: Node3D, malha: Mesh, m: Material, pos := Vector3.ZERO, rot := Vector3.ZERO, esc := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = malha
	mi.material_override = m
	mi.position = pos
	mi.rotation = rot
	mi.scale = esc
	pai.add_child(mi)
	return mi


static func _seta(n: Node3D, y: float) -> void:
	var s := parte(n, Malhas.seta_malha(), Malhas.M("seta"), Vector3(0, y, -0.2))
	s.name = "Seta"
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.visible = false


static func _rotulo(n: Node3D, y: float) -> void:
	var l := Malhas.rotulo("", 34)
	l.name = "Rotulo"
	l.position = Vector3(0, y, 0)
	l.visibility_range_end = 24.0
	n.add_child(l)


static func maquina(t: String) -> Node3D:
	match t:
		"panela":
			return panela()
		"colheitadeira":
			return colheitadeira()
		"acucaradora":
			return acucaradora()
	return esteira()


## Fogão com caldeirão de cobre: fruta entra, bala sai pela bica da frente.
static func panela() -> Node3D:
	var n := Node3D.new()
	parte(n, Malhas.cubo_r(Vector3(1.74, 0.78, 1.74), 0.22), Malhas.M("creme"), Vector3(0, 0.39, 0))
	parte(n, Malhas.cubo_r(Vector3(1.78, 0.12, 1.78), 0.3), Malhas.M("rosa"), Vector3(0, 0.66, 0))
	for x in [-0.45, 0.0, 0.45]:
		parte(n, Malhas.cil(0.08, 0.08, 0.08, 16), Malhas.M("rosa"), Vector3(x, 0.38, -0.88), Vector3(PI / 2, 0, 0))
	parte(n, Malhas.cil(0.56, 0.56, 0.05, 32), Malhas.M("fogo"), Vector3(0, 0.75, 0))
	parte(n, Malhas.cil(0.8, 0.6, 0.86, 40), Malhas.M("esmalte"), Vector3(0, 1.2, 0))
	parte(n, Malhas.toro(0.72, 0.86), Malhas.M("creme"), Vector3(0, 1.63, 0))
	parte(n, Malhas.toro(0.7, 0.78), Malhas.M("creme"), Vector3(0, 1.0, 0), Vector3.ZERO, Vector3(0.93, 1, 0.93))
	for x in [-0.86, 0.86]:
		parte(n, Malhas.toro(0.07, 0.15), Malhas.M("creme"), Vector3(x, 1.42, 0), Vector3(0, 0, PI / 2))
	var calda := parte(n, Malhas.cil(0.72, 0.72, 0.04, 40), Malhas.M("calda").duplicate() as Material, Vector3(0, 1.52, 0))
	calda.name = "Calda"
	var colher := Node3D.new()
	colher.name = "Colher"
	colher.position = Vector3(0, 1.5, 0)
	n.add_child(colher)
	parte(colher, Malhas.cil(0.035, 0.035, 1.3, 8), Malhas.M("madeira"), Vector3(0.3, 0.45, 0), Vector3(0, 0, 0.35))
	parte(colher, Malhas.esf(0.11, 12), Malhas.M("madeira"), Vector3(0.1, -0.05, 0), Vector3.ZERO, Vector3(1, 0.5, 1))
	parte(n, Malhas.cubo_r(Vector3(0.5, 0.12, 0.42), 0.3), Malhas.M("rosa"), Vector3(0, 0.6, -0.95), Vector3(-0.25, 0, 0))
	var vapor := _vapor()
	vapor.name = "Vapor"
	vapor.position = Vector3(0, 1.65, 0)
	n.add_child(vapor)
	_seta(n, 0.05)
	_rotulo(n, 2.55)
	return n


static func _vapor() -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = 14
	p.lifetime = 1.8
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0, 1, 0)
	pm.spread = 14.0
	pm.initial_velocity_min = 0.45
	pm.initial_velocity_max = 0.85
	pm.gravity = Vector3(0, 0.15, 0)
	pm.scale_min = 0.6
	pm.scale_max = 1.3
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.4
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.25, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 0.0), Color(1, 1, 1, 0.45), Color(1, 1, 1, 0.0)])
	var gt := GradientTexture1D.new()
	gt.gradient = g
	pm.color_ramp = gt
	p.process_material = pm
	var s := SphereMesh.new()
	s.radius = 0.2
	s.height = 0.4
	s.radial_segments = 10
	s.rings = 5
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.albedo_color = Color(1, 1, 1)
	s.material = m
	p.draw_pass_1 = s
	p.emitting = false
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p


## Robô colhedor montado em volta do tronco; a calha da frente solta as frutas.
static func colheitadeira() -> Node3D:
	var n := Node3D.new()
	parte(n, Malhas.toro(0.5, 0.95), Malhas.M("menta"), Vector3(0, 0.12, 0), Vector3.ZERO, Vector3(1, 1.1, 1))
	parte(n, Malhas.cil(0.12, 0.15, 1.9, 16), Malhas.M("metal"), Vector3(0.7, 0.95, 0.55))
	parte(n, Malhas.cubo_r(Vector3(0.42, 0.3, 0.42), 0.3), Malhas.M("menta"), Vector3(0.7, 1.9, 0.55))
	var braco := Node3D.new()
	braco.name = "Braco"
	braco.position = Vector3(0.7, 1.95, 0.55)
	n.add_child(braco)
	parte(braco, Malhas.cil(0.06, 0.06, 1.2, 10), Malhas.M("metal"), Vector3(-0.6, 0.1, 0), Vector3(0, 0, PI / 2))
	parte(braco, Malhas.cil(0.26, 0.18, 0.26, 16), Malhas.M("rosa"), Vector3(-1.2, 0.0, 0))
	parte(n, Malhas.cubo_r(Vector3(0.78, 0.36, 0.56), 0.28), Malhas.M("menta"), Vector3(0, 0.26, -0.78))
	parte(n, Malhas.cubo_r(Vector3(0.56, 0.06, 0.5), 0.3), Malhas.M("escuro"), Vector3(0, 0.45, -0.8), Vector3(-0.2, 0, 0))
	var luz := parte(n, Malhas.esf(0.09, 12), Malhas.M("luz").duplicate() as Material, Vector3(0.3, 0.5, -1.02))
	luz.name = "Luz"
	_seta(n, 0.05)
	_rotulo(n, 1.25)
	return n


## Esteira de 2 m: lona com setas que correm na direção do transporte.
static func esteira() -> Node3D:
	var n := Node3D.new()
	parte(n, Malhas.cubo_r(Vector3(1.22, 0.12, 1.94), 0.3), Malhas.M("escuro"), Vector3(0, 0.27, 0))
	for sx in [-0.62, 0.62]:
		parte(n, Malhas.cubo_r(Vector3(0.14, 0.24, 2.0), 0.3), Malhas.M("metal"), Vector3(sx, 0.34, 0))
	var pl := PlaneMesh.new()
	pl.size = Vector2(1.08, 2.0)
	parte(n, pl, Malhas.M("esteira"), Vector3(0, 0.405, 0))
	for sz in [-0.7, 0.7]:
		parte(n, Malhas.cubo_r(Vector3(1.0, 0.24, 0.16), 0.3), Malhas.M("metal"), Vector3(0, 0.12, sz))
	for sz in [-0.97, 0.97]:
		parte(n, Malhas.cil(0.09, 0.09, 1.1, 12), Malhas.M("metal"), Vector3(0, 0.36, sz), Vector3(0, 0, PI / 2))
	_seta(n, 0.46)
	return n


## Tambor que gira as balas no açúcar cristal.
static func acucaradora() -> Node3D:
	var n := Node3D.new()
	parte(n, Malhas.cubo_r(Vector3(1.74, 0.6, 1.74), 0.22), Malhas.M("lilas"), Vector3(0, 0.3, 0))
	for x in [-0.78, 0.78]:
		parte(n, Malhas.cubo_r(Vector3(0.16, 0.95, 0.5), 0.3), Malhas.M("metal"), Vector3(x, 1.0, 0))
	var tambor := Node3D.new()
	tambor.name = "Tambor"
	tambor.position = Vector3(0, 1.35, 0)
	n.add_child(tambor)
	parte(tambor, Malhas.cil(0.58, 0.58, 1.3, 32), Malhas.M("creme"), Vector3.ZERO, Vector3(0, 0, PI / 2))
	for x in [-0.45, 0.0, 0.45]:
		parte(tambor, Malhas.toro(0.56, 0.66), Malhas.M("lilas"), Vector3(x, 0, 0), Vector3(0, 0, PI / 2))
	parte(n, Malhas.cil(0.5, 0.14, 0.55, 24), Malhas.M("metal"), Vector3(0, 2.25, 0.35))
	parte(n, Malhas.esf(0.46, 20), Malhas.M("acucar_pilha"), Vector3(0, 2.5, 0.35), Vector3.ZERO, Vector3(1, 0.35, 1))
	parte(n, Malhas.cubo_r(Vector3(0.6, 0.14, 0.45), 0.3), Malhas.M("lilas"), Vector3(0, 0.62, -0.95), Vector3(-0.25, 0, 0))
	_seta(n, 0.05)
	_rotulo(n, 2.95)
	return n


# ------------------------------------------------------------------ árvores (pontos de colheita)

static func no(tipo: String, semente: int) -> Node3D:
	var n: Node3D
	if tipo == "acucar":
		return _canavial(semente)
	if tipo == "framboesa" or tipo == "amora":
		n = _arbusto(tipo, semente)
	else:
		n = _arvore(tipo, semente)
	parte(n, Malhas.cil(0.92, 0.92, 0.1, 32), Malhas.M("canteiro"), Vector3(0, 0.1, 0))
	parte(n, Malhas.toro(0.9, 1.02), Malhas.M("creme"), Vector3(0, 0.12, 0), Vector3.ZERO, Vector3(1, 0.8, 1))
	return n


static func _placa(n: Node3D, tipo: String, y: float) -> void:
	var txt := "%s\ncompre o sabor no terminal" % D.ARVORE[tipo]
	if tipo == "acucar":
		txt = "Canavial\nprecisa do marco Açúcar cristal"
	var l := Malhas.rotulo(txt, 30, Color(1, 0.9, 0.93))
	l.name = "Placa"
	l.position = Vector3(0, y, 0)
	l.visibility_range_end = 30.0
	n.add_child(l)


static func _frutas_na_copa(fr: Node3D, tipo: String, centro: Vector3, raio: Vector3, qtd: int, rng: RandomNumberGenerator) -> void:
	var info: Dictionary = Malhas.item(tipo)
	for k in qtd:
		var a := TAU * k / qtd + rng.randf_range(-0.25, 0.25)
		var yy := rng.randf_range(-0.6, 0.45)
		var rr := sqrt(1.0 - yy * yy)
		var d := Vector3(cos(a) * rr, yy, sin(a) * rr)
		var p := centro + Vector3(d.x * raio.x, d.y * raio.y, d.z * raio.z)
		var mi := MeshInstance3D.new()
		mi.mesh = info["malha"]
		mi.material_override = info["mat"]
		var b: Basis = info["base"]
		mi.transform = Transform3D(Basis.from_euler(Vector3(rng.randf() * 0.6, rng.randf() * TAU, 0)) * b * 0.95, p)
		fr.add_child(mi)


static func _arvore(tipo: String, semente: int) -> Node3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = semente
	var n := Node3D.new()
	var h := 2.35
	parte(n, Malhas.cil(0.13, 0.22, h, 12), Malhas.M("casca"), Vector3(0, h / 2.0, 0))
	parte(n, Malhas.cil(0.05, 0.09, 1.0, 8), Malhas.M("casca"), Vector3(0.3, h - 0.05, 0.05), Vector3(0, 0, -0.75))
	parte(n, Malhas.cil(0.05, 0.09, 1.0, 8), Malhas.M("casca"), Vector3(-0.25, h - 0.05, -0.1), Vector3(0.2, 0, 0.75))
	var centro := Vector3(0, h + 0.85, 0)
	parte(n, Malhas.copa(1.45, semente, 0.82, 0.16, 28, 40), Malhas.M("folha"), centro)
	var fr := Node3D.new()
	fr.name = "Frutas"
	n.add_child(fr)
	_frutas_na_copa(fr, tipo, centro, Vector3(1.5, 1.24, 1.5), 14, rng)
	_placa(n, tipo, 4.9)
	return n


static func _arbusto(tipo: String, semente: int) -> Node3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = semente
	var n := Node3D.new()
	var centro := Vector3(0, 0.85, 0)
	parte(n, Malhas.copa(1.15, semente + 7, 0.72, 0.18, 24, 36), Malhas.M("folha"), centro)
	parte(n, Malhas.copa(0.7, semente + 9, 0.8, 0.25), Malhas.M("folha"), Vector3(0.55, 0.45, 0.4))
	parte(n, Malhas.copa(0.7, semente + 11, 0.8, 0.25), Malhas.M("folha"), Vector3(-0.55, 0.45, -0.3))
	var fr := Node3D.new()
	fr.name = "Frutas"
	n.add_child(fr)
	_frutas_na_copa(fr, tipo, centro, Vector3(1.18, 0.86, 1.18), 22, rng)
	_placa(n, tipo, 2.6)
	return n


static func _canavial(semente: int) -> Node3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = semente
	var n := Node3D.new()
	parte(n, Malhas.cubo_r(Vector3(1.8, 0.1, 1.8), 0.3), Malhas.M("madeira"), Vector3(0, 0.05, 0))
	var fr := Node3D.new()
	fr.name = "Frutas"
	n.add_child(fr)
	for i in 3:
		for j in 3:
			var p := Vector3((i - 1) * 0.5 + rng.randf_range(-0.1, 0.1), 0, (j - 1) * 0.5 + rng.randf_range(-0.1, 0.1))
			var h := rng.randf_range(2.0, 2.8)
			var inc := Vector3(rng.randf_range(-0.06, 0.06), 0, rng.randf_range(-0.06, 0.06))
			parte(n, Malhas.cil(0.05, 0.06, h, 8), Malhas.M("caule"), p + Vector3(0, h / 2.0, 0), inc)
			for k in int(h / 0.5):
				parte(n, Malhas.cil(0.065, 0.065, 0.04, 8), Malhas.M("caule_folha"), p + Vector3(0, 0.5 * (k + 1), 0), inc)
			for k in 2:
				var a := rng.randf() * TAU
				parte(fr, Malhas.cubo_r(Vector3(0.12, 1.1, 0.02), 0.5), Malhas.M("caule_folha"), p + Vector3(cos(a) * 0.3, h - 0.3 - k * 0.5, sin(a) * 0.3), Vector3(sin(a) * 0.7, a, cos(a) * 0.7))
	_placa(n, "acucar", 3.3)
	return n


# ------------------------------------------------------------------ estruturas fixas

## Pote gigante de vidro lapidado sobre um pedestal de mármore.
static func pote() -> Node3D:
	var n := Node3D.new()
	parte(n, Malhas.cubo_r(Vector3(9.7, 0.8, 9.7), 0.1), Malhas.M("marmore"), Vector3(0, 0.4, 0))
	parte(n, Malhas.cubo_r(Vector3(7.8, 0.5, 7.8), 0.12), Malhas.M("marmore"), Vector3(0, 1.0, 0))
	var taca := Node3D.new()
	taca.name = "Taca"
	taca.position = Vector3(0, 1.25, 0)
	n.add_child(taca)
	var perfil := PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(2.3, 0.0), Vector2(2.32, 0.14), Vector2(2.0, 0.3), Vector2(1.2, 0.55), Vector2(1.0, 0.9),
		Vector2(1.6, 1.02), Vector2(2.8, 1.26), Vector2(3.7, 1.9), Vector2(4.2, 2.9), Vector2(4.4, 4.2), Vector2(4.46, 5.7),
		Vector2(4.4, 5.8), Vector2(4.32, 5.72),
		Vector2(4.3, 4.2), Vector2(4.1, 2.95), Vector2(3.6, 2.02), Vector2(2.72, 1.44), Vector2(1.4, 1.24), Vector2(0.0, 1.2),
	])
	var faceta := func(a: float, i: int) -> float:
		if i >= 6 and i <= 11:
			return 1.0 + 0.026 * absf(sin(a * 14.0))
		return 1.0
	var vidro := parte(taca, Malhas.torno(perfil, 112, faceta), Malhas.M("vidro"))
	vidro.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	vidro.sorting_offset = -2.0
	var tampa := Node3D.new()
	tampa.name = "Tampa"
	taca.add_child(tampa)
	var pt := PackedVector2Array([
		Vector2(4.62, 0.0), Vector2(4.52, 0.18), Vector2(3.9, 0.7), Vector2(2.5, 1.2), Vector2(0.7, 1.45),
		Vector2(0.5, 1.6), Vector2(0.72, 1.95), Vector2(0.4, 2.2), Vector2(0.0, 2.24),
	])
	var vt := parte(tampa, Malhas.torno(pt, 96, func(a: float, i: int) -> float: return 1.0 + (0.02 * absf(sin(a * 12.0)) if i <= 3 else 0.0)), Malhas.M("vidro"))
	vt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var nome := Malhas.rotulo("POTE GIGANTE", 120, Color(1.0, 0.62, 0.72), false)
	nome.position = Vector3(0, 0.42, 4.88)
	nome.pixel_size = 0.008
	n.add_child(nome)
	var info := Malhas.rotulo("", 70, Color(1, 0.97, 0.93), false)
	info.name = "Info"
	info.position = Vector3(0, 1.0, 3.93)
	info.pixel_size = 0.006
	n.add_child(info)
	return n


## O botão do "Clique para continuar".
static func botao() -> Node3D:
	var n := Node3D.new()
	parte(n, Malhas.cil(0.78, 0.92, 1.0, 40), Malhas.M("creme"), Vector3(0, 0.5, 0))
	parte(n, Malhas.toro(0.78, 0.9), Malhas.M("rosa"), Vector3(0, 0.84, 0))
	parte(n, Malhas.cil(0.66, 0.66, 0.14, 40), Malhas.M("metal"), Vector3(0, 1.07, 0))
	var t := Node3D.new()
	t.name = "Tampa"
	t.position = Vector3(0, 1.14, 0)
	n.add_child(t)
	parte(t, Malhas.cil(0.52, 0.54, 0.2, 40), Malhas.M("botao"), Vector3(0, 0.1, 0))
	parte(t, Malhas.esf(0.52, 32), Malhas.M("botao"), Vector3(0, 0.2, 0), Vector3.ZERO, Vector3(1, 0.3, 1))
	var l := Malhas.rotulo("CLIQUE PARA\nCONTINUAR", 40, Color(0.36, 0.25, 0.45), false)
	l.outline_size = 0
	l.position = Vector3(0, 0.45, 0.93)
	n.add_child(l)
	return n


static func terminal() -> Node3D:
	var n := Node3D.new()
	parte(n, Malhas.cubo_r(Vector3(1.3, 0.22, 1.0), 0.25), Malhas.M("escuro"), Vector3(0, 0.11, 0))
	parte(n, Malhas.cubo_r(Vector3(0.5, 1.4, 0.4), 0.3), Malhas.M("creme"), Vector3(0, 0.88, 0))
	var tela := Node3D.new()
	tela.position = Vector3(0, 1.85, 0.05)
	tela.rotation = Vector3(-0.35, 0, 0)
	n.add_child(tela)
	parte(tela, Malhas.cubo_r(Vector3(1.6, 1.0, 0.16), 0.2), Malhas.M("escuro"))
	var q := QuadMesh.new()
	q.size = Vector2(1.4, 0.82)
	parte(tela, q, Malhas.M("tela"), Vector3(0, 0, 0.085))
	var l := Malhas.rotulo("TERMINAL\n[T]", 48, Color(1, 1, 1), false)
	l.outline_size = 0
	l.position = Vector3(0, 0, 0.095)
	tela.add_child(l)
	return n


static func marcador() -> Node3D:
	var n := Node3D.new()
	var c := parte(n, Malhas.cil(0.32, 0.0, 0.6, 20), Malhas.M("marcador"), Vector3(0, 0.3, 0))
	c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var l := Malhas.rotulo("", 36, Color(1, 0.75, 0.83))
	l.name = "Dist"
	l.position = Vector3(0, 1.0, 0)
	l.no_depth_test = true
	l.render_priority = 10
	n.add_child(l)
	return n


# ------------------------------------------------------------------ cenário

static func praca(pai: Node3D) -> void:
	var w := 46.0
	var p := 54.0
	parte(pai, Malhas.cubo_r(Vector3(w + 1.0, 0.16, p + 1.0), 0.15), Malhas.M("borda"), Vector3(0, 0.0, -4.0))
	var pl := PlaneMesh.new()
	pl.size = Vector2(w, p)
	var mi := parte(pai, pl, Malhas.M("piso"), Vector3(0, 0.085, -4.0))
	var m: StandardMaterial3D = mi.material_override
	m.uv1_scale = Vector3(w / 2.0, p / 2.0, 1)
	for x in [-23.6, 23.6]:
		for z in [-30.0, -4.0, 22.0]:
			_poste(pai, Vector3(x, 0, z))


static func _poste(pai: Node3D, pos: Vector3) -> void:
	parte(pai, Malhas.cil(0.32, 0.4, 0.3, 20), Malhas.M("creme"), pos + Vector3(0, 0.15, 0))
	parte(pai, Malhas.cil(0.1, 0.12, 3.6, 16), Malhas.M("listra"), pos + Vector3(0, 2.0, 0))
	parte(pai, Malhas.esf(0.34, 20), Malhas.M("lampada"), pos + Vector3(0, 4.05, 0))
	parte(pai, Malhas.cil(0.05, 0.36, 0.18, 20), Malhas.M("rosa"), pos + Vector3(0, 4.42, 0))


static func _mm(pai: Node3D, malha: Mesh, m: Material, itens: Array, sombra := true) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = malha
	mm.instance_count = itens.size()
	for i in itens.size():
		var it: Array = itens[i]
		var b := Basis(Vector3.UP, float(it[1])).scaled(it[2] if it[2] is Vector3 else Vector3.ONE * float(it[2]))
		mm.set_instance_transform(i, Transform3D(b, it[0]))
		mm.set_instance_color(i, it[3])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	if not sombra:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(mi)
	return mi


static func _subir(m: Mesh, y: float) -> ArrayMesh:
	return Malhas.mesclar([[m, Transform3D(Basis(), Vector3(0, y, 0))]])


## Mata fechada em volta do mapa (anéis de árvores, espelhados em x).
static func floresta(pai: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026
	var redondas := [[], []]
	var pinheiros := []
	var floridas := []
	var troncos := []
	var raios := [47.0, 52.5, 58.0, 64.0, 70.5, 77.5, 85.0, 94.0]
	for ri in raios.size():
		var R: float = raios[ri]
		var n := int(PI * R / (5.2 + ri * 0.35))
		for k in n:
			var th := PI * (k + 0.5 + rng.randf_range(-0.2, 0.2)) / n
			var rr := R + rng.randf_range(-1.8, 1.8)
			var x := sin(th) * rr
			var z := cos(th) * rr
			var s := rng.randf_range(0.85, 1.4) * (1.0 + ri * 0.05)
			var yaw := rng.randf() * TAU
			var q := rng.randf()
			var pares := [[Vector3(x, 0, z), yaw], [Vector3(-x, 0, z), -yaw]]
			if q < 0.55:
				var cor := Color(0.31, 0.6, 0.27).lerp(Color(0.55, 0.78, 0.35), rng.randf())
				var lista: Array = redondas[rng.randi() % 2]
				for p in pares:
					lista.append([p[0], p[1], s, cor])
					troncos.append([p[0], p[1], s, Color(0.47, 0.32, 0.22)])
			elif q < 0.86:
				var cor2 := Color(0.18, 0.42, 0.28).lerp(Color(0.32, 0.56, 0.34), rng.randf())
				for p in pares:
					pinheiros.append([p[0], p[1], s, cor2])
			else:
				var cor3: Color = [Color(0.97, 0.72, 0.8), Color(0.95, 0.63, 0.77), Color(0.98, 0.83, 0.88)][rng.randi() % 3]
				for p in pares:
					floridas.append([p[0], p[1], s, cor3])
					troncos.append([p[0], p[1], s, Color(0.47, 0.32, 0.22)])
	_mm(pai, _subir(Malhas.cil(0.2, 0.32, 3.2, 10), 1.6), Malhas.M("tronco_mm"), troncos)
	_mm(pai, _subir(Malhas.copa(2.5, 11, 0.85, 0.24), 4.6), Malhas.M("folha_mm"), redondas[0])
	_mm(pai, _subir(Malhas.copa(2.4, 23, 0.9, 0.26), 4.6), Malhas.M("folha_mm"), redondas[1])
	_mm(pai, _subir(Malhas.copa(2.3, 37, 0.8, 0.22), 4.5), Malhas.M("folha_mm"), floridas)
	var pin := Malhas.mesclar([
		[Malhas.cil(0.0, 2.3, 2.8, 14), Transform3D(Basis(), Vector3(0, 2.4, 0))],
		[Malhas.cil(0.0, 1.8, 2.4, 14), Transform3D(Basis(), Vector3(0, 3.9, 0))],
		[Malhas.cil(0.0, 1.25, 2.0, 14), Transform3D(Basis(), Vector3(0, 5.2, 0))],
	])
	var pin_t := []
	for p in pinheiros:
		pin_t.append([p[0], p[1], p[2], Color(0.42, 0.3, 0.22)])
	_mm(pai, _subir(Malhas.cil(0.16, 0.24, 1.6, 8), 0.8), Malhas.M("tronco_mm"), pin_t)
	_mm(pai, pin, Malhas.M("folha_mm"), pinheiros)


## Capim, flores, morros e nuvens.
static func natureza(pai: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var tufos := []
	var flores := []
	while tufos.size() < 5200:
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf_range(10.0 * 10.0, 50.0 * 50.0))
		var p := Vector3(cos(a) * r, 0, sin(a) * r)
		if absf(p.x) < 24.5 and p.z > -31.5 and p.z < 23.5:
			continue
		var s := rng.randf_range(0.7, 1.5)
		tufos.append([p, rng.randf() * TAU, s, Color(0.4, 0.64, 0.3).lerp(Color(0.6, 0.82, 0.4), rng.randf())])
		if rng.randf() < 0.13:
			var cf: Color = [Color(1, 0.45, 0.62), Color(1, 0.85, 0.25), Color(0.7, 0.55, 1), Color(1, 1, 1)][rng.randi() % 4]
			flores.append([p + Vector3(0.1, 0.32 * s, 0.05), 0.0, 1.0, cf])
	_mm(pai, Malhas.tufo(), Malhas.M("tufo"), tufos, false)
	_mm(pai, Malhas.esf(0.07, 8), Malhas.M("flor"), flores, false)
	var morros := []
	for k in 9:
		var a := PI * (k + 0.5) / 9.0
		var r := rng.randf_range(125.0, 165.0)
		var s := Vector3(rng.randf_range(28, 42), rng.randf_range(10, 18), rng.randf_range(28, 40))
		var cor := Color(0.4, 0.6, 0.38).lerp(Color(0.5, 0.68, 0.5), rng.randf())
		morros.append([Vector3(sin(a) * r, -2.0, cos(a) * r), 0.0, s, cor])
		morros.append([Vector3(-sin(a) * r, -2.0, cos(a) * r), 0.0, s, cor])
	_mm(pai, Malhas.copa(1.0, 5, 1.0, 0.12), Malhas.M("morro"), morros, false)
	var nuvens := []
	for k in 14:
		var a := rng.randf() * TAU
		var r := rng.randf_range(90.0, 230.0)
		nuvens.append([Vector3(cos(a) * r, rng.randf_range(65.0, 95.0), sin(a) * r), rng.randf() * TAU, Vector3(rng.randf_range(12, 20), rng.randf_range(4, 6), rng.randf_range(8, 12)), Color(1, 1, 1)])
	_mm(pai, Malhas.copa(1.0, 9, 0.7, 0.3), Malhas.M("nuvem"), nuvens, false)
