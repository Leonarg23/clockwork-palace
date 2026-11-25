# The pure-logic smoke test: proves GUT runs from the CLI, gives phase 4 an exit code.
extends "res://addons/gut/test.gd"


func test_smoke():
	assert_eq(1 + 1, 2, "smoke")
