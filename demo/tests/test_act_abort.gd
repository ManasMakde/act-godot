extends GutTest


# 1. Does a performing act stop when abort() is invoked?
# 2. Does abort fail from on_pre_setup?
# 3. Does abort fail from on_post_setup?
# 4. Does abort succeed from on_perform_start?
# 5. Does abort succeed from on_pre_prologue?
# 6. Does abort succeed from on_prologue_complete?
# 7. Does abort succeed from on_post_prologue?
# 8. Does abort succeed from on_pre_enter?
# 9. Does abort succeed from on_post_enter?
# 10. Does abort succeed from on_pre_tick?
# 11. Does abort succeed from on_post_tick?
# 12. Does abort succeed from on_pre_physics_tick?
# 13. Does abort succeed from on_post_physics_tick?
# 14. Does abort fail from on_pre_exit?
# 15. Does abort fail from on_post_exit?
# 16. Does abort succeed from on_perform_end?
# 17. Does abort fail from on_pre_cleanup?
# 18. Does abort fail from on_post_cleanup?
# 19. Does abort succeed from on_enable_changed?
# 20. Does abort succeed from on_block_changed?


func test_abort_stops_performing_act():  # 1

	# Perform Act
	var act := Utilities.ManualFinishAct.new()
	act.init("Test Act")
	act.perform()

	var was_performing := act.is_performing()

	act.abort()


	# Assertions
	assert_true(was_performing, "Act was not performing before abort()!")
	assert_true(!act.is_performing() && act.get_outcome() == Act.Outcome.INTERRUPTED, "Act did not stop on abort()! IsPerforming=" + str(act.is_performing()) + "  Outcome=" + str(act.get_outcome()))
func test_abort_fails_from_on_pre_setup():  # 2

	# Perform Act
	var act := Utilities.ExitAct.new()
	act.on_pre_setup.connect(func(_a): act.abort())
	act.init("Test Act")


	# Assertions
	assert_true(act.call_count == 0 && !act.is_performing(), "Abort from on_pre_setup calling exit()! call_count=" + str(act.call_count) + "  Outcome=" + str(act.get_outcome()))
func test_abort_fails_from_on_post_setup():  # 3

	# Perform Act
	var act := Utilities.ExitAct.new()
	act.on_post_setup.connect(func(_a): act.abort())
	act.init("Test Act")


	# Assertions
	assert_true(act.call_count == 0 && !act.is_performing(), "Abort from on_post_setup calling exit()! call_count=" + str(act.call_count) + "  Outcome=" + str(act.get_outcome()))
func test_abort_succeeds_from_on_perform_start():  # 4

	# Perform Act
	var act := Utilities.EnterAct.new()
	act.on_perform_start.connect(func(_a): act.abort())
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(act.call_count == 0 && act.get_outcome() == Act.Outcome.INTERRUPTED, "Abort from on_perform_start did not cut perform short! call_count=" + str(act.call_count) + "  Outcome=" + str(act.get_outcome()))
func test_abort_succeeds_from_on_pre_prologue():  # 5

	# Perform Act
	var prologue_act := Act.new()
	prologue_act.init("Prologue Act")

	var main_act := Utilities.EnterAct.new()
	main_act.on_pre_prologue.connect(func(_a): main_act.abort())
	main_act.prologue = func(_a): return [[prologue_act]]
	main_act.init("Main Act")

	main_act.perform()


	# Assertions
	assert_true(prologue_act.get_perform_count() == 0 && main_act.call_count == 0 && main_act.get_outcome() == Act.Outcome.INTERRUPTED, "Abort from on_pre_prologue did not cut prologue short! prologue_count=" + str(prologue_act.get_perform_count()) + "  call_count=" + str(main_act.call_count) + "  Outcome=" + str(main_act.get_outcome()))
