extends Button

func _ready() -> void:
	pressed.connect(_on_btn_pause_pressed)

func _on_btn_pause_pressed():
	var menu_pause = get_tree().current_scene.get_node("%PauseMenu")
	
	if menu_pause:
		menu_pause.abrir_menu()
	else:
		print("ERRO: PauseMenu não encontrado!")
