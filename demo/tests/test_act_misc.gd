extends GutTest


# 1. Is is_retrying() valid everywhere?
# 2. Is is_performing() valid everywhere?
# 3. Is is_ongoing() valid everywhere?
# 4. Is is_enabled() valid in every combination?
# 5. Is is_blocked() valid in every combination?

# 6. Is can_tick() valid in every combination?
# 7. Is can_tick() false when no tick flags?

# 8. Is get_theater() return accurate theater?
# 9. Is get_theater() return null when no theater is assigned?

# 10. Is get_blocked_by_acts() return accurate acts?
# 11. Is get_acts_to_block() return accurate acts?

# 12. Is get_status() valid everywhere?
# 13. Is get_status() return None before & after perform?

# 14. Is get_outcome() return accurate outcome after exiting? (Check for all outcomes)

# 15. Is get_perform_count() give accurate perform counts?
# 16. Is get_tick_count() give accurate tick counts?
# 17. Is get_physics_tick_count() give accurate tick counts?

# 18. get_name() return accurate value?

# 19. Is is_blocked_by() true only for the acts actually blocking?
# 20. Is is_blocked_by() false after unblock?
# 21. Is is_blocked_by(self) false when act is disabled?

# 22. Is has_initialized() false before init(), true after init(), false after deinit()?

# 23. Is get_prev_status() valid everywhere?

# 24. Is get_tick_flags() accurate for every flag combination?

# 25. Is get_lifetime_perform_count() accurate?
# 26. Is get_lifetime_tick_count() accurate?
# 27. Is get_lifetime_physics_tick_count() accurate?
# 28. Do lifetime counts persist after deinit() while normal counts reset?


func test_is_retrying_valid():  # 1

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)
	var prologue_act := Act.new()
	prologue_act.init("Prologue Act")

	# Arrays so lambdas can modify them
	var retrying_in_pre_setup := [false]
	var retrying_in_post_setup := [false]
	var retrying_in_perform_start := [false]
	var retrying_in_pre_prologue := [false]
	var retrying_in_prologue_complete := [false]
	var retrying_in_post_prologue := [false]
	var retrying_in_pre_enter := [false]
	var retrying_in_post_enter := [false]
	var retrying_in_pre_tick := [false]
	var retrying_in_post_tick := [false]
	var retrying_in_pre_physics_tick := [false]
	var retrying_in_post_physics_tick := [false]
	var retrying_in_pre_exit := [false]
	var retrying_in_post_exit := [false]
	var retrying_in_perform_end := [false]
	var retrying_in_pre_cleanup := [false]
	var retrying_in_post_cleanup := [false]
	var retrying_in_enable_changed := [false]
	var retrying_in_block_changed := [false]


	# Perform Act
	var act := Utilities.RetryingCheckAct.new()
	act.on_pre_setup.connect(func(a): retrying_in_pre_setup[0] = a.is_retrying())
	act.on_post_setup.connect(func(a): retrying_in_post_setup[0] = a.is_retrying())
	act.on_perform_start.connect(func(a): retrying_in_perform_start[0] = a.is_retrying())
	act.on_pre_prologue.connect(func(a): retrying_in_pre_prologue[0] = a.is_retrying())
	act.on_prologue_complete.connect(func(a, _p_act, _p_outcome): retrying_in_prologue_complete[0] = a.is_retrying())
	act.on_post_prologue.connect(func(a): retrying_in_post_prologue[0] = a.is_retrying())
	act.on_pre_enter.connect(func(a): retrying_in_pre_enter[0] = a.is_retrying())
	act.on_post_enter.connect(func(a): retrying_in_post_enter[0] = a.is_retrying())
	act.on_pre_tick.connect(func(a): retrying_in_pre_tick[0] = a.is_retrying())
	act.on_post_tick.connect(func(a): retrying_in_post_tick[0] = a.is_retrying())
	act.on_pre_physics_tick.connect(func(a): retrying_in_pre_physics_tick[0] = a.is_retrying())
	act.on_post_physics_tick.connect(func(a): retrying_in_post_physics_tick[0] = a.is_retrying())
	act.on_pre_exit.connect(func(a): retrying_in_pre_exit[0] = a.is_retrying())
	act.on_post_exit.connect(func(a): retrying_in_post_exit[0] = a.is_retrying())
	act.on_perform_end.connect(func(a): retrying_in_perform_end[0] = a.is_retrying())
	act.on_pre_cleanup.connect(func(a): retrying_in_pre_cleanup[0] = a.is_retrying())
	act.on_post_cleanup.connect(func(a): retrying_in_post_cleanup[0] = a.is_retrying())
	act.on_enable_changed.connect(func(a, _new_is_enabled): retrying_in_enable_changed[0] = a.is_retrying())
	act.on_block_changed.connect(func(a, _blocking_act, _block_type, _did_block): retrying_in_block_changed[0] = a.is_retrying())
	act.prologue = func(_a): return [[prologue_act]]
	act.init("Misc Retrying Act", theater)

	act.perform()

	await wait_physics_frames(1)
	await wait_physics_frames(1)
	await wait_process_frames(1)
	await wait_process_frames(1)

	act.retry()

	await wait_physics_frames(1)
	await wait_physics_frames(1)
	await wait_process_frames(1)
	await wait_process_frames(1)

	act.abort()

	await wait_physics_frames(1)
	await wait_physics_frames(1)
	await wait_process_frames(1)
	await wait_process_frames(1)

	var retrying_after_finish := act.is_retrying()

	act.deinit()


	# Assertions
	assert_true(!retrying_in_pre_setup[0], "is_retrying() true in on_pre_setup!")
	assert_true(!act.retrying_in_setup, "is_retrying() true in _setup()!")
	assert_true(!retrying_in_post_setup[0], "is_retrying() true in on_post_setup!")

	assert_true(retrying_in_perform_start[0], "is_retrying() false in on_perform_start!")
	assert_true(retrying_in_pre_prologue[0], "is_retrying() false in on_pre_prologue!")
	assert_true(retrying_in_prologue_complete[0], "is_retrying() false in on_prologue_complete!")
	assert_true(retrying_in_post_prologue[0], "is_retrying() false in on_post_prologue!")

	assert_true(retrying_in_pre_enter[0], "is_retrying() false in on_pre_enter!")
	assert_true(act.retrying_in_enter, "is_retrying() false in _enter()!")
	assert_true(retrying_in_post_enter[0], "is_retrying() false in on_post_enter!")

	assert_true(retrying_in_pre_tick[0], "is_retrying() false in on_pre_tick!")
	assert_true(act.retrying_in_tick, "is_retrying() false in _tick()!")
	assert_true(retrying_in_post_tick[0], "is_retrying() false in on_post_tick!")

	assert_true(retrying_in_pre_physics_tick[0], "is_retrying() false in on_pre_physics_tick!")
	assert_true(act.retrying_in_physics_tick, "is_retrying() false in _physics_tick()!")
	assert_true(retrying_in_post_physics_tick[0], "is_retrying() false in on_post_physics_tick!")

	assert_true(retrying_in_pre_exit[0], "is_retrying() false in on_pre_exit!")
	assert_true(act.retrying_in_exit, "is_retrying() false in _exit()!")
	assert_true(retrying_in_post_exit[0], "is_retrying() false in on_post_exit!")

	assert_true(!retrying_in_perform_end[0], "is_retrying() true in on_perform_end!")

	assert_true(!retrying_after_finish, "is_retrying() true even after act has finished perform!")

	assert_true(!retrying_in_pre_cleanup[0], "is_retrying() true in on_pre_cleanup!")
	assert_true(!act.retrying_in_cleanup, "is_retrying() true in _cleanup()!")
	assert_true(!retrying_in_post_cleanup[0], "is_retrying() true in on_post_cleanup!")

	assert_true(!retrying_in_enable_changed[0], "is_retrying() true in on_enable_changed!")
	assert_true(!retrying_in_block_changed[0], "is_retrying() true in on_block_changed!")

	theater.queue_free()

	await wait_process_frames(1)
