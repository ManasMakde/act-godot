extends GutTest


# 1. Are "pre perform request" & "post perform request" signals being broadcasted (with correct arguments)?
# 2. Are "perform start" & "perform end" signals being broadcasted (with correct arguments)?

# 3. Does perform fail when act disabled?
# 4. Does perform fail when theater disabled?
# 5. Does perform fail when act blocked?
# 6. Does perform fail when already performing and cannot reperform?
# 7. Does perform fail when external condition is false?
# 8. Does perform fail when overriden _can_perform() is false?
# 9. Does perform fail when called while exiting?

# 10. Does perform succeed when act enabled?
# 11. Does perform succeed when theater enabled?
# 12. Does perform succeed when already performing and can reperform?
# 13. Does perform succeed when external condition is true?
# 14. Does perform succeed when overriden _can_perform() is true?

# 15. Does _can_reperform work correctly?

# 16. Does perform fail from on_pre_setup?
# 17. Does perform succeed from on_post_setup?
# 18. Does reperform succeed from on_perform_start?
# 19. Does reperform succeed from on_pre_prologue?
# 20. Does reperform succeed from on_prologue_complete?
# 21. Does reperform succeed from on_post_prologue?
# 22. Does reperform succeed from on_pre_enter?
# 23. Does reperform succeed from on_post_enter?
# 24. Does reperform succeed from on_pre_tick?
# 25. Does reperform succeed from on_post_tick?
# 26. Does reperform succeed from on_pre_physics_tick?
# 27. Does reperform succeed from on_post_physics_tick?
# 28. Does reperform fail from on_pre_exit?
# 29. Does reperform fail from on_post_exit?
# 30. Does perform succeed from on_perform_end?
# 31. Does reperform fail from on_pre_cleanup?
# 32. Does reperform succeed from on_post_cleanup?
# 33. Does perform succeed from on_enable_changed?
# 34. Does perform succeed from on_block_changed?


func test_on_perform_pre_and_post_req():  # 1

	# Prerequisites
	var pre_req_tag := "PreReq"
	var post_req_tag := "PostReq"
	var start_tag := "Start"
	var event_order: Array[String] = []


	# Successful perform (arrays so lambdas can modify them)
	var was_pre_req_invoked := [false]
	var pre_req_arg1 := [null]
	var was_post_req_invoked := [false]
	var post_req_arg1 := [null]
	var post_req_arg2 := [false]

	var act := Act.new()
	act.on_pre_perform_req.connect(func(a):
		was_pre_req_invoked[0] = true
		pre_req_arg1[0] = a
		event_order.append(pre_req_tag)
	)
	act.on_post_perform_req.connect(func(a, will_perform):
		was_post_req_invoked[0] = true
		post_req_arg1[0] = a
		post_req_arg2[0] = will_perform
		event_order.append(post_req_tag)
	)
	act.on_perform_start.connect(func(_a): event_order.append(start_tag))
	act.init("Test Act")
	act.perform()


	# Assertions for successful perform
	assert_true(was_pre_req_invoked[0], "on_pre_perform_req not invoked!")
	assert_true(pre_req_arg1[0] == act, "on_pre_perform_req first argument is invalid! Arg1='" + str(pre_req_arg1[0]) + "'")
	assert_true(was_post_req_invoked[0], "on_post_perform_req not invoked!")
	assert_true(post_req_arg1[0] == act, "on_post_perform_req first argument is invalid! Arg1='" + str(post_req_arg1[0]) + "'")
	assert_true(post_req_arg2[0] == true, "on_post_perform_req second argument is not true despite act performing! Arg2='" + str(post_req_arg2[0]) + "'")
	assert_true(event_order.size() == 3 && event_order[0] == pre_req_tag && event_order[1] == post_req_tag && event_order[2] == start_tag, "Perform request events invalid order! Order='" + ",".join(event_order) + "'")


	# Failed perform
	was_pre_req_invoked[0] = false
	was_post_req_invoked[0] = false
	post_req_arg2[0] = true

	var fail_act := Utilities.FalseCanPerformAct.new()
	fail_act.on_pre_perform_req.connect(func(_a): was_pre_req_invoked[0] = true)
	fail_act.on_post_perform_req.connect(func(_a, will_perform):
		was_post_req_invoked[0] = true
		post_req_arg2[0] = will_perform
	)
	fail_act.init("Fail Act")
	fail_act.perform()


	# Assertions for failed perform
	assert_true(was_pre_req_invoked[0], "on_pre_perform_req not invoked despite perform failing!")
	assert_true(was_post_req_invoked[0], "on_post_perform_req not invoked despite perform failing!")
	assert_true(post_req_arg2[0] == false, "on_post_perform_req second argument is not false despite perform failing! Arg2='" + str(post_req_arg2[0]) + "'")
	assert_true(fail_act.get_perform_count() == 0, "Act performed despite _can_perform() being false! Perform Count=" + str(fail_act.get_perform_count()))