func test_abort_succeeds_from_on_prologue_complete():  # 6

	# Perform Act
	var prologue_act := Act.new()
	prologue_act.init("Prologue Act")

	var main_act := Utilities.EnterAct.new()
	main_act.prologue = func(_a): return [[prologue_act]]
	main_act.on_prologue_complete.connect(func(_a, _p_act, _outcome): main_act.abort())
	main_act.init("Main Act")

	main_act.perform()


	# Assertions
	assert_true(main_act.call_count == 0 && main_act.get_outcome() == Act.Outcome.INTERRUPTED, "Abort from on_prologue_complete did not cut perform short! call_count=" + str(main_act.call_count) + "  Outcome=" + str(main_act.get_outcome()))
func test_abort_succeeds_from_on_post_prologue():  # 7

	# Perform Act
	var prologue_act := Act.new()
	prologue_act.init("Prologue Act")

	var main_act := Utilities.EnterAct.new()
	main_act.prologue = func(_a): return [[prologue_act]]
	main_act.on_post_prologue.connect(func(_a): main_act.abort())
	main_act.init("Main Act")

	main_act.perform()


	# Assertions
	assert_true(main_act.call_count == 0 && main_act.get_outcome() == Act.Outcome.INTERRUPTED, "Abort from on_post_prologue did not cut perform short! call_count=" + str(main_act.call_count) + "  Outcome=" + str(main_act.get_outcome()))
func test_abort_succeeds_from_on_pre_enter():  # 8

	# Perform Act
	var act := Utilities.EnterAct.new()
	act.on_pre_enter.connect(func(_a): act.abort())
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(act.call_count == 0 && act.get_outcome() == Act.Outcome.INTERRUPTED, "Abort from on_pre_enter did not cut enter() short! call_count=" + str(act.call_count) + "  Outcome=" + str(act.get_outcome()))
func test_abort_succeeds_from_on_post_enter():  # 9

	# Perform Act
	var act := Utilities.EnterAct.new()
	act.on_post_enter.connect(func(_a): act.abort())
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(act.call_count == 1 && act.get_outcome() == Act.Outcome.INTERRUPTED, "Abort from on_post_enter did not override natural outcome! call_count=" + str(act.call_count) + "  Outcome=" + str(act.get_outcome()))
func test_abort_succeeds_from_on_pre_tick():  # 10

	# Perform Act
	var theater := Theater.new()
	add_child_autofree(theater)
	var act := Utilities.TickAct.new()
	act.on_pre_tick.connect(func(_a): act.abort())
	act.init("Test Act", theater)

	act.perform()

	await wait_process_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(act.call_count == 0 && act.get_outcome() == Act.Outcome.INTERRUPTED, "Abort from on_pre_tick did not cut tick() short! call_count=" + str(act.call_count) + "  Outcome=" + str(act.get_outcome()))
func test_abort_succeeds_from_on_post_tick():  # 11

	# Perform Act
	var theater := Theater.new()
	add_child_autofree(theater)
	var act := Utilities.TickAct.new()
	act.on_post_tick.connect(func(_a): act.abort())
	act.init("Test Act", theater)
	act.perform()

	await wait_process_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(act.call_count == 1 && act.get_outcome() == Act.Outcome.INTERRUPTED, "Abort from on_post_tick did not override natural outcome! call_count=" + str(act.call_count) + "  Outcome=" + str(act.get_outcome()))
func test_abort_succeeds_from_on_pre_physics_tick():  # 12

	# Perform Act
	var theater := Theater.new()
	add_child_autofree(theater)
	var act := Utilities.PhysicsTickAct.new()
	act.on_pre_physics_tick.connect(func(_a): act.abort())
	act.init("Test Act", theater)
	act.perform()

	await wait_physics_frames(1)
	await wait_physics_frames(1)


	# Assertions
	assert_true(act.call_count == 0 && act.get_outcome() == Act.Outcome.INTERRUPTED, "Abort from on_pre_physics_tick did not cut physics_tick() short! call_count=" + str(act.call_count) + "  Outcome=" + str(act.get_outcome()))
