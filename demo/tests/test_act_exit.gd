extends GutTest


# 1. Are pre exit and post exit signals being broadcasted with correct arguments?
# 2. Is exit() being invoked?
# 3. Does invoking abort() while exiting not exit the act again?
# 4. Is the status reset to None after exiting?
# 5. Is perform end signal being invoked after exiting?


func test_on_pre_and_post_exit():  # 1

	# Prerequisites (arrays so lambdas can modify them)
	var was_pre_exit_invoked := [false]
	var pre_exit_arg1 := [null]
	var was_post_exit_invoked := [false]
	var post_exit_arg1 := [null]


	# Perform Act
	var act := Utilities.ManualFinishAct.new()
	act.on_pre_exit.connect(func(a):
		was_pre_exit_invoked[0] = true
		pre_exit_arg1[0] = a
	)
	act.on_post_exit.connect(func(a):
		was_post_exit_invoked[0] = true
		post_exit_arg1[0] = a
	)
	act.init("Test Act")
	act.perform()
	act.manual_finish()


	# Assertions
	assert_true(was_pre_exit_invoked[0], "on_pre_exit not invoked!")
	assert_true(pre_exit_arg1[0] == act, "on_pre_exit first argument is invalid! Arg1='" + str(pre_exit_arg1[0]) + "'")
	assert_true(was_post_exit_invoked[0], "on_post_exit not invoked!")
	assert_true(post_exit_arg1[0] == act, "on_post_exit first argument is invalid! Arg1='" + str(post_exit_arg1[0]) + "'")
func test_exit():  # 2

	# Perform Act
	var act := Utilities.ExitAct.new()
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(act.call_count == 1, "exit() not invoked exactly once! Call count='" + str(act.call_count) + "'")
func test_perform_while_exiting_reperformable():  # 3

	# Perform Act
	var act := Utilities.ManualFinishAct.new()
	act.can_reperform_override = true
	act.on_pre_exit.connect(func(_a):
		act.perform()
	)
	act.init("Test Act")
	act.perform()
	act.manual_finish()


	# Assertions
	assert_true(act.get_perform_count() == 1, "Act reperformed while exiting despite can_reperform true! Perform Count=" + str(act.get_perform_count()))
func test_abort_while_exiting():  # 4

	# Perform Act
	var pre_exit_call_count := [0]  # Array so lambda can modify it
	var act := Utilities.ManualFinishAct.new()
	act.on_pre_exit.connect(func(_a):
		pre_exit_call_count[0] += 1
		act.abort()
	)
	act.init("Test Act")
	act.perform()
	act.manual_finish()


	# Assertions
	assert_true(pre_exit_call_count[0] == 1, "Act exited more than once from calling abort() while exiting! Call count=" + str(pre_exit_call_count[0]))
func test_status_reset_after_exit():  # 5

	# Perform Act
	var act := Utilities.ManualFinishAct.new()
	act.init("Test Act")
	act.perform()
	act.manual_finish()

	var status_after_exit := act.get_status()


	# Assertions
	assert_true(status_after_exit == Act.Status.NONE, "Status did not reset to 'None' after exiting! Status='" + str(status_after_exit) + "'")
func test_on_perform_end_after_exit():  # 6

	# Prerequisites (arrays so lambdas can modify them)
	var was_perform_end_invoked := [false]
	var perform_end_arg1 := [null]
	var status_during_on_perform_end := [Act.Status.ENTERING]


	# Perform Act
	var act := Utilities.ManualFinishAct.new()
	act.on_perform_end.connect(func(a):
		status_during_on_perform_end[0] = a.get_status()
		was_perform_end_invoked[0] = true
		perform_end_arg1[0] = a
	)
	act.init("Test Act")
	act.perform()
	act.manual_finish()


	# Assertions
	assert_true(was_perform_end_invoked[0], "on_perform_end not invoked after exiting!")
	assert_true(status_during_on_perform_end[0] == Act.Status.NONE, "Incorrect status in on_perform_end! status=" + str(status_during_on_perform_end[0]) + "  expected status=" + str(Act.Status.NONE))
	assert_true(perform_end_arg1[0] == act, "on_perform_end first argument is invalid! Arg1='" + str(perform_end_arg1[0]) + "'")
