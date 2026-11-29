extends GutTest


# 1. Does perform deferred work?
# 2. Does perform deferred fail without theater?
# 3. Does perform deferred not immediately perform the act?
# 4. Does act perform once when deferred twice?
# 5. Does perform deferred combined tick flags fire once only for whichever comes first?
# 6. Does perform deferred with tick flag as none do nothing?
# 7. Does cancel perform deferred work?

# 8. Does perform deferred succeed from on_pre_setup?
# 9. Does perform deferred succeed from on_post_setup?
# 10. Does reperform deferred succeed from on_perform_start?
# 11. Does reperform deferred succeed from on_pre_prologue?
# 12. Does reperform deferred succeed from on_prologue_complete?
# 13. Does reperform deferred succeed from on_post_prologue?
# 14. Does reperform deferred succeed from on_pre_enter?
# 15. Does reperform deferred succeed from on_post_enter?
# 16. Does reperform deferred succeed from on_pre_tick?
# 17. Does reperform deferred succeed from on_post_tick?
# 18. Does reperform deferred succeed from on_pre_physics_tick?
# 19. Does reperform deferred succeed from on_post_physics_tick?
# 20. Does reperform deferred succeed from on_pre_exit?
# 21. Does reperform deferred succeed from on_post_exit?
# 22. Does perform deferred succeed from on_perform_end?
# 23. Does reperform deferred fail from on_pre_cleanup?
# 24. Does reperform deferred fail from on_post_cleanup?
# 25. Does perform deferred succeed from on_enable_changed?
# 26. Does perform deferred succeed from on_block_changed?


func test_perform_deferred_works():  # 1

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)


	# Physics Tick Deferr Perform Act
	var physics_act := Act.new()
	physics_act.init("Test Physics Act", theater)
	physics_act.perform_deferred(Act.TickFlags.PHYSICS_TICK)
	await wait_physics_frames(1)
	await wait_process_frames(1)


	# Tick Deferr Perform Act
	var tick_act := Act.new()
	tick_act.init("Test Tick Act", theater)
	tick_act.perform_deferred(Act.TickFlags.TICK)
	await wait_process_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(physics_act.get_perform_count() == 1, "Deferred act did not perform after physics tick!")
	assert_true(tick_act.get_perform_count() == 1, "Deferred act did not perform after tick!")


	theater.queue_free()
func test_perform_defer_without_theater():  # 2

	# Perform Act
	var act := Utilities.WaitInfiniAct.new()
	act.init("Test Act")
	act.perform_deferred()

	await wait_process_frames(1)
	await wait_process_frames(1)
	await wait_physics_frames(1)
	await wait_physics_frames(1)


	# Assertions
	assert_true(!act.is_performing(), "Act is performing despite deferred performing without theater!")
	assert_true(act.get_perform_count() == 0, "Act performed despite missing theater! Perform Count='" + str(act.get_perform_count()) + "'")
func test_perform_deferred_does_not_immediately_perform():  # 3

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)


	# Perform Act
	var act := Act.new()
	act.init("Test Act", theater)
	act.perform_deferred(Act.TickFlags.PHYSICS_TICK)


	# Assertions
	assert_true(act.get_perform_count() == 0, "Act performed immediately despite being deferred!")


	theater.queue_free()
	await wait_process_frames(1)
func test_performs_once_when_deferred_twice():  # 4

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)


	# Tick Deferred Perform
	var tick_act := Utilities.ReperformableInfiAct.new()
	tick_act.init("Test Act", theater)
	tick_act.perform_deferred(Act.TickFlags.TICK)
	tick_act.perform_deferred(Act.TickFlags.TICK)
	await wait_process_frames(1)
	await wait_process_frames(1)

	var tick_deferred_count := tick_act.get_perform_count()


	# Physics Deferred Perform
	var physics_act := Utilities.ReperformableInfiAct.new()
	physics_act.init("Test Act", theater)
	physics_act.perform_deferred(Act.TickFlags.PHYSICS_TICK)
	physics_act.perform_deferred(Act.TickFlags.PHYSICS_TICK)
	await wait_physics_frames(1)
	await wait_process_frames(1)

	var physics_tick_deferred_count := physics_act.get_perform_count()


	# Assertions
	assert_true(tick_deferred_count == 1, "Act did not perform once despite being deferred twice! Count=" + str(tick_deferred_count))
	assert_true(physics_tick_deferred_count == 1, "Act did not perform once despite being deferred twice! Count=" + str(physics_tick_deferred_count))


	theater.queue_free()
