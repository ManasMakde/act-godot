extends GutTest


# 1. Is "enable changed" signal broadcasted with correct arguments when enabled/disabled?
# 2. Is "enable changed" signal not broadcasted when reassigning same value?

# 4. Is "act status change" signal broadcasted with correct arguments on every status change?
# 5. Is "act status change" signal not broadcasted for acts without theater?

# 6. Does perform_all() perform all acts exactly once?
# 7. Does perform_all() not perform all when theater is disabled?
# 8. Does perform_all() not perform acts that are disabled, blocked or when theater is disabled?

# 9. Does retry_all() retry performing acts and perform non performing acts?
# 10. Does retry_all() not retry acts when theater is disabled?

# 11. Does abort_all() abort all performing acts with "Interrupted" outcome?
# 12. Does abort_all() not affect acts of another theater?
# 13. Can all acts perform again after abort_all()?

# 14. Does set_enabled() change is_enabled()?
# 15. Does set_enabled(false) abort all performing acts?
# 16. Does set_enabled(false) cancel all deferred performs, retries and aborts?
# 17. Can acts perform again after set_enabled(true)?

# 18. Does has_act() return true only for acts added to the theater (false after deinit(), other theater, null)?

# 20. Does are_any_performing() return correct state (none, some, all, after finish)?
# 21. Does get_all_performing_acts() return only performing acts?
# 22. Does get_all_acts() return all acts assigned to theater and drop them after deinit()?

# 23. Does removing theater from the tree or freeing theater abort all acts and cancel deferred operations?
# 24. Do acts tick on matching updates (process, physics process) and stop after finish?


func test_enabled_changed():  # 1

	# Prerequisites
	var theater_name := "Test Theater"
	var expected_count := 2
	var received_theaters: Array[Theater] = []
	var received_states: Array[bool] = []


	# Setup theater
	var theater := Theater.new()
	theater.name = theater_name
	add_child_autofree(theater)
	theater.on_enable_changed.connect(func(t, new_is_enabled):
		received_theaters.append(t)
		received_states.append(new_is_enabled)
	)


	# Disable then enable
	theater.set_enabled(false)
	theater.set_enabled(true)


	# Assertions
	assert_true(received_states.size() == expected_count, "on_enable_changed not invoked exactly " + str(expected_count) + " times! Count=" + str(received_states.size()))
	assert_true(received_theaters.all(func(t): return t == theater), "on_enable_changed first argument is invalid!")
	assert_false(received_states[0], "on_enable_changed second argument is not false on disable!")
	assert_true(received_states[1], "on_enable_changed second argument is not true on enable!")


	theater.queue_free()
	await wait_process_frames(1)
func test_enabled_changed_not_on_same_value():  # 2

	# Prerequisites
	var theater_name := "Test Theater"
	var invoke_count := [0]  # Array so lambda can modify it
	var expected_count_after_first_change := 1


	# Setup theater
	var theater := Theater.new()
	theater.name = theater_name
	add_child_autofree(theater)
	theater.on_enable_changed.connect(func(_t, _new_is_enabled): invoke_count[0] += 1)


	# Reassign enabled value
	theater.set_enabled(true)
	var count_after_same_enable: int = invoke_count[0]


	# Disable twice
	theater.set_enabled(false)
	theater.set_enabled(false)


	# Assertions
	assert_true(count_after_same_enable == 0, "on_enable_changed invoked despite reassigning same value! Count=" + str(count_after_same_enable))
	assert_true(invoke_count[0] == expected_count_after_first_change, "on_enable_changed invoked again despite disabling twice! Count=" + str(invoke_count[0]))


	theater.queue_free()
	await wait_process_frames(1)