func test_on_perform_start_and_end():  # 2

	# Prerequisites (arrays so lambdas can modify them)
	var was_start_invoked := [false]
	var start_arg1 := [null]
	var was_end_invoked := [false]
	var end_arg1 := [null]


	# Perform Act
	var act := Act.new()
	act.on_perform_start.connect(func(a):
		was_start_invoked[0] = true
		start_arg1[0] = a
	)
	act.on_perform_end.connect(func(a):
		was_end_invoked[0] = true
		end_arg1[0] = a
	)
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(was_start_invoked[0], "on_perform_start not invoked!")
	assert_true(start_arg1[0] == act, "on_perform_start first argument is invalid! Arg1=`" + str(start_arg1[0]) + "`")
	assert_true(was_end_invoked[0], "on_perform_end not invoked!")
	assert_true(end_arg1[0] == act, "on_perform_end first argument is invalid! Arg1=`" + str(end_arg1[0]) + "`")



func test_perform_when_disabled():  # 3

	# Perform Act
	var act := Act.new()
	act.init("Test Act", null)

	var was_enabled := act.is_enabled()
	act.set_enabled(false)
	var was_disabled := !act.is_enabled()
	act.set_enabled(true)
	var was_re_enabled := act.is_enabled()


	# Assertions
	assert_true(was_enabled, "Act not enabled by default!")
	assert_true(was_disabled, "Act disabling failed!")
	assert_true(was_re_enabled, "Act re-enabling after disabling failed!")
func test_perform_when_theater_disabled():  # 4

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)
	theater.set_enabled(false)


	# Perform Act
	var act := Utilities.WaitInfiniAct.new()
	act.init("Test Act", theater)
	act.perform()


	# Assertions
	assert_false(act.is_performing(), "Act performed despite theater being disabled!")


	theater.queue_free()
	await wait_process_frames(1)
func test_perform_when_blocked():  # 5

	# Perform First Block Later
	var pfbl_act := Utilities.WaitInfiniAct.new()
	pfbl_act.init("Test Act")
	pfbl_act.perform()

	var pfbl_blocking_act := Utilities.WaitInfiniAct.new()
	pfbl_blocking_act.init("Blocking Act")
	pfbl_blocking_act.block = func(_a): return {pfbl_act: Act.BlockType.PERSISTENT}
	pfbl_blocking_act.perform()

	var is_performing_pfbl := pfbl_act.is_performing()
	var is_blocked_pfbl := pfbl_act.is_blocked()


	# Block First Perform Later
	var bfpl_act := Utilities.WaitInfiniAct.new()
	bfpl_act.init("Test Act")

	var bfpl_blocking_act := Utilities.WaitInfiniAct.new()
	bfpl_blocking_act.init("Blocking Act")
	bfpl_blocking_act.block = func(_a): return {bfpl_act: Act.BlockType.PERSISTENT}
	bfpl_blocking_act.perform()

	bfpl_act.perform()


	var is_performing_bfpl := bfpl_act.is_performing()
	var is_blocked_bfpl := bfpl_act.is_blocked()


	# Assertions
	assert_true(!is_performing_pfbl, "Act is performing despite being blocked (Perform First Block Later)!")
	assert_true(is_blocked_pfbl, "Act is unblocked despite being blocked (Perform First Block Later)!")
	assert_true(!is_performing_bfpl, "Act is performing despite being blocked (Block First Perform Later)!")
	assert_true(is_blocked_bfpl, "Act is unblocked despite being blocked (Block First Perform Later)!")
