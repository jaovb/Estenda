extends CanvasLayer
## Interface: moedas, objetivo, mochila, dicas, barra de construção, terminal, pausa e menu.

const D = preload("res://scripts/dados.gd")
const Malhas = preload("res://scripts/malhas.gd")

const C_TXT := Color(1.0, 0.97, 0.93)
const C_SUB := Color(0.8, 0.76, 0.9)
const C_ROSA := Color(1.0, 0.62, 0.72)
const C_MENTA := Color(0.56, 0.89, 0.78)
const C_PAINEL := Color(0.15, 0.12, 0.24, 0.86)
const C_ESCURO := Color(0.17, 0.12, 0.24)

var jogo
var raiz: Control
var lb_moedas: Label
var lb_taxa: Label
var lb_pote: Label
var lb_obj: Label
var lb_obj_sub: Label
var painel_obj: PanelContainer
var lb_moch: Label
var box_moch: VBoxContainer
var assinatura_moch := ""
var painel_prompt: PanelContainer
var lb_prompt: Label
var painel_constr: VBoxContainer
var lb_constr: Label
var slots := []
var toasts: VBoxContainer
var mira: Control
var lb_dica: Label

var term: Control
var listas := {}
var linhas := []
var stats := []
var bt_tampar: Button
var t_term := 0.0

var pausa: Control
var menu: Control
var bt_jogar: Button


func sb(cor: Color, raio := 16, m := 14) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = cor
	s.set_corner_radius_all(raio)
	s.set_content_margin_all(m)
	return s


func lb(txt := "", tam := 18, cor := C_TXT) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", cor)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func painel(cor := C_PAINEL, raio := 16, m := 14) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", sb(cor, raio, m))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


func estilo_botao(b: Button, cor := C_ROSA, tam := 17) -> void:
	b.add_theme_stylebox_override("normal", sb(cor, 12, 10))
	b.add_theme_stylebox_override("hover", sb(cor.lightened(0.15), 12, 10))
	b.add_theme_stylebox_override("pressed", sb(cor.darkened(0.12), 12, 10))
	b.add_theme_stylebox_override("disabled", sb(Color(0.28, 0.25, 0.38), 12, 10))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_color_override("font_color", C_ESCURO)
	b.add_theme_color_override("font_hover_color", C_ESCURO)
	b.add_theme_color_override("font_pressed_color", C_ESCURO)
	b.add_theme_color_override("font_disabled_color", Color(0.66, 0.62, 0.76))
	b.add_theme_font_size_override("font_size", tam)


func _ignorar(c: Control) -> void:
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE


func montar(j) -> void:
	jogo = j
	layer = 5
	raiz = Control.new()
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ignorar(raiz)
	var th := Theme.new()
	th.default_font = Malhas.fonte()
	th.default_font_size = 18
	raiz.theme = th
	add_child(raiz)
	_hud()
	_terminal()
	_pausa()
	_menu()


func _celula(pai: Control, al: int) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.alignment = al
	_ignorar(h)
	pai.add_child(h)
	return h