func test_is_performing_valid():  # 2

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)
	var prologue_act := Act.new()
	prologue_act.init("Prologue Act")

	# Arrays so lambdas can modify them
	var performing_in_pre_setup := [false]
	var performing_in_post_setup := [false]
	var performing_in_perform_start := [false]
	var performing_in_pre_prologue := [false]
	var performing_in_prologue_complete := [false]
	var performing_in_post_prologue := [false]
	var performing_in_pre_enter := [false]
	var performing_in_post_enter := [false]
	var performing_in_pre_tick := [false]
	var performing_in_post_tick := [false]
	var performing_in_pre_physics_tick := [false]
	var performing_in_post_physics_tick := [false]
	var performing_in_pre_exit := [false]
	var performing_in_post_exit := [false]
	var performing_in_perform_end := [false]
	var performing_in_pre_cleanup := [false]
	var performing_in_post_cleanup := [false]
	var performing_in_enable_changed := [false]
	var performing_in_block_changed := [false]


	# Perform Act
	var act := Utilities.PerformingCheckAct.new()
	act.on_pre_setup.connect(func(a): performing_in_pre_setup[0] = a.is_performing())
	act.on_post_setup.connect(func(a): performing_in_post_setup[0] = a.is_performing())
	act.on_perform_start.connect(func(a): performing_in_perform_start[0] = a.is_performing())
	act.on_pre_prologue.connect(func(a): performing_in_pre_prologue[0] = a.is_performing())
	act.on_prologue_complete.connect(func(a, _p_act, _p_outcome): performing_in_prologue_complete[0] = a.is_performing())
	act.on_post_prologue.connect(func(a): performing_in_post_prologue[0] = a.is_performing())
	act.on_pre_enter.connect(func(a): performing_in_pre_enter[0] = a.is_performing())
	act.on_post_enter.connect(func(a): performing_in_post_enter[0] = a.is_performing())
	act.on_pre_tick.connect(func(a): performing_in_pre_tick[0] = a.is_performing())
	act.on_post_tick.connect(func(a): performing_in_post_tick[0] = a.is_performing())
	act.on_pre_physics_tick.connect(func(a): performing_in_pre_physics_tick[0] = a.is_performing())
	act.on_post_physics_tick.connect(func(a): performing_in_post_physics_tick[0] = a.is_performing())
	act.on_pre_exit.connect(func(a): performing_in_pre_exit[0] = a.is_performing())
	act.on_post_exit.connect(func(a): performing_in_post_exit[0] = a.is_performing())
	act.on_perform_end.connect(func(a): performing_in_perform_end[0] = a.is_performing())
	act.on_pre_cleanup.connect(func(a): performing_in_pre_cleanup[0] = a.is_performing())
	act.on_post_cleanup.connect(func(a): performing_in_post_cleanup[0] = a.is_performing())
	act.on_enable_changed.connect(func(a, _new_is_enabled): performing_in_enable_changed[0] = a.is_performing())
	act.on_block_changed.connect(func(a, _blocking_act, _block_type, _did_block): performing_in_block_changed[0] = a.is_performing())
	act.prologue = func(_a): return [[prologue_act]]
	act.init("Misc Performing Act", theater)

	act.perform()

	await wait_physics_frames(1)
	await wait_physics_frames(1)
	await wait_process_frames(1)
	await wait_process_frames(1)

	act.force_finish()
	var performing_after_finish := act.is_performing()

	act.deinit()


	# Assertions
	assert_true(!performing_in_pre_setup[0], "is_performing() true in on_pre_setup!")
	assert_true(!act.performing_in_setup, "is_performing() true in _setup()!")
	assert_true(!performing_in_post_setup[0], "is_performing() true in on_post_setup!")

	assert_true(performing_in_perform_start[0], "is_performing() false in on_perform_start!")
	assert_true(performing_in_pre_prologue[0], "is_performing() false in on_pre_prologue!")
	assert_true(performing_in_prologue_complete[0], "is_performing() false in on_prologue_complete!")
	assert_true(performing_in_post_prologue[0], "is_performing() false in on_post_prologue!")

	assert_true(performing_in_pre_enter[0], "is_performing() false in on_pre_enter!")
	assert_true(act.performing_in_enter, "is_performing() false in _enter()!")
	assert_true(performing_in_post_enter[0], "is_performing() false in on_post_enter!")

	assert_true(performing_in_pre_tick[0], "is_performing() false in on_pre_tick!")
	assert_true(act.performing_in_tick, "is_performing() false in _tick()!")
	assert_true(performing_in_post_tick[0], "is_performing() false in on_post_tick!")

	assert_true(performing_in_pre_physics_tick[0], "is_performing() false in on_pre_physics_tick!")
	assert_true(act.performing_in_physics_tick, "is_performing() false in _physics_tick()!")
	assert_true(performing_in_post_physics_tick[0], "is_performing() false in on_post_physics_tick!")

	assert_true(performing_in_pre_exit[0], "is_performing() false in on_pre_exit!")
	assert_true(act.performing_in_exit, "is_performing() false in _exit()!")
	assert_true(performing_in_post_exit[0], "is_performing() false in on_post_exit!")

	assert_true(!performing_in_perform_end[0], "is_performing() true in on_perform_end!")

	assert_true(!performing_after_finish, "is_performing() true even after act has finished perform!")

	assert_true(!performing_in_pre_cleanup[0], "is_performing() true in on_pre_cleanup!")
	assert_true(!act.performing_in_cleanup, "is_performing() true in _cleanup()!")
	assert_true(!performing_in_post_cleanup[0], "is_performing() true in on_post_cleanup!")

	assert_true(!performing_in_enable_changed[0], "is_performing() true in on_enable_changed!")
	assert_true(!performing_in_block_changed[0], "is_performing() true in on_block_changed!")

	theater.queue_free()

	await wait_process_frames(1)