func test_perform_when_cannot_reperform():  # 6

	# Perform Act
	var act := Utilities.NonReperformableInfiAct.new()
	var enter_count := [0]  # Array so lambda can modify it
	act.on_pre_enter.connect(func(_a):
		enter_count[0] += 1
	)
	act.init("Test Act")
	act.perform()
	act.perform()


	# Assertions
	assert_true(enter_count[0] == 1, "Act reperformed despite _can_reperform being false!")
func test_perform_when_external_condition_false():  # 7

	# Perform Act
	var act := Utilities.WaitInfiniAct.new()
	act.condition = func(_a): return false
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(!act.is_performing(), "Act performed despite external condition being false!")
func test_perform_when_can_perform_false():  # 8

	# Perform Act
	var act := Utilities.FalseCanPerformAct.new()
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(!act.is_performing(), "Act performed despite _can_perform() being false!")
func test_perform_when_exiting():  # 9

	# Prerequisites (arrays so lambdas can modify them)
	var pre_exit_result := [true]
	var post_exit_result := [true]
	var status_in_pre_exit := [Act.Status.NONE]
	var status_in_post_exit := [Act.Status.NONE]


	# Perform Act
	var act := Utilities.ManualFinishAct.new()
	act.can_reperform_override = true
	act.on_pre_exit.connect(func(a):
		status_in_pre_exit[0] = a.get_status()
		pre_exit_result[0] = a.perform()
	)
	act.on_post_exit.connect(func(a):
		status_in_post_exit[0] = a.get_status()
		post_exit_result[0] = a.perform()
	)
	act.init("Test Act")
	act.perform()
	act.manual_finish()


	# Assertions
	assert_true(status_in_pre_exit[0] == Act.Status.EXITING, "Act not exiting in on_pre_exit! Status='" + str(status_in_pre_exit[0]) + "'")
	assert_true(status_in_post_exit[0] == Act.Status.EXITING, "Act not exiting in on_post_exit! Status='" + str(status_in_post_exit[0]) + "'")
	assert_false(pre_exit_result[0], "perform() succeeded from on_pre_exit while exiting!")
	assert_false(post_exit_result[0], "perform() succeeded from on_post_exit while exiting!")
	assert_true(act.get_perform_count() == 1, "Act reperformed while exiting! Perform Count=" + str(act.get_perform_count()))


func test_perform_when_enabled():  # 10

	# Perform Act
	var act := Utilities.WaitInfiniAct.new()
	act.init("Test Act")
	act.set_enabled(true)
	act.perform()


	# Assertions
	assert_true(act.is_performing(), "Act did not perform despite being enabled!")
func test_perform_when_theater_enabled():  # 11

	# Prerequisites
	var theater := Theater.new()
	add_child_autofree(theater)


	# Perform Act
	var act := Utilities.WaitInfiniAct.new()
	act.init("Test Act", theater)
	theater.set_enabled(true)
	act.perform()


	# Assertions
	assert_true(act.is_performing(), "Act did not perform despite theater being enabled!")


	theater.queue_free()
	await wait_process_frames(1)