func test_act_status_change():  # 4

	# Prerequisites
	var theater_name := "Test Theater"
	var act_name := "Test Act"
	var expected_statuses: Array[Act.Status] = [
		Act.Status.PROLOGUING,
		Act.Status.ENTERING,
		Act.Status.EXITING,
		Act.Status.CONCLUDING,
		Act.Status.NONE
	]
	var received_theaters: Array[Theater] = []
	var received_acts: Array[Act] = []
	var received_statuses: Array[Act.Status] = []


	# Setup theater and act, Subscribed after init
	var theater := Theater.new()
	theater.name = theater_name
	add_child_autofree(theater)
	var act := Utilities.ManualFinishAct.new()
	act.init(act_name, theater)
	theater.on_act_status_change.connect(func(t, a):
		received_theaters.append(t)
		received_acts.append(a)
		received_statuses.append(a.get_status())
	)


	# Perform and finish
	act.perform()
	act.manual_finish()


	# Assertions
	assert_true(received_statuses == expected_statuses, "on_act_status_change statuses invalid! Received='" + str(received_statuses) + "'  Expected='" + str(expected_statuses) + "'")
	assert_true(received_theaters.all(func(t): return t == theater), "on_act_status_change first argument is invalid!")
	assert_true(received_acts.all(func(a): return a == act), "on_act_status_change second argument is invalid!")


	theater.queue_free()
	await wait_process_frames(1)
func test_act_status_change_not_for_acts_without_theater():  # 5

	# Prerequisites
	var theater_name := "Test Theater"
	var act_name := "Test Act"
	var invoke_count := [0]  # Array so lambda can modify it


	# Setup theater and act without theater
	var theater := Theater.new()
	theater.name = theater_name
	add_child_autofree(theater)
	theater.on_act_status_change.connect(func(_t, _a): invoke_count[0] += 1)

	var act := Utilities.ManualFinishAct.new()
	act.init(act_name)


	# Perform and finish
	act.perform()
	act.manual_finish()


	# Assertions
	assert_true(invoke_count[0] == 0, "on_act_status_change invoked for act without theater! Count=" + str(invoke_count[0]))


	theater.queue_free()
	await wait_process_frames(1)



func test_perform_all_performs_all_once():  # 6

	# Prerequisites
	var theater_name := "Test Theater"
	var act_name_prefix := "Test Act "
	var act_count := 3
	var expected_perform_count := 1


	# Setup theater and acts
	var theater := Theater.new()
	theater.name = theater_name
	add_child_autofree(theater)
	var acts: Array[Act] = []
	for i in range(act_count):
		var act := Act.new()
		act.init(act_name_prefix + str(i), theater)
		acts.append(act)


	# Perform all
	theater.perform_all()


	# Assertions
	for act in acts:
		assert_true(act.get_perform_count() == expected_perform_count, act.get_name() + " did not perform exactly once! Perform Count=" + str(act.get_perform_count()))


	theater.queue_free()
	await wait_process_frames(1)
func test_perform_all_not_when_theater_disabled():  # 7

	# Prerequisites
	var theater_name := "Test Theater"
	var act_name_prefix := "Test Act "
	var act_count := 3
	var expected_perform_count := 0


	# Setup disabled theater and acts
	var theater := Theater.new()
	theater.name = theater_name
	add_child_autofree(theater)
	var acts: Array[Act] = []
	for i in range(act_count):
		var act := Act.new()
		act.init(act_name_prefix + str(i), theater)
		acts.append(act)
	theater.set_enabled(false)


	# Perform all
	theater.perform_all()


	# Assertions
	for act in acts:
		assert_true(act.get_perform_count() == expected_perform_count, act.get_name() + " performed despite theater being disabled! Perform Count=" + str(act.get_perform_count()))


	theater.queue_free()
	await wait_process_frames(1)