func test_is_ongoing_valid():  # 3

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)
	var prologue_act := Act.new()
	prologue_act.init("Prologue Act")

	# Arrays so lambdas can modify them
	var ongoing_in_pre_setup := [false]
	var ongoing_in_post_setup := [false]
	var ongoing_in_perform_start := [false]
	var ongoing_in_pre_prologue := [false]
	var ongoing_in_prologue_complete := [false]
	var ongoing_in_post_prologue := [false]
	var ongoing_in_pre_enter := [false]
	var ongoing_in_post_enter := [false]
	var ongoing_in_pre_tick := [false]
	var ongoing_in_post_tick := [false]
	var ongoing_in_pre_physics_tick := [false]
	var ongoing_in_post_physics_tick := [false]
	var ongoing_in_pre_exit := [false]
	var ongoing_in_post_exit := [false]
	var ongoing_in_perform_end := [false]
	var ongoing_in_pre_cleanup := [false]
	var ongoing_in_post_cleanup := [false]
	var ongoing_in_enable_changed := [false]
	var ongoing_in_block_changed := [false]


	# Perform Act
	var act := Utilities.OngoingCheckAct.new()
	act.on_pre_setup.connect(func(a): ongoing_in_pre_setup[0] = a.is_ongoing())
	act.on_post_setup.connect(func(a): ongoing_in_post_setup[0] = a.is_ongoing())
	act.on_perform_start.connect(func(a): ongoing_in_perform_start[0] = a.is_ongoing())
	act.on_pre_prologue.connect(func(a): ongoing_in_pre_prologue[0] = a.is_ongoing())
	act.on_prologue_complete.connect(func(a, _p_act, _p_outcome): ongoing_in_prologue_complete[0] = a.is_ongoing())
	act.on_post_prologue.connect(func(a): ongoing_in_post_prologue[0] = a.is_ongoing())
	act.on_pre_enter.connect(func(a): ongoing_in_pre_enter[0] = a.is_ongoing())
	act.on_post_enter.connect(func(a): ongoing_in_post_enter[0] = a.is_ongoing())
	act.on_pre_tick.connect(func(a): ongoing_in_pre_tick[0] = a.is_ongoing())
	act.on_post_tick.connect(func(a): ongoing_in_post_tick[0] = a.is_ongoing())
	act.on_pre_physics_tick.connect(func(a): ongoing_in_pre_physics_tick[0] = a.is_ongoing())
	act.on_post_physics_tick.connect(func(a): ongoing_in_post_physics_tick[0] = a.is_ongoing())
	act.on_pre_exit.connect(func(a): ongoing_in_pre_exit[0] = a.is_ongoing())
	act.on_post_exit.connect(func(a): ongoing_in_post_exit[0] = a.is_ongoing())
	act.on_perform_end.connect(func(a): ongoing_in_perform_end[0] = a.is_ongoing())
	act.on_pre_cleanup.connect(func(a): ongoing_in_pre_cleanup[0] = a.is_ongoing())
	act.on_post_cleanup.connect(func(a): ongoing_in_post_cleanup[0] = a.is_ongoing())
	act.on_enable_changed.connect(func(a, _new_is_enabled): ongoing_in_enable_changed[0] = a.is_ongoing())
	act.on_block_changed.connect(func(a, _blocking_act, _block_type, _did_block): ongoing_in_block_changed[0] = a.is_ongoing())
	act.prologue = func(_a): return [[prologue_act]]
	act.init("Misc Ongoing Act", theater)

	act.perform()

	await wait_physics_frames(1)
	await wait_physics_frames(1)
	await wait_process_frames(1)
	await wait_process_frames(1)

	act.force_finish()
	var ongoing_after_finish := act.is_ongoing()

	act.deinit()


	# Assertions
	assert_true(!ongoing_in_pre_setup[0], "is_ongoing() true in on_pre_setup!")
	assert_true(!act.ongoing_in_setup, "is_ongoing() true in _setup()!")
	assert_true(!ongoing_in_post_setup[0], "is_ongoing() true in on_post_setup!")

	assert_true(!ongoing_in_perform_start[0], "is_ongoing() true in on_perform_start!")
	assert_true(!ongoing_in_pre_prologue[0], "is_ongoing() true in on_pre_prologue!")
	assert_true(!ongoing_in_prologue_complete[0], "is_ongoing() true in on_prologue_complete!")
	assert_true(!ongoing_in_post_prologue[0], "is_ongoing() true in on_post_prologue!")

	assert_true(ongoing_in_pre_enter[0], "is_ongoing() false in on_pre_enter!")
	assert_true(act.ongoing_in_enter, "is_ongoing() false in _enter()!")
	assert_true(ongoing_in_post_enter[0], "is_ongoing() false in on_post_enter!")

	assert_true(ongoing_in_pre_tick[0], "is_ongoing() false in on_pre_tick!")
	assert_true(act.ongoing_in_tick, "is_ongoing() false in _tick()!")
	assert_true(ongoing_in_post_tick[0], "is_ongoing() false in on_post_tick!")

	assert_true(ongoing_in_pre_physics_tick[0], "is_ongoing() false in on_pre_physics_tick!")
	assert_true(act.ongoing_in_physics_tick, "is_ongoing() false in _physics_tick()!")
	assert_true(ongoing_in_post_physics_tick[0], "is_ongoing() false in on_post_physics_tick!")

	assert_true(ongoing_in_pre_exit[0], "is_ongoing() false in on_pre_exit!")
	assert_true(act.ongoing_in_exit, "is_ongoing() false in _exit()!")
	assert_true(ongoing_in_post_exit[0], "is_ongoing() false in on_post_exit!")

	assert_true(!ongoing_in_perform_end[0], "is_ongoing() true in on_perform_end!")

	assert_true(!ongoing_after_finish, "is_ongoing() true even after act has finished perform!")

	assert_true(!ongoing_in_pre_cleanup[0], "is_ongoing() true in on_pre_cleanup!")
	assert_true(!act.ongoing_in_cleanup, "is_ongoing() true in _cleanup()!")
	assert_true(!ongoing_in_post_cleanup[0], "is_ongoing() true in on_post_cleanup!")

	assert_true(!ongoing_in_enable_changed[0], "is_ongoing() true in on_enable_changed!")
	assert_true(!ongoing_in_block_changed[0], "is_ongoing() true in on_block_changed!")

	theater.queue_free()

	await wait_process_frames(1)
func test_is_enabled_valid():  # 4

	# Enabled by default
	var enabled_act := Act.new()
	enabled_act.init("Enabled Act")
	enabled_act.set_enabled(true)


	# Assertions
	assert_true(enabled_act.is_enabled(), "is_enabled() false despite never being disabled!")


	# Disabled
	var disabled_act := Act.new()
	disabled_act.init("Misc Disabled Act")
	disabled_act.set_enabled(false)


	# Assertions
	assert_false(disabled_act.is_enabled(), "is_enabled() true despite being disabled!")


	# Disabled then enabled
	var reenabled_act := Act.new()
	reenabled_act.init("Misc Reenabled Act")
	reenabled_act.set_enabled(false)
	reenabled_act.set_enabled(true)


	# Assertions
	assert_true(reenabled_act.is_enabled(), "is_enabled() false despite being reenabled!")
