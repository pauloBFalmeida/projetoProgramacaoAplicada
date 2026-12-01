class_name AdmGrafoComodos
extends Node

var grafo := GrafoComodos.new()

func colocar_comodo(carta_comodo: CartaRes, pos: Vector2i) -> void:
	if grafo.comodos.has(pos): return
	grafo.colocar(pos, carta_comodo)

func get_quantidade(pos_grid: Vector2i, recurso: GerenciadorRecursos.Recurso) -> int:
	return grafo.quantidade(pos_grid, recurso)

#func get_recursos_comodo(pos_grid: Vector2i) -> Dictionary[GerenciadorRecursos.Recurso, int]:
	#var _recursos : Dictionary[GerenciadorRecursos.Recurso, int] = {}
	#for recurso in GerenciadorRecursos.Recurso.values():
		#_recursos[recurso] = grafo.quantidade(pos_grid, recurso)
	#return _recursos

## Retorna se o nodo comodo na posicao passada esta satisfeito
func is_comodo_satisfeito(pos_grid: Vector2i) -> bool:
	var nodo_comodo := grafo.get_nodo_comodo(pos_grid)
	if nodo_comodo:
		return nodo_comodo.is_satisfeito()
	
	return false

# Nodo Comodo
# -----------------------------------------------------------------------------

## Nodo que representa um comodo do tabuleiro [br]
## Guarda a carta e os valores que recebe
class NodoComodo:
	extends RefCounted
	
	## Avisa quando o nodo tiver valores alterados
	signal alterado
	
	## Posicao na grid
	var pos: Vector2i
	## Carta Resource referente e esse comodo
	var carta: CartaRes

	## Quanto que recebe de um dado recurso [br]
	## Inclusive o quanto emite
	var qtd_recursos: Dictionary[GerenciadorRecursos.Recurso, int] = {}

	func _init(_pos: Vector2i, _carta: CartaRes) -> void:
		pos = _pos
		carta = _carta
	
	## Retorna a quantidade de Recurso que esse nodo tem
	func quantidade(recurso: GerenciadorRecursos.Recurso) -> int:
		return qtd_recursos.get(recurso, 0)

	## Guarda o valor so se for maior que o atual [br]
	## Retorna true se mudou, e false se nao houve alteracao
	func receber(recurso: GerenciadorRecursos.Recurso, valor: int) -> bool:
		# se recebe menos ou igual do que tinha, nao altere
		if valor <= quantidade(recurso): 
			return false
		# se recebe mais, altere
		qtd_recursos[recurso] = valor
		return true
	
	## Retorna False, se algum recurso que deve ser recebido, 
	## esta atualmente esta recebendo menos do que o esperado
	func is_satisfeito() -> bool:
		for recurso : GerenciadorRecursos.Recurso in carta.recurso_recebido:
			var qntd : GerenciadorRecursos.Qntd = carta.recurso_recebido[recurso]
			var valor_esperado_receber : int = GerenciadorRecursos.get_valor_recurso_recebido(recurso, qntd)
			if quantidade(recurso) < valor_esperado_receber:
				return false
		return true
	
	func emitir_alterado() -> void:
		alterado.emit()

# Grafo Comodo
# -----------------------------------------------------------------------------