func _hud() -> void:
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ignorar(m)
	for k in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + k, 22)
	raiz.add_child(m)
	var col := VBoxContainer.new()
	_ignorar(col)
	col.add_theme_constant_override("separation", 10)
	m.add_child(col)

	var topo := HBoxContainer.new()
	_ignorar(topo)
	col.add_child(topo)
	var esq := _celula(topo, BoxContainer.ALIGNMENT_BEGIN)
	var meio := _celula(topo, BoxContainer.ALIGNMENT_CENTER)
	var dir := _celula(topo, BoxContainer.ALIGNMENT_END)

	painel_obj = painel()
	painel_obj.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	painel_obj.custom_minimum_size.x = 380
	esq.add_child(painel_obj)
	var vo := VBoxContainer.new()
	_ignorar(vo)
	painel_obj.add_child(vo)
	vo.add_child(lb("OBJETIVO", 14, C_ROSA))
	lb_obj = lb("", 19)
	lb_obj.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lb_obj.custom_minimum_size.x = 350
	vo.add_child(lb_obj)
	lb_obj_sub = lb("", 15, C_MENTA)
	vo.add_child(lb_obj_sub)

	var pm := painel()
	pm.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	pm.custom_minimum_size.x = 260
	meio.add_child(pm)
	var vm := VBoxContainer.new()
	_ignorar(vm)
	vm.alignment = BoxContainer.ALIGNMENT_CENTER
	pm.add_child(vm)
	var t1 := lb("MOEDAS", 14, C_ROSA)
	t1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vm.add_child(t1)
	lb_moedas = lb("0", 42)
	lb_moedas.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vm.add_child(lb_moedas)
	lb_taxa = lb("", 16, C_MENTA)
	lb_taxa.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vm.add_child(lb_taxa)
	lb_pote = lb("", 14, C_SUB)
	lb_pote.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vm.add_child(lb_pote)

	var pd := painel()
	pd.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	pd.custom_minimum_size.x = 250
	dir.add_child(pd)
	var vd := VBoxContainer.new()
	_ignorar(vd)
	pd.add_child(vd)
	lb_moch = lb("MOCHILA", 14, C_ROSA)
	vd.add_child(lb_moch)
	box_moch = VBoxContainer.new()
	_ignorar(box_moch)
	vd.add_child(box_moch)

	var esp := Control.new()
	_ignorar(esp)
	esp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(esp)

	toasts = VBoxContainer.new()
	_ignorar(toasts)
	toasts.alignment = BoxContainer.ALIGNMENT_END
	toasts.add_theme_constant_override("separation", 6)
	col.add_child(toasts)

	var lp := _celula(col, BoxContainer.ALIGNMENT_CENTER)
	painel_prompt = painel(Color(0.15, 0.12, 0.24, 0.8), 22, 12)
	painel_prompt.visible = false
	lp.add_child(painel_prompt)
	lb_prompt = lb("", 20)
	painel_prompt.add_child(lb_prompt)

	painel_constr = VBoxContainer.new()
	_ignorar(painel_constr)
	painel_constr.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(painel_constr)
	var lc := _celula(painel_constr, BoxContainer.ALIGNMENT_CENTER)
	var pc := painel(Color(0.15, 0.12, 0.24, 0.8), 14, 10)
	lc.add_child(pc)
	lb_constr = lb("", 16, C_SUB)
	pc.add_child(lb_constr)
	var barra := _celula(painel_constr, BoxContainer.ALIGNMENT_CENTER)
	barra.add_theme_constant_override("separation", 10)
	for i in D.ORDEM_MAQ.size():
		var p := painel(C_PAINEL, 14, 10)
		p.custom_minimum_size = Vector2(170, 86)
		barra.add_child(p)
		var v := VBoxContainer.new()
		_ignorar(v)
		p.add_child(v)
		var a := lb("", 14, C_ROSA)
		var b := lb("", 18)
		var c := lb("", 15, C_MENTA)
		v.add_child(a)
		v.add_child(b)
		v.add_child(c)
		slots.append({"p": p, "tecla": a, "nome": b, "custo": c})

	lb_dica = lb("E usar · B construir · T terminal · Esc menu", 15, Color(1, 1, 1, 0.75))
	col.add_child(lb_dica)

	mira = CenterContainer.new()
	mira.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ignorar(mira)
	raiz.add_child(mira)
	var ponto := Panel.new()
	ponto.custom_minimum_size = Vector2(8, 8)
	ponto.add_theme_stylebox_override("panel", sb(Color(1, 1, 1, 0.9), 4, 0))
	_ignorar(ponto)
	mira.add_child(ponto)


func toast(txt: String, cor := C_TXT) -> void:
	var lc := _celula(toasts, BoxContainer.ALIGNMENT_CENTER)
	var p := painel(Color(0.15, 0.12, 0.24, 0.88), 14, 9)
	lc.add_child(p)
	p.add_child(lb(txt, 17, cor))
	while toasts.get_child_count() > 3:
		var velho := toasts.get_child(0)
		toasts.remove_child(velho)
		velho.queue_free()
	var tw := create_tween()
	tw.tween_interval(3.2)
	tw.tween_property(lc, "modulate:a", 0.0, 0.6)
	tw.tween_callback(lc.queue_free)


func objetivo(txt: String, sub: String) -> void:
	lb_obj.text = txt
	lb_obj_sub.text = sub
	lb_obj_sub.visible = sub != ""


func prompt(txt: String) -> void:
	lb_prompt.text = txt
	painel_prompt.visible = txt != ""


func construcao(on: bool, sel: int, msg: String, slots_info: Array) -> void:
	painel_constr.visible = on
	lb_dica.text = ("Clique: colocar · Segure e arraste: linha de esteiras · R: girar · X ou botão direito: remover · B: sair" if on
		else "E usar · B construir · T terminal · Esc menu")
	if not on:
		return
	lb_constr.text = msg
	for i in slots.size():
		var s: Dictionary = slots[i]
		var inf: Dictionary = slots_info[i]
		s["tecla"].text = "TECLA %d" % (i + 1)
		s["nome"].text = inf["nome"]
		s["custo"].text = inf["custo"]
		var cor := C_PAINEL
		if i == sel:
			cor = Color(0.42, 0.25, 0.42, 0.95)
		s["p"].add_theme_stylebox_override("panel", sb(cor, 14, 10))
		s["p"].modulate.a = 1.0 if inf["ok"] else 0.55