func test_is_blocked_valid():  # 5

	var blocked_act := Act.new()
	blocked_act.init("Misc Target Act")

	var blocker := Utilities.ManualFinishAct.new()
	blocker.block = func(_a): return {blocked_act: Act.BlockType.PERSISTENT}
	blocker.init("Misc Blocker Act")

	blocker.perform()

	var is_blocked_while_blocking := blocked_act.is_blocked()
	blocker.manual_finish()
	var is_blocked_after_unblock := blocked_act.is_blocked()


	# Assertions
	assert_true(is_blocked_while_blocking, "is_blocked() false while persistently blocked!")
	assert_true(!is_blocked_after_unblock, "is_blocked() true after persistently unblocked!")



func test_can_tick_flag_combos():  # 6

	# Prerequisites
	var all_combos: Array[Act.TickFlags] = [
		Act.TickFlags.TICK,
		Act.TickFlags.PHYSICS_TICK,
		(Act.TickFlags.TICK | Act.TickFlags.PHYSICS_TICK) as Act.TickFlags,
	]

	# Perform Act
	for combo in all_combos:
		var act := Utilities.ReperformableInfiAct.new()
		act.override_tick_flag = combo
		act.init("Misc Tick Flag Act")

		var expect_tick := (combo & Act.TickFlags.TICK) != 0
		var expect_physics_tick := (combo & Act.TickFlags.PHYSICS_TICK) != 0


		# Assertions
		assert_true(act.can_tick(Act.TickFlags.TICK) == expect_tick, "can_tick(TICK) wrong for combo='" + str(combo) + "'")
		assert_true(act.can_tick(Act.TickFlags.PHYSICS_TICK) == expect_physics_tick, "can_tick(PHYSICS_TICK) wrong for combo='" + str(combo) + "'")
func test_can_tick_no_flags():  # 7

	# Perform Act
	var act := Utilities.ReperformableInfiAct.new()
	act.override_tick_flag = Act.TickFlags.NONE
	act.init("Misc No Tick Flag Act")


	# Assertions
	assert_false(act.can_tick(Act.TickFlags.TICK), "can_tick(TICK) true despite no flags assigned!")
	assert_false(act.can_tick(Act.TickFlags.PHYSICS_TICK), "can_tick(PHYSICS_TICK) true despite no flags assigned!")



func test_get_theater_accurate():  # 8

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)
	var act := Act.new()
	act.init("Misc Theater Act", theater)


	# Assertions
	assert_true(act.get_theater() == theater, "get_theater() did not return assigned theater!")

	theater.queue_free()

	await wait_process_frames(1)
func test_get_theater_null_when_not_assigned():  # 9

	# Perform Act
	var act := Act.new()
	act.init("Misc No Theater Act")


	# Assertions
	assert_true(act.get_theater() == null, "get_theater() not null despite no theater assigned!")


func test_get_blocked_by_acts_valid():  # 10

	# Prerequisites
	var blocked_act := Act.new()
	var blocker_act1 := Utilities.ManualFinishAct.new()
	var blocker_act2 := Utilities.ManualFinishAct.new()

	blocked_act.init("Blocked Act")
	blocker_act1.init("Blocker Act 1")
	blocker_act2.init("Blocker Act 2")
	blocker_act1.block = func(_a): return {blocked_act: Act.BlockType.PERSISTENT}
	blocker_act2.block = func(_a): return {blocked_act: Act.BlockType.PERSISTENT}

	# Perform Act
	blocker_act1.perform()
	blocker_act2.perform()

	var blocked_by_acts := blocked_act.get_blocked_by_acts()


	# Assertions
	assert_true(blocked_by_acts.has(blocker_act1), "get_blocked_by_acts() does not contain blocker_act1!")
	assert_true(blocked_by_acts.has(blocker_act2), "get_blocked_by_acts() does not contain blocker_act2!")
	assert_true(blocked_by_acts.size() == 2, "get_blocked_by_acts() returned incorrect count! Count=" + str(blocked_by_acts.size()))
func test_get_acts_to_block_valid():  # 11

	# Prerequisites
	var target_act1 := Act.new()
	var target_act2 := Act.new()
	var main_act := Utilities.ManualFinishAct.new()

	target_act1.init("Target Act 1")
	target_act2.init("Target Act 2")
	main_act.init("Main Act")
	main_act.block = func(_a): return {
		target_act1: Act.BlockType.PERSISTENT,
		target_act2: Act.BlockType.INTERRUPT
	}

	# Perform Act
	main_act.perform()
	var acts_to_block := main_act.get_acts_to_block()


	# Assertions
	assert_true(acts_to_block.has(target_act1) && acts_to_block[target_act1] == Act.BlockType.PERSISTENT, "get_acts_to_block() invalid for persistent entry!")
	assert_true(acts_to_block.has(target_act2) && acts_to_block[target_act2] == Act.BlockType.INTERRUPT, "get_acts_to_block() invalid for interrupt entry!")
	assert_true(acts_to_block.size() == 2, "get_acts_to_block() returned incorrect count! Count=" + str(acts_to_block.size()))