func test_perform_deferred_combined_flags_fire_on_first_and_clear_other():  # 5

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)


	# Tick and PhysicsTick combo
	var act := Act.new()
	act.init("Test Act", theater)
	act.perform_deferred(Act.TickFlags.TICK | Act.TickFlags.PHYSICS_TICK)

	await wait_physics_frames(1)

	var perform_count_after_physics_tick := act.get_perform_count()

	await wait_process_frames(1)

	var perform_count_after_tick := act.get_perform_count()


	# Assertions
	assert_true(perform_count_after_physics_tick == 1, "Tick|PhysicsTick: Act did not perform on first tick type to fire! Perform Count=" + str(perform_count_after_physics_tick))
	assert_true(perform_count_after_tick == 1, "Tick|PhysicsTick: Act performed again on second tick type despite being cleared! Perform Count=" + str(perform_count_after_tick))


	theater.queue_free()
func test_perform_deferred_with_none_flag_does_nothing():  # 6

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)


	# Perform Act
	var act := Act.new()
	act.init("Test Act", theater)
	act.perform_deferred(Act.TickFlags.NONE)
	await wait_physics_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(act.get_perform_count() == 0, "Act performed despite tick flag being none!")


	theater.queue_free()

func test_cancel_perform_deferred_works():  # 7

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)


	# Physics deferred perform cancelled
	var physics_act := Act.new()
	physics_act.init("Physics Act", theater)
	physics_act.perform_deferred(Act.TickFlags.PHYSICS_TICK)
	physics_act.cancel_perform_deferred()

	await wait_physics_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(physics_act.get_perform_count() == 0, "Physics: Act performed despite deferred perform being cancelled! Perform Count=" + str(physics_act.get_perform_count()))


	# Tick deferred perform cancelled
	var tick_act := Act.new()
	tick_act.init("Tick Act", theater)
	tick_act.perform_deferred(Act.TickFlags.TICK)
	tick_act.cancel_perform_deferred()

	await wait_process_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(tick_act.get_perform_count() == 0, "Tick: Act performed despite deferred perform being cancelled! Perform Count=" + str(tick_act.get_perform_count()))


	theater.queue_free()
func test_perform_deferred_from_on_pre_setup():  # 8

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)


	# Perform Act
	var act := Act.new()
	act.on_pre_setup.connect(func(a):
		a.perform_deferred()
	)
	act.init("Test Act", theater)

	await wait_process_frames(1)
	await wait_physics_frames(1)


	# Assertions
	assert_true(act.get_perform_count() == 1, "Act did not perform deferred from on_pre_setup! Perform Count=" + str(act.get_perform_count()))


	theater.queue_free()
	await wait_process_frames(1)
func test_perform_deferred_from_on_post_setup():  # 9

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)


	# Perform Act
	var act := Act.new()
	act.on_post_setup.connect(func(a):
		a.perform_deferred()
	)
	act.init("Test Act", theater)

	await wait_process_frames(1)
	await wait_physics_frames(1)


	# Assertions
	assert_true(act.get_perform_count() == 1, "Act did not perform deferred from on_post_setup! Perform Count=" + str(act.get_perform_count()))


	theater.queue_free()
	await wait_process_frames(1)
func test_perform_deferred_from_on_perform_start():  # 10

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)


	# Perform Act
	var act := Act.new()
	act.on_perform_start.connect(func(a):
		if(act.get_perform_count() <= 2):
			a.perform_deferred()
	)
	act.init("Test Act", theater)
	act.perform()


	await wait_physics_frames(1)
	await wait_process_frames(1)

	await wait_physics_frames(1)
	await wait_process_frames(1)

	await wait_physics_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(act.get_perform_count() == 3, "Act did not reperform deferred thrice from on_perform_start! Perform Count=" + str(act.get_perform_count()))

	theater.queue_free()