func atualizar(_dt: float) -> void:
	var S: Dictionary = jogo.S
	lb_moedas.text = D.f(S["moedas"])
	lb_taxa.text = "+%s por segundo" % D.f(jogo.taxa) if jogo.taxa > 0.05 else ""
	lb_pote.text = jogo.texto_pote_curto()
	var moch: Dictionary = S["mochila"]
	var ass := str(moch) + str(jogo.cap_mochila())
	if ass != assinatura_moch:
		assinatura_moch = ass
		for c in box_moch.get_children():
			c.queue_free()
		lb_moch.text = "MOCHILA %d/%d" % [jogo.mochila_total(), jogo.cap_mochila()]
		if moch.is_empty():
			box_moch.add_child(lb("vazia", 16, C_SUB))
		for t in moch:
			var h := HBoxContainer.new()
			_ignorar(h)
			var q := ColorRect.new()
			q.color = D.cor_item(t)
			q.custom_minimum_size = Vector2(14, 14)
			q.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			_ignorar(q)
			h.add_child(q)
			h.add_child(lb("%d %s" % [int(moch[t]), D.nome_item(t, int(moch[t]))], 17))
			box_moch.add_child(h)
	if term.visible:
		t_term -= _dt
		if t_term <= 0.0:
			t_term = 0.25
			atualizar_terminal()


# ------------------------------------------------------------------ terminal

func _terminal() -> void:
	term = Control.new()
	term.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	term.visible = false
	raiz.add_child(term)
	var fundo := ColorRect.new()
	fundo.color = Color(0.08, 0.06, 0.14, 0.55)
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	term.add_child(fundo)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	term.add_child(cc)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", sb(Color(0.12, 0.1, 0.2, 0.97), 24, 24))
	p.custom_minimum_size = Vector2(1260, 780)
	cc.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	p.add_child(v)
	var h := HBoxContainer.new()
	v.add_child(h)
	h.add_child(lb("Terminal", 32))
	var e := Control.new()
	e.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(e)
	var fechar := Button.new()
	fechar.text = "Fechar  [T]"
	estilo_botao(fechar, Color(0.36, 0.32, 0.5))
	fechar.add_theme_color_override("font_color", C_TXT)
	fechar.add_theme_color_override("font_hover_color", C_TXT)
	fechar.pressed.connect(func(): jogo.fechar_terminal())
	h.add_child(fechar)
	var hs := HBoxContainer.new()
	hs.add_theme_constant_override("separation", 12)
	v.add_child(hs)
	for i in 4:
		var c := painel(Color(0.2, 0.17, 0.31, 1), 14, 12)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hs.add_child(c)
		var cv := VBoxContainer.new()
		_ignorar(cv)
		c.add_child(cv)
		var a := lb("", 26)
		a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var b := lb("", 14, C_SUB)
		b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cv.add_child(a)
		cv.add_child(b)
		stats.append([a, b])
	bt_tampar = Button.new()
	bt_tampar.text = "Tampar o pote e começar um maior: tudo passa a valer 2× mais"
	bt_tampar.custom_minimum_size.y = 54
	estilo_botao(bt_tampar, C_MENTA, 20)
	bt_tampar.pressed.connect(func(): jogo.comprar("tampar", ""))
	v.add_child(bt_tampar)
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 14)
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(cols)
	for par in [["marco", "Marcos e sabores", "liberam coisas novas"], ["melh", "Melhorias", "compre quantas vezes quiser"], ["bot", "O botão", "não pergunte"]]:
		var cv := VBoxContainer.new()
		cv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cv.add_theme_constant_override("separation", 8)
		cols.add_child(cv)
		var hh := HBoxContainer.new()
		cv.add_child(hh)
		hh.add_child(lb(par[1], 21))
		var ee := Control.new()
		ee.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hh.add_child(ee)
		hh.add_child(lb(par[2], 14, C_SUB))
		var sc := ScrollContainer.new()
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
		sc.custom_minimum_size.y = 460
		cv.add_child(sc)
		var lista := VBoxContainer.new()
		lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lista.add_theme_constant_override("separation", 8)
		sc.add_child(lista)
		listas[par[0]] = lista


func _linha(lista: VBoxContainer, kind: String, id: String) -> void:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", sb(Color(0.2, 0.17, 0.31, 1), 14, 12))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	p.add_child(h)
	var tv := VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(tv)
	var lt := lb("", 17)
	tv.add_child(lt)
	var ld := lb("", 14, C_SUB)
	ld.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ld.custom_minimum_size.x = 220
	tv.add_child(ld)
	var b := Button.new()
	b.custom_minimum_size = Vector2(120, 48)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	estilo_botao(b)
	b.pressed.connect(func(): jogo.comprar(kind, id))
	h.add_child(b)
	lista.add_child(p)
	linhas.append({"kind": kind, "id": id, "t": lt, "d": ld, "b": b, "p": p})