func test_get_status():  # 12, 13

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)

	var prologue_act := Act.new()
	prologue_act.init("Prologue Act")

	var status_before_perform := Act.Status.NONE
	var status_after_perform := Act.Status.NONE

	# Arrays so lambdas can modify them
	var status_in_pre_setup := [Act.Status.NONE]
	var status_in_post_setup := [Act.Status.NONE]
	var status_in_perform_start := [Act.Status.NONE]
	var status_in_pre_prologue := [Act.Status.NONE]
	var status_in_prologue_complete := [Act.Status.NONE]
	var status_in_post_prologue := [Act.Status.NONE]
	var status_in_pre_enter := [Act.Status.NONE]
	var status_in_post_enter := [Act.Status.NONE]
	var status_in_pre_tick := [Act.Status.NONE]
	var status_in_post_tick := [Act.Status.NONE]
	var status_in_pre_physics_tick := [Act.Status.NONE]
	var status_in_post_physics_tick := [Act.Status.NONE]
	var status_in_pre_exit := [Act.Status.NONE]
	var status_in_post_exit := [Act.Status.NONE]
	var status_in_perform_end := [Act.Status.NONE]
	var status_in_pre_cleanup := [Act.Status.NONE]
	var status_in_post_cleanup := [Act.Status.NONE]


	var act := Utilities.StatusCheckAct.new()
	act.on_pre_setup.connect(func(a): status_in_pre_setup[0] = a.get_status())
	act.on_post_setup.connect(func(a): status_in_post_setup[0] = a.get_status())
	act.on_perform_start.connect(func(a): status_in_perform_start[0] = a.get_status())
	act.on_pre_prologue.connect(func(a): status_in_pre_prologue[0] = a.get_status())
	act.on_prologue_complete.connect(func(a, _p_act, _p_outcome): status_in_prologue_complete[0] = a.get_status())
	act.on_post_prologue.connect(func(a): status_in_post_prologue[0] = a.get_status())
	act.on_pre_enter.connect(func(a): status_in_pre_enter[0] = a.get_status())
	act.on_post_enter.connect(func(a): status_in_post_enter[0] = a.get_status())
	act.on_pre_tick.connect(func(a): status_in_pre_tick[0] = a.get_status())
	act.on_post_tick.connect(func(a): status_in_post_tick[0] = a.get_status())
	act.on_pre_physics_tick.connect(func(a): status_in_pre_physics_tick[0] = a.get_status())
	act.on_post_physics_tick.connect(func(a): status_in_post_physics_tick[0] = a.get_status())
	act.on_pre_exit.connect(func(a): status_in_pre_exit[0] = a.get_status())
	act.on_post_exit.connect(func(a): status_in_post_exit[0] = a.get_status())
	act.on_perform_end.connect(func(a): status_in_perform_end[0] = a.get_status())
	act.on_pre_cleanup.connect(func(a): status_in_pre_cleanup[0] = a.get_status())
	act.on_post_cleanup.connect(func(a): status_in_post_cleanup[0] = a.get_status())
	act.prologue = func(_a): return [[prologue_act]]
	act.init("Misc Status Act", theater)

	status_before_perform = act.get_status()
	act.perform()

	await wait_physics_frames(1)
	await wait_physics_frames(1)
	await wait_process_frames(1)

	act.force_finish()

	status_after_perform = act.get_status()

	act.deinit()


	# Assertions
	assert_true(status_in_pre_setup[0] == Act.Status.INITIALIZING, "Status wrong in on_pre_setup! Status='" + str(status_in_pre_setup[0]) + "'")
	assert_true(status_in_post_setup[0] == Act.Status.NONE, "Status wrong in on_post_setup! Status='" + str(status_in_post_setup[0]) + "'")
	assert_true(status_before_perform == Act.Status.NONE, "Status should be None before perform() is called. Status='" + str(status_before_perform) + "'")
	assert_true(status_in_perform_start[0] == Act.Status.PROLOGUING, "Status wrong in on_perform_start! Status='" + str(status_in_perform_start[0]) + "'")
	assert_true(status_in_pre_prologue[0] == Act.Status.PROLOGUING, "Status wrong in on_pre_prologue! Status='" + str(status_in_pre_prologue[0]) + "'")
	assert_true(status_in_prologue_complete[0] == Act.Status.PROLOGUING, "Status wrong in on_prologue_complete! Status='" + str(status_in_prologue_complete[0]) + "'")
	assert_true(status_in_post_prologue[0] == Act.Status.PROLOGUING, "Status wrong in on_post_prologue! Status='" + str(status_in_post_prologue[0]) + "'")
	assert_true(status_in_pre_enter[0] == Act.Status.ENTERING, "Status wrong in on_pre_enter! Status='" + str(status_in_pre_enter[0]) + "'")
	assert_true(status_in_post_enter[0] == Act.Status.ENTERING, "Status wrong in on_post_enter! Status='" + str(status_in_post_enter[0]) + "'")
	assert_true(status_in_pre_tick[0] == Act.Status.TICKING, "Status wrong in on_pre_tick! Status='" + str(status_in_pre_tick[0]) + "'")
	assert_true(status_in_post_tick[0] == Act.Status.TICKING, "Status wrong in on_post_tick! Status='" + str(status_in_post_tick[0]) + "'")
	assert_true(status_in_pre_physics_tick[0] == Act.Status.TICKING, "Status wrong in on_pre_physics_tick! Status='" + str(status_in_pre_physics_tick[0]) + "'")
	assert_true(status_in_post_physics_tick[0] == Act.Status.TICKING, "Status wrong in on_post_physics_tick! Status='" + str(status_in_post_physics_tick[0]) + "'")
	assert_true(status_in_pre_exit[0] == Act.Status.EXITING, "Status wrong in on_pre_exit! Status='" + str(status_in_pre_exit[0]) + "'")
	assert_true(status_in_post_exit[0] == Act.Status.EXITING, "Status wrong in on_post_exit! Status='" + str(status_in_post_exit[0]) + "'")
	assert_true(status_after_perform == Act.Status.NONE, "Status should be None after perform() has ended. Status='" + str(status_after_perform) + "'")
	assert_true(status_in_pre_cleanup[0] == Act.Status.DEINITIALIZING, "Status wrong in on_pre_cleanup! Status='" + str(status_in_pre_cleanup[0]) + "'")
	assert_true(status_in_post_cleanup[0] == Act.Status.NONE, "Status wrong in on_post_cleanup! Status='" + str(status_in_post_cleanup[0]) + "'")

	theater.queue_free()

	await wait_process_frames(1)
func test_get_outcome_accurate_for_all_outcomes():  # 14

	# Interrupted outcome
	var interrupted_act := Utilities.ManualFinishAct.new()
	interrupted_act.init("Misc Outcome Act")
	interrupted_act.perform()
	interrupted_act.manual_finish(Act.Outcome.INTERRUPTED)

	assert_true(interrupted_act.get_outcome() == Act.Outcome.INTERRUPTED, "get_outcome() wrong for Interrupted! Outcome='" + str(interrupted_act.get_outcome()) + "'")


	# Failure outcome
	var failure_act := Utilities.ManualFinishAct.new()
	failure_act.init("Misc Outcome Act")
	failure_act.perform()
	failure_act.manual_finish(Act.Outcome.FAILURE)

	assert_true(failure_act.get_outcome() == Act.Outcome.FAILURE, "get_outcome() wrong for Failure! Outcome='" + str(failure_act.get_outcome()) + "'")


	# Success outcome
	var success_act := Utilities.ManualFinishAct.new()
	success_act.init("Misc Outcome Act")
	success_act.perform()
	success_act.manual_finish(Act.Outcome.SUCCESS)

	assert_true(success_act.get_outcome() == Act.Outcome.SUCCESS, "get_outcome() wrong for Success! Outcome='" + str(success_act.get_outcome()) + "'")


	# Retry outcome, captured during exit since retry auto reperforms
	var recived_outcome := [Act.Outcome.PENDING]  # Array so lambda can modify it
	var retry_act := Utilities.ManualFinishAct.new()
	retry_act.on_pre_exit.connect(func(a): recived_outcome[0] = a.get_outcome())
	retry_act.init("Misc Outcome Act")
	retry_act.perform()
	retry_act.manual_finish(Act.Outcome.RETRY)

	assert_true(recived_outcome[0] == Act.Outcome.RETRY, "get_outcome() wrong for Retry! Outcome='" + str(recived_outcome[0]) + "'")



func test_get_perform_count_accurate():  # 15

	# Perform Act
	var act := Act.new()
	act.init("Misc Perform Count Act")

	act.perform()
	act.perform()
	act.perform()


	# Assertions
	assert_true(act.get_perform_count() == 3, "get_perform_count() inaccurate! Count='" + str(act.get_perform_count()) + "'")
func test_get_tick_count_accurate():  # 16

	var theater := Theater.new()
	add_child_autofree(theater)

	var tick_event_count := [0]  # Array so lambda can modify it

	var act := Utilities.ManualFinishAct.new()
	act.override_tick_flags = Act.TickFlags.TICK
	act.on_post_tick.connect(func(_a): tick_event_count[0] += 1)
	act.init("Misc Tick Count Act", theater)
	act.perform()

	await wait_physics_frames(1)
	await wait_physics_frames(1)
	await wait_process_frames(1)

	act.manual_finish()

	assert_true(act.get_tick_count() == tick_event_count[0] && tick_event_count[0] > 0, "get_tick_count() inaccurate! Count='" + str(act.get_tick_count()) + "' Expected='" + str(tick_event_count[0]) + "'")

	theater.queue_free()
	await wait_process_frames(1)