func test_perform_deferred_from_on_pre_prologue():  # 11

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)


	# Prologue act so the prologue signal actually fires
	var prologue_act := Utilities.ReperformableAct.new()
	prologue_act.init("Prologue Act")


	# Perform Act
	var act := Utilities.ReperformableAct.new()
	act.prologue = func(_a): return [[prologue_act]]
	act.on_pre_prologue.connect(func(a):
		if(act.get_perform_count() <= 2):
			a.perform_deferred()
	)
	act.init("Test Act", theater)
	act.perform()


	await wait_physics_frames(1)
	await wait_process_frames(1)

	await wait_physics_frames(1)
	await wait_process_frames(1)

	await wait_physics_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(act.get_perform_count() == 3, "Act did not reperform deferred thrice from on_pre_prologue! Perform Count=" + str(act.get_perform_count()))


	theater.queue_free()
func test_perform_deferred_from_on_prologue_complete():  # 12

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)


	# Prologue act
	var prologue1_act := Utilities.ReperformableAct.new()
	prologue1_act.init("Prologue 1 Act")

	var prologue2_act := Utilities.ReperformableAct.new()
	prologue2_act.init("Prologue 2 Act")


	# Perform Act
	var act := Utilities.ReperformableAct.new()
	act.prologue = func(_a): return [[prologue1_act, prologue2_act]]
	act.on_prologue_complete.connect(func(_a, _p_a, p_o):
		if(p_o != Act.Outcome.SUCCESS):
			return

		if(act.get_perform_count() <= 2):
			act.perform_deferred()
	)
	act.init("Test Act", theater)
	act.perform()


	await wait_physics_frames(1)
	await wait_process_frames(1)

	await wait_physics_frames(1)
	await wait_process_frames(1)

	await wait_physics_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(act.get_perform_count() == 3, "Act did not reperform deferred thrice from on_pre_prologue! Perform Count=" + str(act.get_perform_count()))


	theater.queue_free()
func test_perform_deferred_from_on_post_prologue():  # 13

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)


	# Prologue act so the prologue signal actually fires
	var prologue_act := Utilities.ReperformableAct.new()
	prologue_act.init("Prologue Act")


	# Perform Act
	var act := Utilities.ReperformableAct.new()
	act.prologue = func(_a): return [[prologue_act]]
	act.on_post_prologue.connect(func(_a):
		if(act.get_perform_count() <= 2):
			act.perform_deferred()
	)
	act.init("Test Act", theater)
	act.perform()


	await wait_physics_frames(1)
	await wait_process_frames(1)

	await wait_physics_frames(1)
	await wait_process_frames(1)

	await wait_physics_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(act.get_perform_count() == 3, "Act did not reperform deferred thrice from on_post_prologue! Perform Count=" + str(act.get_perform_count()))


	theater.queue_free()
func test_perform_deferred_from_on_pre_enter():  # 14

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)


	# Perform Act
	var act := Utilities.ReperformableAct.new()
	act.on_pre_enter.connect(func(a):
		if(act.get_perform_count() <= 2):
			a.perform_deferred()
	)
	act.init("Test Act", theater)
	act.perform()


	await wait_physics_frames(1)
	await wait_process_frames(1)

	await wait_physics_frames(1)
	await wait_process_frames(1)

	await wait_physics_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(act.get_perform_count() == 3, "Act did not reperform deferred thrice from on_pre_enter! Perform Count=" + str(act.get_perform_count()))


	theater.queue_free()
func test_perform_deferred_from_on_post_enter():  # 15

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)


	# Perform Act
	var act := Utilities.ReperformableAct.new()
	act.on_post_enter.connect(func(a):
		if(act.get_perform_count() <= 2):
			a.perform_deferred()
	)
	act.init("Test Act", theater)
	act.perform()


	await wait_physics_frames(1)
	await wait_process_frames(1)

	await wait_physics_frames(1)
	await wait_process_frames(1)

	await wait_physics_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(act.get_perform_count() == 3, "Act did not reperform deferred thrice from on_post_enter! Perform Count=" + str(act.get_perform_count()))


	theater.queue_free()