func montar_terminal() -> void:
	for k in listas:
		for c in listas[k].get_children():
			c.queue_free()
	linhas.clear()
	for m in D.MARCOS:
		_linha(listas["marco"], "marco", m["id"])
	for m in D.MELH:
		_linha(listas["melh"], "melh", m["id"])
	for m in D.BOT:
		_linha(listas["bot"], "bot", m["id"])
	atualizar_terminal()


func atualizar_terminal() -> void:
	for l in linhas:
		var inf: Dictionary = jogo.info_compra(l["kind"], l["id"])
		l["t"].text = inf["titulo"]
		l["d"].text = inf["desc"]
		l["b"].text = inf["botao"]
		l["b"].disabled = not inf["pode"]
		l["p"].modulate.a = 0.55 if inf.get("feito", false) else 1.0
	var st: Array = jogo.info_stats()
	for i in stats.size():
		stats[i][0].text = st[i][0]
		stats[i][1].text = st[i][1]
	bt_tampar.visible = jogo.pote_cheio()


func abrir_terminal() -> void:
	montar_terminal()
	term.visible = true


func fechar_terminal() -> void:
	term.visible = false


# ------------------------------------------------------------------ pausa e menu

func _overlay(alpha: float) -> Array:
	var o := Control.new()
	o.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	o.visible = false
	raiz.add_child(o)
	var fundo := ColorRect.new()
	fundo.color = Color(0.1, 0.07, 0.16, alpha)
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	o.add_child(fundo)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	o.add_child(cc)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", sb(Color(0.12, 0.1, 0.2, 0.95), 26, 32))
	cc.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	p.add_child(v)
	return [o, v]


func _botao_menu(v: VBoxContainer, txt: String, acao: Callable, cor := C_ROSA) -> Button:
	var b := Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(420, 56)
	estilo_botao(b, cor, 20)
	b.pressed.connect(acao)
	v.add_child(b)
	return b


func _pausa() -> void:
	var r := _overlay(0.45)
	pausa = r[0]
	var v: VBoxContainer = r[1]
	var t := lb("Pausado", 38)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	_botao_menu(v, "Continuar", func(): jogo.pausar(false))
	_botao_menu(v, "Tela cheia ou janela  (F11)", func(): jogo.alternar_tela_cheia(), Color(0.75, 0.7, 0.92))
	_botao_menu(v, "Sair do jogo", func(): jogo.sair(), Color(0.75, 0.7, 0.92))


func _menu() -> void:
	var r := _overlay(0.25)
	menu = r[0]
	var v: VBoxContainer = r[1]
	var t := lb("Doce Fábrica", 72, C_ROSA)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var s := lb("Colha frutas, cozinhe balas, automatize e encha o pote gigante.", 19, C_SUB)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(s)
	var como := painel(Color(0.2, 0.17, 0.31, 1), 16, 18)
	v.add_child(como)
	var cv := VBoxContainer.new()
	_ignorar(cv)
	como.add_child(cv)
	cv.add_child(lb("Como jogar", 20, C_MENTA))
	for linha in [
		"1.  Segure E numa árvore para colher frutas.",
		"2.  Coloque as frutas na panela (E). Ela cozinha balas.",
		"3.  Despeje as balas no pote gigante (E) e ganhe moedas.",
		"4.  No terminal (T), libere máquinas e novos sabores.",
		"5.  Construa (B) colheitadeiras e esteiras para tudo andar sozinho.",
	]:
		cv.add_child(lb(linha, 17))
	cv.add_child(lb("WASD anda · Shift corre · Espaço pula · mouse olha", 15, C_SUB))
	bt_jogar = _botao_menu(v, "Jogar", func(): jogo.jogar(false))
	_botao_menu(v, "Novo jogo", func(): jogo.jogar(true), Color(0.75, 0.7, 0.92))
	_botao_menu(v, "Sair", func(): jogo.sair(), Color(0.75, 0.7, 0.92))


func mostrar_menu(tem_save: bool) -> void:
	bt_jogar.text = "Continuar" if tem_save else "Jogar"
	menu.visible = true
	_hud_visivel(false)


func esconder_menu() -> void:
	menu.visible = false
	_hud_visivel(true)


func mostrar_pausa(on: bool) -> void:
	pausa.visible = on


func _hud_visivel(on: bool) -> void:
	for c in raiz.get_children():
		if c != menu and c != pausa and c != term:
			c.visible = on
