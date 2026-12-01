extends CanvasLayer

var _overlay: ColorRect

func _ready():
	layer = 100
	
	_overlay = ColorRect.new()
	_overlay.color = Color(0, 0, 0, 0)
	
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	add_child(_overlay)

func definir_brilho(valor: float):
	if _overlay:
		var opacidade = 1.0 - valor 
		_overlay.color = Color(0, 0, 0, opacidade)
