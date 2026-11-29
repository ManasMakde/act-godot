extends GutTest


# 1. Are "pre cleanup" & "post cleanup" signals being broadcasted (with correct arguments)?
# 2. Is cleanup() being invoked?
# 3. Does calling deinit() twice fail?
# 4. Is theater set to null after deinitialization?
# 5. Does act abort on deinitialization?
# 6. Does prologue act abort on deinitialization?
# 7. Does get_perform_count() reset to 0 after deinitialization?
# 8. After deinit() is the act removed from the theater's all acts & performing acts?


func test_on_pre_and_post_cleanup():  # 1

	# Prerequisites (arrays so lambdas can modify them)
	var was_pre_cleanup_invoked := [false]
	var pre_cleanup_arg1 := [null]
	var was_post_cleanup_invoked := [false]
	var post_cleanup_arg1 := [null]


	# Perform Act
	var act := Act.new()
	act.on_pre_cleanup.connect(func(a):
		was_pre_cleanup_invoked[0] = true
		pre_cleanup_arg1[0] = a
	)
	act.on_post_cleanup.connect(func(a):
		was_post_cleanup_invoked[0] = true
		post_cleanup_arg1[0] = a
	)
	act.init("Test Act")
	act.deinit()


	# Assertions
	assert_true(was_pre_cleanup_invoked[0], "on_pre_cleanup not invoked!")
	assert_true(pre_cleanup_arg1[0] == act, "on_pre_cleanup first argument is invalid! Arg1=`" + str(pre_cleanup_arg1[0]) + "`")
	assert_true(was_post_cleanup_invoked[0], "on_post_cleanup not invoked!")
	assert_true(post_cleanup_arg1[0] == act, "on_post_cleanup first argument is invalid! Arg1=`" + str(pre_cleanup_arg1[0]) + "`")
func test_cleanup():  # 2

	# Perform Act
	var act := Utilities.CleanupAct.new()
	act.init("Test Act")
	act.deinit()


	# Assertions
	assert_true(act.call_count == 1, "cleanup() not invoked exactly once! Call count=" + str(act.call_count))
func test_deinit_called_twice_fails():  # 3

	# Prerequisites (arrays so lambdas can modify them)
	var pre_cleanup_count := [0]
	var post_cleanup_count := [0]

	# Perform Act
	var act := Act.new()
	act.on_pre_cleanup.connect(func(_a): pre_cleanup_count[0] += 1)
	act.on_post_cleanup.connect(func(_a): post_cleanup_count[0] += 1)
	act.init("Test Act")
	act.deinit()
	act.deinit()


	# Assertions
	assert_true(pre_cleanup_count[0] == 1, "on_pre_cleanup invoked more than once despite calling deinit() twice! Count=" + str(pre_cleanup_count[0]))
	assert_true(post_cleanup_count[0] == 1, "on_post_cleanup invoked more than once despite calling deinit() twice! Count=" + str(post_cleanup_count[0]))
func test_theater_null_after_deinit():  # 4

	# Perform Act
	var theater := Theater.new()
	add_child_autofree(theater)
	var act := Act.new()
	act.init("Test Act", theater)
	act.deinit()


	# Assertions
	assert_true(act.get_theater() == null, "Theater is not null after deinit()! Theater='" + str(act.get_theater()) + "'")
func test_abort_on_deinit():  # 5

	# Perform Act
	var act := Utilities.WaitInfiniAct.new()
	act.init("Test Act")
	act.perform()
	act.deinit()


	# Assertions
	assert_true(!act.is_performing(), "Act is still performing after deinit()!")
func test_abort_prologue_on_deinit():  # 6

	# Prerequisites
	var prologue_act := Utilities.WaitInfiniAct.new()
	prologue_act.init("Prologue Act")


	# Perform Act
	var main_act := Act.new()
	main_act.init("Main Act")
	main_act.prologue = func(_a): return [[prologue_act]]
	main_act.perform()
	prologue_act.deinit()


	# Assertions
	assert_true(!main_act.is_performing(), "Main act is still performing after deinit()!")
	assert_true(!prologue_act.is_performing(), "Prologue act is still performing after deinit()!")
func test_perform_count_reset_after_deinit():  # 7

	# Perform Act
	var act := Act.new()
	act.init("Test Act")
	act.perform()
	var perform_count_before_deinit := act.get_perform_count()
	act.deinit()
	var perform_count_after_deinit := act.get_perform_count()


	# Assertions
	assert_true(perform_count_before_deinit == 1, "Act did not perform exactly once before deinit, Perform Count=" + str(perform_count_before_deinit))
	assert_true(perform_count_after_deinit == 0, "Perform count did not reset after deinit, Perform Count=" + str(perform_count_after_deinit))
func test_removed_from_theater_after_deinit():  # 8

	# Prerequisites
	var theater_obj := Theater.new()
	add_child_autofree(theater_obj)


	# Perform Act
	var act := Utilities.WaitInfiniAct.new()
	act.init("Test Act", theater_obj)
	act.perform()
	var was_in_all_acts := theater_obj.has_act(act)
	act.deinit()


	# Assertions
	assert_true(was_in_all_acts, "Act was never added to theater's all acts!")
	assert_false(theater_obj.has_act(act), "Act still present in theater's all acts after deinit()!")
	assert_false(theater_obj.are_any_performing(), "Theater still reports act as performing after deinit()!")


	theater_obj.queue_free()
	await wait_process_frames(1)
