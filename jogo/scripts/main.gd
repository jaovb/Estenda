extends Node3D
## Doce Fábrica: jogo incremental 3D de fábrica de doces.
## Simulação em grade de 2 m (esteiras, colheitadeiras, panelas, açucaradoras) e um pote gigante que enche em camadas.

const D = preload("res://scripts/dados.gd")
const Malhas = preload("res://scripts/malhas.gd")
const Modelos = preload("res://scripts/modelos.gd")
const Hud = preload("res://scripts/hud.gd")
const Jogador = preload("res://scripts/jogador.gd")

const CELL := 2.0
const ESP := 0.5
const SAVE := "user://doce_fabrica.json"
const POTE_C := Vector2i(0, -10)
const BOTAO_C := Vector2i(0, 4)
const TERMINAIS := [Vector2i(-4, -10), Vector2i(4, -10)]
const PERFIL_INT := [Vector2(0.0, 1.2), Vector2(1.4, 1.24), Vector2(2.72, 1.44), Vector2(3.6, 2.02), Vector2(4.1, 2.95), Vector2(4.3, 4.2), Vector2(4.32, 5.72)]
const T_COLHER := 2.5
const T_PANELA := 3.0
const T_ACUC := 2.5

var modo_teste := false
var rng := RandomNumberGenerator.new()
var S := {}
var ents := {}
var contagem := {}
var nos := {}
var fixos := {}
var celulas_pote := {}
var hud
var jogador
var cam_menu: Camera3D
var jogando := false
var pausado := false
var terminal_aberto := false
var construindo := false
var sel_maq := 0
var rot_constr := 0
var arrastando := false
var arr_ini := Vector2i.ZERO
var holos := {}
var holos_esteira := []
var msg_constr := ""
var alvo := {}
var e_antes := false
var t_colher := 0.0
var t_aviso := -10.0
var agora := 0.0
var t_status := 0.0
var t_save := 0.0
var t_taxa := 0.0
var t_tut := 0.0
var taxa := 0.0
var ganhos := []
var multi_itens := {}
var voando := []
var pote_node: Node3D
var taca: Node3D
var tampa: Node3D
var info_pote: Label3D
var pote_pos := []
var pote_cam := []
var pote_fim_cam := []
var pote_mm := {}
var pote_mm_n := {}
var marcador: Node3D
var raiz_ents: Node3D
var botao_node: Node3D
var botao_anim := 0.0
var tampa_anim := 0.0
var t_fantasma := 0.0


func _ready() -> void:
	rng.randomize()
	_mundo()
	hud = Hud.new()
	add_child(hud)
	hud.montar(self)
	carregar()
	reconstruir()
	if not modo_teste:
		hud.mostrar_menu(FileAccess.file_exists(SAVE))


func novo_estado() -> Dictionary:
	return {
		"moedas": 0.0, "total": 0.0, "marcos": {}, "melh": {}, "bot": {}, "apertos": 0, "selos": 0,
		"pote_n": 0, "pote_tipos": [], "camada_base": 0, "mochila": {}, "ents": [], "tut": 0, "stats": {},
		"jog": [0.0, 18.0, 0.0],
	}


# ================================================================== mundo

func cel_pos(c: Vector2i) -> Vector3:
	return Vector3(c.x * CELL, 0.0, c.y * CELL)


func cel_de(p: Vector3) -> Vector2i:
	return Vector2i(roundi(p.x / CELL), roundi(p.z / CELL))


func _corpo(pai: Node3D, centro: Vector3, tam: Vector3, meta: Dictionary, camada: int) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.collision_layer = camada
	b.collision_mask = 0
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = tam
	cs.shape = bs
	cs.position = centro
	b.add_child(cs)
	b.set_meta("alvo", meta)
	pai.add_child(b)
	return b


func _mundo() -> void:
	var env := Environment.new()
	var sky := Sky.new()
	var psm := ProceduralSkyMaterial.new()
	psm.sky_top_color = Color(0.45, 0.63, 0.92)
	psm.sky_horizon_color = Color(1.0, 0.86, 0.82)
	psm.sky_curve = 0.12
	psm.ground_horizon_color = Color(1.0, 0.86, 0.82)
	psm.ground_bottom_color = Color(0.4, 0.55, 0.36)
	psm.sun_angle_max = 25.0
	sky.sky_material = psm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 1.0
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 6.0
	env.ssao_enabled = true
	env.ssao_radius = 1.2
	env.ssao_intensity = 1.5
	env.glow_enabled = true
	env.glow_intensity = 0.45
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 1.3
	env.fog_enabled = true
	env.fog_light_color = Color(1.0, 0.89, 0.86)
	env.fog_density = 0.0032
	env.fog_sky_affect = 0.2
	env.fog_aerial_perspective = 0.4
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.12
	env.adjustment_contrast = 1.04
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-44, -35, 0)
	sol.light_color = Color(1.0, 0.95, 0.88)
	sol.light_energy = 1.25
	sol.shadow_enabled = true
	sol.directional_shadow_max_distance = 110.0
	sol.shadow_blur = 1.4
	add_child(sol)

	var chao := StaticBody3D.new()
	chao.collision_layer = 1
	var cs := CollisionShape3D.new()
	cs.shape = WorldBoundaryShape3D.new()
	chao.add_child(cs)
	add_child(chao)
	var pm := PlaneMesh.new()
	pm.size = Vector2(700, 700)
	Modelos.parte(self, pm, Malhas.M("grama"))

	Modelos.praca(self)
	Modelos.floresta(self)
	Modelos.natureza(self)
	raiz_ents = Node3D.new()
	add_child(raiz_ents)

	pote_node = Modelos.pote()
	pote_node.position = cel_pos(POTE_C)
	add_child(pote_node)
	taca = pote_node.get_node("Taca")
	tampa = taca.get_node("Tampa")
	info_pote = pote_node.get_node("Info")
	_corpo(pote_node, Vector3(0, 3.6, 0), Vector3(9.7, 7.2, 9.7), {"k": "pote"}, 1)
	for x in range(-2, 3):
		for z in range(-12, -7):
			celulas_pote[Vector2i(x, z)] = true

	botao_node = Modelos.botao()
	botao_node.position = cel_pos(BOTAO_C)
	add_child(botao_node)
	_corpo(botao_node, Vector3(0, 0.75, 0), Vector3(1.8, 1.5, 1.8), {"k": "botao"}, 1)
	fixos[BOTAO_C] = "botao"
	for c in TERMINAIS:
		var t: Node3D = Modelos.terminal()
		t.position = cel_pos(c)
		add_child(t)
		_corpo(t, Vector3(0, 1.2, 0), Vector3(1.6, 2.4, 1.2), {"k": "terminal"}, 1)
		fixos[c] = "terminal"

	for it in D.lista_nos():
		var tipo: String = it[0]
		var c: Vector2i = it[1]
		var n: Node3D = Modelos.no(tipo, absi(c.x) * 31 + c.y * 7 + 100)
		n.position = cel_pos(c)
		if c.x < 0:
			n.scale = Vector3(-1, 1, 1)
		add_child(n)
		_corpo(self, cel_pos(c) + Vector3(0, 2.0, 0), Vector3(1.5, 4.0, 1.5), {"k": "no", "c": c}, 1)
		nos[c] = {"tipo": tipo, "node": n}

	for t in D.todos_itens():
		var info: Dictionary = Malhas.item(t)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = info["malha"]
		mm.instance_count = 1500
		mm.visible_instance_count = 0
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = info["mat"]
		add_child(mi)
		multi_itens[t] = mi

	marcador = Modelos.marcador()
	add_child(marcador)
	cam_menu = Camera3D.new()
	cam_menu.fov = 60.0
	cam_menu.far = 700.0
	add_child(cam_menu)
	cam_menu.current = true
	jogador = Jogador.new()
	add_child(jogador)
	jogador.position = Vector3(0, 0, 18)


