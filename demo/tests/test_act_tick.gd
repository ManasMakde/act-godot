extends GutTest


# 1. Are all "pre tick" & "post tick" signals being broadcasted with correct arguments?
# 2. Are all tick() methods being invoked?
# 3. Is ticking not being invoked when tick flag is set to none?
# 4. Does ticking fail if not theater is assigned?


func test_on_pre_and_post_tick():  # 1

	# Tick (arrays so lambdas can modify them)
	var was_pre_tick_invoked := [false]
	var pre_tick_arg1 := [null]
	var was_post_tick_invoked := [false]
	var post_tick_arg1 := [null]

	var tick_theater := Theater.new()
	tick_theater.name = "Test Theater"
	add_child_autofree(tick_theater)
	var tick_act := Utilities.TickAct.new()
	tick_act.on_pre_tick.connect(func(a):
		was_pre_tick_invoked[0] = true
		pre_tick_arg1[0] = a
	)
	tick_act.on_post_tick.connect(func(a):
		was_post_tick_invoked[0] = true
		post_tick_arg1[0] = a
	)
	tick_act.init("Test Act", tick_theater)
	tick_act.perform()

	await wait_process_frames(1)

	# Assertions
	assert_true(was_pre_tick_invoked[0], "on_pre_tick not invoked!")
	assert_true(pre_tick_arg1[0] == tick_act, "on_pre_tick first argument is invalid! Arg1='" + str(pre_tick_arg1[0]) + "'")
	assert_true(was_post_tick_invoked[0], "on_post_tick not invoked!")
	assert_true(post_tick_arg1[0] == tick_act, "on_post_tick first argument is invalid! Arg1='" + str(post_tick_arg1[0]) + "'")


	# PhysicsTick (arrays so lambdas can modify them)
	var was_pre_physics_tick_invoked := [false]
	var pre_physics_tick_arg1 := [null]
	var was_post_physics_tick_invoked := [false]
	var post_physics_tick_arg1 := [null]

	var physics_theater := Theater.new()
	physics_theater.name = "Test Theater"
	add_child_autofree(physics_theater)
	var physics_act := Utilities.PhysicsTickAct.new()
	physics_act.on_pre_physics_tick.connect(func(a):
		was_pre_physics_tick_invoked[0] = true
		pre_physics_tick_arg1[0] = a
	)
	physics_act.on_post_physics_tick.connect(func(a):
		was_post_physics_tick_invoked[0] = true
		post_physics_tick_arg1[0] = a
	)
	physics_act.init("Test Act", physics_theater)
	physics_act.perform()

	await wait_physics_frames(1)

	# Assertions
	assert_true(was_pre_physics_tick_invoked[0], "on_pre_physics_tick not invoked!")
	assert_true(pre_physics_tick_arg1[0] == physics_act, "on_pre_physics_tick first argument is invalid! Arg1='" + str(pre_physics_tick_arg1[0]) + "'")
	assert_true(was_post_physics_tick_invoked[0], "on_post_physics_tick not invoked!")
	assert_true(post_physics_tick_arg1[0] == physics_act, "on_post_physics_tick first argument is invalid! Arg1='" + str(post_physics_tick_arg1[0]) + "'")
func test_tick():  # 2

	# Tick
	var tick_theater := Theater.new()
	tick_theater.name = "Test Theater"
	add_child_autofree(tick_theater)
	var tick_act := Utilities.TickAct.new()
	tick_act.init("Test Act", tick_theater)
	tick_act.perform()

	await wait_process_frames(1)

	# Assertions
	assert_true(1 <= tick_act.call_count, "tick() not invoked! Call count='" + str(tick_act.call_count) + "'")


	# PhysicsTick
	var physics_theater := Theater.new()
	physics_theater.name = "Test Theater"
	add_child_autofree(physics_theater)
	var physics_act := Utilities.PhysicsTickAct.new()
	physics_act.init("Test Act", physics_theater)
	physics_act.perform()

	await wait_physics_frames(1)

	# Assertions
	assert_true(1 <= physics_act.call_count, "physics_tick() not invoked! Call count='" + str(physics_act.call_count) + "'")
func test_tick_with_flag_none():  # 3

	# Prerequisites (arrays so lambdas can modify them)
	var was_pre_tick_invoked := [false]
	var was_pre_physics_tick_invoked := [false]

	# Perform Act
	var theater := Theater.new()
	theater.name = "Test Theater"
	add_child_autofree(theater)
	var act := Utilities.NoneTickAct.new()
	act.on_pre_tick.connect(func(_a): was_pre_tick_invoked[0] = true)
	act.on_pre_physics_tick.connect(func(_a): was_pre_physics_tick_invoked[0] = true)
	act.init("Test Act", theater)
	act.perform()

	await wait_physics_frames(1)
	await wait_process_frames(1)

	# Assertions
	assert_true(act.get_status() == Act.Status.NONE, "Act status is not 'None' despite TickFlags.NONE! Status='" + str(act.get_status()) + "'")
	assert_false(was_pre_tick_invoked[0], "on_pre_tick invoked despite TickFlags.NONE!")
	assert_false(was_pre_physics_tick_invoked[0], "on_pre_physics_tick invoked despite TickFlags.NONE!")
func test_tick_without_theater():  # 4

	# Tick type
	var tick_act := Utilities.TickAct.new()
	tick_act.init("Test Act")
	tick_act.perform()

	var tick_act_status := tick_act.get_status()

	# Assertions
	assert_true(tick_act_status == Act.Status.ENTERING, "Act did not stay 'Entering' when ticking without theater! Status='" + str(tick_act_status) + "'")
	assert_true(tick_act.call_count == 0, "tick() invoked despite missing theater! Call count='" + str(tick_act.call_count) + "'")


	# PhysicsTick type
	var physics_act := Utilities.PhysicsTickAct.new()
	physics_act.init("Test Act")
	physics_act.perform()

	var physics_act_status := physics_act.get_status()

	# Assertions
	assert_true(physics_act_status == Act.Status.ENTERING, "Act did not stay 'Entering' when physics ticking without theater! Status='" + str(physics_act_status) + "'")
	assert_true(physics_act.call_count == 0, "physics_tick() invoked despite missing theater! Call count='" + str(physics_act.call_count) + "'")