## Grafo dos comodos
class GrafoComodos:
	extends RefCounted

	## Emitido quando algum valor do grafo mudou
	signal atualizado

	## Direcoes para serem adicionadas a posicao na grid, 
	## para se obter as posicoes da grid vizinhos conectados
	const DIRECOES: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]

	## NodoComodos por posicao na grid
	var comodos: Dictionary[Vector2i, NodoComodo] = {}
	
	
	func get_nodo_comodo(pos: Vector2i) -> NodoComodo:
		return comodos.get(pos, null)
	
	## Retorna a quantidade de um Recurso em uma posicao da grid
	func quantidade(pos: Vector2i, recurso: GerenciadorRecursos.Recurso) -> int:
		# se nao tiver, retorne 0
		if not comodos.has(pos): return 0
		# se tiver, retorne a quantidade
		return comodos[pos].quantidade(recurso)

	## Posicoes vizinhas que possuem comodo
	func vizinhos_pos(pos: Vector2i) -> Array[Vector2i]:
		var resultado: Array[Vector2i] = []
		for direcao in DIRECOES:
			var vizinho_pos := pos + direcao
			if comodos.has(vizinho_pos):
				resultado.append(vizinho_pos)
		return resultado

	## Coloca um comodo e atualiza so o que for afetado por ele
	func colocar(pos: Vector2i, carta: CartaRes) -> void:
		var nodo := NodoComodo.new(pos, carta)
		comodos[pos] = nodo
		# calcula o que ele gera, e adiciona o melhor que cada vizinho gera -1
		var _recursos: Dictionary[GerenciadorRecursos.Recurso, int] = {}
		for recurso in carta.recurso_gerado:
			var _qtde := carta.recurso_gerado[recurso]
			var _valor := GerenciadorRecursos.get_valor_recurso_gerado(recurso, _qtde)
			_recursos[recurso] = _valor
		
		for vizinho_pos in vizinhos_pos(pos):
			var _vizinho : NodoComodo = comodos[vizinho_pos]
			# pega os recursos que cada vizinho tem
			for recurso in _vizinho.qtd_recursos.keys():
				var qtd: int = _vizinho.qtd_recursos[recurso] - 1
				# se for maior do que atual, entao recebe
				if qtd > _recursos.get(recurso, 0):
					_recursos[recurso] = qtd

		# espalha a partir dele
		var alterados := {}
		_espalhar(pos, _recursos, alterados)
		_notificar(alterados)

	## Remove comodo [br]
	## Valores podem diminuir, entao recalcula tudo
	func remover(pos: Vector2i) -> void:
		comodos.erase(pos)

		var antes := {}
		for nodo: NodoComodo in comodos.values():
			antes[nodo] = nodo.qtd_recursos
			nodo.qtd_recursos = {}

		var ignorado := {}
		for nodo: NodoComodo in comodos.values():
			_espalhar(nodo.pos, nodo.carta.recurso_gerado, ignorado)

		# So avisa quem realmente mudou
		var alterados := {}
		for nodo: NodoComodo in comodos.values():
			if nodo.qtd_recursos != antes[nodo]:
				alterados[nodo] = true
		_notificar(alterados)

	## Aplica "valores" em "origem" e propaga para os vizinhos perdendo 1 por passo.
	## So continua por um caminho enquanto o valor novo for maior que o que o nodo ja tem
	func _espalhar(origem: Vector2i, valores: Dictionary, alterados: Dictionary) -> void:
		var nodo_origem := comodos[origem]

		for recurso in valores:
			if not nodo_origem.receber(recurso, valores[recurso]):
				continue
			alterados[nodo_origem] = true

			var fila: Array[Vector2i] = [origem]
			var i := 0
			while i < fila.size():
				var atual := fila[i]
				i += 1

				var proximo: int = comodos[atual].quantidade(recurso) - 1
				if proximo <= 0: continue

				for vizinho_pos in vizinhos_pos(atual):
					var vizinho : NodoComodo = comodos[vizinho_pos]
					if vizinho.receber(recurso, proximo):
						alterados[vizinho] = true
						fila.append(vizinho_pos)

	func _notificar(alterados: Dictionary) -> void:
		if alterados.is_empty(): return
		for nodo: NodoComodo in alterados:
			nodo.emitir_alterado()
		atualizado.emit()
		
# ============ CÓDIGOS DO DIOGO (SALVAMENTO) ============

func obter_dados_salvamento() -> Array:
	var dados = []
	for pos in grafo.comodos:
		var nodo = grafo.comodos[pos]
		dados.append({
			"grid_x": pos.x,
			"grid_y": pos.y,
			"carta_path": nodo.carta.resource_path
		})
	return dados

func carregar_dados_salvamento(dados: Array) -> void:
	grafo.comodos.clear()
	for info in dados:
		var pos = Vector2i(info["grid_x"], info["grid_y"])
		var caminho_carta = info["carta_path"]
		var carta = load(caminho_carta) as CartaRes
		if carta:
			grafo.colocar(pos, carta)
	grafo.atualizado.emit()