# ================================================================== estado

func tem(id: String) -> bool:
	return S["marcos"].has(id)


func nv(id: String) -> int:
	return int(S["melh"].get(id, 0))


func nvb(id: String) -> int:
	return int(S["bot"].get(id, 0))


func st(k: String) -> float:
	return float(S["stats"].get(k, 0))


func st_add(k: String, n := 1.0) -> void:
	S["stats"][k] = st(k) + n


func sabor_ativo(tipo: String) -> bool:
	if tipo == "acucar":
		return tem("acucar")
	return tipo == "limao" or tem(tipo)


func mult_botao() -> float:
	var a := int(S["apertos"])
	var n := 0
	while a >= 10:
		a /= 10
		n += 1
	return pow(1.5 if nvb("dourado") > 0 else 1.25, n)


func mult_global() -> float:
	return pow(1.5, nv("receita")) * pow(2.0, int(S["selos"])) * mult_botao()


func mult_camada(k: int) -> float:
	return pow(1.6, k + int(S["camada_base"]))


func valor(t: String) -> float:
	var b: float = D.VALOR[D.sabor(t)]
	if t.begins_with("a_"):
		b *= 4.0
	return b * mult_global()


func vel_maq() -> float:
	return 1.0 + 0.25 * nv("engrenagem")


func vel_esteira() -> float:
	var n := 0
	for id in ["esteira2", "esteira3", "esteira4"]:
		if tem(id):
			n += 1
	return 1.0 * pow(2.0, n)


func cap_mochila() -> int:
	return 10 + 10 * nv("mochila")


func mochila_total() -> int:
	var n := 0
	for t in S["mochila"]:
		n += int(S["mochila"][t])
	return n


func _set_mochila(t: String, n: int) -> void:
	if n <= 0:
		S["mochila"].erase(t)
	else:
		S["mochila"][t] = n


func _add_mochila(t: String, n := 1) -> void:
	_set_mochila(t, int(S["mochila"].get(t, 0)) + n)


func ganhar(v: float) -> void:
	S["moedas"] = float(S["moedas"]) + v
	S["total"] = float(S["total"]) + v
	ganhos.append([agora, v])


func maior_valor_base() -> float:
	var m := 1.0
	for s in D.SABORES:
		if sabor_ativo(s):
			m = maxf(m, D.VALOR[s])
	return m


func custo(t: String) -> float:
	var m: Dictionary = D.MAQ[t]
	return float(m["custo"]) * pow(float(m["cresc"]), int(contagem.get(t, 0)))


# ================================================================== salvar e carregar

func carregar() -> void:
	S = novo_estado()
	if modo_teste or not FileAccess.file_exists(SAVE):
		return
	var d = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	if typeof(d) != TYPE_DICTIONARY:
		return
	for k in d:
		S[k] = d[k]
	for k in ["apertos", "selos", "pote_n", "camada_base", "tut"]:
		S[k] = int(S[k])
	for k in S["mochila"].keys():
		S["mochila"][k] = int(S["mochila"][k])


func salvar() -> void:
	if modo_teste:
		return
	var l := []
	for e in ents.values():
		l.append([e["t"], e["c"].x, e["c"].y, e["d"]])
	S["ents"] = l
	S["jog"] = [jogador.position.x, jogador.position.z, jogador.yaw]
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(S))
		f.close()


func reconstruir() -> void:
	for e in ents.values():
		e["node"].queue_free()
	ents.clear()
	contagem.clear()
	var lista: Array = S.get("ents", [])
	if lista.is_empty():
		construir("panela", Vector2i(0, 0), 0, true)
	else:
		for it in lista:
			construir(String(it[0]), Vector2i(int(it[1]), int(it[2])), int(it[3]), true)
	var j: Array = S.get("jog", [0.0, 18.0, 0.0])
	jogador.position = Vector3(float(j[0]), 0.0, float(j[1]))
	jogador.yaw = float(j[2])
	jogador.pitch = 0.0
	jogador.aplicar_rot()
	montar_pote()
	atualizar_nos()


func atualizar_nos() -> void:
	for c in nos:
		var no: Dictionary = nos[c]
		var ativo := sabor_ativo(no["tipo"])
		var n: Node3D = no["node"]
		n.get_node("Frutas").visible = ativo
		n.get_node("Placa").visible = not ativo


# ================================================================== construir

func pode_construir(t: String, c: Vector2i) -> String:
	var m: Dictionary = D.MAQ[t]
	if m["marco"] != "" and not tem(m["marco"]):
		return "Precisa do marco %s (terminal)" % _marco(m["marco"])["nome"]
	if Vector2(c).length() > 21.0:
		return "Longe demais do centro"
	if celulas_pote.has(c) or fixos.has(c):
		return "Lugar ocupado"
	if ents.has(c):
		if t == "esteira" and ents[c]["t"] == "esteira":
			return ""
		return "Já tem uma máquina aqui"
	if t == "colheitadeira":
		if not nos.has(c):
			return "A colheitadeira vai em cima de uma árvore"
		if not sabor_ativo(nos[c]["tipo"]):
			return "Essa árvore ainda não dá fruta"
	elif nos.has(c):
		return "Tem uma árvore aqui"
	if float(S["moedas"]) < custo(t):
		return "Faltam %s moedas" % D.f(custo(t) - float(S["moedas"]))
	return ""


func construir(t: String, c: Vector2i, d: int, gratis := false) -> void:
	if ents.has(c):
		var ex: Dictionary = ents[c]
		if t == "esteira" and ex["t"] == "esteira":
			ex["d"] = d
			ex["node"].rotation.y = -d * PI / 2.0
		return
	if not gratis:
		S["moedas"] = float(S["moedas"]) - custo(t)
	var n: Node3D = Modelos.maquina(t)
	n.position = cel_pos(c)
	n.rotation.y = -d * PI / 2.0
	raiz_ents.add_child(n)
	if t != "colheitadeira":
		var alto := 0.5 if t == "esteira" else 1.8
		_corpo(n, Vector3(0, alto / 2.0, 0), Vector3(1.9, alto, 1.9), {"k": "ent", "c": c}, 2 if t == "esteira" else 1)
	var e := {
		"t": t, "c": c, "d": d, "node": n, "itens": [], "buf": {}, "out": [], "prog": 0.0, "coz": "",
		"mexer": 0.0, "acucar": 0, "balas": [], "ok": false,
		"seta": n.get_node_or_null("Seta"), "rot": n.get_node_or_null("Rotulo"),
	}
	if e["seta"] != null:
		e["seta"].visible = construindo
	match t:
		"panela":
			e["colher"] = n.get_node("Colher")
			e["vapor"] = n.get_node("Vapor")
			e["calda"] = n.get_node("Calda").material_override
		"colheitadeira":
			e["braco"] = n.get_node("Braco")
			e["luz"] = n.get_node("Luz").material_override
		"acucaradora":
			e["tambor"] = n.get_node("Tambor")
	ents[c] = e
	contagem[t] = int(contagem.get(t, 0)) + 1