func test_abort_succeeds_from_on_post_physics_tick():  # 13

	# Perform Act
	var theater := Theater.new()
	add_child_autofree(theater)
	var act := Utilities.PhysicsTickAct.new()
	act.on_post_physics_tick.connect(func(_a): act.abort())
	act.init("Test Act", theater)
	act.perform()

	await wait_physics_frames(1)
	await wait_physics_frames(1)


	# Assertions
	assert_true(act.call_count == 1 && act.get_outcome() == Act.Outcome.INTERRUPTED, "Abort from on_post_physics_tick did not override natural outcome! call_count=" + str(act.call_count) + "  Outcome=" + str(act.get_outcome()))
func test_abort_fails_from_on_pre_exit():  # 14

	# Perform Act
	var act := Utilities.ManualFinishAct.new()
	act.on_pre_exit.connect(func(_a): act.abort())
	act.init("Test Act")
	act.perform()

	act.manual_finish(Act.Outcome.SUCCESS)


	# Assertions
	assert_true(!act.is_performing() && act.get_outcome() == Act.Outcome.SUCCESS, "Abort from on_pre_exit wrongly overrode outcome! Outcome=" + str(act.get_outcome()))
func test_abort_fails_from_on_post_exit():  # 15

	# Perform Act
	var act := Utilities.ManualFinishAct.new()
	act.on_post_exit.connect(func(_a): act.abort())
	act.init("Test Act")
	act.perform()

	act.manual_finish(Act.Outcome.SUCCESS)


	# Assertions
	assert_true(!act.is_performing() && act.get_outcome() == Act.Outcome.SUCCESS, "Abort from on_post_exit wrongly overrode outcome! Outcome=" + str(act.get_outcome()))
func test_abort_succeeds_from_on_perform_end():  # 16

	# Perform Act
	var main_act := Act.new()
	main_act.on_perform_end.connect(func(_a): main_act.abort())
	main_act.init("Main Act")

	main_act.perform()


	# Assertions
	assert_true(!main_act.is_performing() && main_act.get_outcome() == Act.Outcome.SUCCESS, "Abort from on_perform_end overrode outcome! IsPerforming=" + str(main_act.is_performing()) + "  Outcome=" + str(main_act.get_outcome()))
func test_abort_fails_from_on_pre_cleanup():  # 17

	# Perform Act
	var act := Act.new()
	act.on_pre_cleanup.connect(func(_a): act.abort())
	act.init("Test Act")
	act.deinit()


	# Assertions
	assert_true(!act.is_performing(), "Abort from on_pre_cleanup wronglymade act performing! Performing=" + str(act.is_performing()))
func test_abort_fails_from_on_post_cleanup():  # 18

	# Perform Act
	var act := Act.new()
	act.on_post_cleanup.connect(func(_a): act.abort())
	act.init("Test Act")
	act.deinit()


	# Assertions
	assert_true(!act.is_performing(), "Abort from on_post_cleanup wrongly made act performing! Performing=" + str(act.is_performing()))
func test_abort_succeeds_from_on_enable_changed():  # 19

	# Perform Act
	var act := Act.new()
	act.on_enable_changed.connect(func(_a, _e): act.abort())
	act.init("Test Act")

	act.set_enabled(false)
	var is_performing_after_disable := act.is_performing()
	act.set_enabled(true)
	var is_performing_after_enable := act.is_performing()


	# Assertions
	assert_true(!is_performing_after_disable, "Abort from on_enable_changed false made act performing! is_performing_after_disable=" + str(is_performing_after_disable))
	assert_true(!is_performing_after_enable, "Abort from on_enable_changed true made act performing! is_performing_after_enable=" + str(is_performing_after_enable))
func test_abort_succeeds_from_on_block_changed():  # 20

	var blocked_act := Utilities.WaitInfiniAct.new()
	blocked_act.on_block_changed.connect(func(_a, _by_act, _block_type, _did_block): blocked_act.abort())
	blocked_act.init("Blocked Act")
	blocked_act.perform()

	var blocker_act := Utilities.WaitInfiniAct.new()
	blocker_act.block = func(_a): return {blocked_act: Act.BlockType.PERSISTENT}
	blocker_act.init("Blocker Act")

	blocker_act.perform()


	# Assertions
	assert_true(!blocked_act.is_performing(), "Abort from on_block_changed made act performing! IsPerforming=" + str(blocked_act.is_performing()))
