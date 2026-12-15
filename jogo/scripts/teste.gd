extends Node
## Teste automático (roda no GitHub Actions): simula a fábrica e tira fotos do jogo.

const D = preload("res://scripts/dados.gd")
const Malhas = preload("res://scripts/malhas.gd")

var saida := "/tmp/saida"
var jogo
var falhas := 0


func _ok(cond: bool, txt: String) -> void:
	print(("OK    " if cond else "FALHOU ") + txt)
	if not cond:
		falhas += 1


func _quadros(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _foto(nome: String) -> void:
	var t0 := Time.get_ticks_msec()
	await _quadros(3)
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(saida.path_join(nome + ".png"))
	print("FOTO %s (%d ms)" % [nome, Time.get_ticks_msec() - t0])


## Põe o jogador em pos olhando para o ponto alvo.
func _mirar(pos: Vector3, alvo: Vector3) -> void:
	var j = jogo.jogador
	j.position = pos
	var olho := pos + Vector3(0, 1.62, 0)
	var d := alvo - olho
	j.yaw = atan2(-d.x, -d.z)
	j.pitch = atan2(d.y, Vector2(d.x, d.z).length())
	j.aplicar_rot()
	j.cam.current = true


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--saida="):
			saida = a.substr(8)
	DirAccess.make_dir_recursive_absolute(saida)
	print("TESTE: placa de vídeo: ", RenderingServer.get_video_adapter_name(), " / ", RenderingServer.get_video_adapter_vendor())
	var t0 := Time.get_ticks_msec()
	jogo = load("res://main.tscn").instantiate()
	jogo.modo_teste = true
	add_child(jogo)
	print("TESTE: mundo montado em %d ms" % (Time.get_ticks_msec() - t0))
	await get_tree().create_timer(2.5).timeout

	jogo.cam_menu.position = Vector3(26, 15, 22)
	jogo.cam_menu.look_at(Vector3(0, 3, -8))
	jogo.hud.mostrar_menu(false)
	await _foto("00_menu")
	jogo.hud.esconder_menu()

	_mirar(Vector3(0, 0, 18), Vector3(0, 2.5, -6))
	jogo.jogando = true
	jogo._tutorial()
	await _foto("01_inicio")
	_mirar(Vector3(5, 0, 10), Vector3(8, 1.6, 4))
	await _quadros(3)
	await _foto("01b_limoeiro")

	# ---- ciclo manual: limões -> panela -> balas -> pote
	var c0 := Vector2i(0, 0)
	var p: Dictionary = jogo.ents[c0]
	jogo.S["mochila"] = {"limao": 5}
	jogo._usar({"k": "ent", "c": c0, "ent": p})
	_ok(jogo.mochila_total() == 0, "limões foram para a panela")
	for i in 400:
		jogo.passo_sim(0.05)
	_ok(p["out"].size() >= 4, "a panela cozinhou %d balas" % p["out"].size())
	jogo._usar({"k": "ent", "c": c0, "ent": p})
	_ok(int(jogo.S["mochila"].get("b_limao", 0)) >= 4, "peguei as balas da panela")
	_mirar(Vector3(0, 0, -6), Vector3(0, 4, -20))
	jogo._despejar_mochila()
	_ok(int(jogo.S["pote_n"]) >= 4, "balas no pote: %d" % int(jogo.S["pote_n"]))
	_ok(float(jogo.S["moedas"]) > 0.0, "moedas: %s" % D.f(jogo.S["moedas"]))
	for i in 40:
		jogo._voos(0.05)

	# ---- automação
	jogo.S["moedas"] = 1.0e12
	for m in D.MARCOS:
		jogo.S["marcos"][m["id"]] = true
	jogo.atualizar_nos()
	var linhas := [
		["colheitadeira", 4, 2, 3], ["esteira", 3, 2, 3], ["esteira", 2, 2, 3], ["esteira", 1, 2, 0], ["esteira", 1, 1, 0], ["esteira", 1, 0, 3],
		["colheitadeira", -4, 2, 1], ["esteira", -3, 2, 1], ["esteira", -2, 2, 1], ["esteira", -1, 2, 0], ["esteira", -1, 1, 0], ["esteira", -1, 0, 1],
		["colheitadeira", 9, -3, 3], ["panela", 2, -3, 3], ["esteira", 1, -3, 3],
		["acucaradora", 3, -11, 3],
	]
	for x in range(3, 9):
		linhas.append(["esteira", x, -3, 3])
	for z in range(-1, -8, -1):
		linhas.append(["esteira", 0, z, 0])
	for l in linhas:
		var msg: String = jogo.pode_construir(l[0], Vector2i(l[1], l[2]))
		if msg != "":
			_ok(false, "construir %s em %d,%d: %s" % [l[0], l[1], l[2], msg])
		jogo.construir(l[0], Vector2i(l[1], l[2]), l[3])
	_ok(jogo.ents.size() == linhas.size() + 1, "máquinas construídas: %d" % jogo.ents.size())
	var antes := int(jogo.S["pote_n"])
	var ac: Dictionary = jogo.ents[Vector2i(3, -11)]
	for i in 1800:
		if i % 40 == 0:
			while ac["balas"].size() < 6:
				ac["balas"].append("b_framboesa")
			ac["acucar"] = 6
		jogo.passo_sim(0.05)
	var depois := int(jogo.S["pote_n"])
	_ok(depois - antes > 30, "em 90 s a fábrica pôs %d balas no pote" % (depois - antes))
	var tipos := {}
	for t in jogo.S["pote_tipos"]:
		tipos[t] = int(tipos.get(t, 0)) + 1
	print("TESTE: tipos no pote ", tipos)
	_ok(tipos.has("b_lima"), "chegaram balas de lima (fusão lateral de esteiras)")
	_ok(tipos.has("a_framboesa"), "chegaram balas açucaradas da açucaradora")
	var nesteira := 0
	for e in jogo.ents.values():
		if e["t"] == "esteira":
			nesteira += e["itens"].size()
	print("TESTE: itens nas esteiras agora: ", nesteira)
	print("TESTE: moedas ", D.f(jogo.S["moedas"]), " · camada base ", jogo.S["camada_base"], " · capacidade do pote ", jogo.pote_pos.size(), " em ", jogo.pote_fim_cam.size(), " camadas")
	for i in 60:
		jogo._voos(0.05)

	jogo.jogando = true
	_mirar(Vector3(8, 0, 9), Vector3(0, 0.5, -3))
	await _foto("02_fabrica")

	var r := RandomNumberGenerator.new()
	r.seed = 3
	var sab := ["b_limao", "b_lima", "b_laranja", "b_framboesa", "b_amora", "a_limao", "a_laranja", "a_framboesa", "a_amora", "a_lima"]
	for i in 260:
		jogo.depositar_pote(sab[r.randi() % sab.size()], Vector3(0, 2, -6))
	for i in 40:
		jogo._voos(0.05)
	_mirar(Vector3(0, 0, -2.5), Vector3(0, 4.0, -20))
	await _foto("03_pote")
	jogo.cam_menu.current = true
	jogo.cam_menu.position = Vector3(0, 15, -6)
	jogo.cam_menu.look_at(Vector3(0, 3, -20))
	await _foto("03b_pote_cima")

	var vit := Node3D.new()
	jogo.add_child(vit)
	var linhas_doces := [["b_limao", "b_lima", "b_laranja", "b_framboesa", "b_amora"], ["a_limao", "a_lima", "a_laranja", "a_framboesa", "a_amora"], ["limao", "lima", "laranja", "framboesa", "amora", "acucar"]]
	for li in linhas_doces.size():
		var fila: Array = linhas_doces[li]
		for k in fila.size():
			var info: Dictionary = Malhas.item(fila[k])
			var mi := MeshInstance3D.new()
			mi.mesh = info["malha"]
			mi.material_override = info["mat"]
			var b: Basis = info["base"]
			if D.eh_bala(fila[k]):
				b = Basis(Vector3.RIGHT, 0.5) * Basis.from_scale(Vector3.ONE * float(info["esc"]))
			mi.transform = Transform3D(b, Vector3((k - (fila.size() - 1) / 2.0) * 0.78, 1.55 - li * 0.55, 10.0))
			vit.add_child(mi)
	_mirar(Vector3(0, 0, 12.3), Vector3(0, 1.0, 10.0))
	await _foto("04_doces")
	vit.queue_free()

	_mirar(Vector3(14, 0, 2), Vector3(19, 2.5, 12))
	await _foto("05_pomar")
	_mirar(Vector3(-24, 0, -4), Vector3(-32, 1.0, -14))
	await _foto("06_frutinhas")

	jogo.cam_menu.current = true
	jogo.cam_menu.position = Vector3(42, 40, 46)
	jogo.cam_menu.look_at(Vector3(0, 0, -6))
	await _foto("07_aereo")

	_mirar(Vector3(-2, 0, 6), Vector3(-5, 0, 0))
	jogo.alternar_construcao()
	jogo.sel_maq = 2
	await _quadros(2)
	await _foto("08_construcao")
	jogo.alternar_construcao()

	jogo.abrir_terminal()
	await _foto("09_terminal")
	jogo.fechar_terminal()

	print("TESTE: fim · falhas = %d" % falhas)
	get_tree().quit(1 if falhas > 0 else 0)