func desmontar(c: Vector2i) -> void:
	if not ents.has(c):
		return
	var e: Dictionary = ents[c]
	if e["t"] == "panela" and int(contagem.get("panela", 0)) <= 1:
		hud.toast("Essa é a sua única panela: ela fica.")
		return
	contagem[e["t"]] = int(contagem[e["t"]]) - 1
	S["moedas"] = float(S["moedas"]) + custo(e["t"])
	e["node"].queue_free()
	ents.erase(c)


# ================================================================== simulação

func passo_sim(dt: float) -> void:
	var ve := vel_esteira() * dt
	var vm := vel_maq() * dt
	for e in ents.values():
		if e["t"] == "esteira":
			_mover_esteira(e, ve)
	for e in ents.values():
		match e["t"]:
			"colheitadeira":
				_colheitadeira(e, vm)
			"panela":
				_panela(e, vm, dt)
			"acucaradora":
				_acucaradora(e, vm)
	var f := nvb("fantasma")
	if f > 0:
		t_fantasma += dt * f
		while t_fantasma >= 1.0:
			t_fantasma -= 1.0
			apertar(false)


func _mover_esteira(e: Dictionary, dist: float) -> void:
	var its: Array = e["itens"]
	if its.is_empty():
		return
	for i in its.size():
		var lim := 1.0 if i == 0 else float(its[i - 1]["p"]) - ESP
		its[i]["p"] = minf(float(its[i]["p"]) + dist, lim)
	if float(its[0]["p"]) >= 1.0:
		var d: int = e["d"]
		if entregar(its[0]["t"], e["c"] + D.DIRS[d], d, e):
			its.pop_front()


func entregar(t: String, c: Vector2i, d: int, origem: Dictionary) -> bool:
	if celulas_pote.has(c):
		if not D.eh_bala(t) or pote_cheio():
			return false
		var dv := Vector3(D.DIRS[d].x, 0, D.DIRS[d].y)
		depositar_pote(t, cel_pos(origem["c"]) + dv * CELL * 0.5 + Vector3(0, 0.6, 0))
		st_add("pote_esteira" if origem["t"] == "esteira" else "pote_maquina")
		return true
	if not ents.has(c):
		return false
	var b: Dictionary = ents[c]
	match b["t"]:
		"esteira":
			if int(b["d"]) == (d + 2) % 4:
				return false
			var its: Array = b["itens"]
			if its.size() > 0 and float(its.back()["p"]) < ESP:
				return false
			its.append({"t": t, "p": 0.0, "r": randf() * TAU})
			return true
		"panela":
			if t in D.SABORES and _total_buf(b) < 10:
				b["buf"][t] = int(b["buf"].get(t, 0)) + 1
				if origem["t"] == "esteira":
					st_add("panela_esteira")
				return true
		"acucaradora":
			if t == "acucar" and int(b["acucar"]) < 6:
				b["acucar"] = int(b["acucar"]) + 1
				return true
			if t.begins_with("b_") and b["balas"].size() < 6:
				b["balas"].append(t)
				return true
	return false


func _total_buf(e: Dictionary) -> int:
	var n := 0
	for k in e["buf"]:
		n += int(e["buf"][k])
	return n


func _empurrar(e: Dictionary) -> void:
	var out: Array = e["out"]
	if out.size() > 0:
		var d: int = e["d"]
		if entregar(out[0], e["c"] + D.DIRS[d], d, e):
			out.pop_front()


func _colheitadeira(e: Dictionary, dt: float) -> void:
	var no: Dictionary = nos[e["c"]]
	e["ok"] = sabor_ativo(no["tipo"]) and e["out"].size() < 3
	if e["ok"]:
		e["prog"] = float(e["prog"]) + dt / T_COLHER
		if float(e["prog"]) >= 1.0:
			e["prog"] = float(e["prog"]) - 1.0
			e["out"].append(no["tipo"])
	_empurrar(e)


func _panela(e: Dictionary, dt: float, dt_real: float) -> void:
	e["mexer"] = maxf(0.0, float(e["mexer"]) - dt_real)
	if e["coz"] == "":
		var melhor := ""
		for s in D.SABORES:
			if int(e["buf"].get(s, 0)) > 0:
				melhor = s
		if melhor != "":
			e["buf"][melhor] = int(e["buf"][melhor]) - 1
			if int(e["buf"][melhor]) <= 0:
				e["buf"].erase(melhor)
			e["coz"] = melhor
			e["prog"] = 0.0
	if e["coz"] != "" and e["out"].size() < 6:
		var k := 3.0 if float(e["mexer"]) > 0.0 else 1.0
		e["prog"] = float(e["prog"]) + dt * k / T_PANELA
		if float(e["prog"]) >= 1.0:
			e["out"].append("b_" + String(e["coz"]))
			e["coz"] = ""
			e["prog"] = 0.0
			st_add("balas")
	_empurrar(e)


func _acucaradora(e: Dictionary, dt: float) -> void:
	if e["coz"] == "" and e["balas"].size() > 0 and int(e["acucar"]) > 0:
		e["coz"] = "a_" + D.sabor(e["balas"].pop_front())
		e["acucar"] = int(e["acucar"]) - 1
		e["prog"] = 0.0
	if e["coz"] != "" and e["out"].size() < 6:
		e["prog"] = float(e["prog"]) + dt / T_ACUC
		if float(e["prog"]) >= 1.0:
			e["out"].append(e["coz"])
			e["coz"] = ""
	_empurrar(e)


# ================================================================== pote gigante

func escala_pote() -> float:
	return minf(1.0 + 0.1 * int(S["selos"]), 1.35)


func pote_cheio() -> bool:
	return int(S["pote_n"]) >= pote_pos.size()


func _raio_int(y: float) -> float:
	for i in range(1, PERFIL_INT.size()):
		var a: Vector2 = PERFIL_INT[i - 1]
		var b: Vector2 = PERFIL_INT[i]
		if y <= b.y:
			return lerpf(a.x, b.x, clampf((y - a.y) / maxf(b.y - a.y, 0.001), 0.0, 1.0))
	return PERFIL_INT[-1].x