func test_perform_when_can_reperform():  # 12

	# Perform Act
	var act := Utilities.ReperformableInfiAct.new()
	var enter_count := [0]  # Array so lambda can modify it
	act.on_pre_enter.connect(func(_a):
		enter_count[0] += 1
	)
	act.init("Test Act")
	act.perform()
	act.perform()


	# Assertions
	assert_true(enter_count[0] == 2, "Act did not reperform despite _can_reperform being true!")
func test_perform_when_external_condition_true():  # 13

	# Perform Act
	var act := Utilities.WaitInfiniAct.new()
	act.condition = func(_a): return true
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(act.is_performing(), "Act did not perform despite external condition being true!")
func test_perform_when_can_perform_true():  # 14

	# Perform Act
	var act := Utilities.CanPerformAct.new()
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(act.call_count == 1, "_can_perform() not invoked despite performing!")
	assert_true(act.get_perform_count() == 1, "Act did not perform despite _can_perform() being true!")



func test_can_reperform_works_correctly():  # 15

	# Perform Act
	var cannot_reperform_act := Utilities.NonReperformableInfiAct.new()
	cannot_reperform_act.init("Cannot Reperform Act")
	cannot_reperform_act.perform()
	cannot_reperform_act.perform()

	var can_reperform_act := Utilities.ReperformableInfiAct.new()
	can_reperform_act.init("Can Reperform Act")
	can_reperform_act.perform()
	can_reperform_act.perform()


	# Assertions
	assert_true(cannot_reperform_act.get_perform_count() == 1, "Act reperformed despite _can_reperform being false! Count=" + str(cannot_reperform_act.get_perform_count()))
	assert_true(can_reperform_act.get_perform_count() == 2, "Act did not reperform despite _can_reperform being true! Count=" + str(can_reperform_act.get_perform_count()))



func test_perform_from_on_pre_setup():  # 16

	# Perform Act
	var act := Act.new()
	act.on_pre_setup.connect(func(a):
		a.perform()
	)
	act.init("Test Act")


	# Assertions
	assert_true(act.get_perform_count() == 0, "Act performed from on_pre_setup! Perform Count=" + str(act.get_perform_count()))
func test_perform_from_on_post_setup():  # 17

	# Perform Act
	var act := Act.new()
	act.on_post_setup.connect(func(a):
		a.perform()
	)
	act.init("Test Act")


	# Assertions
	assert_true(act.get_perform_count() == 1, "Act did not perform exactly once from on_post_setup! Perform Count=" + str(act.get_perform_count()))
func test_perform_from_on_perform_start():  # 18

	# Perform Act
	var act := Utilities.ReperformableAct.new()
	act.on_perform_start.connect(func(a):
		if(act.get_perform_count() <= 2):
			a.perform()
	)
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(act.get_perform_count() == 3, "Act did not reperform from on_perform_start! Perform Count=" + str(act.get_perform_count()))
func test_perform_from_on_pre_prologue():  # 19

	# Prologue act so the prologue signal actually fires
	var prologue_act := Utilities.ReperformableAct.new()
	prologue_act.init("Prologue Act")


	# Perform Act
	var act := Utilities.ReperformableAct.new()
	act.prologue = func(_a): return [[prologue_act]]
	act.on_pre_prologue.connect(func(a):
		if(act.get_perform_count() <= 2):
			a.perform()
	)
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(act.get_perform_count() == 3, "Act did not reperform thrice from on_pre_prologue! Perform Count=" + str(act.get_perform_count()))
func test_perform_from_on_prologue_complete():  # 20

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
			act.perform()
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
	assert_true(act.get_perform_count() == 3, "Act did not reperform thrice from on_pre_prologue! Perform Count=" + str(act.get_perform_count()))


	theater.queue_free()
