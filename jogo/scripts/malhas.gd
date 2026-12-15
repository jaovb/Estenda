extends RefCounted
## Malhas, texturas e materiais feitos por código (o jogo não usa arquivos de modelo).

const D = preload("res://scripts/dados.gd")

static var cache := {}
static var _fonte: Font


static func fonte() -> Font:
	if _fonte == null:
		var f := SystemFont.new()
		f.font_names = PackedStringArray(["Segoe UI", "Noto Sans", "DejaVu Sans", "Arial"])
		f.font_weight = 600
		_fonte = f
	return _fonte


# ------------------------------------------------------------------ materiais

static func mat(c: Color, rough := 0.6, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	return m


static func M(nome: String) -> Material:
	var ch := "M_" + nome
	if cache.has(ch):
		return cache[ch]
	var m: StandardMaterial3D
	match nome:
		"creme":
			m = mat(Color(1.0, 0.953, 0.894), 0.5)
		"creme2":
			m = mat(Color(0.95, 0.88, 0.8), 0.6)
		"rosa":
			m = mat(Color(1.0, 0.6, 0.7), 0.4)
		"menta":
			m = mat(Color(0.55, 0.85, 0.76), 0.42)
		"lilas":
			m = mat(Color(0.76, 0.68, 0.93), 0.42)
		"manteiga":
			m = mat(Color(1.0, 0.87, 0.52), 0.5)
		"metal":
			m = mat(Color(0.86, 0.88, 0.93), 0.28, 0.7)
		"escuro":
			m = mat(Color(0.24, 0.21, 0.32), 0.55)
		"esmalte":
			m = mat(Color(1.0, 0.56, 0.64), 0.22)
			m.clearcoat_enabled = true
			m.clearcoat = 0.7
		"cobre":
			m = mat(Color(0.87, 0.53, 0.35), 0.25, 0.9)
		"madeira":
			m = mat(Color(0.55, 0.36, 0.24), 0.85)
		"casca":
			m = mat(Color(0.47, 0.32, 0.22), 0.95)
			m.normal_enabled = true
			m.normal_texture = ruido_normal("n_casca", 0.05, 6.0)
			m.uv1_scale = Vector3(1, 3, 1)
		"folha":
			m = mat(Color(0.37, 0.64, 0.29), 0.85)
			m.vertex_color_use_as_albedo = true
			m.normal_enabled = true
			m.normal_texture = ruido_normal("n_folha", 0.09, 7.0)
			m.uv1_scale = Vector3(4, 3, 1)
			m.backlight_enabled = true
			m.backlight = Color(0.25, 0.4, 0.1)
		"folha_mm":
			m = mat(Color(1, 1, 1), 0.88)
			m.vertex_color_use_as_albedo = true
			m.normal_enabled = true
			m.normal_texture = ruido_normal("n_folha", 0.09, 7.0)
			m.uv1_scale = Vector3(4, 3, 1)
			m.backlight_enabled = true
			m.backlight = Color(0.2, 0.3, 0.1)
		"tronco_mm":
			m = mat(Color(1, 1, 1), 0.95)
			m.vertex_color_use_as_albedo = true
		"tufo":
			m = mat(Color(1, 1, 1), 0.9)
			m.vertex_color_use_as_albedo = true
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		"flor":
			m = mat(Color(1, 1, 1), 0.6)
			m.vertex_color_use_as_albedo = true
		"grama":
			m = mat(Color(1, 1, 1), 0.95)
			m.albedo_texture = tex_ruido("t_grama", [Color(0.42, 0.66, 0.31), Color(0.5, 0.74, 0.35), Color(0.6, 0.8, 0.4)], [0.0, 0.55, 1.0], 0.012)
			m.uv1_scale = Vector3(120, 120, 1)
		"piso":
			m = mat(Color(1, 1, 1), 0.55)
			m.albedo_texture = tex_piso()
		"canteiro":
			m = mat(Color(0.42, 0.66, 0.3), 0.9)
			m.normal_enabled = true
			m.normal_texture = ruido_normal("n_folha", 0.09, 7.0)
		"borda":
			m = mat(Color(0.93, 0.79, 0.74), 0.6)
		"marmore":
			m = mat(Color(1, 1, 1), 0.22)
			m.albedo_texture = tex_ruido("t_marmore", [Color(0.99, 0.98, 0.97), Color(0.95, 0.93, 0.93), Color(0.78, 0.76, 0.8)], [0.0, 0.8, 1.0], 0.006, FastNoiseLite.TYPE_SIMPLEX, 5, true)
			m.uv1_triplanar = true
			m.uv1_scale = Vector3(0.12, 0.12, 0.12)
		"vidro":
			m = mat(Color(0.9, 0.96, 1.0, 0.14), 0.03)
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.metallic_specular = 1.0
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
			m.rim_enabled = true
			m.rim = 0.45
			m.rim_tint = 0.1
		"esteira":
			m = mat(Color(1, 1, 1), 0.7)
			m.albedo_texture = tex_esteira()
			m.uv1_scale = Vector3(1, 2, 1)
		"fogo":
			m = mat(Color(1.0, 0.5, 0.2), 0.5)
			m.emission_enabled = true
			m.emission = Color(1.0, 0.45, 0.15)
			m.emission_energy_multiplier = 3.0
		"tela":
			m = mat(Color(0.35, 0.3, 0.55), 0.3)
			m.emission_enabled = true
			m.emission = Color(0.62, 0.52, 0.95)
			m.emission_energy_multiplier = 1.4
		"botao":
			m = mat(Color(0.93, 0.16, 0.25), 0.15)
			m.clearcoat_enabled = true
			m.clearcoat = 1.0
			m.clearcoat_roughness = 0.05
		"ouro":
			m = mat(Color(1.0, 0.8, 0.4), 0.25, 1.0)
		"caule":
			m = mat(Color(0.62, 0.78, 0.36), 0.6)
		"caule_folha":
			m = mat(Color(0.44, 0.7, 0.3), 0.7)
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		"listra":
			m = mat(Color(1, 1, 1), 0.3)
			m.albedo_texture = tex_listras()
			m.uv1_scale = Vector3(2, 4, 1)
			m.clearcoat_enabled = true
		"lampada":
			m = mat(Color(1.0, 0.95, 0.85), 0.3)
			m.emission_enabled = true
			m.emission = Color(1.0, 0.85, 0.65)
			m.emission_energy_multiplier = 2.5
		"nuvem":
			m = mat(Color(1, 1, 1), 1.0)
			m.emission_enabled = true
			m.emission = Color(1.0, 0.95, 0.95)
			m.emission_energy_multiplier = 0.35
		"morro":
			m = mat(Color(0.36, 0.56, 0.36), 0.95)
			m.vertex_color_use_as_albedo = true
		"holo_ok":
			m = _holo(Color(0.45, 1.0, 0.75, 0.38))
		"holo_nao":
			m = _holo(Color(1.0, 0.35, 0.4, 0.38))
		"seta":
			m = mat(Color(1.0, 0.55, 0.7), 0.5)
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		"marcador":
			m = mat(Color(1.0, 0.55, 0.7), 0.5)
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.no_depth_test = true
			m.render_priority = 10
		"calda":
			m = mat(Color(0.97, 0.84, 0.29), 0.1)
			m.emission_enabled = true
			m.emission = Color(0.3, 0.2, 0.05)
		"luz":
			m = mat(Color(0.4, 1.0, 0.6), 0.4)
			m.emission_enabled = true
			m.emission = Color(0.4, 1.0, 0.6)
			m.emission_energy_multiplier = 2.0
		"acucar_pilha":
			m = mat(Color(1, 1, 1), 0.8)
			m.normal_enabled = true
			m.normal_texture = ruido_normal("n_acucar_fino", 0.32, 4.0)
		_:
			m = mat(Color(1, 0, 1))
	cache[ch] = m
	return m


static func _holo(c: Color) -> StandardMaterial3D:
	var m := mat(c, 0.5)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


## Material de bala: brilhante (normal) ou coberta de açúcar cristal (açucarada).
static func mat_bala(cor: Color, acuc: bool, tex: Texture2D) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	if tex != null:
		m.albedo_texture = tex
		m.albedo_color = Color(1, 1, 1)
	else:
		m.albedo_color = cor.lightened(0.12) if acuc else cor
	m.subsurf_scatter_enabled = true
	m.subsurf_scatter_strength = 0.35
	m.backlight_enabled = true
	m.backlight = cor.darkened(0.35)
	if acuc:
		m.roughness = 0.6
		m.normal_enabled = true
		m.normal_texture = ruido_normal("n_acucar_fino", 0.32, 4.0)
		m.normal_scale = 0.7
		m.detail_enabled = true
		m.detail_albedo = tex_ruido("t_cristais", [Color(1, 1, 1, 0.0), Color(1, 1, 1, 0.1), Color(1, 1, 1, 0.95)], [0.0, 0.68, 0.9], 0.42, FastNoiseLite.TYPE_CELLULAR, 1, false, false, 1.0, 512)
	else:
		m.roughness = 0.12
		m.clearcoat_enabled = true
		m.clearcoat = 0.8
		m.clearcoat_roughness = 0.04
		m.rim_enabled = true
		m.rim = 0.25
		m.rim_tint = 0.6
	return m


# ------------------------------------------------------------------ texturas

static func ruido_normal(chave: String, freq: float, forca: float) -> NoiseTexture2D:
	return tex_ruido(chave, [], [], freq, FastNoiseLite.TYPE_CELLULAR, 2, false, true, forca)


static func tex_ruido(chave: String, cores: Array, offs: Array, freq := 0.01, tipo := FastNoiseLite.TYPE_SIMPLEX_SMOOTH, oit := 4, ridged := false, normal := false, forca := 4.0, tam := 512) -> NoiseTexture2D:
	if cache.has(chave):
		return cache[chave]
	var fn := FastNoiseLite.new()
	fn.noise_type = tipo
	fn.frequency = freq
	fn.fractal_octaves = oit
	fn.seed = chave.hash() % 1000
	if ridged:
		fn.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	var nt := NoiseTexture2D.new()
	nt.width = tam
	nt.height = tam
	nt.seamless = true
	nt.noise = fn
	nt.generate_mipmaps = true
	if normal:
		nt.as_normal_map = true
		nt.bump_strength = forca
	else:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array(offs)
		g.colors = PackedColorArray(cores)
		nt.color_ramp = g
	cache[chave] = nt
	return nt


static func _img_tex(img: Image) -> ImageTexture:
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## Piso da praça: um ladrilho de 2 m (uma célula de construção) com rejunte.
static func tex_piso() -> Texture2D:
	if cache.has("t_piso"):
		return cache["t_piso"]
	var tam := 256
	var meio := 128
	var img := Image.create(tam, tam, false, Image.FORMAT_RGBA8)
	var rej := Color(0.84, 0.69, 0.69)
	for y in tam:
		for x in tam:
			var lx := x % meio
			var ly := y % meio
			var base := Color(0.97, 0.91, 0.86) if ((x / meio + y / meio) % 2 == 0) else Color(0.96, 0.8, 0.83)
			var b := mini(mini(lx, ly), mini(meio - 1 - lx, meio - 1 - ly))
			var c := base
			if b < 2:
				c = rej
			elif b < 5:
				c = base.lerp(rej, 0.35)
			else:
				c = base.lerp(Color(1, 0.97, 0.95), 0.12 + 0.12 * sin(x * 0.07 + y * 0.045))
			img.set_pixel(x, y, c)
	var t := _img_tex(img)
	cache["t_piso"] = t
	return t


## Lona da esteira: setas que andam na direção do transporte.
static func tex_esteira() -> Texture2D:
	if cache.has("t_esteira"):
		return cache["t_esteira"]
	var w := 64
	var h := 128
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var fundo := Color(0.27, 0.25, 0.36)
	var seta := Color(1.0, 0.7, 0.8)
	for y in h:
		for x in w:
			var cx := absf((x + 0.5) / w - 0.5) * 2.0
			var yy := (y + 0.5) / h
			var t := fposmod(yy - 0.42 * cx, 1.0)
			var c := fundo
			if cx < 0.8 and t > 0.3 and t < 0.48:
				c = seta
			if cx > 0.92:
				c = fundo.darkened(0.25)
			img.set_pixel(x, y, c)
	var tx := _img_tex(img)
	cache["t_esteira"] = tx
	return tx


static func tex_listras() -> Texture2D:
	if cache.has("t_listras"):
		return cache["t_listras"]
	var tam := 64
	var img := Image.create(tam, tam, false, Image.FORMAT_RGBA8)
	for y in tam:
		for x in tam:
			img.set_pixel(x, y, Color(0.93, 0.25, 0.35) if posmod(x + y, 32) < 14 else Color(1, 0.97, 0.95))
	var t := _img_tex(img)
	cache["t_listras"] = t
	return t


## Desenho do gomo cítrico (casca, parte branca e gomos com membranas).
static func tex_gomo(s: String) -> Texture2D:
	var ch := "t_gomo_" + s
	if cache.has(ch):
		return cache[ch]
	var cor: Color = D.COR_BALA[s]
	var casca := cor.darkened(0.12)
	var polpa := cor.lightened(0.08)
	var clara := cor.lerp(Color(1, 0.98, 0.9), 0.62)
	var tam := 256
	var n := 10
	var img := Image.create(tam, tam, false, Image.FORMAT_RGBA8)
	for y in tam:
		for x in tam:
			var px := (x + 0.5) / tam * 2.0 - 1.0
			var py := 1.0 - (y + 0.5) / tam * 2.0
			var r := sqrt(px * px + py * py)
			var c := polpa
			if r > 0.9:
				c = casca
			elif r > 0.8:
				c = clara
			else:
				var ang := atan2(py, px)
				var seg := TAU / n
				var fr := fposmod(ang + 0.13, seg) / seg
				var borda := minf(fr, 1.0 - fr) * seg * r
				var vv := 0.92 + 0.08 * sin(r * 70.0 + ang * 9.0)
				c = Color(polpa.r * vv, polpa.g * vv, polpa.b * vv)
				if borda < 0.022 or r < 0.07:
					c = clara
				elif borda < 0.045:
					c = polpa.lerp(clara, 0.35)
			img.set_pixel(x, y, c)
	var t := _img_tex(img)
	cache[ch] = t
	return t


# ------------------------------------------------------------------ malhas

static func _normais(v: PackedVector3Array, idx: PackedInt32Array) -> PackedVector3Array:
	var n := PackedVector3Array()
	n.resize(v.size())
	for i in range(0, idx.size(), 3):
		var ia := idx[i]
		var ib := idx[i + 1]
		var ic := idx[i + 2]
		var fn := (v[ic] - v[ia]).cross(v[ib] - v[ia])
		n[ia] = n[ia] + fn
		n[ib] = n[ib] + fn
		n[ic] = n[ic] + fn
	return n


static func _normalizar(n: PackedVector3Array) -> void:
	for i in n.size():
		n[i] = n[i].normalized() if n[i].length_squared() > 1e-14 else Vector3.UP


static func _montar(v: PackedVector3Array, idx: PackedInt32Array, uv: PackedVector2Array, cols: PackedColorArray, nrm: PackedVector3Array, tangentes := true) -> ArrayMesh:
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = nrm
	if uv.size() == v.size():
		arr[Mesh.ARRAY_TEX_UV] = uv
	if cols.size() == v.size():
		arr[Mesh.ARRAY_COLOR] = cols
	arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	if tangentes and uv.size() == v.size():
		var st := SurfaceTool.new()
		st.create_from(m, 0)
		st.generate_tangents()
		return st.commit()
	return m


## Esfera deformável: pos_f(dir) devolve a posição, cor_f(dir, pos) a cor do vértice.
static func globo(nlat: int, nlon: int, pos_f: Callable, cor_f: Callable) -> ArrayMesh:
	var v := PackedVector3Array()
	var uv := PackedVector2Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	for i in nlat + 1:
		var t := PI * i / nlat
		for j in nlon + 1:
			var p := TAU * j / nlon
			var d := Vector3(sin(t) * cos(p), cos(t), sin(t) * sin(p))
			var pos: Vector3 = pos_f.call(d)
			v.append(pos)
			uv.append(Vector2(float(j) / nlon, float(i) / nlat))
			cols.append(cor_f.call(d, pos))
	var w := nlon + 1
	for i in nlat:
		for j in nlon:
			var a := i * w + j
			var b := a + w
			idx.append_array(PackedInt32Array([a, b, a + 1, a + 1, b, b + 1]))
	var n := _normais(v, idx)
	for i in nlat + 1:
		var s := n[i * w] + n[i * w + nlon]
		n[i * w] = s
		n[i * w + nlon] = s
	for k in [0, nlat]:
		var s := Vector3.ZERO
		for j in w:
			s += n[k * w + j]
		for j in w:
			n[k * w + j] = s
	_normalizar(n)
	return _montar(v, idx, uv, cols, n)


## Superfície de revolução (taça, tampa, pé). perfil: Vector2(raio, altura) de baixo para cima.
static func torno(perfil: PackedVector2Array, nseg: int, rf := Callable()) -> ArrayMesh:
	var v := PackedVector3Array()
	var uv := PackedVector2Array()
	var idx := PackedInt32Array()
	var np := perfil.size()
	var w := nseg + 1
	for i in np:
		for j in w:
			var a := TAU * j / nseg
			var r := perfil[i].x
			if rf.is_valid():
				r *= float(rf.call(a, i))
			v.append(Vector3(cos(a) * r, perfil[i].y, sin(a) * r))
			uv.append(Vector2(float(j) / nseg, float(i) / (np - 1)))
	for i in np - 1:
		for j in nseg:
			var a := i * w + j
			var b := a + w
			idx.append_array(PackedInt32Array([a, a + 1, b, a + 1, b + 1, b]))
	var n := _normais(v, idx)
	for i in np:
		var s := n[i * w] + n[i * w + nseg]
		n[i * w] = s
		n[i * w + nseg] = s
	_normalizar(n)
	return _montar(v, idx, uv, PackedColorArray(), n, false)


static func _sp(x: float, e: float) -> float:
	return signf(x) * pow(absf(x), e)


## Caixa de cantos arredondados (superelipsoide).
static func cubo_r(s: Vector3, e := 0.25) -> ArrayMesh:
	var ch := "cubo_%s_%s" % [str(s), str(e)]
	if cache.has(ch):
		return cache[ch]
	var pf := func(d: Vector3) -> Vector3:
		return Vector3(_sp(d.x, e) * s.x * 0.5, _sp(d.y, e) * s.y * 0.5, _sp(d.z, e) * s.z * 0.5)
	var cf := func(_d: Vector3, _p: Vector3) -> Color:
		return Color(1, 1, 1)
	var m := globo(18, 28, pf, cf)
	cache[ch] = m
	return m


## Copa de árvore / arbusto / nuvem: esfera irregular com sombreado nas cores dos vértices.
static func copa(raio: float, semente: int, achatar := 0.85, amp := 0.22, nlat := 16, nlon := 24) -> ArrayMesh:
	var ch := "copa_%d_%s_%s_%s" % [semente, str(raio), str(achatar), str(amp)]
	if cache.has(ch):
		return cache[ch]
	var nz := FastNoiseLite.new()
	nz.seed = semente
	nz.frequency = 1.3
	nz.fractal_octaves = 2
	var pf := func(d: Vector3) -> Vector3:
		var r := raio * (1.0 + amp * nz.get_noise_3dv(d * 1.0))
		return Vector3(d.x * r, d.y * r * achatar, d.z * r)
	var cf := func(d: Vector3, _p: Vector3) -> Color:
		var g := clampf(0.55 + 0.45 * (d.y * 0.5 + 0.5) + 0.3 * nz.get_noise_3dv(d * 2.3), 0.4, 1.0)
		return Color(g, g, g)
	var m := globo(nlat, nlon, pf, cf)
	cache[ch] = m
	return m


## Junta várias malhas primitivas (do mesmo formato) numa só.
static func mesclar(partes: Array) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p in partes:
		st.append_from(p[0], 0, p[1])
	return st.commit()


static func cil(rt: float, rb: float, h: float, seg := 24) -> CylinderMesh:
	var ch := "cil_%s_%s_%s_%d" % [str(rt), str(rb), str(h), seg]
	if cache.has(ch):
		return cache[ch]
	var c := CylinderMesh.new()
	c.top_radius = rt
	c.bottom_radius = rb
	c.height = h
	c.radial_segments = seg
	c.rings = 1
	cache[ch] = c
	return c


static func esf(r: float, seg := 24) -> SphereMesh:
	var ch := "esf_%s_%d" % [str(r), seg]
	if cache.has(ch):
		return cache[ch]
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = seg
	s.rings = maxi(seg / 2, 4)
	cache[ch] = s
	return s


static func toro(ri: float, ro: float) -> TorusMesh:
	var ch := "toro_%s_%s" % [str(ri), str(ro)]
	if cache.has(ch):
		return cache[ch]
	var t := TorusMesh.new()
	t.inner_radius = ri
	t.outer_radius = ro
	t.rings = 32
	t.ring_segments = 12
	cache[ch] = t
	return t


## Seta achatada apontando para -Z (frente), para mostrar a saída das máquinas.
static func seta_malha() -> ArrayMesh:
	if cache.has("seta"):
		return cache["seta"]
	var v := PackedVector3Array([
		Vector3(0, 0, -0.62), Vector3(0.34, 0, -0.18), Vector3(-0.34, 0, -0.18),
		Vector3(-0.09, 0, -0.18), Vector3(0.09, 0, -0.18), Vector3(0.09, 0, 0.32), Vector3(-0.09, 0, 0.32),
	])
	var idx := PackedInt32Array([0, 1, 2, 3, 4, 5, 3, 5, 6])
	var n := PackedVector3Array()
	for i in v.size():
		n.append(Vector3.UP)
	var m := _montar(v, idx, PackedVector2Array(), PackedColorArray(), n, false)
	cache["seta"] = m
	return m


## Tufo de capim: três folhas finas, base escura e ponta clara.
static func tufo() -> ArrayMesh:
	if cache.has("tufo"):
		return cache["tufo"]
	var v := PackedVector3Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	var n := PackedVector3Array()
	for k in 5:
		var a := TAU * k / 5.0 + 0.4
		var h := 0.32 + 0.1 * (k % 3)
		var lado := Vector3(cos(a), 0, sin(a)) * 0.05
		var inc := Vector3(cos(a + 1.3), 0, sin(a + 1.3)) * 0.12
		var b := v.size()
		v.append(-lado)
		v.append(lado)
		v.append(inc + Vector3(0, h, 0))
		cols.append(Color(0.55, 0.55, 0.55))
		cols.append(Color(0.55, 0.55, 0.55))
		cols.append(Color(1, 1, 1))
		for _i in 3:
			n.append(Vector3.UP)
		idx.append_array(PackedInt32Array([b, b + 1, b + 2]))
	var m := _montar(v, idx, PackedVector2Array(), cols, n, false)
	cache["tufo"] = m
	return m


# ------------------------------------------------------------------ doces e frutas

## Bala em forma de gomo de fruta cítrica (meia-lua estufada), como nas balas de goma de verdade.
static func bala_gomo() -> ArrayMesh:
	if cache.has("gomo"):
		return cache["gomo"]
	var R := 0.5
	var T := 0.36
	var nr := 12
	var na := 30
	var v := PackedVector3Array()
	var uv := PackedVector2Array()
	var idx := PackedInt32Array()
	for lado in [1.0, -1.0]:
		var b0 := v.size()
		for i in nr + 1:
			var r := R * float(i) / nr
			for j in na + 1:
				var ang := PI * float(j) / na
				var x := r * cos(ang)
				var y := r * sin(ang)
				var dist := minf(R - r, y)
				var h := T * 0.5 * pow(clampf(dist / 0.17, 0.0, 1.0), 0.5)
				v.append(Vector3(x, y - R * 0.42, h * lado))
				uv.append(Vector2(0.5 + 0.5 * x / R, 0.5 - 0.5 * y / R))
		var w := na + 1
		for i in nr:
			for j in na:
				var a := b0 + i * w + j
				var b := a + w
				if lado > 0.0:
					idx.append_array(PackedInt32Array([a, a + 1, b, a + 1, b + 1, b]))
				else:
					idx.append_array(PackedInt32Array([a, b, a + 1, a + 1, b, b + 1]))
	var n := _normais(v, idx)
	_normalizar(n)
	var cols := PackedColorArray()
	for i in v.size():
		cols.append(Color(1, 1, 1))
	var m := _montar(v, idx, uv, cols, n)
	cache["gomo"] = m
	return m


## Bala de frutinha (framboesa/amora): gota coberta de bolinhas (drupéolas).
static func bala_frutinha(along := 1.0, nb := 34, amp := 0.14, raio := 0.5) -> ArrayMesh:
	var ch := "fr_%s_%d_%s_%s" % [str(along), nb, str(amp), str(raio)]
	if cache.has(ch):
		return cache[ch]
	var cs := []
	var ga := PI * (3.0 - sqrt(5.0))
	for k in nb:
		var yy := 1.0 - 2.0 * (k + 0.5) / nb
		var rr := sqrt(maxf(0.0, 1.0 - yy * yy))
		cs.append(Vector3(cos(ga * k) * rr, yy, sin(ga * k) * rr))
	var lim := 2.1 / sqrt(float(nb))
	var fb := func(d: Vector3) -> float:
		var best := 0.0
		for c in cs:
			var dd: float = d.dot(c)
			if dd > 0.7:
				best = maxf(best, 1.0 - acos(clampf(dd, -1.0, 1.0)) / lim)
		best = clampf(best, 0.0, 1.0)
		return best * best * (3.0 - 2.0 * best)
	var pf := func(d: Vector3) -> Vector3:
		var r: float = raio * (1.0 + amp * float(fb.call(d)))
		var y := d.y * along
		if d.y < 0.0:
			y *= 0.82
		return Vector3(d.x * r, y * r, d.z * r)
	var cf := func(d: Vector3, _p: Vector3) -> Color:
		var g := 0.62 + 0.38 * float(fb.call(d))
		return Color(g, g, g)
	var m := globo(30, 40, pf, cf)
	cache[ch] = m
	return m


## Dados de desenho de cada item: malha, material, rotação/escala base e altura acima da esteira.
static func item(t: String) -> Dictionary:
	var ch := "it_" + t
	if cache.has(ch):
		return cache[ch]
	var info := {}
	var base := Basis()
	var esc := 1.0
	if D.eh_bala(t):
		var s := D.sabor(t)
		var acuc := t.begins_with("a_")
		var cor: Color = D.COR_BALA[s]
		if s in D.CITRICOS:
			info["malha"] = bala_gomo()
			info["mat"] = mat_bala(cor, acuc, tex_gomo(s))
			base = Basis(Vector3.RIGHT, -PI / 2.0)
			esc = 0.6
			info["alt"] = 0.12
		else:
			info["malha"] = bala_frutinha(1.0 if s == "framboesa" else 1.2)
			info["mat"] = mat_bala(cor, acuc, null)
			esc = 0.52
			info["alt"] = 0.28
	else:
		var cor: Color = D.COR_FRUTA[t]
		var m := mat(cor, 0.5)
		match t:
			"limao":
				var pf := func(d: Vector3) -> Vector3:
					return Vector3(d.x * 0.19, d.y * 0.26 * (1.0 + 0.3 * pow(absf(d.y), 6.0)), d.z * 0.19)
				var cf := func(_d: Vector3, _p: Vector3) -> Color:
					return Color(1, 1, 1)
				info["malha"] = globo(14, 20, pf, cf)
				base = Basis(Vector3.BACK, PI / 2.0)
				info["alt"] = 0.19
				m.normal_enabled = true
				m.normal_texture = ruido_normal("n_citrico", 0.07, 3.0)
				m.roughness = 0.45
			"lima":
				info["malha"] = esf(0.17, 20)
				info["alt"] = 0.17
				m.normal_enabled = true
				m.normal_texture = ruido_normal("n_citrico", 0.07, 3.0)
			"laranja":
				info["malha"] = esf(0.23, 24)
				info["alt"] = 0.23
				m.normal_enabled = true
				m.normal_texture = ruido_normal("n_citrico", 0.07, 3.0)
			"framboesa":
				info["malha"] = bala_frutinha(1.05, 40, 0.24, 0.17)
				info["alt"] = 0.18
				m.vertex_color_use_as_albedo = true
				m.roughness = 0.55
				m.subsurf_scatter_enabled = true
				m.subsurf_scatter_strength = 0.4
			"amora":
				info["malha"] = bala_frutinha(1.3, 44, 0.24, 0.15)
				info["alt"] = 0.2
				m.vertex_color_use_as_albedo = true
				m.roughness = 0.22
				m.clearcoat_enabled = true
			"acucar":
				info["malha"] = cubo_r(Vector3(0.34, 0.34, 0.34), 0.3)
				info["alt"] = 0.17
				m.roughness = 0.75
				m.normal_enabled = true
				m.normal_texture = ruido_normal("n_acucar_fino", 0.32, 4.0)
		info["mat"] = m
		esc = 0.82
		info["alt"] = float(info["alt"]) * esc
	info["esc"] = esc
	info["base"] = base.scaled(Vector3.ONE * esc)
	cache[ch] = info
	return info


static func rotulo(texto: String, tam := 40, cor := Color(1, 0.97, 0.93), billboard := true) -> Label3D:
	var l := Label3D.new()
	l.text = texto
	l.font = fonte()
	l.font_size = tam
	l.pixel_size = 0.005
	l.outline_size = 14
	l.outline_modulate = Color(0.17, 0.12, 0.25, 0.9)
	l.modulate = cor
	l.double_sided = true
	if billboard:
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	return l
