extends GutTest


# 1. Does retry deferred work?
# 2. Does retry deferred fail without theater?
# 3. Does retry deferred not immediately retry the act?
# 4. Does act retry once when deferred twice?
# 5. Does retry deferred combined tick flags fire once only for whichever comes first?
# 6. Does cancel retry deferred work?


# Checks epilogue survived the retry
func _assert_epilogue_kept(p_act: Act, e_act: Act, prefix: String = ""):
	# assert_true(p_act._epilogue_groups.has(e_act), prefix + "Prologue act lost its epilogue after retry! Epilogue count=" + str(p_act._epilogue_groups.size()))
	assert_true(e_act.is_performing(), prefix + "Epilogue act stopped performing after prologue retried!")
	assert_true(e_act.get_status() == Act.Status.PROLOGUING, prefix + "Epilogue act did not stay 'Prologuing' after prologue retried! Status=" + str(e_act.get_status()))
	assert_true(e_act.get_perform_count() == 1, prefix + "Epilogue act performed again after prologue retried! Perform Count=" + str(e_act.get_perform_count()))


func test_retry_deferred_works():  # 1

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)


	# Physics tick deferred retry
	var physics_p_act := Utilities.WaitInfiniAct.new()
	physics_p_act.init("Physics Prologue Act", theater)

	var physics_main_act := Utilities.WaitInfiniAct.new()
	physics_main_act.prologue = func(_a): return [[physics_p_act]]
	physics_main_act.init("Physics Main Act", theater)
	physics_main_act.perform()

	physics_p_act.retry_deferred(Act.TickFlags.PHYSICS_TICK)
	await wait_physics_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(physics_p_act.get_perform_count() == 2, "Physics: Act did not retry after physics tick! Perform Count=" + str(physics_p_act.get_perform_count()))
	assert_true(physics_p_act.get_status() == Act.Status.ENTERING, "Physics: Act did not re enter after retrying! Status=" + str(physics_p_act.get_status()))
	_assert_epilogue_kept(physics_p_act, physics_main_act, "Physics: ")


	# Tick deferred retry
	var tick_p_act := Utilities.WaitInfiniAct.new()
	tick_p_act.init("Tick Prologue Act", theater)

	var tick_main_act := Utilities.WaitInfiniAct.new()
	tick_main_act.prologue = func(_a): return [[tick_p_act]]
	tick_main_act.init("Tick Main Act", theater)
	tick_main_act.perform()

	tick_p_act.retry_deferred(Act.TickFlags.TICK)
	await wait_process_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(tick_p_act.get_perform_count() == 2, "Tick: Act did not retry after tick! Perform Count=" + str(tick_p_act.get_perform_count()))
	assert_true(tick_p_act.get_status() == Act.Status.ENTERING, "Tick: Act did not re enter after retrying! Status=" + str(tick_p_act.get_status()))
	_assert_epilogue_kept(tick_p_act, tick_main_act, "Tick: ")


	theater.queue_free()
func test_retry_defer_without_theater():  # 2

	# Perform Acts
	var p_act := Utilities.WaitInfiniAct.new()
	p_act.init("Prologue Act")

	var main_act := Utilities.WaitInfiniAct.new()
	main_act.prologue = func(_a): return [[p_act]]
	main_act.init("Main Act")
	main_act.perform()

	p_act.retry_deferred()

	await wait_process_frames(1)
	await wait_process_frames(1)
	await wait_physics_frames(1)
	await wait_physics_frames(1)


	# Assertions
	assert_true(p_act.get_perform_count() == 1, "Act retried despite missing theater! Perform Count=" + str(p_act.get_perform_count()))
	assert_true(p_act.get_status() == Act.Status.ENTERING, "Act did not stay 'Entering' when retry deferred without theater! Status=" + str(p_act.get_status()))
	_assert_epilogue_kept(p_act, main_act)
func test_retry_deferred_not_immediately_retry():  # 3

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)


	# Perform Acts
	var p_act := Utilities.WaitInfiniAct.new()
	p_act.init("Prologue Act", theater)

	var main_act := Utilities.WaitInfiniAct.new()
	main_act.prologue = func(_a): return [[p_act]]
	main_act.init("Main Act", theater)
	main_act.perform()

	p_act.retry_deferred(Act.TickFlags.PHYSICS_TICK)


	# Assertions
	assert_true(p_act.get_perform_count() == 1, "Act retried immediately despite being deferred! Perform Count=" + str(p_act.get_perform_count()))
	_assert_epilogue_kept(p_act, main_act)


	theater.queue_free()
	await wait_process_frames(1)