func test_perform_from_on_post_prologue():  # 21

	# Prologue act so the prologue signal actually fires
	var prologue_act := Utilities.ReperformableAct.new()
	prologue_act.init("Prologue Act")


	# Perform Act
	var act := Utilities.ReperformableAct.new()
	act.prologue = func(_a): return [[prologue_act]]
	act.on_post_prologue.connect(func(_a):
		if(act.get_perform_count() <= 2):
			act.perform()
	)
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(act.get_perform_count() == 3, "Act did not reperform thrice from on_post_prologue! Perform Count=" + str(act.get_perform_count()))
func test_perform_from_on_pre_enter():  # 22

	# Perform Act
	var act := Utilities.ReperformableAct.new()
	act.on_pre_enter.connect(func(a):
		if(act.get_perform_count() <= 2):
			a.perform()
	)
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(act.get_perform_count() == 3, "Act did not reperform thrice from on_pre_enter! Perform Count=" + str(act.get_perform_count()))
func test_perform_from_on_post_enter():  # 23

	# Perform Act
	var act := Utilities.ReperformableAct.new()
	act.on_post_enter.connect(func(a):
		if(act.get_perform_count() <= 2):
			a.perform()
	)
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(act.get_perform_count() == 3, "Act did not reperform thrice from on_post_enter! Perform Count=" + str(act.get_perform_count()))
func test_perform_from_on_pre_tick():  # 24

	# Real theater needed to drive ticks
	var theater := Theater.new()
	add_child_autofree(theater)


	# Perform Act
	var act := Utilities.ReperformableInfiAct.new()
	act.override_tick_flag = Act.TickFlags.TICK
	act.on_pre_tick.connect(func(a):
		if(act.get_perform_count() <= 2):
			a.perform()
	)
	act.init("Test Act", theater)
	act.perform()


	# Wait for tick cascade
	var frame := 0
	while(act.get_perform_count() < 3 && frame < 10):
		await wait_process_frames(1)
		frame += 1


	# Assertions
	assert_true(act.get_perform_count() == 3, "Act did not reperform thrice from on_pre_tick! Perform Count=" + str(act.get_perform_count()))


	# Cleanup
	theater.queue_free()
func test_perform_from_on_post_tick():  # 25

	# Real theater needed to drive ticks
	var theater := Theater.new()
	add_child_autofree(theater)


	# Perform Act
	var act := Utilities.ReperformableInfiAct.new()
	act.override_tick_flag = Act.TickFlags.TICK
	act.on_post_tick.connect(func(a):
		if(act.get_perform_count() <= 2):
			a.perform()
	)
	act.init("Test Act", theater)
	act.perform()


	# Wait for tick cascade
	var frame := 0
	while(act.get_perform_count() < 3 && frame < 10):
		await wait_process_frames(1)
		frame += 1


	# Assertions
	assert_true(act.get_perform_count() == 3, "Act did not reperform thrice from on_post_tick! Perform Count=" + str(act.get_perform_count()))


	# Cleanup
	theater.queue_free()
func test_perform_from_on_pre_physics_tick():  # 26

	# Real theater needed to drive ticks
	var theater := Theater.new()
	add_child_autofree(theater)


	# Perform Act
	var act := Utilities.ReperformableInfiAct.new()
	act.override_tick_flag = Act.TickFlags.PHYSICS_TICK
	act.on_pre_physics_tick.connect(func(a):
		if(act.get_perform_count() <= 2):
			a.perform()
	)
	act.init("Test Act", theater)
	act.perform()


	# Wait for physics tick cascade
	var frame := 0
	while(act.get_perform_count() < 3 && frame < 10):
		await wait_physics_frames(1)
		frame += 1


	# Assertions
	assert_true(act.get_perform_count() == 3, "Act did not reperform thrice from on_pre_physics_tick! Perform Count=" + str(act.get_perform_count()))


	# Cleanup
	theater.queue_free()
