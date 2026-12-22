class_name LogicStep
extends RefCounted
## One thing a person can work out: this piece goes only one way.

var cell: int
## 1 what is around it, 2 loops and cut-off parts, 3 trying a position out.
var technique: int
## BORDER, NEIGHBOUR, LOOP, SEAL or TRY.
var reason: StringName
## The pieces that explain it.
var because: PackedInt32Array
