extends GutTest


# 1. Does building a prologue chain fail when one of the prologue act in the middle is past prologuing?
# 2. Does building a prologue chain succeed even if one of the prologue act at the end is past prologuing?

# 3. Does failing to build a prologue chain interrupt any of the acts that were going to part of the chain?

# 4. Does adding a duplicate act twice in prologue chain still allow everything perform as intended? and Does the duplicate act only perform once?
# 5. Does adding a duplicate act thrice in prologue chain still allow everything perform as intended? and Does the duplicate act only perform once?
# 6. Does adding multiple duplicate acts in prologue chain still allow everything perform as intended? and Do the duplicate acts only perform once?

# 7. Does the main act blocking the prologue act fail the entire chain?
# 8. Does the prologue act blocking the main act fail the entire chain?

# 9. Does a prologue act performing a sibling act not fail the entire chain?

# 10. Does retrying a prologue in the middle of a chain leave prologues that are not its own unaffected?
# 11. Do completed prologues stay unaffected when their epilogues are aborted or retried?


func test_build_fails_when_middle_act_past_prologuing():  # 1

	# Setup acts
	var act_a := Act.new()
	act_a.init("ActA")

	var act_b := Utilities.WaitInfiniAct.new()
	act_b.init("ActB")

	var act_c := Act.new()
	act_c.init("ActC")

	var main_act := Act.new()
	main_act.prologue = func(_a): return [[act_a], [act_b], [act_c]]
	main_act.init("MainAct")


	# Push middle act past prologuing then perform main
	act_b.perform()
	var status_before_main := act_b.get_status()

	main_act.perform()


	# Assertions
	assert_true(status_before_main == Act.Status.ENTERING, "ActB is not past prologuing before main performs! Status=" + str(status_before_main))
	assert_true(main_act.get_outcome() == Act.Outcome.FAILURE, "Main act did not fail despite middle prologue act being past prologuing! Outcome=" + str(main_act.get_outcome()))
	assert_false(main_act.is_performing(), "Main act is still performing despite chain build failing!")
	assert_true(act_a.get_perform_count() == 0, "ActA performed despite chain build failing! Perform Count=" + str(act_a.get_perform_count()))
	assert_true(act_c.get_perform_count() == 0, "ActC performed despite chain build failing! Perform Count=" + str(act_c.get_perform_count()))
	assert_true(act_b.get_perform_count() == 1 && act_b.is_performing(), "ActB got disturbed by failed chain build! Perform Count=" + str(act_b.get_perform_count()) + "  IsPerforming=" + str(act_b.is_performing()))


	# Check chain sets cleared after failed build
	Utilities.assert_chain_cleared(act_a)
	Utilities.assert_chain_cleared(act_b)
	Utilities.assert_chain_cleared(act_c)
	Utilities.assert_chain_cleared(main_act)
func test_build_succeeds_when_first_act_past_prologuing():  # 2

	# Prerequisites
	var ideal_order: Array[String] = ["ActA", "ActB", "MainAct"]
	var execution_order: Array[String] = []


	# Setup acts
	var act_a := Utilities.ManualFinishAct.new()
	act_a.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a.init("ActA")

	var act_b := Act.new()
	act_b.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b.init("ActB")

	var main_act := Act.new()
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.prologue = func(_a): return [[act_a], [act_b]]
	main_act.init("MainAct")


	# Push first act past prologuing then perform main
	act_a.perform()
	var status_a_before_main := act_a.get_status()

	main_act.perform()

	var status_main_while_waiting := main_act.get_status()
	var status_b_while_waiting := act_b.get_status()
	var perform_count_a_while_waiting := act_a.get_perform_count()


	# Finish first act so chain continues
	act_a.manual_finish()


	# Assertions
	assert_true(status_a_before_main == Act.Status.ENTERING, "ActA is not past prologuing before main performs! Status=" + str(status_a_before_main))
	assert_true(status_main_while_waiting == Act.Status.PROLOGUING, "Main act did not wait on prologue despite chain build succeeding! Status=" + str(status_main_while_waiting))
	assert_true(status_b_while_waiting == Act.Status.PROLOGUING, "ActB did not wait on ActA! Status=" + str(status_b_while_waiting))
	assert_true(perform_count_a_while_waiting == 1, "ActA got performed again by the chain! Perform Count=" + str(perform_count_a_while_waiting))
	assert_true(act_a.get_perform_count() == 1, "ActA did not perform exactly once! Perform Count=" + str(act_a.get_perform_count()))
	assert_true(act_b.get_perform_count() == 1, "ActB did not perform exactly once! Perform Count=" + str(act_b.get_perform_count()))
	assert_true(main_act.get_perform_count() == 1, "MainAct did not perform exactly once! Perform Count=" + str(main_act.get_perform_count()))
	assert_true(main_act.get_outcome() == Act.Outcome.SUCCESS, "Main act did not succeed after first act finished! Outcome=" + str(main_act.get_outcome()))
	assert_true(execution_order == ideal_order, "Incorrect execution order\nExpected Order=[" + ", ".join(ideal_order) + "]\nOutput Order=[" + ", ".join(execution_order) + "]")


	# Check chain sets cleared after perform
	Utilities.assert_chain_cleared(act_a)
	Utilities.assert_chain_cleared(act_b)
	Utilities.assert_chain_cleared(main_act)