func test_perform_all_skips_disabled_and_blocked_acts():  # 8

	# Prerequisites
	var theater_name := "Test Theater"
	var expected_perform_count := 1
	var expected_skipped_count := 0


	# Setup theater and acts
	var theater := Theater.new()
	theater.name = theater_name
	add_child_autofree(theater)

	var normal_act := Act.new()
	normal_act.init("Normal Act", theater)

	var disabled_act := Act.new()
	disabled_act.init("Disabled Act", theater)
	disabled_act.set_enabled(false)

	var blocked_act := Act.new()
	blocked_act.init("Blocked Act", theater)

	var blocker_act := Utilities.WaitInfiniAct.new()
	blocker_act.init("Blocker Act")
	blocker_act.block = func(_a): return {blocked_act: Act.BlockType.PERSISTENT}
	blocker_act.perform()


	# Perform all
	theater.perform_all()


	# Assertions
	assert_true(blocked_act.is_blocked(), "Blocked act is not blocked!")
	assert_true(normal_act.get_perform_count() == expected_perform_count, "Normal act did not perform exactly once! Perform Count=" + str(normal_act.get_perform_count()))
	assert_true(disabled_act.get_perform_count() == expected_skipped_count, "Disabled act performed! Perform Count=" + str(disabled_act.get_perform_count()))
	assert_true(blocked_act.get_perform_count() == expected_skipped_count, "Blocked act performed! Perform Count=" + str(blocked_act.get_perform_count()))


	theater.queue_free()
	await wait_process_frames(1)



func test_retry_all_retries_and_performs():  # 9

	# Prerequisites
	var theater_name := "Test Theater"
	var expected_retried_count := 2
	var expected_performed_count := 1


	# Setup theater and acts
	var theater := Theater.new()
	theater.name = theater_name
	add_child_autofree(theater)

	var performing_act := Utilities.WaitInfiniAct.new()
	performing_act.init("Performing Act", theater)
	performing_act.perform()

	var idle_act := Act.new()
	idle_act.init("Idle Act", theater)


	# Retry all
	theater.retry_all()


	# Assertions
	assert_true(performing_act.get_perform_count() == expected_retried_count, "Performing act did not retry! Perform Count=" + str(performing_act.get_perform_count()))
	assert_true(performing_act.get_status() == Act.Status.ENTERING, "Performing act did not re enter after retrying! Status=" + str(performing_act.get_status()))
	assert_true(idle_act.get_perform_count() == expected_performed_count, "Idle act did not perform on retry_all()! Perform Count=" + str(idle_act.get_perform_count()))


	theater.queue_free()
	await wait_process_frames(1)
func test_retry_all_not_when_theater_disabled():  # 10

	# Prerequisites
	var theater_name := "Test Theater"
	var expected_performing_count := 1
	var expected_idle_count := 0


	# Setup theater and acts
	var theater := Theater.new()
	theater.name = theater_name
	add_child_autofree(theater)

	var performing_act := Utilities.WaitInfiniAct.new()
	performing_act.init("Performing Act", theater)
	performing_act.perform()

	var idle_act := Act.new()
	idle_act.init("Idle Act", theater)


	# Disable theater then retry all
	theater.set_enabled(false)
	theater.retry_all()


	# Assertions
	assert_true(performing_act.get_perform_count() == expected_performing_count, "Performing act retried despite theater being disabled! Perform Count=" + str(performing_act.get_perform_count()))
	assert_false(performing_act.is_performing(), "Performing act is still performing despite theater being disabled!")
	assert_true(idle_act.get_perform_count() == expected_idle_count, "Idle act performed despite theater being disabled! Perform Count=" + str(idle_act.get_perform_count()))


	theater.queue_free()
	await wait_process_frames(1)