func montar_pote() -> void:
	var esc := escala_pote()
	taca.scale = Vector3.ONE * esc
	pote_pos.clear()
	pote_cam.clear()
	pote_fim_cam.clear()
	var r := RandomNumberGenerator.new()
	r.seed = 77 + int(S["selos"])
	var dy := 0.5 / esc
	var sp := 0.62 / esc
	var y := 1.2 + 0.3 / esc
	var k := 0
	while y < 5.45:
		var rd := _raio_int(y) - 0.36 / esc
		var pts := []
		var nmax := int(ceil(rd / sp)) + 1
		for j in range(-nmax, nmax + 1):
			for i in range(-nmax, nmax + 1):
				var x := (i + 0.5 * posmod(j, 2)) * sp
				var z := j * sp * 0.866
				if Vector2(x, z).length() <= rd:
					pts.append(Vector2(x + r.randf_range(-0.06, 0.06) / esc, z + r.randf_range(-0.06, 0.06) / esc))
		pts.sort_custom(func(a, b): return a.length() < b.length())
		for p in pts:
			var bas := Basis.from_euler(Vector3(r.randf() * TAU, r.randf() * TAU, r.randf() * TAU))
			pote_pos.append(Transform3D(bas, Vector3(p.x, y + r.randf_range(-0.05, 0.05) / esc, p.y)))
			pote_cam.append(k)
		if pts.size() > 0:
			pote_fim_cam.append(pote_pos.size() - 1)
			k += 1
		y += dy
	for t in pote_mm:
		pote_mm[t].queue_free()
	pote_mm.clear()
	pote_mm_n.clear()
	for s in D.SABORES:
		for pre in ["b_", "a_"]:
			var t: String = pre + s
			var info: Dictionary = Malhas.item(t)
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = info["malha"]
			mm.instance_count = pote_pos.size()
			mm.visible_instance_count = 0
			var mi := MultiMeshInstance3D.new()
			mi.multimesh = mm
			mi.material_override = info["mat"]
			taca.add_child(mi)
			pote_mm[t] = mi
			pote_mm_n[t] = 0
	S["pote_n"] = mini(int(S["pote_n"]), pote_pos.size())
	for i in int(S["pote_n"]):
		_mostrar_doce(i, S["pote_tipos"][i])


func _mostrar_doce(i: int, t: String) -> void:
	if not pote_mm.has(t) or i >= pote_pos.size():
		return
	var mi: MultiMeshInstance3D = pote_mm[t]
	var n: int = pote_mm_n[t]
	var info: Dictionary = Malhas.item(t)
	var tr: Transform3D = pote_pos[i]
	mi.multimesh.set_instance_transform(n, Transform3D(tr.basis.scaled(Vector3.ONE * float(info["esc"]) / escala_pote()), tr.origin))
	pote_mm_n[t] = n + 1
	mi.multimesh.visible_instance_count = n + 1


func depositar_pote(t: String, de: Vector3, atraso := 0.0) -> bool:
	if not D.eh_bala(t) or pote_cheio():
		return false
	var i := int(S["pote_n"])
	S["pote_n"] = i + 1
	S["pote_tipos"].append(t)
	var k: int = pote_cam[i]
	ganhar(valor(t) * mult_camada(k))
	st_add("pote")
	_voar(t, de, i, atraso)
	if i == int(pote_fim_cam[k]):
		var b := 25.0 * mult_camada(k) * maior_valor_base() * mult_global()
		ganhar(b)
		if k + 1 < pote_fim_cam.size():
			hud.toast("Camada %d completa! +%s moedas. A próxima paga 1,6× mais." % [k + 1, D.f(b)], Hud.C_MENTA)
	if pote_cheio():
		hud.toast("O pote está cheio! Abra o terminal (T) e tampe para começar um maior.", Hud.C_MENTA)
	return true


func _voar(t: String, de: Vector3, i: int, atraso: float) -> void:
	if voando.size() > 60:
		_mostrar_doce(i, t)
		return
	var info: Dictionary = Malhas.item(t)
	var mi := MeshInstance3D.new()
	mi.mesh = info["malha"]
	mi.material_override = info["mat"]
	mi.visible = false
	add_child(mi)
	voando.append({"mi": mi, "de": de, "i": i, "t": t, "k": -atraso})


func _voos(dt: float) -> void:
	for v in voando.duplicate():
		v["k"] = float(v["k"]) + dt / 0.8
		var k: float = v["k"]
		var mi: MeshInstance3D = v["mi"]
		if k < 0.0:
			continue
		if int(v["i"]) >= pote_pos.size():
			mi.queue_free()
			voando.erase(v)
			continue
		if k >= 1.0:
			_mostrar_doce(int(v["i"]), v["t"])
			mi.queue_free()
			voando.erase(v)
			continue
		var tr: Transform3D = pote_pos[int(v["i"])]
		var para := taca.to_global(tr.origin)
		var e := k * k * (3.0 - 2.0 * k)
		var de: Vector3 = v["de"]
		var p := de.lerp(para, e)
		p.y += sin(k * PI) * 4.0
		mi.visible = true
		var info: Dictionary = Malhas.item(v["t"])
		mi.transform = Transform3D(Basis.from_euler(Vector3(k * 7.0, k * 5.0, 0)).scaled(Vector3.ONE * float(info["esc"])), p)


func tampar() -> void:
	if not pote_cheio():
		return
	S["camada_base"] = int(S["camada_base"]) + pote_fim_cam.size()
	S["selos"] = int(S["selos"]) + 1
	S["pote_n"] = 0
	S["pote_tipos"] = []
	for v in voando:
		v["mi"].queue_free()
	voando.clear()
	tampa_anim = 1.0
	montar_pote()
	hud.toast("Pote tampado e enviado! Agora tudo vale 2× mais e o novo pote é maior.", Hud.C_MENTA)


func texto_pote_curto() -> String:
	if pote_cheio():
		return "Pote %d cheio: tampe no terminal" % (int(S["selos"]) + 1)
	var i := int(S["pote_n"])
	var k: int = pote_cam[i] if i < pote_cam.size() else 0
	return "Pote %d · camada %d de %d · paga %s×" % [int(S["selos"]) + 1, k + 1, pote_fim_cam.size(), D.f(mult_camada(k))]


func _camada_info() -> Array:
	var i := mini(int(S["pote_n"]), pote_pos.size() - 1)
	var k: int = pote_cam[i]
	var ini := 0 if k == 0 else int(pote_fim_cam[k - 1]) + 1
	return [k, int(S["pote_n"]) - ini, int(pote_fim_cam[k]) - ini + 1]


# ================================================================== o botão

func apertar(manual: bool) -> void:
	var n := int(S["apertos"]) + 1
	S["apertos"] = n
	ganhar((1.0 + taxa * 0.25) * pow(3.0, nvb("maior")))
	if manual:
		botao_anim = 1.0
	var x := n
	while x >= 10 and x % 10 == 0:
		x /= 10
	if n >= 10 and x == 1:
		hud.toast("%s apertos! Tudo vale %s× mais, para sempre." % [D.f(n), "1,5" if nvb("dourado") > 0 else "1,25"], Hud.C_ROSA)


