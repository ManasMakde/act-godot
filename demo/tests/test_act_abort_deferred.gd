extends GutTest


# 1. Does abort deferred work?
# 2. Does abort deferred fail without theater?
# 3. Does abort deferred not immediately abort the act?
# 4. Does abort deferred combined tick flags fire once only for whichever comes first?
# 5. Does cancel abort deferred work?


func test_abort_deferred_works():  # 1

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)


	# Physics tick deferred abort
	var physics_act := Utilities.WaitInfiniAct.new()
	physics_act.init("Physics Act", theater)
	physics_act.perform()
	physics_act.abort_deferred(Act.TickFlags.PHYSICS_TICK)

	await wait_physics_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_false(physics_act.is_performing(), "Physics: Act did not abort after physics tick!")
	assert_true(physics_act.get_outcome() == Act.Outcome.INTERRUPTED, "Physics: Act outcome is not 'Interrupted' after deferred abort! Outcome=" + str(physics_act.get_outcome()))


	# Tick deferred abort
	var tick_act := Utilities.WaitInfiniAct.new()
	tick_act.init("Tick Act", theater)
	tick_act.perform()
	tick_act.abort_deferred(Act.TickFlags.TICK)

	await wait_process_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_false(tick_act.is_performing(), "Tick: Act did not abort after tick!")
	assert_true(tick_act.get_outcome() == Act.Outcome.INTERRUPTED, "Tick: Act outcome is not 'Interrupted' after deferred abort! Outcome=" + str(tick_act.get_outcome()))


	theater.queue_free()
func test_abort_defer_without_theater():  # 2

	# Perform Act
	var act := Utilities.WaitInfiniAct.new()
	act.init("Test Act")
	act.perform()
	act.abort_deferred()

	await wait_process_frames(1)
	await wait_process_frames(1)
	await wait_physics_frames(1)
	await wait_physics_frames(1)


	# Assertions
	assert_true(act.is_performing(), "Act aborted despite missing theater!")
	assert_true(act.get_outcome() == Act.Outcome.PENDING, "Act outcome changed despite missing theater! Outcome=" + str(act.get_outcome()))
func test_abort_deferred_does_not_immediately_abort():  # 3

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)


	# Perform Act
	var act := Utilities.WaitInfiniAct.new()
	act.init("Test Act", theater)
	act.perform()
	act.abort_deferred(Act.TickFlags.PHYSICS_TICK)


	# Assertions
	assert_true(act.is_performing(), "Act aborted immediately despite being deferred!")
	assert_true(act.get_outcome() == Act.Outcome.PENDING, "Act outcome changed immediately despite being deferred! Outcome=" + str(act.get_outcome()))


	theater.queue_free()
	await wait_process_frames(1)
func test_abort_deferred_combined_flags_fire_on_first_and_clear_other():  # 4

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)


	# Tick and PhysicsTick combo
	var act := Utilities.WaitInfiniAct.new()
	act.init("Test Act", theater)
	act.perform()
	act.abort_deferred(Act.TickFlags.TICK | Act.TickFlags.PHYSICS_TICK)

	await wait_physics_frames(1)

	var performing_after_physics_tick := act.is_performing()


	# Reperform so a second abort would be visible
	act.perform()

	await wait_process_frames(1)

	var performing_after_tick := act.is_performing()


	# Assertions
	assert_false(performing_after_physics_tick, "Tick|PhysicsTick: Act did not abort on first tick type to fire!")
	assert_true(act.get_perform_count() == 2, "Tick|PhysicsTick: Act did not reperform after abort! Perform Count=" + str(act.get_perform_count()))
	assert_true(performing_after_tick, "Tick|PhysicsTick: Act aborted again on second tick type despite being cleared!")


	theater.queue_free()
func test_cancel_abort_deferred_works():  # 5

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)


	# Physics deferred abort cancelled
	var physics_act := Utilities.WaitInfiniAct.new()
	physics_act.init("Physics Act", theater)
	physics_act.perform()
	physics_act.abort_deferred(Act.TickFlags.PHYSICS_TICK)
	physics_act.cancel_abort_deferred()

	await wait_physics_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(physics_act.is_performing(), "Physics: Act aborted despite deferred abort being cancelled!")
	assert_true(physics_act.get_outcome() == Act.Outcome.PENDING, "Physics: Act outcome changed despite deferred abort being cancelled! Outcome=" + str(physics_act.get_outcome()))


	# Tick deferred abort cancelled
	var tick_act := Utilities.WaitInfiniAct.new()
	tick_act.init("Tick Act", theater)
	tick_act.perform()
	tick_act.abort_deferred(Act.TickFlags.TICK)
	tick_act.cancel_abort_deferred()

	await wait_process_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(tick_act.is_performing(), "Tick: Act aborted despite deferred abort being cancelled!")
	assert_true(tick_act.get_outcome() == Act.Outcome.PENDING, "Tick: Act outcome changed despite deferred abort being cancelled! Outcome=" + str(tick_act.get_outcome()))


	theater.queue_free()