func test_get_physics_tick_count_accurate():  # 17

	var theater := Theater.new()
	add_child_autofree(theater)

	var physics_tick_event_count := [0]  # Array so lambda can modify it

	var act := Utilities.ManualFinishAct.new()
	act.override_tick_flags = Act.TickFlags.PHYSICS_TICK
	act.on_post_physics_tick.connect(func(_a): physics_tick_event_count[0] += 1)
	act.init("Misc Tick Count Act", theater)
	act.perform()

	await wait_physics_frames(1)
	await wait_physics_frames(1)
	await wait_process_frames(1)

	act.manual_finish()

	assert_true(act.get_physics_tick_count() == physics_tick_event_count[0] && physics_tick_event_count[0] > 0, "get_physics_tick_count() inaccurate! Count='" + str(act.get_physics_tick_count()) + "' Expected='" + str(physics_tick_event_count[0]) + "'")

	theater.queue_free()
	await wait_process_frames(1)



func test_get_name_accurate():  # 18

	# Perform Act
	var act_name := "Misc Name Act"
	var act := Act.new()
	act.init(act_name)


	# Assertions
	assert_true(act.get_name() == act_name, "get_name() inaccurate! Name='" + act.get_name() + "'  Expected name='" + act_name + "'")


func test_is_blocked_by_only_actual_blockers():  # 19

	# Prerequisites
	var target_name := "Misc Target Act"
	var other_target_name := "Misc Other Target Act"
	var blocker_name := "Misc Blocker Act"
	var other_blocker_name := "Misc Other Blocker Act"
	var idle_blocker_name := "Misc Idle Blocker Act"

	var target := Act.new()
	var other_target := Act.new()
	var blocker := Utilities.ManualFinishAct.new()
	var other_blocker := Utilities.ManualFinishAct.new()
	var idle_blocker := Utilities.ManualFinishAct.new()

	target.init(target_name)
	other_target.init(other_target_name)
	blocker.init(blocker_name)
	other_blocker.init(other_blocker_name)
	idle_blocker.init(idle_blocker_name)

	blocker.block = func(_a): return {target: Act.BlockType.PERSISTENT}
	other_blocker.block = func(_a): return {other_target: Act.BlockType.PERSISTENT}
	idle_blocker.block = func(_a): return {target: Act.BlockType.PERSISTENT}


	# Perform blockers, idle blocker never performs
	blocker.perform()
	other_blocker.perform()


	# Assertions
	assert_true(target.is_blocked_by(blocker), "is_blocked_by() false for the act actually blocking!")
	assert_false(target.is_blocked_by(other_blocker), "is_blocked_by() true for an act blocking someone else!")
	assert_false(target.is_blocked_by(idle_blocker), "is_blocked_by() true for an act that is not performing!")
	assert_false(target.is_blocked_by(target), "is_blocked_by() true for self while enabled!")
	assert_false(other_target.is_blocked_by(blocker), "is_blocked_by() true for blocker of another target!")
	assert_true(other_target.is_blocked_by(other_blocker), "is_blocked_by() false for other target's actual blocker!")
func test_is_blocked_by_self_false_when_disabled():  # 21

	# Prerequisites
	var act_name := "Misc Disabled Act"
	var blocker_name := "Misc Blocker Act"


	# Only disabled
	var only_disabled_act := Act.new()
	only_disabled_act.init(act_name)
	only_disabled_act.set_enabled(false)


	# Assertions
	assert_false(only_disabled_act.is_enabled(), "is_enabled() true despite being disabled!")
	assert_false(only_disabled_act.is_blocked_by(only_disabled_act), "is_blocked_by(self) true when act is disabled!")


	# Disabled and blocked by another act
	var act := Act.new()
	var blocker := Utilities.ManualFinishAct.new()
	act.init(act_name)
	blocker.init(blocker_name)
	blocker.block = func(_a): return {act: Act.BlockType.PERSISTENT}

	act.set_enabled(false)
	blocker.perform()


	# Assertions
	assert_false(act.is_blocked_by(act), "is_blocked_by(self) true when act is disabled and blocked!")
	assert_true(act.is_blocked_by(blocker), "is_blocked_by() false for blocker when act is also disabled!")



func test_has_initialized_valid():  # 22

	# Prerequisites
	var act_name := "Misc Initialized Act"
	var act := Act.new()


	# Check at every stage
	var before_init := act.has_initialized()
	act.init(act_name)
	var after_init := act.has_initialized()
	act.deinit()
	var after_deinit := act.has_initialized()


	# Assertions
	assert_false(before_init, "has_initialized() true before init()!")
	assert_true(after_init, "has_initialized() false after init()!")
	assert_false(after_deinit, "has_initialized() true after deinit()!")



