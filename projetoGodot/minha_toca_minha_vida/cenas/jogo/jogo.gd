extends Node

@onready var background: Background = $Mundo/Background
@onready var camera_2d: Camera2D = $Mundo/Camera2D

@onready var adm_grafo_comodos: AdmGrafoComodos = $AdmGrafoComodos
@onready var adm_jogo: AdmJogo = $AdmJogo

@onready var escolha_cartas = $UI/MenuCartas/EscolhaCartas
@onready var grid_comodos: GridComodos = $Mundo/GridComodos

const LISTA_CARTAS_COMODOS = preload("uid://de8vnfhq31gcq")

func _process(_delta: float) -> void:
	background.aumentar_ate_cam(camera_2d.global_position)

func _ready() -> void:
	escolha_cartas.carta_colocada.connect(_on_carta_colocada)
	
	# Sempre inicia para preparar as cartas do nível
	adm_jogo.iniciar() 
	
	AudioManager.parar_musica()
	
	if not GameState.dados_carregados.is_empty():
		var dados = GameState.dados_carregados
		
		if dados.has("nivel"):
			adm_jogo.nivel_atual = dados["nivel"]
			
		if dados.has("comodos"):
			adm_grafo_comodos.carregar_dados_salvamento(dados["comodos"])
			
			for pos in adm_grafo_comodos.grafo.comodos:
				var nodo = adm_grafo_comodos.grafo.comodos[pos]
				var comodo_visual = grid_comodos.comodos_por_pos.get(pos)
				if comodo_visual:
					comodo_visual.ocupar(nodo.carta.imagem)
			
			# Força o comodo inicial a aparecer
			var nodo_inicial = adm_grafo_comodos.grafo.comodos.get(Vector2i(2, 0))
			if nodo_inicial:
				grid_comodos.posicionar_comodo_inicial(nodo_inicial.carta.imagem)
			else:
				grid_comodos.posicionar_comodo_inicial(adm_jogo.carta_comodo_inicial.imagem)
			
			# Libera os vizinhos para poder colocar cartas
			grid_comodos.liberar_posicoes_salvas(dados["comodos"])
					
		if dados.has("cartas_mao"):
			escolha_cartas.restaurar_cartas(dados["cartas_mao"])
			
		GameState.dados_carregados = {}
		GameState.carregando_save = false

func _on_carta_colocada(area: Area2D, carta: CartaRes) -> void:
	var comodo : ComodoBase = grid_comodos.get_comodo_from_area(area)
	
	if comodo:
		comodo.ocupar(carta.imagem)
		adm_grafo_comodos.colocar_comodo(carta, comodo.grid_pos)