# ================================================================== compras

func _marco(id: String) -> Dictionary:
	for m in D.MARCOS:
		if m["id"] == id:
			return m
	return {}


func _de_lista(lista: Array, id: String) -> Dictionary:
	for m in lista:
		if m["id"] == id:
			return m
	return {}


func info_compra(kind: String, id: String) -> Dictionary:
	var moedas := float(S["moedas"])
	match kind:
		"marco":
			var m := _marco(id)
			var feito := tem(id)
			return {"titulo": m["nome"], "desc": m["desc"], "botao": "feito" if feito else D.f(m["custo"]), "pode": not feito and moedas >= float(m["custo"]), "feito": feito}
		"melh":
			var m := _de_lista(D.MELH, id)
			var c := float(m["custo"]) * pow(float(m["cresc"]), nv(id))
			return {"titulo": "%s · nível %d" % [m["nome"], nv(id)], "desc": m["desc"], "botao": D.f(c), "pode": moedas >= c}
		"bot":
			var m := _de_lista(D.BOT, id)
			var n := nvb(id)
			if float(m["cresc"]) == 0.0:
				return {"titulo": m["nome"], "desc": m["desc"], "botao": "feito" if n > 0 else D.f(m["custo"]), "pode": n == 0 and moedas >= float(m["custo"]), "feito": n > 0}
			var c := float(m["custo"]) * pow(float(m["cresc"]), n)
			return {"titulo": "%s · nível %d" % [m["nome"], n], "desc": m["desc"], "botao": D.f(c), "pode": moedas >= c}
	return {"titulo": "", "desc": "", "botao": "", "pode": false}


func comprar(kind: String, id: String) -> void:
	if kind == "tampar":
		tampar()
		hud.atualizar_terminal()
		return
	var inf := info_compra(kind, id)
	if not inf["pode"]:
		return
	match kind:
		"marco":
			S["moedas"] = float(S["moedas"]) - float(_marco(id)["custo"])
			S["marcos"][id] = true
			_ao_marco(id)
		"melh":
			var m := _de_lista(D.MELH, id)
			S["moedas"] = float(S["moedas"]) - float(m["custo"]) * pow(float(m["cresc"]), nv(id))
			S["melh"][id] = nv(id) + 1
		"bot":
			var m := _de_lista(D.BOT, id)
			var n := nvb(id)
			S["moedas"] = float(S["moedas"]) - float(m["custo"]) * (pow(float(m["cresc"]), n) if float(m["cresc"]) > 0.0 else 1.0)
			S["bot"][id] = n + 1
	hud.atualizar_terminal()


func _ao_marco(id: String) -> void:
	atualizar_nos()
	match id:
		"automacao":
			hud.toast("Colheitadeira e esteira liberadas! Aperte B para construir.", Hud.C_MENTA)
		"acucar":
			hud.toast("Canavial e açucaradora liberados!", Hud.C_MENTA)
		_:
			if id in D.SABORES:
				hud.toast("Novo sabor: %s! As árvores começaram a dar fruta." % D.NOME[id], Hud.C_MENTA)
			else:
				hud.toast(_marco(id)["nome"] + " liberado!", Hud.C_MENTA)


func info_stats() -> Array:
	return [
		[D.f(mult_global()) + "×", "valor dos doces"],
		[D.f(vel_maq() * 100.0) + "%", "velocidade das máquinas"],
		[D.f(int(S["apertos"])), "apertos no botão"],
		[str(int(S["selos"])), "potes tampados"],
	]


# ================================================================== interação