func test_perform_deferred_from_on_pre_tick():  # 16

	# Real theater needed to drive ticks
	var theater := Theater.new()
	add_child_autofree(theater)


	# Perform Act
	var act := Utilities.ReperformableInfiAct.new()
	act.override_tick_flag = Act.TickFlags.TICK
	act.on_pre_tick.connect(func(a):
		if(act.get_perform_count() <= 2):
			a.perform_deferred(Act.TickFlags.TICK)
	)
	act.init("Test Act", theater)
	act.perform()


	await wait_physics_frames(1)
	await wait_process_frames(1)

	await wait_physics_frames(1)
	await wait_process_frames(1)

	await wait_physics_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(act.get_perform_count() == 3, "Act did not reperform deferred thrice from on_pre_tick! Perform Count=" + str(act.get_perform_count()))


	# Cleanup
	theater.queue_free()
func test_perform_deferred_from_on_post_tick():  # 17

	# Real theater needed to drive ticks
	var theater := Theater.new()
	add_child_autofree(theater)


	# Perform Act
	var act := Utilities.ReperformableInfiAct.new()
	act.override_tick_flag = Act.TickFlags.TICK
	act.on_post_tick.connect(func(a):
		if(act.get_perform_count() <= 2):
			a.perform_deferred(Act.TickFlags.TICK)
	)
	act.init("Test Act", theater)
	act.perform()


	await wait_physics_frames(1)
	await wait_process_frames(1)

	await wait_physics_frames(1)
	await wait_process_frames(1)

	await wait_physics_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(act.get_perform_count() == 3, "Act did not reperform deferred thrice from on_post_tick! Perform Count=" + str(act.get_perform_count()))


	# Cleanup
	theater.queue_free()
func test_perform_deferred_from_on_pre_physics_tick():  # 18

	# Real theater needed to drive ticks
	var theater := Theater.new()
	add_child_autofree(theater)


	# Perform Act
	var act := Utilities.ReperformableInfiAct.new()
	act.override_tick_flag = Act.TickFlags.PHYSICS_TICK
	act.on_pre_physics_tick.connect(func(a):
		if(act.get_perform_count() <= 2):
			a.perform_deferred(Act.TickFlags.PHYSICS_TICK)
	)
	act.init("Test Act", theater)
	act.perform()


	await wait_physics_frames(1)
	await wait_process_frames(1)

	await wait_physics_frames(1)
	await wait_process_frames(1)

	await wait_physics_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(act.get_perform_count() == 3, "Act did not reperform deferred thrice from on_pre_physics_tick! Perform Count=" + str(act.get_perform_count()))


	# Cleanup
	theater.queue_free()
func test_perform_deferred_from_on_post_physics_tick():  # 19

	# Real theater needed to drive ticks
	var theater := Theater.new()
	add_child_autofree(theater)


	# Perform Act
	var act := Utilities.ReperformableInfiAct.new()
	act.override_tick_flag = Act.TickFlags.PHYSICS_TICK
	act.on_post_physics_tick.connect(func(a):
		if(act.get_perform_count() <= 2):
			a.perform_deferred(Act.TickFlags.PHYSICS_TICK)
	)
	act.init("Test Act", theater)
	act.perform()


	await wait_physics_frames(1)
	await wait_process_frames(1)

	await wait_physics_frames(1)
	await wait_process_frames(1)

	await wait_physics_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(act.get_perform_count() == 3, "Act did not reperform deferred thrice from on_post_physics_tick! Perform Count=" + str(act.get_perform_count()))


	# Cleanup
	theater.queue_free()
func test_perform_deferred_from_on_pre_exit():  # 20

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)


	# Perform Act
	var act := Utilities.ReperformableAct.new()
	act.on_pre_exit.connect(func(a):
		if(act.get_perform_count() <= 2):
			a.perform_deferred()
	)
	act.init("Test Act", theater)
	act.perform()


	await wait_physics_frames(1)
	await wait_process_frames(1)

	await wait_physics_frames(1)
	await wait_process_frames(1)

	await wait_physics_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(act.get_perform_count() == 3, "Act did not reperform deferred thrice from on_pre_exit! Perform Count=" + str(act.get_perform_count()))


	theater.queue_free()
