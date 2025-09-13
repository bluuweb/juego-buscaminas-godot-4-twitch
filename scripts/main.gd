extends Node2D
@onready var board: GridContainer = $Board
const ROWS = 8
const COLS = 8
const MINES = 10
var grid: Array = []

func _ready() -> void:
	create_board()
	place_mines()
	calculate_numbers()

func create_board():
	board.columns = COLS
	grid.resize(ROWS)
	
	for y in range(ROWS):
		grid[y] = []
		for x in range(COLS):
			var cell = Cell.new()
			cell.x = x
			cell.y = y
			board.add_child(cell)
			grid[y].append(cell)
			
			cell.revealed.connect(_on_cell_revealed)
			cell.flagged.connect(_on_cell_flagged)

func place_mines():
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	
	var placed = 0
	while placed < MINES:
		var x = rng.randi_range(0, COLS - 1)
		var y = rng.randi_range(0, ROWS - 1)
		var cell = grid[y][x]
		if not cell.is_mine:
			cell.is_mine = true
			placed += 1

func calculate_numbers():
	for y in range(ROWS):
		for x in range(COLS):
			var cell = grid[y][x] as Cell
			if cell.is_mine:
				continue
			
			var count = 0
			for ny in range(y - 1, y + 2):
				for nx in range(x - 1, x + 2):
					if nx < 0 or ny < 0 or nx >= COLS or ny >= ROWS:
						continue
					if grid[ny][nx].is_mine:
						count += 1
			cell.number = count

func _on_cell_revealed(cell: Cell):
	if cell.is_mine:
		print("Game over")
		reveal_all()
	elif cell.number == 0:
		# Para celdas vacías, el flood_fill se encarga de revelarlas
		flood_fill(cell.x, cell.y)

func _on_cell_flagged(cell: Cell):
	if cell.text == "🚩":
		cell.text = ""
	else:
		cell.text = "🚩"

func flood_fill(x: int, y: int):
	var stack = [Vector2(x, y)]
	var visited = {}
	
	while stack.size() > 0:
		var pos = stack.pop_back()
		var cx = int(pos.x)
		var cy = int(pos.y)
		
		# Verificar límites
		if cx < 0 or cy < 0 or cx >= COLS or cy >= ROWS:
			continue
			
		# Crear clave única para la posición
		var key = str(cx) + "," + str(cy)
		if key in visited:
			continue
			
		var cell = grid[cy][cx] as Cell
		
		# Saltar si es mina o está marcada con bandera
		if cell.is_mine or cell.text == "🚩":
			continue
		
		# Si ya está revelada y no es número 0, no expandir más
		if cell.is_revealed and cell.number > 0:
			continue
			
		# Marcar como visitada
		visited[key] = true
		
		# Revelar la celda si no está revelada
		if not cell.is_revealed:
			cell.reveal()
		
		# Solo expandir si la celda actual tiene number == 0
		if cell.number == 0:
			# Agregar todas las celdas vecinas al stack
			for ny in range(cy - 1, cy + 2):
				for nx in range(cx - 1, cx + 2):
					# Saltar la celda actual
					if nx == cx and ny == cy:
						continue
					stack.append(Vector2(nx, ny))

func reveal_all():
	for row in grid:
		for cell in row:
			cell.reveal()
