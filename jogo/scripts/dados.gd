extends RefCounted
## Dados fixos do jogo: itens, máquinas, marcos, melhorias e formatação.

const CELL := 2.0
const DIRS := [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
const SABORES := ["limao", "lima", "laranja", "framboesa", "amora"]
const CITRICOS := ["limao", "lima", "laranja"]

const NOME := {"limao": "limão", "lima": "lima", "laranja": "laranja", "framboesa": "framboesa", "amora": "amora", "acucar": "açúcar"}
const PLURAL := {"limao": "limões", "lima": "limas", "laranja": "laranjas", "framboesa": "framboesas", "amora": "amoras", "acucar": "açúcar"}
const ARVORE := {"limao": "Limoeiro", "lima": "Pé de lima", "laranja": "Laranjeira", "framboesa": "Pé de framboesa", "amora": "Amoreira", "acucar": "Canavial"}
const VALOR := {"limao": 1.0, "lima": 4.0, "laranja": 15.0, "framboesa": 60.0, "amora": 250.0}

static var COR_FRUTA := {
	"limao": Color(0.95, 0.82, 0.18), "lima": Color(0.53, 0.76, 0.23), "laranja": Color(0.96, 0.57, 0.16),
	"framboesa": Color(0.83, 0.18, 0.32), "amora": Color(0.25, 0.11, 0.24), "acucar": Color(0.98, 0.98, 0.96),
}
static var COR_BALA := {
	"limao": Color(0.97, 0.84, 0.29), "lima": Color(0.62, 0.81, 0.29), "laranja": Color(0.97, 0.6, 0.22),
	"framboesa": Color(0.88, 0.24, 0.37), "amora": Color(0.36, 0.15, 0.34),
}

const MAQ := {
	"colheitadeira": {"nome": "Colheitadeira", "custo": 15.0, "cresc": 1.15, "marco": "automacao"},
	"esteira": {"nome": "Esteira", "custo": 1.0, "cresc": 1.0, "marco": "automacao"},
	"panela": {"nome": "Panela", "custo": 25.0, "cresc": 1.25, "marco": ""},
	"acucaradora": {"nome": "Açucaradora", "custo": 2500.0, "cresc": 1.3, "marco": "acucar"},
}
const ORDEM_MAQ := ["colheitadeira", "esteira", "panela", "acucaradora"]

const MARCOS := [
	{"id": "automacao", "nome": "Automação", "custo": 25.0, "desc": "Libera a colheitadeira e a esteira."},
	{"id": "lima", "nome": "Sabor lima", "custo": 150.0, "desc": "Os pés de lima dão fruta. Bala de lima vale 4."},
	{"id": "esteira2", "nome": "Esteiras rápidas", "custo": 800.0, "desc": "Esteiras 2× mais rápidas."},
	{"id": "laranja", "nome": "Sabor laranja", "custo": 2500.0, "desc": "As laranjeiras dão fruta. Bala de laranja vale 15."},
	{"id": "acucar", "nome": "Açúcar cristal", "custo": 10000.0, "desc": "Libera o canavial e a açucaradora: bala + açúcar vira bala açucarada (vale 4×)."},
	{"id": "framboesa", "nome": "Sabor framboesa", "custo": 60000.0, "desc": "Os pés de framboesa dão fruta. Bala de framboesa vale 60."},
	{"id": "esteira3", "nome": "Esteiras turbo", "custo": 250000.0, "desc": "Esteiras 2× mais rápidas de novo."},
	{"id": "amora", "nome": "Sabor amora", "custo": 1500000.0, "desc": "As amoreiras dão fruta. Bala de amora vale 250."},
	{"id": "esteira4", "nome": "Esteiras a jato", "custo": 20000000.0, "desc": "O limite da física."},
]
const MELH := [
	{"id": "receita", "nome": "Receita secreta", "custo": 300.0, "cresc": 5.0, "desc": "Todos os doces valem ×1,5."},
	{"id": "engrenagem", "nome": "Engrenagens", "custo": 120.0, "cresc": 3.0, "desc": "Máquinas 25% mais rápidas."},
	{"id": "mochila", "nome": "Mochila maior", "custo": 20.0, "cresc": 3.0, "desc": "Carrega mais 10 itens."},
	{"id": "maos", "nome": "Mãos rápidas", "custo": 10.0, "cresc": 2.5, "desc": "Colhe à mão 40% mais rápido."},
]
const BOT := [
	{"id": "maior", "nome": "Botão maior", "custo": 50.0, "cresc": 6.0, "desc": "Cada aperto rende 3× mais."},
	{"id": "fantasma", "nome": "Dedo fantasma", "custo": 300.0, "cresc": 4.0, "desc": "Aperta sozinho mais 1 vez por segundo."},
	{"id": "dourado", "nome": "Botão dourado", "custo": 5000.0, "cresc": 0.0, "desc": "Cada marco de apertos (10, 100, 1000…) vale ×1,5 em vez de ×1,25."},
]

const PASSOS := [
	{"txt": "Vá até um limoeiro e segure E para colher 5 limões.", "alvo": "limao"},
	{"txt": "Leve os limões até a panela e aperte E para colocar.", "alvo": "panela"},
	{"txt": "Espere a panela cozinhar (segure E para mexer mais rápido). Depois aperte E para pegar as balas.", "alvo": "panela"},
	{"txt": "Leve as balas até o pote gigante e aperte E para despejar.", "alvo": "pote"},
	{"txt": "Repita até juntar 25 moedas.", "alvo": "limao"},
	{"txt": "Aperte T para abrir o terminal e compre o marco Automação.", "alvo": "terminal"},
	{"txt": "Aperte B para construir. Escolha a Colheitadeira (tecla 1) e clique em cima de um limoeiro.", "alvo": "limao"},
	{"txt": "Escolha a Esteira (tecla 2). Segure o clique e arraste da seta da colheitadeira até a panela.", "alvo": "panela"},
	{"txt": "Agora faça uma linha de esteiras da frente da panela até o pote.", "alvo": "pote"},
	{"txt": "Complete a primeira camada do pote.", "alvo": "pote"},
	{"txt": "Compre o sabor lima no terminal e automatize os pés de lima.", "alvo": "terminal"},
	{"txt": "Aperte o botão gigante 10 vezes. Por quê? Ninguém sabe.", "alvo": "botao"},
	{"txt": "Encha o pote inteiro e tampe no terminal. O próximo pote é maior e tudo vale 2× mais.", "alvo": "pote"},
]


static func eh_bala(t: String) -> bool:
	return t.begins_with("b_") or t.begins_with("a_")


static func sabor(t: String) -> String:
	return t.substr(2) if eh_bala(t) else t


static func nome_item(t: String, n := 1) -> String:
	if eh_bala(t):
		var s := ("bala" if n == 1 else "balas") + " de " + String(NOME[sabor(t)])
		if t.begins_with("a_"):
			s += " açucarada" if n == 1 else " açucaradas"
		return s
	return String(NOME[t]) if n == 1 else String(PLURAL[t])


static func cor_item(t: String) -> Color:
	if eh_bala(t):
		return COR_BALA[sabor(t)]
	return COR_FRUTA[t]


static func todos_itens() -> Array:
	var l := []
	for s in SABORES:
		l.append(s)
	l.append("acucar")
	for s in SABORES:
		l.append("b_" + s)
		l.append("a_" + s)
	return l


## Árvores e canaviais: tudo espelhado em x para o mapa ficar simétrico.
static func lista_nos() -> Array:
	var base := {
		"limao": [[4, 2], [6, 4], [4, 6]],
		"lima": [[9, -3], [11, -1], [9, 1]],
		"laranja": [[9, 7], [11, 9], [9, 11]],
		"framboesa": [[15, -9], [17, -7], [15, -5]],
		"amora": [[15, 3], [17, 5], [15, 7]],
		"acucar": [[6, -14], [8, -12], [6, -10]],
	}
	var l := []
	for t in base:
		for p in base[t]:
			l.append([t, Vector2i(p[0], p[1])])
			l.append([t, Vector2i(-p[0], p[1])])
	return l


## Números grandes em português: 1,23 mi, 45,6 bi…
static func f(n: float) -> String:
	if n < 0.0:
		return "-" + f(-n)
	if n < 1000.0:
		if n < 10.0 and absf(n - roundf(n)) > 0.05:
			return ("%.1f" % n).replace(".", ",")
		return str(int(floor(n + 0.0001)))
	var suf := ["mil", "mi", "bi", "tri", "quatri", "quinti", "sexti", "septi", "octi", "noni", "deci"]
	var e := int(floor(log(n) / log(1000.0)))
	var m := n / pow(1000.0, e)
	if m >= 999.5:
		m /= 1000.0
		e += 1
	if e - 1 >= suf.size():
		return String.num_scientific(n).replace(".", ",")
	var s := ""
	if m < 10.0:
		s = "%.2f" % m
	elif m < 100.0:
		s = "%.1f" % m
	else:
		s = "%.0f" % m
	return s.replace(".", ",") + " " + String(suf[e - 1])
