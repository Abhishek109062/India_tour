extends Node2D
## Original bitmap lettering. Paint once at full size for a crisp title at any scale.
const INK := Color("#161b32")
const CREAM := Color("#fff4c8")
const BIG := {
	"I":[63,63,12,12,12,12,12,63,63],
	"N":[99,115,123,123,111,111,103,99,99],
	"D":[124,126,103,99,99,99,103,126,124],
	"A":[28,62,119,99,99,127,127,99,99],
}
const SMALL := {
	"H":[17,17,17,31,17,17,17], "A":[14,17,17,31,17,17,17],
	"R":[30,17,17,30,20,18,17], "D":[30,17,17,17,17,17,30],
	"M":[17,27,21,21,17,17,17], "O":[14,17,17,17,17,17,14],
	"E":[31,16,16,30,16,16,31]
}

func _letters(word: String, start: Vector2, cell: Vector2, border: int, shade: Color, big := false) -> void:
	var x := start.x
	for letter in word:
		if letter == " ":
			x += cell.x * 3.4
			continue
		var rows: Array = BIG[letter] if big else SMALL[letter]
		var width := (6 if letter == "I" else 7) if big else 5
		for row in rows.size():
			for bit in width:
				if not (rows[row] & (1 << (width-bit-1))):
					continue
				var p := Vector2(x + bit * cell.x, start.y + row * cell.y)
				var fill := shade
				if big and border == 0:
					fill = [Color("#fff699"),Color("#ffdf5d"),Color("#ffcb38"),Color("#ffac23"),Color("#ff9427")][row/2]
				draw_rect(Rect2(p,cell).grow(border),fill)
				if border == 0 and (row == 0 or not (rows[row-1] & (1 << (width-bit-1)))):
					draw_rect(Rect2(p,Vector2(cell.x,4 if big else 2)),Color("#fffddd"))
		x += (width+1) * cell.x

func _draw() -> void:
	var cell := Vector2(16,17)
	for drop in [16,0]:
		_letters("INDIA",Vector2(0,drop),cell,14,CREAM,true)
	for drop in [16,0]:
		_letters("INDIA",Vector2(0,drop),cell,9,INK,true)
	_letters("INDIA",Vector2(0,8),cell,3,Color("#b44327"),true)
	_letters("INDIA",Vector2.ZERO,cell,0,CREAM,true)
	# Enamel destination board, with a recessed face and two rivets.
	draw_rect(Rect2(4,175,584,112),INK)
	draw_rect(Rect2(12,183,568,90),Color("#118184"))
	draw_rect(Rect2(12,183,568,5),Color("#63ede0"))
	draw_rect(Rect2(12,267,568,8),Color("#06434b"))
	for x in [28,562]:
		for y in [198,250]:
			draw_rect(Rect2(x-5,y-4,10,10),INK)
			draw_rect(Rect2(x-4,y-5,7,7),CREAM)
	_letters("HARD MODE",Vector2(44,203),Vector2(10,8),3,INK)
	_letters("HARD MODE",Vector2(44,200),Vector2(10,8),0,CREAM)