func test_build_failure_does_not_interrupt_chain_acts():  # 3

	# Setup acts
	var act_a := Utilities.WaitInfiniAct.new()
	act_a.init("ActA")

	var act_b := Utilities.WaitInfiniAct.new()
	act_b.init("ActB")

	var act_c := Utilities.WaitInfiniAct.new()
	act_c.init("ActC")

	var main_act := Act.new()
	main_act.prologue = func(_a): return [[act_a], [act_b], [act_c]]
	main_act.init("MainAct")


	# Push middle and last act past prologuing then perform main
	act_b.perform()
	act_c.perform()

	main_act.perform()


	# Assertions for main act
	assert_true(main_act.get_outcome() == Act.Outcome.FAILURE, "Main act did not fail despite chain build failing! Outcome=" + str(main_act.get_outcome()))
	assert_false(main_act.is_performing(), "Main act is still performing despite chain build failing!")


	# Assertions for idle chain act
	assert_true(act_a.get_perform_count() == 0, "ActA performed despite chain build failing! Perform Count=" + str(act_a.get_perform_count()))
	assert_true(act_a.get_outcome() == Act.Outcome.NONE, "ActA got interrupted by failed chain build! Outcome=" + str(act_a.get_outcome()))


	# Assertions for already performing chain acts
	assert_true(act_b.is_performing() && act_b.get_outcome() == Act.Outcome.PENDING, "ActB got interrupted by failed chain build! IsPerforming=" + str(act_b.is_performing()) + "  Outcome=" + str(act_b.get_outcome()))
	assert_true(act_c.is_performing() && act_c.get_outcome() == Act.Outcome.PENDING, "ActC got interrupted by failed chain build! IsPerforming=" + str(act_c.is_performing()) + "  Outcome=" + str(act_c.get_outcome()))
	assert_true(act_b.get_perform_count() == 1, "ActB performed again due to failed chain build! Perform Count=" + str(act_b.get_perform_count()))
	assert_true(act_c.get_perform_count() == 1, "ActC performed again due to failed chain build! Perform Count=" + str(act_c.get_perform_count()))


	# Check chain sets cleared after failed build
	Utilities.assert_chain_cleared(act_a)
	Utilities.assert_chain_cleared(act_b)
	Utilities.assert_chain_cleared(act_c)
	Utilities.assert_chain_cleared(main_act)


func test_duplicate_act_twice():  # 4

	# Prerequisites
	var ideal_order: Array[String] = ["ActA", "ActB", "MainAct"]
	var execution_order: Array[String] = []


	# Setup acts
	var act_a := Act.new()
	act_a.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a.init("ActA")

	var act_b := Act.new()
	act_b.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b.init("ActB")

	var main_act := Act.new()
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.prologue = func(_a): return [[act_a, act_a, act_b]]
	main_act.init("MainAct")


	# Perform main
	main_act.perform()


	# Assertions
	assert_true(act_a.get_perform_count() == 1, "Duplicate ActA did not perform exactly once! Perform Count=" + str(act_a.get_perform_count()))
	assert_true(act_b.get_perform_count() == 1, "ActB did not perform exactly once! Perform Count=" + str(act_b.get_perform_count()))
	assert_true(main_act.get_perform_count() == 1, "MainAct did not perform exactly once! Perform Count=" + str(main_act.get_perform_count()))
	assert_true(main_act.get_outcome() == Act.Outcome.SUCCESS, "MainAct did not succeed! Outcome=" + str(main_act.get_outcome()))
	assert_true(execution_order == ideal_order, "Incorrect execution order\nExpected Order=[" + ", ".join(ideal_order) + "]\nOutput Order=[" + ", ".join(execution_order) + "]")


	# Check chain sets cleared after perform
	Utilities.assert_chain_cleared(act_a)
	Utilities.assert_chain_cleared(act_b)
	Utilities.assert_chain_cleared(main_act)