func test_get_prev_status():  # 23

	# Prerequisites
	var theater_name := "Misc Prev Status Theater"
	var prologue_name := "Prologue Act"
	var act_name := "Misc Prev Status Act"
	var wait_frame_count := 2

	var theater := Theater.new()
	theater.name = theater_name
	add_child_autofree(theater)

	var prologue_act := Act.new()
	prologue_act.init(prologue_name)

	# Arrays so lambdas can modify them
	var prev_in_pre_setup := [Act.Status.ENTERING]
	var prev_in_post_setup := [Act.Status.ENTERING]
	var prev_in_perform_start := [Act.Status.ENTERING]
	var prev_in_pre_prologue := [Act.Status.ENTERING]
	var prev_in_prologue_complete := [Act.Status.ENTERING]
	var prev_in_post_prologue := [Act.Status.ENTERING]
	var prev_in_pre_enter := [Act.Status.ENTERING]
	var prev_in_post_enter := [Act.Status.ENTERING]
	var prev_in_pre_tick := [Act.Status.NONE]
	var prev_in_post_tick := [Act.Status.NONE]
	var prev_in_pre_physics_tick := [Act.Status.NONE]
	var prev_in_post_physics_tick := [Act.Status.NONE]
	var prev_in_pre_exit := [Act.Status.NONE]
	var prev_in_post_exit := [Act.Status.NONE]
	var prev_in_perform_end := [Act.Status.NONE]
	var prev_in_pre_cleanup := [Act.Status.ENTERING]
	var prev_in_post_cleanup := [Act.Status.ENTERING]


	# Setup act
	var act := Utilities.PrevStatusCheckAct.new()
	act.on_pre_setup.connect(func(a): prev_in_pre_setup[0] = a.get_prev_status())
	act.on_post_setup.connect(func(a): prev_in_post_setup[0] = a.get_prev_status())
	act.on_perform_start.connect(func(a): prev_in_perform_start[0] = a.get_prev_status())
	act.on_pre_prologue.connect(func(a): prev_in_pre_prologue[0] = a.get_prev_status())
	act.on_prologue_complete.connect(func(a, _p_act, _p_outcome): prev_in_prologue_complete[0] = a.get_prev_status())
	act.on_post_prologue.connect(func(a): prev_in_post_prologue[0] = a.get_prev_status())
	act.on_pre_enter.connect(func(a): prev_in_pre_enter[0] = a.get_prev_status())
	act.on_post_enter.connect(func(a): prev_in_post_enter[0] = a.get_prev_status())
	act.on_pre_tick.connect(func(a): prev_in_pre_tick[0] = a.get_prev_status())
	act.on_post_tick.connect(func(a): prev_in_post_tick[0] = a.get_prev_status())
	act.on_pre_physics_tick.connect(func(a): prev_in_pre_physics_tick[0] = a.get_prev_status())
	act.on_post_physics_tick.connect(func(a): prev_in_post_physics_tick[0] = a.get_prev_status())
	act.on_pre_exit.connect(func(a): prev_in_pre_exit[0] = a.get_prev_status())
	act.on_post_exit.connect(func(a): prev_in_post_exit[0] = a.get_prev_status())
	act.on_perform_end.connect(func(a): prev_in_perform_end[0] = a.get_prev_status())
	act.on_pre_cleanup.connect(func(a): prev_in_pre_cleanup[0] = a.get_prev_status())
	act.on_post_cleanup.connect(func(a): prev_in_post_cleanup[0] = a.get_prev_status())
	act.prologue = func(_a): return [[prologue_act]]
	act.init(act_name, theater)

	var prev_after_init := act.get_prev_status()

	act.perform()

	for i in range(wait_frame_count):
		await wait_physics_frames(1)
		await wait_process_frames(1)

	act.force_finish()

	var prev_after_perform := act.get_prev_status()

	act.deinit()


	# Assertions for init
	assert_true(prev_in_pre_setup[0] == Act.Status.NONE, "PrevStatus wrong in on_pre_setup! Prev='" + str(prev_in_pre_setup[0]) + "'")
	assert_true(act.prev_status_in_setup == Act.Status.NONE, "PrevStatus wrong in _setup()! Prev='" + str(act.prev_status_in_setup) + "'")
	assert_true(prev_in_post_setup[0] == Act.Status.INITIALIZING, "PrevStatus wrong in on_post_setup! Prev='" + str(prev_in_post_setup[0]) + "'")
	assert_true(prev_after_init == Act.Status.INITIALIZING, "PrevStatus wrong after init()! Prev='" + str(prev_after_init) + "'")


	# Assertions for prologue
	assert_true(prev_in_perform_start[0] == Act.Status.NONE, "PrevStatus wrong in on_perform_start! Prev='" + str(prev_in_perform_start[0]) + "'")
	assert_true(prev_in_pre_prologue[0] == Act.Status.NONE, "PrevStatus wrong in on_pre_prologue! Prev='" + str(prev_in_pre_prologue[0]) + "'")
	assert_true(prev_in_prologue_complete[0] == Act.Status.NONE, "PrevStatus wrong in on_prologue_complete! Prev='" + str(prev_in_prologue_complete[0]) + "'")
	assert_true(prev_in_post_prologue[0] == Act.Status.NONE, "PrevStatus wrong in on_post_prologue! Prev='" + str(prev_in_post_prologue[0]) + "'")


	# Assertions for enter
	assert_true(prev_in_pre_enter[0] == Act.Status.PROLOGUING, "PrevStatus wrong in on_pre_enter! Prev='" + str(prev_in_pre_enter[0]) + "'")
	assert_true(act.prev_status_in_enter == Act.Status.PROLOGUING, "PrevStatus wrong in _enter()! Prev='" + str(act.prev_status_in_enter) + "'")
	assert_true(prev_in_post_enter[0] == Act.Status.PROLOGUING, "PrevStatus wrong in on_post_enter! Prev='" + str(prev_in_post_enter[0]) + "'")


	# Assertions for ticks
	assert_true(prev_in_pre_tick[0] == Act.Status.ENTERING, "PrevStatus wrong in on_pre_tick! Prev='" + str(prev_in_pre_tick[0]) + "'")
	assert_true(act.prev_status_in_tick == Act.Status.ENTERING, "PrevStatus wrong in _tick()! Prev='" + str(act.prev_status_in_tick) + "'")
	assert_true(prev_in_post_tick[0] == Act.Status.ENTERING, "PrevStatus wrong in on_post_tick! Prev='" + str(prev_in_post_tick[0]) + "'")
	assert_true(prev_in_pre_physics_tick[0] == Act.Status.ENTERING, "PrevStatus wrong in on_pre_physics_tick! Prev='" + str(prev_in_pre_physics_tick[0]) + "'")
	assert_true(act.prev_status_in_physics_tick == Act.Status.ENTERING, "PrevStatus wrong in _physics_tick()! Prev='" + str(act.prev_status_in_physics_tick) + "'")
	assert_true(prev_in_post_physics_tick[0] == Act.Status.ENTERING, "PrevStatus wrong in on_post_physics_tick! Prev='" + str(prev_in_post_physics_tick[0]) + "'")


	# Assertions for exit
	assert_true(prev_in_pre_exit[0] == Act.Status.TICKING, "PrevStatus wrong in on_pre_exit! Prev='" + str(prev_in_pre_exit[0]) + "'")
	assert_true(act.prev_status_in_exit == Act.Status.TICKING, "PrevStatus wrong in _exit()! Prev='" + str(act.prev_status_in_exit) + "'")
	assert_true(prev_in_post_exit[0] == Act.Status.TICKING, "PrevStatus wrong in on_post_exit! Prev='" + str(prev_in_post_exit[0]) + "'")
	assert_true(prev_in_perform_end[0] == Act.Status.CONCLUDING, "PrevStatus wrong in on_perform_end! Prev='" + str(prev_in_perform_end[0]) + "'")
	assert_true(prev_after_perform == Act.Status.CONCLUDING, "PrevStatus wrong after perform ended! Prev='" + str(prev_after_perform) + "'")


	# Assertions for cleanup
	assert_true(prev_in_pre_cleanup[0] == Act.Status.NONE, "PrevStatus wrong in on_pre_cleanup! Prev='" + str(prev_in_pre_cleanup[0]) + "'")
	assert_true(act.prev_status_in_cleanup == Act.Status.NONE, "PrevStatus wrong in _cleanup()! Prev='" + str(act.prev_status_in_cleanup) + "'")
	assert_true(prev_in_post_cleanup[0] == Act.Status.DEINITIALIZING, "PrevStatus wrong in on_post_cleanup! Prev='" + str(prev_in_post_cleanup[0]) + "'")

	theater.queue_free()

	await wait_process_frames(1)



func test_get_tick_flags_accurate():  # 24

	# Prerequisites
	var act_name := "Misc Tick Flags Act"
	var all_combos: Array[Act.TickFlags] = [
		Act.TickFlags.NONE,
		Act.TickFlags.TICK,
		Act.TickFlags.PHYSICS_TICK,
		(Act.TickFlags.TICK | Act.TickFlags.PHYSICS_TICK) as Act.TickFlags,
	]


	# Check every combo
	for combo in all_combos:
		var act := Utilities.ReperformableInfiAct.new()
		act.override_tick_flag = combo
		act.init(act_name)


		# Assertions
		assert_true(act.get_tick_flags() == combo, "get_tick_flags() wrong for combo='" + str(combo) + "'! Flags='" + str(act.get_tick_flags()) + "'")



