extends GutTest


# 1. Is "block changed" signal being broadcasted (with correct arguments) when blocked/unblocked?
# 2. Is "block changed" signal not being broadcasted when enabled/disabled?
# 3. Does blocking abort the act?
# 4. Can a persistantly unblocked act perform?

# 5. Does interrupt block stop the act's performing perform?
# 6. Can a interrupt blocked act perform despite blocker act still performing?

# 7. Does persistent blocking fail when adding self act to block?


func test_on_block_changed():  # 1

	# Prerequisites (arrays so lambdas can modify them)
	var was_block_changed_invoked := [false]
	var block_changed_arg1 := [null]
	var block_changed_arg2 := [null]
	var block_changed_arg3 := [Act.BlockType.INTERRUPT]
	var block_changed_arg4 := [false]


	# Setup main and target act
	var main_act := Utilities.ManualFinishAct.new()
	var target_act := Act.new()
	target_act.on_block_changed.connect(func(a, b_act, b_type, did_block):
		was_block_changed_invoked[0] = true
		block_changed_arg1[0] = a
		block_changed_arg2[0] = b_act
		block_changed_arg3[0] = b_type
		block_changed_arg4[0] = did_block
	)
	main_act.init("Main Act")
	target_act.init("Target Act")
	main_act.block = func(_a): return {target_act: Act.BlockType.PERSISTENT}


	# Perform main act, Should block target act
	main_act.perform()


	# Assertions for block
	assert_true(was_block_changed_invoked[0], "on_block_changed not invoked on block!")
	assert_true(block_changed_arg1[0] == target_act, "on_block_changed first argument is invalid! Arg1='" + str(block_changed_arg1[0]) + "'")
	assert_true(block_changed_arg2[0] == main_act, "on_block_changed second argument is invalid! Arg2='" + str(block_changed_arg2[0]) + "'")
	assert_true(block_changed_arg3[0] == Act.BlockType.PERSISTENT, "on_block_changed third argument is invalid! Arg3='" + str(block_changed_arg3[0]) + "'")
	assert_true(block_changed_arg4[0] == true, "on_block_changed fourth argument is not true on block!")


	# Reset and finish main act, Should unblock target act
	was_block_changed_invoked[0] = false
	main_act.manual_finish()


	# Assertions for unblock
	assert_true(was_block_changed_invoked[0], "on_block_changed not invoked on unblock!")
	assert_true(block_changed_arg1[0] == target_act, "on_block_changed first argument is invalid! Arg1='" + str(block_changed_arg1[0]) + "'")
	assert_true(block_changed_arg2[0] == main_act, "on_block_changed second argument is invalid! Arg2='" + str(block_changed_arg2[0]) + "'")
	assert_true(block_changed_arg3[0] == Act.BlockType.PERSISTENT, "on_block_changed third argument is invalid! Arg3='" + str(block_changed_arg3[0]) + "'")
	assert_true(block_changed_arg4[0] == false, "on_block_changed fourth argument is not false on unblock!")
func test_block_change_not_on_enable_disable():  # 2

	# Prerequisites (array so lambda can modify it)
	var was_block_changed_invoked := [false]


	# Setup act
	var act := Act.new()
	act.on_block_changed.connect(func(_a, _b_act, _b_type, _did_block):
		was_block_changed_invoked[0] = true
	)
	act.init("Test Act")


	# Disable and enable act
	act.set_enabled(false)
	act.set_enabled(true)


	# Assertions
	assert_true(!was_block_changed_invoked[0], "on_block_changed invoked despite enable disable!")
func test_blocking_aborts_act():  # 3

	# Prerequisites (arrays so lambdas can modify them)
	var was_aborted := [false]
	var recived_outcome := [Act.Outcome.PENDING]


	# Setup main and target act
	var main_act := Utilities.ManualFinishAct.new()
	var target_act := Utilities.ManualFinishAct.new()
	target_act.on_pre_exit.connect(func(a):
		was_aborted[0] = true
		recived_outcome[0] = a.get_outcome()
	)
	main_act.init("Main Act")
	target_act.init("Target Act")
	main_act.block = func(_a): return {target_act: Act.BlockType.PERSISTENT}


	# Perform target then main, Main should abort target
	target_act.perform()
	main_act.perform()


	# Assertions
	assert_true(was_aborted[0], "Target act did not go through exit despite getting blocked!")
	assert_true(recived_outcome[0] == Act.Outcome.INTERRUPTED, "Target act did not recieve 'Interrupted' outcome on block! recived_outcome=" + str(recived_outcome[0]))
	assert_true(!target_act.is_performing(), "Target act is still performing despite getting blocked!")
func test_unblocked_act_can_perform():  # 4

	# Setup main and target act
	var main_act := Utilities.ManualFinishAct.new()
	var target_act := Act.new()
	main_act.init("Main Act")
	target_act.init("Target Act")
	main_act.block = func(_a): return {target_act: Act.BlockType.PERSISTENT}


	# Perform main act, Should block target act
	main_act.perform()


	# Finish main act, Should unblock target act
	main_act.manual_finish()
	target_act.perform()


	# Assertions
	assert_true(!target_act.is_blocked(), "Target act is still blocked despite main act finishing!")
	assert_true(target_act.get_perform_count() == 1, "Target act did not perform despite getting unblocked! Perform Count=" + str(target_act.get_perform_count()))


func test_interrupt_blocked_act_ends_perform():  # 5

	# Prerequisites (array so lambda can modify it)
	var was_aborted := [false]


	# Setup main and target act
	var main_act := Utilities.ManualFinishAct.new()
	var target_act := Utilities.ManualFinishAct.new()
	target_act.on_pre_exit.connect(func(_a):
		was_aborted[0] = true
	)
	main_act.init("Main Act")
	target_act.init("Target Act")
	main_act.block = func(_a): return {target_act: Act.BlockType.INTERRUPT}


	# Perform target then main, Main should end target via interrupt block
	target_act.perform()
	main_act.perform()


	# Assertions
	assert_true(was_aborted[0], "Target act did not go through exit despite interrupt block!")
	assert_true(!target_act.is_performing(), "Target act is still performing despite interrupt block!")
func test_interrupt_blocked_act_can_reperform():  # 6

	# Setup main and target act
	var main_act := Utilities.ManualFinishAct.new()
	var target_act := Act.new()
	main_act.init("Main Act")
	target_act.init("Target Act")
	main_act.block = func(_a): return {target_act: Act.BlockType.INTERRUPT}


	# Perform main act, Should interrupt block target act once
	main_act.perform()
	target_act.perform()


	# Assertions
	assert_true(main_act.is_performing(), "Main act is not performing!")
	assert_true(!target_act.is_blocked(), "Target act is still blocked despite interrupt block!")
	assert_true(target_act.get_perform_count() == 1, "Target act did not perform despite interrupt block being one time only! Perform Count=" + str(target_act.get_perform_count()))


func test_add_self_to_block():  # 7

	# Setup main act
	var main_act := Utilities.ManualFinishAct.new()
	main_act.init("Main Act")


	# Try adding self to block list
	main_act.block = func(_a): return {main_act: Act.BlockType.PERSISTENT}
	main_act.perform()


	# Assertions
	assert_true(main_act.is_performing(), "Main act did not perform despite trying to add self to block being a no op!")
	assert_true(!main_act.is_blocked(), "Main act got blocked despite trying to add self to block being reserved for enable disable!")