func test_perform_deferred_from_on_post_exit():  # 21

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)


	# Perform Act
	var act := Utilities.ReperformableAct.new()
	act.on_post_exit.connect(func(a):
		if(act.get_perform_count() <= 2):
			a.perform_deferred()
	)
	act.init("Test Act", theater)
	act.perform()


	await wait_physics_frames(1)
	await wait_process_frames(1)

	await wait_physics_frames(1)
	await wait_process_frames(1)

	await wait_physics_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(act.get_perform_count() == 3, "Act did not reperform deferred thrice from on_post_exit! Perform Count=" + str(act.get_perform_count()))


	theater.queue_free()
func test_perform_deferred_from_on_perform_end():  # 22

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)


	# Perform Act
	var act := Utilities.ReperformableAct.new()
	act.on_perform_end.connect(func(a):
		if(act.get_perform_count() <= 2):
			a.perform_deferred()
	)
	act.init("Test Act", theater)
	act.perform()


	await wait_physics_frames(1)
	await wait_process_frames(1)

	await wait_physics_frames(1)
	await wait_process_frames(1)

	await wait_physics_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(act.get_perform_count() == 3, "Act did not reperform deferred thrice from on_perform_end! Perform Count=" + str(act.get_perform_count()))

	theater.queue_free()
func test_perform_deferred_from_on_pre_cleanup():  # 23

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)


	# Perform Act
	var act := Utilities.ReperformableAct.new()
	act.on_pre_cleanup.connect(func(a):
		a.perform_deferred()
	)
	act.init("Test Act", theater)
	act.deinit()

	await wait_physics_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(act.get_perform_count() == 0, "Act performed from on_pre_cleanup! Perform Count=" + str(act.get_perform_count()))

	theater.queue_free()
func test_perform_deferred_from_on_post_cleanup():  # 24

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)


	# Perform Act
	var act := Utilities.ReperformableAct.new()
	act.on_post_cleanup.connect(func(a):
		a.perform_deferred()
	)
	act.init("Test Act", theater)
	act.deinit()


	await wait_physics_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(act.get_perform_count() == 0, "Act performed from on_post_cleanup! Perform Count=" + str(act.get_perform_count()))

	theater.queue_free()
func test_perform_deferred_from_on_enable_changed():  # 25

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)


	# Perform Act
	var act := Act.new()
	act.on_enable_changed.connect(func(a, _new_enabled):
		if(act.get_perform_count() <= 2):
			a.perform_deferred()
	)
	act.init("Test Act", theater)


	# Toggle with a wait between each, so all deferred performs should happen before next toggle
	act.set_enabled(false)
	await wait_physics_frames(1)
	await wait_process_frames(1)
	act.set_enabled(true)
	await wait_physics_frames(1)
	await wait_process_frames(1)
	act.set_enabled(false)
	await wait_physics_frames(1)
	await wait_process_frames(1)
	act.set_enabled(true)
	await wait_physics_frames(1)
	await wait_process_frames(1)
	act.set_enabled(false)
	await wait_physics_frames(1)
	await wait_process_frames(1)
	act.set_enabled(true)
	await wait_physics_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(act.get_perform_count() == 3, "Act did not reperform deferred thrice from on_enable_changed! Perform Count=" + str(act.get_perform_count()))


	theater.queue_free()
func test_perform_deferred_from_on_block_changed():  # 26

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)


	# Perform Act
	var act := Act.new()
	act.on_block_changed.connect(func(a, _by_act, _block_type, _did_block):
		if(act.get_perform_count() <= 2):
			a.perform_deferred()
	)
	act.init("Test Act", theater)


	var blocker := Utilities.ReperformableAct.new()
	blocker.init("Blocker Act")
	blocker.block = func(_a): return {act: Act.BlockType.PERSISTENT}


	# Toggle with a wait between each, so all deferred performs should happen before next toggle
	blocker.perform()
	await wait_physics_frames(1)
	await wait_process_frames(1)
	blocker.abort()
	await wait_physics_frames(1)
	await wait_process_frames(1)
	blocker.perform()
	await wait_physics_frames(1)
	await wait_process_frames(1)
	blocker.abort()
	await wait_physics_frames(1)
	await wait_process_frames(1)
	blocker.perform()
	await wait_physics_frames(1)
	await wait_process_frames(1)
	blocker.abort()
	await wait_physics_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(act.get_perform_count() == 3, "Act did not reperform deferred thrice from on_block_changed! Perform Count=" + str(act.get_perform_count()))


	theater.queue_free()
