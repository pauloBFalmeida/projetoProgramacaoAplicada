extends Control

const MAIN_MENU = "uid://clchghhc7g57k"

@onready var UI_SOUND = UISoundConnector

# --- SLIDERS DE ÁUDIO ---
@onready var slider_master: HSlider = %SliderMaster
@onready var slider_music: HSlider = %SliderMusic
@onready var slider_ui: HSlider = %SliderUi
@onready var check_mute: CheckButton = %CheckMute

# --- LABELS DE PORCENTAGEM ---
@onready var por_master: Label = %porMaster
@onready var por_music: Label = %porMusic
@onready var por_ui: Label = %porUi

# --- SLIDERS DE VÍDEO ---
@onready var slider_brightness: HSlider = %SliderBrightness
@onready var check_vsync: CheckButton = %CheckVSync
@onready var opt_fps: OptionButton = %OptFPS

# --- AVISO VISUAL ---
@onready var label_aviso: Label = %LabelAviso

# --- PÁGINAS DAS ABAS ---
@onready var paginas = {
	"geral": %PaginaGeral,
	"audio": %PaginaAudio,
	"video": %PaginaVideo,
	"mobile": %PaginaMobile
}

func _ready():
	var conector = UI_SOUND.new()
	add_child(conector)
	await get_tree().process_frame
	conector.conectar_botoes(self)

	slider_master.value = Config.volume_master
	slider_music.value = Config.volume_music
	slider_ui.value = Config.volume_ui
	_aplicar_volumes()
	_atualizar_textos_porcentagem()
	
	slider_brightness.value = Config.brightness
	BrightnessLayer.definir_brilho(slider_brightness.value)

	_mostrar_pagina("geral")

# ============ LÓGICA DAS ABAS ============

func _mostrar_pagina(nome_pagina: String):
	for chave in paginas:
		paginas[chave].visible = (chave == nome_pagina)

func _on_btn_tab_geral_pressed(): _mostrar_pagina("geral")
func _on_btn_tab_audio_pressed(): _mostrar_pagina("audio")
func _on_btn_tab_video_pressed(): _mostrar_pagina("video")
func _on_btn_tab_mobile_pressed(): _mostrar_pagina("mobile")

func _on_btn_voltar_pressed():
	Config.salvar()
	
	if get_tree().paused:
		var pause_menu = get_parent()
		pause_menu.get_node("background").show()
		pause_menu.get_node("VBoxContainer").show()
		
		pause_menu.get_node("VBoxContainer/BtnSalvar").release_focus()
		pause_menu.get_node("VBoxContainer/BtnSaves").release_focus()
		
		queue_free()
	else:
		get_tree().change_scene_to_file(MAIN_MENU)

func _unhandled_input(event):
	if event.is_action_pressed("ui_focus_next"):
		_on_btn_voltar_pressed() 
		get_viewport().set_input_as_handled()

# ============ FUNÇÃO DE AVISO ============

func _mostrar_aviso():
	%LabelAviso.show()
	await get_tree().create_timer(1.0).timeout
	%LabelAviso.hide()

# ============ ÁUDIO ============

func _aplicar_volumes():
	AudioServer.set_bus_volume_db(0, linear_to_db(slider_master.value))
	AudioServer.set_bus_volume_db(1, linear_to_db(slider_music.value))
	AudioServer.set_bus_volume_db(3, linear_to_db(slider_ui.value))
	AudioServer.set_bus_mute(0, check_mute.button_pressed)

func _atualizar_textos_porcentagem():
	por_master.text = str(int(slider_master.value * 100)) + "%"
	por_music.text = str(int(slider_music.value * 100)) + "%"
	por_ui.text = str(int(slider_ui.value * 100)) + "%"

func _on_slider_master_value_changed(value):
	Config.volume_master = value
	_aplicar_volumes()
	_atualizar_textos_porcentagem()

func _on_slider_music_value_changed(value):
	Config.volume_music = value
	_aplicar_volumes()
	_atualizar_textos_porcentagem()

func _on_slider_ui_value_changed(value):
	Config.volume_ui = value
	_aplicar_volumes()
	_atualizar_textos_porcentagem()

func _on_check_mute_toggled(toggled_on: bool):
	Config.mute = toggled_on
	_aplicar_volumes()

# ============ VÍDEO (BRILHO, VSYNC, FPS) ============

func _on_slider_brightness_value_changed(value):
	Config.brightness = value
	BrightnessLayer.definir_brilho(value)

func _on_check_vsync_toggled(pressed):
	if pressed:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	
	_mostrar_aviso()

func _on_opt_fps_item_selected(index):
	var valores_fps = [30, 60, 120, 144]
	Engine.max_fps = valores_fps[index]
	
	_mostrar_aviso()
