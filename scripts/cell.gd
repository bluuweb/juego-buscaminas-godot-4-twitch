class_name Cell
extends Button

signal revealed(cell: Cell)
signal flagged(cell: Cell)

var x: int
var y: int
var is_mine: bool = false
var is_revealed: bool = false
var number: int = 0

func _ready() -> void:
	text = "" # Inicialmente vacía
	self.custom_minimum_size = Vector2(40,40)

func reveal():
	if is_revealed:
		return
	is_revealed = true
	
	if is_mine:
		text = "💣"
		modulate = Color.RED
	elif number > 0:
		text = str(number)
	else:
		text = ""
		
	self.disabled = true
	modulate = Color.SALMON

func _gui_input(event):
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if not is_revealed and text != "🚩":  # Solo si no está revelada y no tiene bandera
				# Emitir señal y revelar
				revealed.emit(self)
				# Si no es una celda vacía (number != 0) o es mina, revelar directamente
				if number != 0 or is_mine:
					reveal()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			if not is_revealed:  # Solo permitir banderas en celdas no reveladas
				flagged.emit(self)