func _raio(dist: float, mask: int) -> Dictionary:
	var cam: Camera3D = jogador.cam
	var o := cam.global_position
	var f := -cam.global_transform.basis.z
	var q := PhysicsRayQueryParameters3D.create(o, o + f * dist, mask)
	q.exclude = [jogador.get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(q)


func _calc_alvo() -> Dictionary:
	var r := _raio(5.5, 1 | 2)
	if r.is_empty():
		return {}
	var col = r["collider"]
	if col == null or not col.has_meta("alvo"):
		return {}
	var a: Dictionary = col.get_meta("alvo").duplicate()
	if a.has("c"):
		a["ent"] = ents.get(a["c"])
		a["no"] = nos.get(a["c"])
	return a


func _balas_na_mochila() -> int:
	var n := 0
	for t in S["mochila"]:
		if D.eh_bala(t):
			n += int(S["mochila"][t])
	return n


func _frutas_na_mochila() -> int:
	var n := 0
	for t in S["mochila"]:
		if t in D.SABORES:
			n += int(S["mochila"][t])
	return n


func _texto_alvo(a: Dictionary) -> String:
	if a.is_empty():
		return ""
	match a["k"]:
		"pote":
			if pote_cheio():
				return "Pote cheio · tampe no terminal (T)"
			var nb := _balas_na_mochila()
			if nb > 0:
				return "[E] Despejar %d balas no pote" % nb
			return "Pote gigante · traga balas para cá"
		"botao":
			return "[E] Apertar o botão"
		"terminal":
			return "[E] Abrir o terminal"
	var e = a.get("ent")
	var no = a.get("no")
	if e != null:
		match e["t"]:
			"panela":
				if _frutas_na_mochila() > 0:
					return "[E] Colocar frutas na panela"
				if e["out"].size() > 0:
					return "[E] Pegar %d balas" % e["out"].size()
				if e["coz"] != "":
					return "Cozinhando bala de %s · [Segure E] mexer (3× mais rápido)" % D.NOME[e["coz"]]
				return "Panela vazia · traga frutas"
			"acucaradora":
				if _balas_na_mochila() > 0 or S["mochila"].has("acucar"):
					return "[E] Colocar balas e açúcar"
				if e["out"].size() > 0:
					return "[E] Pegar %d balas açucaradas" % e["out"].size()
				return "Açucaradora · precisa de bala + açúcar"
			"colheitadeira":
				if e["out"].size() > 0:
					return "[E] Pegar %d %s" % [e["out"].size(), D.nome_item(e["out"][0], e["out"].size())]
			"esteira":
				if e["itens"].size() > 0:
					return "[E] Pegar itens da esteira"
				return ""
	if no != null:
		if sabor_ativo(no["tipo"]):
			return "[Segure E] Colher %s" % D.NOME[no["tipo"]]
		if no["tipo"] == "acucar":
			return "Canavial · precisa do marco Açúcar cristal"
		return "%s · compre o sabor no terminal (T)" % D.ARVORE[no["tipo"]]
	return ""


func _pegar_lista(tipos: Array) -> int:
	var n := 0
	for t in tipos:
		if mochila_total() >= cap_mochila():
			_aviso("Mochila cheia!")
			break
		_add_mochila(t)
		n += 1
	return n


func _aviso(txt: String) -> void:
	if agora - t_aviso > 2.0:
		t_aviso = agora
		hud.toast(txt, Hud.C_ROSA)


func _usar(a: Dictionary) -> void:
	match a.get("k", ""):
		"pote":
			_despejar_mochila()
			return
		"botao":
			apertar(true)
			return
		"terminal":
			abrir_terminal()
			return
	var e = a.get("ent")
	if e == null:
		return
	match e["t"]:
		"panela":
			var pos := 0
			for s in D.SABORES:
				var q := int(S["mochila"].get(s, 0))
				while q > 0 and _total_buf(e) < 10:
					q -= 1
					e["buf"][s] = int(e["buf"].get(s, 0)) + 1
					pos += 1
				_set_mochila(s, q)
			if pos > 0:
				st_add("panela_mao")
				hud.toast("%d frutas na panela" % pos)
				return
			var out: Array = e["out"]
			var n := _pegar_lista(out)
			out = out.slice(n)
			e["out"] = out
			if n > 0:
				st_add("pegou_bala", n)
			elif e["coz"] == "":
				_aviso("A panela precisa de frutas. Colha numa árvore (segure E).")
		"acucaradora":
			var pos := 0
			for t in S["mochila"].keys():
				var q := int(S["mochila"][t])
				if t == "acucar":
					while q > 0 and int(e["acucar"]) < 6:
						q -= 1
						e["acucar"] = int(e["acucar"]) + 1
						pos += 1
				elif t.begins_with("b_"):
					while q > 0 and e["balas"].size() < 6:
						q -= 1
						e["balas"].append(t)
						pos += 1
				_set_mochila(t, q)
			if pos == 0:
				var out: Array = e["out"]
				var n := _pegar_lista(out)
				e["out"] = out.slice(n)
		"colheitadeira":
			var out: Array = e["out"]
			var n := _pegar_lista(out)
			e["out"] = out.slice(n)
		"esteira":
			var its: Array = e["itens"]
			var tipos := []
			for it in its:
				tipos.append(it["t"])
			var n := _pegar_lista(tipos)
			e["itens"] = its.slice(n)


func _despejar_mochila() -> void:
	var cam: Camera3D = jogador.cam
	var de := cam.global_position - cam.global_transform.basis.z * 0.8 - Vector3(0, 0.4, 0)
	var n := 0
	for t in S["mochila"].keys():
		if D.eh_bala(t):
			var q := int(S["mochila"][t])
			while q > 0 and depositar_pote(t, de, n * 0.06):
				q -= 1
				n += 1
			_set_mochila(t, q)
	if n == 0:
		if pote_cheio():
			_aviso("O pote está cheio! Tampe no terminal (T).")
		elif _frutas_na_mochila() > 0:
			_aviso("O pote só aceita balas. Cozinhe as frutas na panela primeiro.")
		else:
			_aviso("Traga balas para o pote.")


func _segurar(a: Dictionary, dt: float) -> void:
	if a.is_empty():
		t_colher = 0.0
		return
	var e = a.get("ent")
	var no = a.get("no")
	if e != null and e["t"] == "panela" and e["coz"] != "":
		e["mexer"] = 0.2
	if no != null and (e == null or e["t"] == "colheitadeira") and sabor_ativo(no["tipo"]):
		t_colher += dt * (1.0 + 0.4 * nv("maos"))
		while t_colher >= 0.4:
			t_colher -= 0.4
			if mochila_total() >= cap_mochila():
				_aviso("Mochila cheia! Leve as frutas para a panela.")
				t_colher = 0.0
				return
			_add_mochila(no["tipo"])
			st_add("colhidas")
	else:
		t_colher = 0.0


# ================================================================== modo construção

func info_slots() -> Array:
	var l := []
	for t in D.ORDEM_MAQ:
		var m: Dictionary = D.MAQ[t]
		var ok: bool = m["marco"] == "" or tem(m["marco"])
		l.append({"nome": m["nome"], "custo": (D.f(custo(t)) + " moedas") if ok else "bloqueado", "ok": ok})
	return l


func alternar_construcao() -> void:
	construindo = not construindo
	arrastando = false
	for e in ents.values():
		if e["seta"] != null:
			e["seta"].visible = construindo
	if not construindo:
		_esconder_holos()


func _esconder_holos() -> void:
	for h in holos.values():
		h.visible = false
	for h in holos_esteira:
		h.visible = false


func _pintar_holo(n: Node, m: Material) -> void:
	for c in n.get_children():
		if c is MeshInstance3D:
			c.material_override = m
			c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if c.name == "Seta":
				c.visible = true
		elif c is Label3D or c is GPUParticles3D:
			c.visible = false
		if c is Node3D:
			_pintar_holo(c, m)


func _holo(t: String, i := -1) -> Node3D:
	if t == "esteira" and i >= 0:
		while holos_esteira.size() <= i:
			var h: Node3D = Modelos.esteira()
			add_child(h)
			holos_esteira.append(h)
		return holos_esteira[i]
	if not holos.has(t):
		var h: Node3D = Modelos.maquina(t)
		add_child(h)
		holos[t] = h
	return holos[t]


func _mostrar_holo(h: Node3D, c: Vector2i, d: int, ok: bool) -> void:
	h.visible = true
	h.position = cel_pos(c) + Vector3(0, 0.02, 0)
	h.rotation.y = -d * PI / 2.0
	var m := Malhas.M("holo_ok" if ok else "holo_nao")
	if h.get_meta("cor", null) != m:
		h.set_meta("cor", m)
		_pintar_holo(h, m)


func _alvo_construcao():
	var r := _raio(16.0, 1 | 2)
	if not r.is_empty():
		var col = r["collider"]
		if col != null and col.has_meta("alvo"):
			var m: Dictionary = col.get_meta("alvo")
			if m.has("c"):
				return m["c"]
		return cel_de(r["position"])
	return null


func _linha_esteira(a: Vector2i, b: Vector2i) -> Array:
	var dl := b - a
	var res := []
	if dl == Vector2i.ZERO:
		return [[a, rot_constr]]
	if absi(dl.x) >= absi(dl.y):
		var s := signi(dl.x)
		var d := 1 if s > 0 else 3
		for i in mini(absi(dl.x), 40) + 1:
			res.append([a + Vector2i(i * s, 0), d])
	else:
		var s := signi(dl.y)
		var d := 2 if s > 0 else 0
		for i in mini(absi(dl.y), 40) + 1:
			res.append([a + Vector2i(0, i * s), d])
	return res


func _atualizar_construcao() -> void:
	_esconder_holos()
	var t: String = D.ORDEM_MAQ[sel_maq]
	var c = _alvo_construcao()
	if c == null:
		msg_constr = "Olhe para o chão para escolher o lugar"
		return
	if arrastando and t == "esteira":
		var linha := _linha_esteira(arr_ini, c)
		var gasto := 0.0
		var nok := 0
		for i in linha.size():
			var cc: Vector2i = linha[i][0]
			var ok := pode_construir("esteira", cc) == "" and float(S["moedas"]) - gasto >= 1.0
			if ok:
				gasto += 1.0
				nok += 1
			_mostrar_holo(_holo("esteira", i), cc, linha[i][1], ok)
		msg_constr = "Solte para colocar %d esteiras (%s moedas)" % [nok, D.f(gasto)]
		return
	var msg := pode_construir(t, c)
	_mostrar_holo(_holo(t), c, rot_constr, msg == "")
	if msg == "":
		msg_constr = "%s · clique para colocar (%s moedas) · R gira" % [D.MAQ[t]["nome"], D.f(custo(t))]
	else:
		msg_constr = msg


func _clique_construir() -> void:
	var t: String = D.ORDEM_MAQ[sel_maq]
	var c = _alvo_construcao()
	if c == null:
		return
	if t == "esteira":
		arrastando = true
		arr_ini = c
		return
	var msg := pode_construir(t, c)
	if msg == "":
		construir(t, c, rot_constr)
	else:
		_aviso(msg)


func _soltar_construir() -> void:
	if not arrastando:
		return
	arrastando = false
	var c = _alvo_construcao()
	if c == null:
		c = arr_ini
	for it in _linha_esteira(arr_ini, c):
		if pode_construir("esteira", it[0]) == "":
			construir("esteira", it[0], it[1])


func _remover_alvo() -> void:
	var c = _alvo_construcao()
	if c != null and ents.has(c):
		desmontar(c)


# ================================================================== tutorial

func _tut_feito(i: int) -> bool:
	match i:
		0:
			return st("colhidas") >= 5
		1:
			return st("panela_mao") >= 1 or st("panela_esteira") >= 1
		2:
			return st("pegou_bala") >= 1 or st("pote") >= 1
		3:
			return st("pote") >= 1
		4:
			return float(S["moedas"]) >= 25.0 or tem("automacao")
		5:
			return tem("automacao")
		6:
			return int(contagem.get("colheitadeira", 0)) >= 1
		7:
			return st("panela_esteira") >= 1
		8:
			return st("pote_esteira") >= 1
		9:
			return int(S["camada_base"]) > 0 or int(S["pote_n"]) > int(pote_fim_cam[0])
		10:
			return tem("lima")
		11:
			return int(S["apertos"]) >= 10
		12:
			return int(S["selos"]) >= 1
	return false


func _tutorial() -> void:
	var i := int(S["tut"])
	while i < D.PASSOS.size() and _tut_feito(i):
		i += 1
		S["tut"] = i
		hud.toast("Objetivo concluído!", Hud.C_MENTA)
	var sub := ""
	match i:
		0:
			sub = "%d de 5 limões" % mini(int(st("colhidas")), 5)
		4:
			sub = "%s de 25 moedas" % D.f(minf(float(S["moedas"]), 25.0))
		9:
			var ci := _camada_info()
			sub = "%d de %d balas na camada" % [ci[1], ci[2]]
		11:
			sub = "%d de 10 apertos" % mini(int(S["apertos"]), 10)
	if i < D.PASSOS.size():
		hud.objetivo(D.PASSOS[i]["txt"], sub)
	else:
		hud.objetivo("Libere sabores, açucare as balas e encha potes cada vez maiores.", texto_pote_curto())


func _pos_alvo_tut():
	var i := int(S["tut"])
	if i >= D.PASSOS.size():
		return null
	var p: Vector3 = jogador.position
	match D.PASSOS[i]["alvo"]:
		"limao":
			var melhor = null
			for c in nos:
				if nos[c]["tipo"] == "limao":
					var q := cel_pos(c)
					if melhor == null or q.distance_to(p) < melhor.distance_to(p):
						melhor = q
			return melhor + Vector3(0, 4.6, 0)
		"panela":
			var melhor = null
			for e in ents.values():
				if e["t"] == "panela":
					var q := cel_pos(e["c"])
					if melhor == null or q.distance_to(p) < melhor.distance_to(p):
						melhor = q
			return null if melhor == null else melhor + Vector3(0, 3.1, 0)
		"pote":
			return cel_pos(POTE_C) + Vector3(0, 9.5, 0)
		"terminal":
			var a := cel_pos(TERMINAIS[0])
			var b := cel_pos(TERMINAIS[1])
			return (a if a.distance_to(p) < b.distance_to(p) else b) + Vector3(0, 3.2, 0)
		"botao":
			return cel_pos(BOTAO_C) + Vector3(0, 2.6, 0)
	return null


# ================================================================== quadro a quadro

func _process(dt: float) -> void:
	dt = minf(dt, 0.1)
	agora += dt
	if not jogando and not modo_teste:
		var a := agora * 0.05
		cam_menu.position = Vector3(sin(a) * 36.0, 15.0, cos(a) * 36.0 - 6.0)
		cam_menu.look_at(Vector3(0, 3, -8))
	if jogando and not pausado:
		passo_sim(dt)
		if not terminal_aberto:
			alvo = _calc_alvo()
			var seg := Input.is_physical_key_pressed(KEY_E) or (Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not construindo and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED)
			if seg and not e_antes:
				_usar(alvo)
			if seg:
				_segurar(alvo, dt)
			else:
				t_colher = 0.0
			e_antes = seg
			hud.prompt("" if construindo else _texto_alvo(alvo))
			if construindo:
				_atualizar_construcao()
		else:
			hud.prompt("")
		t_tut -= dt
		if t_tut <= 0.0:
			t_tut = 0.2
			_tutorial()
		t_save += dt
		if t_save > 15.0:
			t_save = 0.0
			salvar()
	_visuais(dt)
	if hud != null:
		hud.construcao(construindo and jogando, sel_maq, msg_constr, info_slots())
		hud.atualizar(dt)


func _visuais(dt: float) -> void:
	_atualizar_itens()
	_voos(dt)
	var mat_e: StandardMaterial3D = Malhas.M("esteira")
	mat_e.uv1_offset.y = fposmod(mat_e.uv1_offset.y + dt * 2.0 * vel_esteira(), 1.0)
	for e in ents.values():
		match e["t"]:
			"panela":
				var coz: bool = e["coz"] != ""
				if coz:
					e["colher"].rotation.y += dt * (9.0 if float(e["mexer"]) > 0.0 else 2.0)
					e["calda"].albedo_color = D.COR_BALA[e["coz"]]
				if e["vapor"].emitting != coz:
					e["vapor"].emitting = coz
			"colheitadeira":
				if e["ok"]:
					e["braco"].rotation.y += dt * 2.2
				var cor := Color(0.4, 1.0, 0.6) if e["ok"] else Color(1.0, 0.45, 0.4)
				e["luz"].albedo_color = cor
				e["luz"].emission = cor
			"acucaradora":
				if e["coz"] != "":
					e["tambor"].rotation.x += dt * 4.0
	botao_anim = maxf(0.0, botao_anim - dt * 5.0)
	botao_node.get_node("Tampa").position.y = 1.14 - 0.12 * botao_anim
	tampa_anim = maxf(0.0, tampa_anim - dt * 0.6)
	var desce := sin(tampa_anim * PI)
	tampa.position = Vector3(0, lerpf(7.3 + 0.25 * sin(agora * 1.2), 5.8, desce), 0)
	tampa.rotation = Vector3(0.05 * sin(agora * 0.7) * (1.0 - desce), agora * 0.1, 0)
	t_status -= dt
	if t_status <= 0.0:
		t_status = 0.25
		_status()
		if jogando:
			_marcador()
	t_taxa -= dt
	if t_taxa <= 0.0:
		t_taxa = 0.5
		var soma := 0.0
		while ganhos.size() > 0 and float(ganhos[0][0]) < agora - 5.0:
			ganhos.pop_front()
		for g in ganhos:
			soma += float(g[1])
		taxa = soma / 5.0
	if marcador.visible:
		marcador.get_child(0).position.y = 0.3 + 0.25 * sin(agora * 4.0)


func _marcador() -> void:
	var p = _pos_alvo_tut()
	if p == null or terminal_aberto:
		marcador.visible = false
		return
	var dist := Vector2(p.x - jogador.position.x, p.z - jogador.position.z).length()
	marcador.visible = dist > 3.0
	marcador.position = p
	marcador.get_node("Dist").text = "%d m" % int(dist)


func _status() -> void:
	if S["pote_n"] != null and pote_pos.size() > 0:
		if pote_cheio():
			info_pote.text = "Cheio! Tampe no terminal"
		else:
			var ci := _camada_info()
			info_pote.text = "Camada %d de %d  ·  %d/%d  ·  paga %s×" % [ci[0] + 1, pote_fim_cam.size(), ci[1], ci[2], D.f(mult_camada(ci[0]))]
	for e in ents.values():
		var l: Label3D = e["rot"]
		if l == null:
			continue
		var txt := ""
		match e["t"]:
			"panela":
				if e["coz"] != "":
					txt = "Panela\ncozinhando %s %d%%" % [D.NOME[e["coz"]], int(float(e["prog"]) * 100.0)]
				elif e["out"].size() >= 6:
					txt = "Panela\ncheia: ligue uma esteira na frente"
				else:
					txt = "Panela\nesperando fruta"
			"colheitadeira":
				var no: Dictionary = nos[e["c"]]
				if not sabor_ativo(no["tipo"]):
					txt = "Colheitadeira\nárvore sem fruta"
				elif e["out"].size() >= 3:
					txt = "Colheitadeira\nsaída bloqueada"
				else:
					txt = "Colheitadeira\ncolhendo %s" % D.NOME[no["tipo"]]
			"acucaradora":
				if e["coz"] != "":
					txt = "Açucaradora\nacucarando %d%%" % int(float(e["prog"]) * 100.0)
				elif e["balas"].size() == 0:
					txt = "Açucaradora\nfalta bala"
				elif int(e["acucar"]) == 0:
					txt = "Açucaradora\nfalta açúcar"
				else:
					txt = "Açucaradora"
		l.text = txt


func _atualizar_itens() -> void:
	var cont := {}
	for t in multi_itens:
		cont[t] = 0
	for e in ents.values():
		var d: int = e["d"]
		var dv := Vector3(D.DIRS[d].x, 0, D.DIRS[d].y)
		var base := cel_pos(e["c"])
		if e["t"] == "esteira":
			for it in e["itens"]:
				_por_item(it["t"], base + dv * (float(it["p"]) - 0.5) * CELL + Vector3(0, 0.41, 0), float(it["r"]), cont)
		elif e["out"].size() > 0:
			_por_item(e["out"][0], base + dv * 0.98 + Vector3(0, 0.2, 0), 0.0, cont)
	for t in multi_itens:
		multi_itens[t].multimesh.visible_instance_count = cont[t]


func _por_item(t: String, pos: Vector3, r: float, cont: Dictionary) -> void:
	var mi: MultiMeshInstance3D = multi_itens[t]
	var i: int = cont[t]
	if i >= mi.multimesh.instance_count:
		return
	var info: Dictionary = Malhas.item(t)
	var b: Basis = Basis(Vector3.UP, r) * info["base"]
	mi.multimesh.set_instance_transform(i, Transform3D(b, pos + Vector3(0, float(info["alt"]), 0)))
	cont[t] = i + 1


# ================================================================== entrada e menus

func _input(ev: InputEvent) -> void:
	if modo_teste:
		return
	if ev is InputEventKey and ev.pressed and not ev.echo:
		if ev.physical_keycode == KEY_F11:
			alternar_tela_cheia()
			return
		if ev.physical_keycode == KEY_ESCAPE:
			if terminal_aberto:
				fechar_terminal()
			elif construindo:
				alternar_construcao()
			elif jogando and not pausado:
				pausar(true)
			elif pausado:
				pausar(false)
			return
	if not jogando or pausado:
		return
	if ev is InputEventKey and ev.pressed and not ev.echo:
		match ev.physical_keycode:
			KEY_T:
				if terminal_aberto:
					fechar_terminal()
				else:
					abrir_terminal()
			KEY_B:
				if not terminal_aberto:
					alternar_construcao()
			KEY_R:
				rot_constr = (rot_constr + 1) % 4
			KEY_X:
				if construindo:
					_remover_alvo()
			KEY_1, KEY_2, KEY_3, KEY_4:
				if not construindo and not terminal_aberto:
					alternar_construcao()
				sel_maq = int(ev.physical_keycode) - int(KEY_1)
	if terminal_aberto:
		return
	if ev is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		jogador.olhar(ev.relative)
	if ev is InputEventMouseButton and ev.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		return
	if ev is InputEventMouseButton and construindo:
		if ev.button_index == MOUSE_BUTTON_LEFT:
			if ev.pressed:
				_clique_construir()
			else:
				_soltar_construir()
		elif ev.button_index == MOUSE_BUTTON_RIGHT and ev.pressed:
			_remover_alvo()
		elif ev.button_index == MOUSE_BUTTON_WHEEL_DOWN and ev.pressed:
			sel_maq = (sel_maq + 1) % D.ORDEM_MAQ.size()
		elif ev.button_index == MOUSE_BUTTON_WHEEL_UP and ev.pressed:
			sel_maq = (sel_maq + D.ORDEM_MAQ.size() - 1) % D.ORDEM_MAQ.size()


func jogar(novo: bool) -> void:
	if novo:
		S = novo_estado()
		if FileAccess.file_exists(SAVE):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
		reconstruir()
	jogando = true
	hud.esconder_menu()
	jogador.cam.current = true
	jogador.ativo = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_tutorial()


func pausar(on: bool) -> void:
	pausado = on
	hud.mostrar_pausa(on)
	jogador.ativo = not on
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_CAPTURED
	if on:
		salvar()


func abrir_terminal() -> void:
	if construindo:
		alternar_construcao()
	terminal_aberto = true
	jogador.ativo = false
	hud.abrir_terminal()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func fechar_terminal() -> void:
	terminal_aberto = false
	jogador.ativo = true
	hud.fechar_terminal()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func alternar_tela_cheia() -> void:
	var m := DisplayServer.window_get_mode()
	if m == DisplayServer.WINDOW_MODE_FULLSCREEN or m == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_size(Vector2i(1600, 900))
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


func sair() -> void:
	if jogando:
		salvar()
	get_tree().quit()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and jogando:
		salvar()
