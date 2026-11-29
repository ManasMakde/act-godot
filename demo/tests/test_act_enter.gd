extends GutTest


# 1. Are pre enter and post enter signals being broadcasted with correct arguments?
# 2. Is enter() being invoked?
# 3. Does returning outcome pending make the act wait until finish() is invoked?
# 4. Does using finish() pass accurate outcomes to exit()?


func test_on_pre_and_post_enter():  # 1

	# Prerequisites (arrays so lambdas can modify them)
	var was_pre_enter_invoked := [false]
	var pre_enter_arg1 := [null]
	var was_post_enter_invoked := [false]
	var post_enter_arg1 := [null]


	# Perform Act
	var act := Act.new()
	act.on_pre_enter.connect(func(a):
		was_pre_enter_invoked[0] = true
		pre_enter_arg1[0] = a
	)
	act.on_post_enter.connect(func(a):
		was_post_enter_invoked[0] = true
		post_enter_arg1[0] = a
	)
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(was_pre_enter_invoked[0], "on_pre_enter not invoked!")
	assert_true(pre_enter_arg1[0] == act, "on_pre_enter first argument is invalid! Arg1='" + str(pre_enter_arg1[0]) + "'")
	assert_true(was_post_enter_invoked[0], "on_post_enter not invoked!")
	assert_true(post_enter_arg1[0] == act, "on_post_enter first argument is invalid! Arg1='" + str(post_enter_arg1[0]) + "'")
func test_enter():  # 2

	# Perform Act
	var act := Utilities.EnterAct.new()
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(act.call_count == 1, "enter() not invoked exactly once! Call count='" + str(act.call_count) + "'")
func test_enter_finish():  # 3

	# Perform Act
	var went_through_exit := [false]  # Array so lambda can modify it
	var act := Utilities.ManualFinishAct.new()
	act.on_pre_exit.connect(func(_a):
		went_through_exit[0] = true
	)
	act.init("Test Act")
	act.perform()

	var act_status := act.get_status()
	var was_performing := act.is_performing()

	act.manual_finish()

	var did_complete := !act.is_performing()


	# Assertions
	assert_true(act_status == Act.Status.ENTERING, "Act did not have status 'Entering' despite pending outcome! Status='" + str(act_status) + "'")
	assert_true(was_performing, "Act is not performing despite pending outcome!")
	assert_true(did_complete && act.get_perform_count() == 1, "Act is not exit despite calling finish()! Perform Count=" + str(act.get_perform_count()))
	assert_true(went_through_exit[0], "Act is not go through exit on calling finish()!")
func test_finish_passes_accurate_outcome():  # 4

	# Interrupted outcome
	var interrupted_given_outcome := Act.Outcome.INTERRUPTED
	var interrupted_recived_outcome := [Act.Outcome.PENDING]  # Array so lambda can modify it
	var interrupted_act := Utilities.ManualFinishAct.new()
	interrupted_act.on_pre_exit.connect(func(a):
		interrupted_recived_outcome[0] = a.get_outcome()
	)
	interrupted_act.init("Test Act")
	interrupted_act.perform()
	interrupted_act.manual_finish(interrupted_given_outcome)


	# Assertions
	assert_true(interrupted_recived_outcome[0] == interrupted_given_outcome, "Failed to pass 'Interrupted' outcome to exit()! given_outcome=" + str(interrupted_given_outcome) + "  recived_outcome=" + str(interrupted_recived_outcome[0]))


	# Failure outcome
	var failure_given_outcome := Act.Outcome.FAILURE
	var failure_recived_outcome := [Act.Outcome.PENDING]
	var failure_act := Utilities.ManualFinishAct.new()
	failure_act.on_pre_exit.connect(func(a):
		failure_recived_outcome[0] = a.get_outcome()
	)
	failure_act.init("Test Act")
	failure_act.perform()
	failure_act.manual_finish(failure_given_outcome)


	# Assertions
	assert_true(failure_recived_outcome[0] == failure_given_outcome, "Failed to pass 'Failure' outcome to exit()! given_outcome=" + str(failure_given_outcome) + "  recived_outcome=" + str(failure_recived_outcome[0]))


	# Success outcome
	var success_given_outcome := Act.Outcome.SUCCESS
	var success_recived_outcome := [Act.Outcome.PENDING]
	var success_act := Utilities.ManualFinishAct.new()
	success_act.on_pre_exit.connect(func(a):
		success_recived_outcome[0] = a.get_outcome()
	)
	success_act.init("Test Act")
	success_act.perform()
	success_act.manual_finish(success_given_outcome)


	# Assertions
	assert_true(success_recived_outcome[0] == success_given_outcome, "Failed to pass 'Success' outcome to exit()! given_outcome=" + str(success_given_outcome) + "  recived_outcome=" + str(success_recived_outcome[0]))


	# Retry outcome
	var retry_given_outcome := Act.Outcome.RETRY
	var retry_recived_outcome := [Act.Outcome.PENDING]
	var retry_act := Utilities.ManualFinishAct.new()
	retry_act.on_pre_exit.connect(func(a):
		retry_recived_outcome[0] = a.get_outcome()
	)
	retry_act.init("Test Act")
	retry_act.perform()
	retry_act.manual_finish(retry_given_outcome)


	# Assertions
	assert_true(retry_recived_outcome[0] == retry_given_outcome, "Failed to pass 'Retry' outcome to exit()! given_outcome=" + str(retry_given_outcome) + "  recived_outcome=" + str(retry_recived_outcome[0]))