func test_abort_all_interrupts_all_acts():  # 11

	# Prerequisites
	var theater_name := "Test Theater"
	var act_name_prefix := "Test Act "
	var act_count := 3


	# Setup theater and perform acts
	var theater := Theater.new()
	theater.name = theater_name
	add_child_autofree(theater)
	var acts: Array[Act] = []
	for i in range(act_count):
		var act := Utilities.WaitInfiniAct.new()
		act.init(act_name_prefix + str(i), theater)
		act.perform()
		acts.append(act)


	# Abort all
	theater.abort_all()


	# Assertions
	for act in acts:
		assert_false(act.is_performing(), act.get_name() + " still performing despite abort_all()!")
		assert_true(act.get_outcome() == Act.Outcome.INTERRUPTED, act.get_name() + " outcome is not 'Interrupted'! Outcome=" + str(act.get_outcome()))


	theater.queue_free()
	await wait_process_frames(1)
func test_abort_all_not_affect_other_theater():  # 12

	# Prerequisites
	var theater_name := "Test Theater"
	var other_theater_name := "Other Test Theater"


	# Setup theaters and perform acts
	var theater := Theater.new()
	theater.name = theater_name
	add_child_autofree(theater)
	var other_theater := Theater.new()
	other_theater.name = other_theater_name
	add_child_autofree(other_theater)

	var act := Utilities.WaitInfiniAct.new()
	act.init("Test Act", theater)
	act.perform()

	var other_act := Utilities.WaitInfiniAct.new()
	other_act.init("Other Test Act", other_theater)
	other_act.perform()


	# Abort all on first theater
	theater.abort_all()


	# Assertions
	assert_false(act.is_performing(), "Act still performing despite abort_all()!")
	assert_true(other_act.is_performing(), "Act of other theater aborted by abort_all()!")


	theater.queue_free()
	other_theater.queue_free()
	await wait_process_frames(1)
func test_perform_after_abort_all():  # 13

	# Prerequisites
	var theater_name := "Test Theater"
	var act_name_prefix := "Test Act "
	var act_count := 3


	# Setup theater and perform acts
	var theater := Theater.new()
	theater.name = theater_name
	add_child_autofree(theater)
	var acts: Array[Act] = []
	for i in range(act_count):
		var act := Utilities.WaitInfiniAct.new()
		act.init(act_name_prefix + str(i), theater)
		act.perform()
		acts.append(act)


	# Abort all then reperform
	theater.abort_all()
	for act in acts:
		act.perform()


	# Assertions
	for act in acts:
		assert_true(act.is_performing(), act.get_name() + " did not perform after abort_all()!")


	theater.queue_free()
	await wait_process_frames(1)



func test_set_enabled_changes_is_enabled():  # 14

	# Prerequisites
	var theater_name := "Test Theater"


	# Toggle enabled
	var theater := Theater.new()
	theater.name = theater_name
	add_child_autofree(theater)

	var is_enabled_by_default := theater.is_enabled()
	theater.set_enabled(false)
	var is_enabled_after_disable := theater.is_enabled()
	theater.set_enabled(true)
	var is_enabled_after_enable := theater.is_enabled()


	# Assertions
	assert_true(is_enabled_by_default, "is_enabled() false despite theater being enabled by default!")
	assert_false(is_enabled_after_disable, "is_enabled() true despite set_enabled(false)!")
	assert_true(is_enabled_after_enable, "is_enabled() false despite set_enabled(true)!")


	theater.queue_free()
	await wait_process_frames(1)
func test_set_enabled_false_aborts_all_acts():  # 15

	# Prerequisites
	var theater_name := "Test Theater"
	var act_name_prefix := "Test Act "
	var act_count := 3


	# Setup theater and perform acts
	var theater := Theater.new()
	theater.name = theater_name
	add_child_autofree(theater)
	var acts: Array[Act] = []
	for i in range(act_count):
		var act := Utilities.WaitInfiniAct.new()
		act.init(act_name_prefix + str(i), theater)
		act.perform()
		acts.append(act)


	# Disable theater
	theater.set_enabled(false)


	# Assertions
	for act in acts:
		assert_false(act.is_performing(), act.get_name() + " still performing despite theater being disabled!")
		assert_true(act.get_outcome() == Act.Outcome.INTERRUPTED, act.get_name() + " outcome is not 'Interrupted'! Outcome=" + str(act.get_outcome()))


	theater.queue_free()
	await wait_process_frames(1)