func test_duplicate_act_thrice():  # 5

	# Prerequisites
	var ideal_order: Array[String] = ["ActA", "ActB", "MainAct"]
	var execution_order: Array[String] = []


	# Setup acts
	var act_a := Act.new()
	act_a.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a.init("ActA")

	var act_b := Act.new()
	act_b.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b.init("ActB")

	var main_act := Act.new()
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.prologue = func(_a): return [[act_a, act_a, act_a, act_b]]
	main_act.init("MainAct")


	# Perform main
	main_act.perform()


	# Assertions
	assert_true(act_a.get_perform_count() == 1, "Triplicate ActA did not perform exactly once! Perform Count=" + str(act_a.get_perform_count()))
	assert_true(act_b.get_perform_count() == 1, "ActB did not perform exactly once! Perform Count=" + str(act_b.get_perform_count()))
	assert_true(main_act.get_perform_count() == 1, "MainAct did not perform exactly once! Perform Count=" + str(main_act.get_perform_count()))
	assert_true(main_act.get_outcome() == Act.Outcome.SUCCESS, "MainAct did not succeed! Outcome=" + str(main_act.get_outcome()))
	assert_true(execution_order == ideal_order, "Incorrect execution order\nExpected Order=[" + ", ".join(ideal_order) + "]\nOutput Order=[" + ", ".join(execution_order) + "]")


	# Check chain sets cleared after perform
	Utilities.assert_chain_cleared(act_a)
	Utilities.assert_chain_cleared(act_b)
	Utilities.assert_chain_cleared(main_act)
func test_multiple_duplicate_acts():  # 6

	# Prerequisites
	var ideal_order: Array[String] = ["ActA1", "ActA2", "ActB1", "ActB2", "ActC1", "ActC2", "MainAct"]
	var execution_order: Array[String] = []


	# Setup acts
	var act_a1 := Act.new()
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("ActA1")

	var act_a2 := Act.new()
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("ActA2")

	var act_b1 := Act.new()
	act_b1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b1.init("ActB1")

	var act_b2 := Act.new()
	act_b2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b2.init("ActB2")

	var act_c1 := Act.new()
	act_c1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c1.init("ActC1")

	var act_c2 := Act.new()
	act_c2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c2.init("ActC2")

	var main_act := Act.new()
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.prologue = func(_a): return [
		[act_a1, act_a1, act_a2, act_a1],
		[act_b1, act_b2, act_b2, act_b1],
		[act_c1, act_c1, act_c2, act_c2, act_c1]
	]
	main_act.init("MainAct")


	# Perform main
	main_act.perform()


	# Assertions
	assert_true(act_a1.get_perform_count() == 1, "Duplicate ActA1 did not perform exactly once! Perform Count=" + str(act_a1.get_perform_count()))
	assert_true(act_a2.get_perform_count() == 1, "ActA2 did not perform exactly once! Perform Count=" + str(act_a2.get_perform_count()))
	assert_true(act_b1.get_perform_count() == 1, "Duplicate ActB1 did not perform exactly once! Perform Count=" + str(act_b1.get_perform_count()))
	assert_true(act_b2.get_perform_count() == 1, "Duplicate ActB2 did not perform exactly once! Perform Count=" + str(act_b2.get_perform_count()))
	assert_true(act_c1.get_perform_count() == 1, "Duplicate ActC1 did not perform exactly once! Perform Count=" + str(act_c1.get_perform_count()))
	assert_true(act_c2.get_perform_count() == 1, "Duplicate ActC2 did not perform exactly once! Perform Count=" + str(act_c2.get_perform_count()))
	assert_true(main_act.get_perform_count() == 1, "MainAct did not perform exactly once! Perform Count=" + str(main_act.get_perform_count()))
	assert_true(main_act.get_outcome() == Act.Outcome.SUCCESS, "MainAct did not succeed! Outcome=" + str(main_act.get_outcome()))
	assert_true(execution_order == ideal_order, "Incorrect execution order\nExpected Order=[" + ", ".join(ideal_order) + "]\nOutput Order=[" + ", ".join(execution_order) + "]")


	# Check chain sets cleared after perform
	Utilities.assert_chain_cleared(act_a1)
	Utilities.assert_chain_cleared(act_a2)
	Utilities.assert_chain_cleared(act_b1)
	Utilities.assert_chain_cleared(act_b2)
	Utilities.assert_chain_cleared(act_c1)
	Utilities.assert_chain_cleared(act_c2)
	Utilities.assert_chain_cleared(main_act)