func test_retries_once_when_deferred_twice():  # 4

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)


	# Tick deferred twice
	var tick_p_act := Utilities.WaitInfiniAct.new()
	tick_p_act.init("Tick Prologue Act", theater)

	var tick_main_act := Utilities.WaitInfiniAct.new()
	tick_main_act.prologue = func(_a): return [[tick_p_act]]
	tick_main_act.init("Tick Main Act", theater)
	tick_main_act.perform()

	tick_p_act.retry_deferred(Act.TickFlags.TICK)
	tick_p_act.retry_deferred(Act.TickFlags.TICK)
	await wait_process_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(tick_p_act.get_perform_count() == 2, "Tick: Act did not retry once despite being deferred twice! Perform Count=" + str(tick_p_act.get_perform_count()))
	_assert_epilogue_kept(tick_p_act, tick_main_act, "Tick: ")


	# Physics tick deferred twice
	var physics_p_act := Utilities.WaitInfiniAct.new()
	physics_p_act.init("Physics Prologue Act", theater)

	var physics_main_act := Utilities.WaitInfiniAct.new()
	physics_main_act.prologue = func(_a): return [[physics_p_act]]
	physics_main_act.init("Physics Main Act", theater)
	physics_main_act.perform()

	physics_p_act.retry_deferred(Act.TickFlags.PHYSICS_TICK)
	physics_p_act.retry_deferred(Act.TickFlags.PHYSICS_TICK)
	await wait_physics_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(physics_p_act.get_perform_count() == 2, "Physics: Act did not retry once despite being deferred twice! Perform Count=" + str(physics_p_act.get_perform_count()))
	_assert_epilogue_kept(physics_p_act, physics_main_act, "Physics: ")


	theater.queue_free()
func test_retry_deferred_combined_flags():  # 5

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)


	# Tick and PhysicsTick combo
	var p_act := Utilities.WaitInfiniAct.new()
	p_act.init("Tick Physics Prologue Act", theater)

	var main_act := Utilities.WaitInfiniAct.new()
	main_act.prologue = func(_a): return [[p_act]]
	main_act.init("Tick Physics Main Act", theater)
	main_act.perform()

	p_act.retry_deferred(Act.TickFlags.TICK | Act.TickFlags.PHYSICS_TICK)

	await wait_physics_frames(1)

	var count_after_physics_tick := p_act.get_perform_count()

	await wait_process_frames(1)

	var count_after_tick := p_act.get_perform_count()


	# Assertions
	assert_true(count_after_physics_tick == 2, "Tick|PhysicsTick: Act did not retry on first tick type to fire! Perform Count=" + str(count_after_physics_tick))
	assert_true(count_after_tick == 2, "Tick|PhysicsTick: Act retried again on second tick type despite being cleared! Perform Count=" + str(count_after_tick))
	_assert_epilogue_kept(p_act, main_act, "Tick|PhysicsTick: ")


	theater.queue_free()
func test_cancel_retry_deferred_works():  # 6

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)


	# Physics deferred retry cancelled
	var physics_p_act := Utilities.WaitInfiniAct.new()
	physics_p_act.init("Physics Prologue Act", theater)

	var physics_main_act := Utilities.WaitInfiniAct.new()
	physics_main_act.prologue = func(_a): return [[physics_p_act]]
	physics_main_act.init("Physics Main Act", theater)
	physics_main_act.perform()

	physics_p_act.retry_deferred(Act.TickFlags.PHYSICS_TICK)
	physics_p_act.cancel_retry_deferred()

	await wait_physics_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(physics_p_act.get_perform_count() == 1, "Physics: Act retried despite deferred retry being cancelled! Perform Count=" + str(physics_p_act.get_perform_count()))
	_assert_epilogue_kept(physics_p_act, physics_main_act, "Physics: ")


	# Tick deferred retry cancelled
	var tick_p_act := Utilities.WaitInfiniAct.new()
	tick_p_act.init("Tick Prologue Act", theater)

	var tick_main_act := Utilities.WaitInfiniAct.new()
	tick_main_act.prologue = func(_a): return [[tick_p_act]]
	tick_main_act.init("Tick Main Act", theater)
	tick_main_act.perform()

	tick_p_act.retry_deferred(Act.TickFlags.TICK)
	tick_p_act.cancel_retry_deferred()

	await wait_process_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(tick_p_act.get_perform_count() == 1, "Tick: Act retried despite deferred retry being cancelled! Perform Count=" + str(tick_p_act.get_perform_count()))
	_assert_epilogue_kept(tick_p_act, tick_main_act, "Tick: ")


	theater.queue_free()