func test_set_enabled_false_cancels_deferred():  # 16

	# Prerequisites
	var theater_name := "Test Theater"
	var all_flags := (Act.TickFlags.TICK | Act.TickFlags.PHYSICS_TICK) as Act.TickFlags
	var expected_perform_defer_count := 0
	var expected_retry_defer_count := 2


	# Setup theater and acts
	var theater := Theater.new()
	theater.name = theater_name
	add_child_autofree(theater)

	var perform_defer_act := Act.new()
	perform_defer_act.init("Perform Defer Act", theater)

	var retry_defer_act := Utilities.WaitInfiniAct.new()
	retry_defer_act.init("Retry Defer Act", theater)
	retry_defer_act.perform()

	var abort_defer_act := Utilities.WaitInfiniAct.new()
	abort_defer_act.init("Abort Defer Act", theater)
	abort_defer_act.perform()


	# Defer operations then disable and enable theater
	perform_defer_act.perform_deferred(all_flags)
	retry_defer_act.retry_deferred(all_flags)
	abort_defer_act.abort_deferred(all_flags)

	theater.set_enabled(false)
	theater.set_enabled(true)


	# Reperform so leftover deferred operations would be visible
	retry_defer_act.perform()
	abort_defer_act.perform()

	await wait_physics_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_true(perform_defer_act.get_perform_count() == expected_perform_defer_count, "Deferred perform fired despite theater being disabled! Perform Count=" + str(perform_defer_act.get_perform_count()))
	assert_true(retry_defer_act.get_perform_count() == expected_retry_defer_count, "Deferred retry fired despite theater being disabled! Perform Count=" + str(retry_defer_act.get_perform_count()))
	assert_true(abort_defer_act.is_performing(), "Deferred abort fired despite theater being disabled!")


	theater.queue_free()
func test_perform_after_set_enabled_true():  # 17

	# Prerequisites
	var theater_name := "Test Theater"


	# Setup theater and act
	var theater := Theater.new()
	theater.name = theater_name
	add_child_autofree(theater)
	var act := Utilities.WaitInfiniAct.new()
	act.init("Test Act", theater)


	# Perform while disabled then enabled
	theater.set_enabled(false)
	act.perform()
	var performing_while_disabled := act.is_performing()

	theater.set_enabled(true)
	act.perform()


	# Assertions
	assert_false(performing_while_disabled, "Act performed while theater was disabled!")
	assert_true(act.is_performing(), "Act did not perform after theater was enabled again!")


	theater.queue_free()
	await wait_process_frames(1)



func test_has_act_valid():  # 18

	# Prerequisites
	var theater_name := "Test Theater"
	var other_theater_name := "Other Test Theater"


	# Setup theaters and acts
	var theater := Theater.new()
	theater.name = theater_name
	add_child_autofree(theater)
	var other_theater := Theater.new()
	other_theater.name = other_theater_name
	add_child_autofree(other_theater)

	var act := Act.new()
	act.init("Test Act", theater)

	var other_act := Act.new()
	other_act.init("Other Test Act", other_theater)

	var never_added_act := Act.new()
	never_added_act.init("Never Added Act")


	# Check before and after deinit
	var has_act_before_deinit := theater.has_act(act)
	act.deinit()
	var has_act_after_deinit := theater.has_act(act)


	# Assertions
	assert_true(has_act_before_deinit, "has_act() false for act added to theater!")
	assert_false(has_act_after_deinit, "has_act() true after deinit()!")
	assert_false(theater.has_act(other_act), "has_act() true for act of other theater!")
	assert_false(theater.has_act(never_added_act), "has_act() true for act without theater!")
	assert_false(theater.has_act(null), "has_act() true for null!")


	theater.queue_free()
	other_theater.queue_free()
	await wait_process_frames(1)