func test_main_blocking_prologue_fails_chain():  # 7

	# Prerequisites
	var entered_names: Array[String] = []


	# Setup acts
	var prologue_act := Act.new()
	prologue_act.on_pre_enter.connect(func(a): entered_names.append(a.get_name()))
	prologue_act.init("PrologueAct")

	var main_act := Act.new()
	main_act.on_pre_enter.connect(func(a): entered_names.append(a.get_name()))
	main_act.prologue = func(_a): return [[prologue_act]]
	main_act.block = func(_a): return {prologue_act: Act.BlockType.PERSISTENT}
	main_act.init("MainAct")


	# Perform main
	main_act.perform()


	# Assertions
	assert_true(main_act.get_outcome() == Act.Outcome.FAILURE, "Main act did not fail despite blocking its own prologue act! Outcome=" + str(main_act.get_outcome()))
	assert_false(main_act.is_performing(), "Main act is still performing despite blocking its own prologue act!")
	assert_false(prologue_act.is_performing(), "Prologue act is performing despite being blocked by main act!")
	assert_true(prologue_act.get_perform_count() == 0, "Prologue act performed despite being blocked! Perform Count=" + str(prologue_act.get_perform_count()))
	assert_true(entered_names.size() == 0, "Some act entered despite chain failing! Entered=[" + ", ".join(entered_names) + "]")
	assert_false(prologue_act.is_blocked(), "Prologue act is still blocked after main act concluded!")


	# Check chain sets cleared after failed chain
	Utilities.assert_chain_cleared(prologue_act)
	Utilities.assert_chain_cleared(main_act)
func test_prologue_blocking_main_fails_chain():  # 8

	# Prerequisites
	var entered_names: Array[String] = []


	# Setup acts
	var prologue_act := Act.new()
	var main_act := Act.new()

	prologue_act.on_pre_enter.connect(func(a): entered_names.append(a.get_name()))
	prologue_act.block = func(_a): return {main_act: Act.BlockType.PERSISTENT}
	prologue_act.init("PrologueAct")

	main_act.on_pre_enter.connect(func(a): entered_names.append(a.get_name()))
	main_act.prologue = func(_a): return [[prologue_act]]
	main_act.init("MainAct")


	# Perform main
	main_act.perform()


	# Assertions
	assert_true(main_act.get_outcome() != Act.Outcome.SUCCESS, "Main act succeeded despite being blocked by its prologue act! Outcome=" + str(main_act.get_outcome()))
	assert_false(main_act.is_performing(), "Main act is still performing despite being blocked by its prologue act!")
	assert_false(prologue_act.is_performing(), "Prologue act is still performing despite chain failing!")
	assert_true(entered_names.size() == 0, "Some act entered despite chain failing! Entered=[" + ", ".join(entered_names) + "]")
	assert_false(main_act.is_blocked(), "Main act is still blocked after prologue act concluded!")


	# Check chain sets cleared after failed chain
	Utilities.assert_chain_cleared(prologue_act)
	Utilities.assert_chain_cleared(main_act)


func test_prologue_act_performing_sibling_keeps_chain():  # 9

	# Setup acts
	var act_b := Utilities.ManualFinishAct.new()
	act_b.init("ActB")

	var act_a := Act.new()
	act_a.on_pre_enter.connect(func(_a): act_b.perform())
	act_a.init("ActA")

	var main_act := Act.new()
	main_act.prologue = func(_a): return [[act_a, act_b]]
	main_act.init("MainAct")


	# Perform main, sibling should keep chain waiting
	main_act.perform()

	var status_main_while_waiting := main_act.get_status()
	var is_b_performing_while_waiting := act_b.is_performing()


	# Finish sibling so chain continues
	act_b.manual_finish()


	# Assertions
	assert_true(status_main_while_waiting == Act.Status.PROLOGUING, "Main act did not wait on sibling prologue act! Status=" + str(status_main_while_waiting))
	assert_true(is_b_performing_while_waiting, "ActB is not performing despite ActA performing it!")
	assert_true(act_a.get_perform_count() == 1, "ActA did not perform exactly once! Perform Count=" + str(act_a.get_perform_count()))
	assert_true(act_b.get_perform_count() == 1, "ActB did not perform exactly once! Perform Count=" + str(act_b.get_perform_count()))
	assert_true(main_act.get_perform_count() == 1, "MainAct did not perform exactly once! Perform Count=" + str(main_act.get_perform_count()))
	assert_true(main_act.get_outcome() == Act.Outcome.SUCCESS, "Main act did not succeed despite sibling performing! Outcome=" + str(main_act.get_outcome()))


	# Check chain sets cleared after perform
	Utilities.assert_chain_cleared(act_a)
	Utilities.assert_chain_cleared(act_b)
	Utilities.assert_chain_cleared(main_act)