func test_perform_from_on_post_physics_tick():  # 27

	# Real theater needed to drive ticks
	var theater := Theater.new()
	add_child_autofree(theater)


	# Perform Act
	var act := Utilities.ReperformableInfiAct.new()
	act.override_tick_flag = Act.TickFlags.PHYSICS_TICK
	act.on_post_physics_tick.connect(func(a):
		if(act.get_perform_count() <= 2):
			a.perform()
	)
	act.init("Test Act", theater)
	act.perform()


	# Wait for physics tick cascade
	var frame := 0
	while(act.get_perform_count() < 3 && frame < 10):
		await wait_physics_frames(1)
		frame += 1


	# Assertions
	assert_true(act.get_perform_count() == 3, "Act did not reperform thrice from on_post_physics_tick! Perform Count=" + str(act.get_perform_count()))


	# Cleanup
	theater.queue_free()
func test_perform_from_on_pre_exit():  # 28

	# Perform Act
	var act := Utilities.ReperformableAct.new()
	act.on_pre_exit.connect(func(a):
		if(act.get_perform_count() <= 2):
			a.perform()
	)
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(act.get_perform_count() != 3, "Act reperformed from on_pre_exit! Perform Count=" + str(act.get_perform_count()))
func test_perform_from_on_post_exit():  # 29

	# Perform Act
	var act := Utilities.ReperformableAct.new()
	act.on_post_exit.connect(func(a):
		if(act.get_perform_count() <= 2):
			a.perform()
	)
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(act.get_perform_count() != 3, "Act reperformed from on_post_exit! Perform Count=" + str(act.get_perform_count()))
func test_perform_from_on_perform_end():  # 30

	# Perform Act
	var act := Utilities.ReperformableAct.new()
	act.on_perform_end.connect(func(a):
		if(act.get_perform_count() <= 2):
			a.perform()
	)
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(act.get_perform_count() == 3, "Act did not reperform thrice from on_perform_end! Perform Count=" + str(act.get_perform_count()))
func test_perform_from_on_pre_cleanup():  # 31

	# Perform Act
	var act := Utilities.ReperformableAct.new()
	act.on_pre_cleanup.connect(func(a):
		a.perform()
	)
	act.init("Test Act")
	act.deinit()


	# Assertions
	assert_true(act.get_perform_count() == 0, "Act performed from on_pre_cleanup! Perform Count=" + str(act.get_perform_count()))
func test_perform_from_on_post_cleanup():  # 32

	# Perform Act
	var act := Act.new()
	act.on_post_cleanup.connect(func(a):
		a.perform()
	)
	act.init("Test Act")
	act.deinit()


	# Assertions
	assert_true(act.get_perform_count() == 1, "Act performed not exactly once from on_post_cleanup! Perform Count=" + str(act.get_perform_count()))
func test_perform_from_on_enable_changed():  # 33

	# Perform Act
	var act := Act.new()
	act.on_enable_changed.connect(func(a, _new_enabled):
		if(act.get_perform_count() <= 2):
			a.perform()
	)
	act.init("Test Act")
	act.set_enabled(false)
	act.set_enabled(true)
	act.set_enabled(false)
	act.set_enabled(true)
	act.set_enabled(false)
	act.set_enabled(true)


	# Assertions
	assert_true(act.get_perform_count() == 3, "Act did not reperform thrice from on_enable_changed! Perform Count=" + str(act.get_perform_count()))
func test_perform_from_on_block_changed():  # 34

	# Perform Act
	var act := Act.new()
	act.on_block_changed.connect(func(a, _by_act, _block_type, _did_block):
		if(act.get_perform_count() <= 2):
			a.perform()
	)
	act.init("Test Act")


	var blocker := Utilities.ReperformableAct.new()
	blocker.init("Blocker Act")
	blocker.block = func(_a): return {act: Act.BlockType.PERSISTENT}
	blocker.perform()
	blocker.abort()
	blocker.perform()
	blocker.abort()
	blocker.perform()
	blocker.abort()


	# Assertions
	assert_true(act.get_perform_count() == 3, "Act did not reperform thrice from on_block_changed! Perform Count=" + str(act.get_perform_count()))