func test_are_any_performing_valid():  # 20

	# Prerequisites
	var theater_name := "Test Theater"


	# Setup theater and acts
	var theater := Theater.new()
	theater.name = theater_name
	add_child_autofree(theater)

	var act_a := Utilities.WaitInfiniAct.new()
	act_a.init("Test Act A", theater)

	var act_b := Utilities.ManualFinishAct.new()
	act_b.init("Test Act B", theater)


	# Check at every stage
	var any_when_none := theater.are_any_performing()

	act_a.perform()
	var any_when_some := theater.are_any_performing()

	act_b.perform()
	var any_when_all := theater.are_any_performing()

	act_a.abort()
	act_b.manual_finish()
	var any_after_finish := theater.are_any_performing()


	# Assertions
	assert_false(any_when_none, "are_any_performing() true despite no acts performing!")
	assert_true(any_when_some, "are_any_performing() false despite one act performing!")
	assert_true(any_when_all, "are_any_performing() false despite all acts performing!")
	assert_false(any_after_finish, "are_any_performing() true after all acts finished!")


	theater.queue_free()
	await wait_process_frames(1)
func test_get_all_performing_acts_valid():  # 21

	# Prerequisites
	var theater_name := "Test Theater"
	var expected_performing_count := 2
	var expected_count_after_abort := 1


	# Setup theater and acts
	var theater := Theater.new()
	theater.name = theater_name
	add_child_autofree(theater)

	var act_a := Utilities.WaitInfiniAct.new()
	act_a.init("Test Act A", theater)
	act_a.perform()

	var act_b := Utilities.WaitInfiniAct.new()
	act_b.init("Test Act B", theater)
	act_b.perform()

	var idle_act := Act.new()
	idle_act.init("Idle Act", theater)


	# Check before and after abort
	var performing_acts := theater.get_all_performing_acts()
	act_a.abort()
	var performing_acts_after_abort := theater.get_all_performing_acts()


	# Assertions
	assert_true(performing_acts.has(act_a), "get_all_performing_acts() does not contain Act A!")
	assert_true(performing_acts.has(act_b), "get_all_performing_acts() does not contain Act B!")
	assert_false(performing_acts.has(idle_act), "get_all_performing_acts() contains idle act!")
	assert_true(performing_acts.size() == expected_performing_count, "get_all_performing_acts() returned incorrect count! Count=" + str(performing_acts.size()))
	assert_true(performing_acts_after_abort.size() == expected_count_after_abort && performing_acts_after_abort.has(act_b), "get_all_performing_acts() invalid after abort! Count=" + str(performing_acts_after_abort.size()))


	theater.queue_free()
	await wait_process_frames(1)
func test_get_all_acts_valid():  # 22

	# Prerequisites
	var theater_name := "Test Theater"
	var act_name_prefix := "Test Act "
	var act_count := 3


	# Setup theater and acts
	var theater := Theater.new()
	theater.name = theater_name
	add_child_autofree(theater)
	var acts: Array[Act] = []
	for i in range(act_count):
		var act := Act.new()
		act.init(act_name_prefix + str(i), theater)
		acts.append(act)


	# Check before and after deinit
	var all_acts := theater.get_all_acts()
	var deinit_act := acts[0]
	deinit_act.deinit()
	var all_acts_after_deinit := theater.get_all_acts()


	# Assertions
	for act in acts:
		assert_true(all_acts.has(act), "get_all_acts() does not contain " + act.get_name() + "!")
	assert_true(all_acts.size() == act_count, "get_all_acts() returned incorrect count! Count=" + str(all_acts.size()))
	assert_false(all_acts_after_deinit.has(deinit_act), "get_all_acts() still contains act after deinit()!")
	assert_true(all_acts_after_deinit.size() == act_count - 1, "get_all_acts() returned incorrect count after deinit()! Count=" + str(all_acts_after_deinit.size()))


	theater.queue_free()
	await wait_process_frames(1)