func test_prologue_retry_isolated_from_others():  # 10

	# Prerequisites
	var theater := Theater.new()
	theater.name = "Theater"
	add_child_autofree(theater)
	var a := Utilities.ManualFinishAct.new()
	var b := Utilities.ManualFinishAct.new()
	var c := Utilities.ManualFinishAct.new()
	var x := Utilities.ManualFinishAct.new()
	var head := Utilities.ManualFinishAct.new()
	a.init("A", theater)
	b.init("B", theater)
	c.init("C", theater)
	x.init("X", theater)
	head.init("Head", theater)
	b.prologue = func(_act): return [[x]]
	head.prologue = func(_act): return [[a], [b], [c]]


	# Perform Act
	head.perform()
	a.manual_finish()
	b.retry()


	# Assertions
	assert_eq(a.get_perform_count(), 1, "A was re-performed by retrying B, count " + str(a.get_perform_count()))
	assert_eq(a.get_outcome(), Act.Outcome.SUCCESS, "A outcome changed by retrying B, outcome " + str(a.get_outcome()))
	assert_eq(c.get_perform_count(), 1, "C was re-performed by retrying B, count " + str(c.get_perform_count()))
	assert_eq(c.get_status(), Act.Status.PROLOGUING, "C status changed by retrying B, status " + str(c.get_status()))
	assert_eq(x.get_perform_count(), 2, "Own prologue X was not re-performed, count " + str(x.get_perform_count()))
	assert_eq(b.get_perform_count(), 2, "B was not retried, count " + str(b.get_perform_count()))
	assert_true(head.is_performing(), "Head should still be performing")


	# Complete chain
	x.manual_finish()
	b.manual_finish()
	c.manual_finish()
	head.manual_finish()
	assert_eq(head.get_outcome(), Act.Outcome.SUCCESS, "Head did not succeed, outcome " + str(head.get_outcome()))
	assert_eq(a.get_perform_count(), 1, "A was re-performed after chain completion, count " + str(a.get_perform_count()))


	theater.queue_free()
	await wait_process_frames(1)
func test_completed_prologue_ignores_epilogues():  # 11

	# Prerequisites
	var theater := Theater.new()
	theater.name = "Theater"
	add_child_autofree(theater)
	var a := Utilities.ManualFinishAct.new()
	var b := Utilities.ManualFinishAct.new()
	var c := Utilities.ManualFinishAct.new()
	var head := Utilities.ManualFinishAct.new()
	a.init("A", theater)
	b.init("B", theater)
	c.init("C", theater)
	head.init("Head", theater)
	head.prologue = func(_act): return [[a], [b], [c]]


	# Perform Act
	head.perform()
	a.manual_finish()
	assert_true(!a.is_performing(), "A should have completed")


	# Retry epilogue
	b.retry()
	assert_eq(a.get_perform_count(), 1, "A was re-performed by epilogue retry, count " + str(a.get_perform_count()))
	assert_eq(a.get_outcome(), Act.Outcome.SUCCESS, "A outcome changed by epilogue retry, outcome " + str(a.get_outcome()))
	assert_true(!a.is_performing(), "A should not be performing after epilogue retry")


	# Abort epilogue
	b.abort()
	assert_eq(head.get_outcome(), Act.Outcome.INTERRUPTED, "Head should be interrupted, outcome " + str(head.get_outcome()))
	assert_eq(a.get_perform_count(), 1, "A was re-performed by epilogue abort, count " + str(a.get_perform_count()))
	assert_eq(a.get_outcome(), Act.Outcome.SUCCESS, "A outcome changed by epilogue abort, outcome " + str(a.get_outcome()))
	assert_true(!a.is_performing(), "A should not be performing after epilogue abort")


	theater.queue_free()
	await wait_process_frames(1)
