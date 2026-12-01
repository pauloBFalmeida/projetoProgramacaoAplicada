extends CanvasLayer

@onready var fundo_escuro = $background 
@onready var vbox_botoes = $VBoxContainer
@onready var save_popup: PopupPanel = %SavePopup
@onready var confirm_save: ConfirmationDialog = %ConfirmSave

var slot_pendente: int = -1
var saindo_do_jogo: bool = false

const SAVES = preload("uid://bxyr6l60euag6")
const SETTINGS = preload("uid://ovssyi1b1mwe")
const MAIN_MENU = "uid://clchghhc7g57k"

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	save_popup.process_mode = Node.PROCESS_MODE_ALWAYS
	confirm_save.process_mode = Node.PROCESS_MODE_ALWAYS
	
	if not confirm_save.confirmed.is_connected(_on_confirm_save_confirmed):
		confirm_save.confirmed.connect(_on_confirm_save_confirmed)
	if not confirm_save.canceled.is_connected(_on_confirm_save_canceled):
		confirm_save.canceled.connect(_on_confirm_save_canceled)
	
	hide()

func abrir_menu():
	show()
	fundo_escuro.modulate = Color(1, 1, 1, 1)
	vbox_botoes.modulate = Color(1, 1, 1, 1)
	get_tree().paused = true
	
	$VBoxContainer/BtnSalvar.release_focus()
	$VBoxContainer/BtnSaves.release_focus()
	$VBoxContainer/BtnConfig.release_focus()
	$VBoxContainer/BtnSair.release_focus()

func fechar_menu():
	hide()
	get_tree().paused = false

func _fechar_popup_e_voltar():
	save_popup.hide()
	confirm_save.hide()
	fundo_escuro.modulate = Color(1, 1, 1, 1)
	vbox_botoes.modulate = Color(1, 1, 1, 1)

func _salvar_no_slot(slot: int):
	GameState.slot_atual = slot
	
	var jogo_atual = get_tree().current_scene
	var dados_grafo = []
	var nivel = 1
	var cartas_na_mao = [] 
	
	if jogo_atual:
		if jogo_atual.has_node("AdmGrafoComodos"):
			var adm_grafo = jogo_atual.get_node("AdmGrafoComodos")
			if adm_grafo.has_method("obter_dados_salvamento"):
				dados_grafo = adm_grafo.obter_dados_salvamento()
				
		if jogo_atual.has_node("AdmJogo"):
			var adm_jogo = jogo_atual.get_node("AdmJogo")
			nivel = adm_jogo.nivel_atual
			
		# Aqui usa o nome que está na cena do jogo: EscolhaCartas
		if jogo_atual.has_node("UI/MenuCartas/EscolhaCartas"):
			var escolha = jogo_atual.get_node("UI/MenuCartas/EscolhaCartas")
			if escolha.has_method("pegar_cartas_na_mao"):
				cartas_na_mao = escolha.pegar_cartas_na_mao()
	
	SaveManager.salvar(slot, {
		"comodos": dados_grafo,
		"nivel": nivel,
		"cartas_mao": cartas_na_mao 
	})
	
	print("Jogo salvo no slot ", slot)
	get_tree().call_group("hud", "mostrar_aviso_salvo")
	
	save_popup.hide()
	
	if saindo_do_jogo:
		get_tree().paused = false
		get_tree().change_scene_to_file(MAIN_MENU)
	else:
		fundo_escuro.modulate = Color(1, 1, 1, 1)
		vbox_botoes.modulate = Color(1, 1, 1, 1)

func _on_btn_continuar_pressed(): fechar_menu()

func _on_btn_saves_pressed():
	vbox_botoes.hide()
	fundo_escuro.hide()
	var saves_scene = SAVES.instantiate()
	saves_scene.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(saves_scene)

func _on_btn_config_pressed():
	vbox_botoes.hide()
	fundo_escuro.hide()
	var config_scene = SETTINGS.instantiate()
	config_scene.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(config_scene)

func _on_btn_sair_pressed():
	confirm_save.dialog_text = "Deseja salvar o jogo antes de sair?"
	confirm_save.ok_button_text = "Sim, salvar"
	confirm_save.cancel_button_text = "Não, sair sem salvar"
	confirm_save.popup_centered()

func _on_btn_salvar_pressed():
	saindo_do_jogo = false
	fundo_escuro.modulate = Color(1, 1, 1, 0)
	vbox_botoes.modulate = Color(1, 1, 1, 0)
	save_popup.popup_centered()

func _on_popup_slot_1_pressed():
	slot_pendente = 1
	save_popup.hide()
	confirm_save.dialog_text = "Deseja salvar no Slot 1?"
	confirm_save.popup_centered()

func _on_popup_slot_2_pressed():
	slot_pendente = 2
	save_popup.hide()
	confirm_save.dialog_text = "Deseja salvar no Slot 2?"
	confirm_save.popup_centered()

func _on_popup_slot_3_pressed():
	slot_pendente = 3
	save_popup.hide()
	confirm_save.dialog_text = "Deseja salvar no Slot 3?"
	confirm_save.popup_centered()

func _on_popup_cancelar_pressed(): _fechar_popup_e_voltar()

func _on_confirm_save_confirmed():
	if confirm_save.dialog_text == "Deseja salvar o jogo antes de sair?":
		saindo_do_jogo = true
		fundo_escuro.modulate = Color(1, 1, 1, 0)
		vbox_botoes.modulate = Color(1, 1, 1, 0)
		save_popup.popup_centered()
	else:
		_salvar_no_slot(slot_pendente)

func _on_confirm_save_canceled():
	if confirm_save.dialog_text == "Deseja salvar o jogo antes de sair?":
		get_tree().paused = false
		get_tree().change_scene_to_file(MAIN_MENU)
	else:
		_fechar_popup_e_voltar()
