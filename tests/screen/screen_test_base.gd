extends GutTest
## Shared setup and helpers for the screen tests (not a test file itself).

const SIZES: Array[Vector2i] = [
	Vector2i(720, 1280), Vector2i(1080, 2400), Vector2i(960, 1280), Vector2i(2276, 1280)
]
## 2026-12-21, a Monday.
const TODAY := -14

## One per process, so test files can run side by side.
static var path := "user://test_screen/%d.json" % OS.get_process_id()
var _day := TODAY


func before_each() -> void:
	_day = TODAY
	for f in ["", ".tmp", ".broken"]:
		DirAccess.remove_absolute(path + f)
	var store := GameStore.new(path)
	store.set_setting("language", "en")


func after_each() -> void:
	DirAccess.remove_absolute(path)
	TranslationServer.set_locale("en")


## A store past the first boards, so the app opens on the home page.
func _solve_first(count: int) -> void:
	var store := GameStore.new(path)
	for i in count:
		store.solve_trail(i, i % 2 == 0)


func _app(size := Vector2i(720, 1280), build: StringName = &"play") -> App:
	var viewport: SubViewport = autofree(SubViewport.new())
	viewport.size = size
	add_child(viewport)
	var app: App = load("res://src/screen/app.tscn").instantiate()
	app.store_path = path
	app.store_override = build
	app.instant_win = true
	app.today_source = func() -> int: return _day
	viewport.add_child(app)
	return app


func _solve(app: App) -> void:
	var s := app.play_page().state()
	for cell in s.field.n * s.field.n:
		while s.masks[cell] != s.field.solution[cell] and not s.is_solved():
			app.play_page().tap(cell)


func _button(node: Node, text: String) -> Button:
	for b: Button in node.find_children("*", "Button", true, false):
		if b.text == text and b.is_visible_in_tree():
			return b
	return null


func _press(node: Node, text: String) -> void:
	var b := _button(node, text)
	assert_not_null(b, "a button that says '%s'" % text)
	if b:
		b.pressed.emit()


func _texts(node: Node) -> String:
	var out := PackedStringArray()
	for child in node.find_children("*", "", true, false):
		if child is Label or child is Button:
			out.append(child.text)
	return "\n".join(out)