func test_lifecycle_aborts_all_and_cancels_deferred():  # 23

	# Prerequisites
	var theater_name := "Test Theater"
	var all_flags := (Act.TickFlags.TICK | Act.TickFlags.PHYSICS_TICK) as Act.TickFlags
	var expected_perform_defer_count := 0


	# Theater removed from the tree
	var object_theater := Theater.new()
	object_theater.name = theater_name
	add_child_autofree(object_theater)

	var object_act := Utilities.WaitInfiniAct.new()
	object_act.init("Object Act", object_theater)
	object_act.perform()
	object_act.abort_deferred(all_flags)

	var object_defer_act := Act.new()
	object_defer_act.init("Object Defer Act", object_theater)
	object_defer_act.perform_deferred(all_flags)

	remove_child(object_theater)
	var performing_after_deactivate := object_act.is_performing()
	add_child(object_theater)

	object_act.perform()

	await wait_physics_frames(1)
	await wait_process_frames(1)


	# Assertions
	assert_false(performing_after_deactivate, "Object: Act still performing after theater removed from the tree!")
	assert_true(object_act.is_performing(), "Object: Deferred abort fired after theater removed from the tree!")
	assert_true(object_defer_act.get_perform_count() == expected_perform_defer_count, "Object: Deferred perform fired after theater removed from the tree! Perform Count=" + str(object_defer_act.get_perform_count()))

	object_theater.queue_free()


	# Theater freed
	var destroy_theater := Theater.new()
	destroy_theater.name = theater_name
	add_child_autofree(destroy_theater)

	var destroy_act := Utilities.WaitInfiniAct.new()
	destroy_act.init("Destroy Act", destroy_theater)
	destroy_act.perform()

	destroy_theater.queue_free()

	await wait_process_frames(1)


	# Assertions
	assert_false(destroy_act.is_performing(), "Destroy: Act still performing after theater freed!")
func test_acts_tick_on_matching_updates():  # 24

	# Prerequisites
	var theater_name := "Test Theater"
	var wait_frame_count := 3
	var no_tick_count := 0


	# Setup theater and acts
	var theater := Theater.new()
	theater.name = theater_name
	add_child_autofree(theater)

	var tick_act := Utilities.TickAct.new()
	tick_act.init("Tick Act", theater)
	tick_act.perform()

	var physics_tick_act := Utilities.PhysicsTickAct.new()
	physics_tick_act.init("Physics Tick Act", theater)
	physics_tick_act.perform()


	# Wait for updates
	for i in range(wait_frame_count):
		await wait_physics_frames(1)
		await wait_process_frames(1)


	# Assertions for matching updates
	assert_true(tick_act.get_tick_count() > no_tick_count, "Tick act did not tick on process!")
	assert_true(tick_act.get_physics_tick_count() == no_tick_count, "Tick act ticked on non matching updates!")
	assert_true(physics_tick_act.get_physics_tick_count() > no_tick_count, "Physics tick act did not tick on physics process!")
	assert_true(physics_tick_act.get_tick_count() == no_tick_count, "Physics tick act ticked on non matching updates!")


	# Finish acts and store counts
	tick_act.abort()
	physics_tick_act.abort()

	var tick_count_after_finish := tick_act.get_tick_count()
	var physics_tick_count_after_finish := physics_tick_act.get_physics_tick_count()

	for i in range(wait_frame_count):
		await wait_physics_frames(1)
		await wait_process_frames(1)


	# Assertions for finished acts
	assert_true(tick_act.get_tick_count() == tick_count_after_finish, "Tick act kept ticking after finish! Count=" + str(tick_act.get_tick_count()))
	assert_true(physics_tick_act.get_physics_tick_count() == physics_tick_count_after_finish, "Physics tick act kept ticking after finish! Count=" + str(physics_tick_act.get_physics_tick_count()))


	theater.queue_free()
	await wait_process_frames(1)
