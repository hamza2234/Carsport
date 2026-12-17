class_name QuestionRow
extends Node3D
## A row of three gates (one per lane) for a single question.

var gates: Array = []
var question: Dictionary = {}
var state := 0  # 0 = pending, 1 = resolved, 2 = empty
var prompted := false
var index := -1
var hidden := false
var revealed := false


func setup(q: Dictionary, madd_color: Color, question_index: int) -> void:
	clear()
	question = q
	index = question_index
	state = 0
	prompted = false
	revealed = not bool(q.get("hidden", false))
	hidden = not revealed
	visible = true
	var options: Array = q.get("options", [])
	for i in 3:
		var gate := Gate.new()
		gate.name = "Gate%d" % i
		add_child(gate)
		gate.build(options[i] if i < options.size() else {}, i, madd_color)
		if hidden:
			gate.hide_label()
		gates.append(gate)
	var shared := 210
	for i in gates.size():
		var opt: Dictionary = options[i] if i < options.size() else {}
		shared = mini(shared, (gates[i] as Gate).label_size_for(String(opt.get("text", ""))))
	for g in gates:
		(g as Gate).apply_label_size(shared)


func reveal() -> void:
	if revealed:
		return
	revealed = true
	hidden = false
	for g in gates:
		if is_instance_valid(g):
			g.reveal_label()


func clear() -> void:
	for g in gates:
		if is_instance_valid(g):
			g.queue_free()
	gates.clear()


func gate_for_lane(lane: int) -> Gate:
	if lane < 0 or lane >= gates.size():
		return null
	return gates[lane]


func correct_gate() -> Gate:
	for g in gates:
		if g.is_correct:
			return g
	return null


func correct_lane() -> int:
	for i in gates.size():
		if gates[i].is_correct:
			return i
	return -1


func hide_row() -> void:
	state = 2
	visible = false
	clear()