func test_get_lifetime_perform_count_accurate():  # 25

	# Prerequisites
	var act_name := "Misc Lifetime Perform Act"
	var fail_act_name := "Misc Fail Perform Act"
	var perform_attempts := 3
	var extra_attempts := 1


	# Successful performs
	var act := Act.new()
	act.init(act_name)

	for i in range(perform_attempts):
		act.perform()

	var lifetime_before_deinit := act.get_lifetime_perform_count()
	var count_before_deinit := act.get_perform_count()


	# Reinit and perform again
	act.deinit()
	act.init(act_name)

	for i in range(extra_attempts):
		act.perform()


	# Failed performs
	var fail_act := Utilities.FalseCanPerformAct.new()
	fail_act.init(fail_act_name)

	for i in range(perform_attempts):
		fail_act.perform()


	# Assertions
	assert_true(lifetime_before_deinit == perform_attempts, "get_lifetime_perform_count() inaccurate! Count=" + str(lifetime_before_deinit) + "  Expected=" + str(perform_attempts))
	assert_true(lifetime_before_deinit == count_before_deinit, "get_lifetime_perform_count() differs from get_perform_count() before deinit! Lifetime=" + str(lifetime_before_deinit) + "  Normal=" + str(count_before_deinit))
	assert_true(act.get_lifetime_perform_count() == perform_attempts + extra_attempts, "get_lifetime_perform_count() did not accumulate after reinit! Count=" + str(act.get_lifetime_perform_count()))
	assert_true(fail_act.get_lifetime_perform_count() == 0, "get_lifetime_perform_count() counted failed performs! Count=" + str(fail_act.get_lifetime_perform_count()))
func test_get_lifetime_tick_count_accurate():  # 26

	# Prerequisites
	var theater_name := "Misc Lifetime Tick Theater"
	var act_name := "Misc Lifetime Tick Act"
	var wait_frame_count := 3

	var theater := Theater.new()
	theater.name = theater_name
	add_child_autofree(theater)

	var tick_event_count := [0]  # Array so lambda can modify it


	# Perform Act
	var act := Utilities.TickAct.new()
	act.on_post_tick.connect(func(_a): tick_event_count[0] += 1)
	act.init(act_name, theater)
	act.perform()

	for i in range(wait_frame_count):
		await wait_process_frames(1)

	act.abort()


	# Assertions
	assert_true(act.get_lifetime_tick_count() == tick_event_count[0] && tick_event_count[0] > 0, "get_lifetime_tick_count() inaccurate! Count='" + str(act.get_lifetime_tick_count()) + "' Expected='" + str(tick_event_count[0]) + "'")
	assert_true(act.get_lifetime_tick_count() == act.get_tick_count(), "get_lifetime_tick_count() differs from get_tick_count() before deinit! Lifetime='" + str(act.get_lifetime_tick_count()) + "' Normal='" + str(act.get_tick_count()) + "'")

	theater.queue_free()
	await wait_process_frames(1)
func test_get_lifetime_physics_tick_count_accurate():  # 27

	# Prerequisites
	var theater_name := "Misc Lifetime Physics Tick Theater"
	var act_name := "Misc Lifetime Physics Tick Act"
	var wait_frame_count := 3

	var theater := Theater.new()
	theater.name = theater_name
	add_child_autofree(theater)

	var physics_tick_event_count := [0]  # Array so lambda can modify it


	# Perform Act
	var act := Utilities.PhysicsTickAct.new()
	act.on_post_physics_tick.connect(func(_a): physics_tick_event_count[0] += 1)
	act.init(act_name, theater)
	act.perform()

	for i in range(wait_frame_count):
		await wait_physics_frames(1)

	act.abort()


	# Assertions
	assert_true(act.get_lifetime_physics_tick_count() == physics_tick_event_count[0] && physics_tick_event_count[0] > 0, "get_lifetime_physics_tick_count() inaccurate! Count='" + str(act.get_lifetime_physics_tick_count()) + "' Expected='" + str(physics_tick_event_count[0]) + "'")
	assert_true(act.get_lifetime_physics_tick_count() == act.get_physics_tick_count(), "get_lifetime_physics_tick_count() differs from get_physics_tick_count() before deinit! Lifetime='" + str(act.get_lifetime_physics_tick_count()) + "' Normal='" + str(act.get_physics_tick_count()) + "'")

	theater.queue_free()
	await wait_process_frames(1)
func test_lifetime_counts_persist_after_deinit():  # 28

	# Prerequisites
	var theater_name := "Misc Lifetime Deinit Theater"
	var act_name := "Misc Lifetime Deinit Act"
	var wait_frame_count := 3
	var reset_count := 0

	var theater := Theater.new()
	theater.name = theater_name
	add_child_autofree(theater)


	# Perform Act
	var act := Utilities.PerformingCheckAct.new()
	act.init(act_name, theater)
	act.perform()

	for i in range(wait_frame_count):
		await wait_physics_frames(1)
		await wait_process_frames(1)


	# Store counts before deinit
	var lifetime_perform_before := act.get_lifetime_perform_count()
	var lifetime_tick_before := act.get_lifetime_tick_count()
	var lifetime_physics_tick_before := act.get_lifetime_physics_tick_count()

	act.deinit()


	# Assertions for lifetime counts
	assert_true(lifetime_perform_before > 0, "Act did not perform before deinit! Lifetime Perform Count=" + str(lifetime_perform_before))
	assert_true(lifetime_tick_before > 0, "Act did not tick before deinit! Lifetime Tick Count=" + str(lifetime_tick_before))
	assert_true(lifetime_physics_tick_before > 0, "Act did not physics tick before deinit! Lifetime Physics Tick Count=" + str(lifetime_physics_tick_before))
	assert_true(act.get_lifetime_perform_count() == lifetime_perform_before, "Lifetime perform count changed after deinit()! Count=" + str(act.get_lifetime_perform_count()) + "  Expected=" + str(lifetime_perform_before))
	assert_true(act.get_lifetime_tick_count() == lifetime_tick_before, "Lifetime tick count changed after deinit()! Count=" + str(act.get_lifetime_tick_count()) + "  Expected=" + str(lifetime_tick_before))
	assert_true(act.get_lifetime_physics_tick_count() == lifetime_physics_tick_before, "Lifetime physics tick count changed after deinit()! Count=" + str(act.get_lifetime_physics_tick_count()) + "  Expected=" + str(lifetime_physics_tick_before))


	# Assertions for normal counts
	assert_true(act.get_perform_count() == reset_count, "Perform count did not reset after deinit()! Count=" + str(act.get_perform_count()))
	assert_true(act.get_tick_count() == reset_count, "Tick count did not reset after deinit()! Count=" + str(act.get_tick_count()))
	assert_true(act.get_physics_tick_count() == reset_count, "Physics tick count did not reset after deinit()! Count=" + str(act.get_physics_tick_count()))

	theater.queue_free()
	await wait_process_frames(1)
