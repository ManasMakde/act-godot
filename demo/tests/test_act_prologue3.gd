extends GutTest


# 1. Does prologue chain {{actA, actA1, actA3}} work?
# 1. Does prologue chain {{actA, actA1, actA3}, {actB1, actB2, actB3}} work?
# 1. Does prologue chain {{actA, actA1, actA3}, {actB1, actB2, actB3}, {actC1, actC2, actC3}} work?


func test_prologue_instant3():

	var execution_order: Array[String] = []
	var act_a1 := Act.new()
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("ActA1")

	var act_a2 := Act.new()
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("ActA2")

	var act_a3 := Act.new()
	act_a3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a3.init("ActA3")

	var main_act := Act.new()
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.prologue = func(_a): return [[act_a1, act_a2, act_a3]]
	main_act.init("MainAct")

	main_act.perform()

	assert_true(act_a1.get_perform_count() == 1, "ActA1 did not perform exactly once, Perform Count=" + str(act_a1.get_perform_count()))
	assert_true(act_a2.get_perform_count() == 1, "ActA2 did not perform exactly once, Perform Count=" + str(act_a2.get_perform_count()))
	assert_true(act_a3.get_perform_count() == 1, "ActA3 did not perform exactly once, Perform Count=" + str(act_a3.get_perform_count()))
	assert_true(main_act.get_perform_count() == 1, "MainAct did not perform exactly once, Perform Count=" + str(main_act.get_perform_count()))
	assert_true(execution_order.find("MainAct") > execution_order.find("ActA1"), "MainAct performed before ActA1")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActA2"), "MainAct performed before ActA2")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActA3"), "MainAct performed before ActA3")

	# Check chain sets cleared after perform
	Utilities.assert_chain_cleared(act_a1)
	Utilities.assert_chain_cleared(act_a2)
	Utilities.assert_chain_cleared(act_a3)
	Utilities.assert_chain_cleared(main_act)

func test_prologue_seq_instant3():

	var execution_order: Array[String] = []
	var act_a1 := Act.new()
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("ActA1")

	var act_a2 := Act.new()
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("ActA2")

	var act_a3 := Act.new()
	act_a3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a3.init("ActA3")

	var main_act := Act.new()
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.prologue = func(_a): return [[act_a1, act_a2, act_a3]]
	main_act.init("MainAct")

	main_act.perform()

	assert_true(act_a1.get_perform_count() == 1, "ActA1 did not perform exactly once in Seq() variation, Perform Count=" + str(act_a1.get_perform_count()))
	assert_true(act_a2.get_perform_count() == 1, "ActA2 did not perform exactly once in Seq() variation, Perform Count=" + str(act_a2.get_perform_count()))
	assert_true(act_a3.get_perform_count() == 1, "ActA3 did not perform exactly once in Seq() variation, Perform Count=" + str(act_a3.get_perform_count()))
	assert_true(main_act.get_perform_count() == 1, "MainAct did not perform exactly once in Seq() variation, Perform Count=" + str(main_act.get_perform_count()))
	assert_true(execution_order.find("MainAct") > execution_order.find("ActA1"), "MainAct performed before ActA1 in Seq() variation")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActA2"), "MainAct performed before ActA2 in Seq() variation")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActA3"), "MainAct performed before ActA3 in Seq() variation")

	# Check chain sets cleared after perform
	Utilities.assert_chain_cleared(act_a1, "", " in Seq() variation")
	Utilities.assert_chain_cleared(act_a2, "", " in Seq() variation")
	Utilities.assert_chain_cleared(act_a3, "", " in Seq() variation")
	Utilities.assert_chain_cleared(main_act, "", " in Seq() variation")

func test_prologue_instant3x3():

	var execution_order: Array[String] = []
	var act_a1 := Act.new()
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("ActA1")

	var act_a2 := Act.new()
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("ActA2")

	var act_a3 := Act.new()
	act_a3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a3.init("ActA3")

	var act_b1 := Act.new()
	act_b1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b1.prologue = func(_a): return [[act_a1, act_a2, act_a3]]
	act_b1.init("ActB1")

	var act_b2 := Act.new()
	act_b2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b2.prologue = func(_a): return [[act_a1, act_a2, act_a3]]
	act_b2.init("ActB2")

	var act_b3 := Act.new()
	act_b3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b3.prologue = func(_a): return [[act_a1, act_a2, act_a3]]
	act_b3.init("ActB3")

	var main_act := Act.new()
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.prologue = func(_a): return [[act_b1, act_b2, act_b3]]
	main_act.init("MainAct")

	main_act.perform()

	assert_true(act_a1.get_perform_count() == 3, "Instant: ActA1 did not perform exactly once, Perform Count=" + str(act_a1.get_perform_count()))
	assert_true(act_a2.get_perform_count() == 3, "Instant: ActA2 did not perform exactly once, Perform Count=" + str(act_a2.get_perform_count()))
	assert_true(act_a3.get_perform_count() == 3, "Instant: ActA3 did not perform exactly once, Perform Count=" + str(act_a3.get_perform_count()))
	assert_true(act_b1.get_perform_count() == 1, "Instant: ActB1 did not perform exactly once, Perform Count=" + str(act_b1.get_perform_count()))
	assert_true(act_b2.get_perform_count() == 1, "Instant: ActB2 did not perform exactly once, Perform Count=" + str(act_b2.get_perform_count()))
	assert_true(act_b3.get_perform_count() == 1, "Instant: ActB3 did not perform exactly once, Perform Count=" + str(act_b3.get_perform_count()))
	assert_true(main_act.get_perform_count() == 1, "Instant: MainAct did not perform exactly once, Perform Count=" + str(main_act.get_perform_count()))
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA1"), "Instant: ActB1 performed before ActA1")
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA2"), "Instant: ActB1 performed before ActA2")
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA3"), "Instant: ActB1 performed before ActA3")
	assert_true(execution_order.find("ActB2") > execution_order.find("ActA1"), "Instant: ActB2 performed before ActA1")
	assert_true(execution_order.find("ActB2") > execution_order.find("ActA2"), "Instant: ActB2 performed before ActA2")
	assert_true(execution_order.find("ActB2") > execution_order.find("ActA3"), "Instant: ActB2 performed before ActA3")
	assert_true(execution_order.find("ActB3") > execution_order.find("ActA1"), "Instant: ActB3 performed before ActA1")
	assert_true(execution_order.find("ActB3") > execution_order.find("ActA2"), "Instant: ActB3 performed before ActA2")
	assert_true(execution_order.find("ActB3") > execution_order.find("ActA3"), "Instant: ActB3 performed before ActA3")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActB1"), "Instant: MainAct performed before ActB1")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActB2"), "Instant: MainAct performed before ActB2")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActB3"), "Instant: MainAct performed before ActB3")

	# Check chain sets cleared after perform
	Utilities.assert_chain_cleared(act_a1, "Instant: ")
	Utilities.assert_chain_cleared(act_a2, "Instant: ")
	Utilities.assert_chain_cleared(act_a3, "Instant: ")
	Utilities.assert_chain_cleared(act_b1, "Instant: ")
	Utilities.assert_chain_cleared(act_b2, "Instant: ")
	Utilities.assert_chain_cleared(act_b3, "Instant: ")
	Utilities.assert_chain_cleared(main_act, "Instant: ")

func test_prologue_timed3x3():

	var theater := Theater.new()
	add_child_autofree(theater)
	var execution_order: Array[String] = []
	var act_a1 := Utilities.SingleTickAct.new()
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("ActA1", theater)

	var act_a2 := Utilities.SingleTickAct.new()
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("ActA2", theater)

	var act_a3 := Utilities.SingleTickAct.new()
	act_a3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a3.init("ActA3", theater)

	var act_b1 := Utilities.SingleTickAct.new()
	act_b1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b1.prologue = func(_a): return [[act_a1, act_a2, act_a3]]
	act_b1.init("ActB1", theater)

	var act_b2 := Utilities.SingleTickAct.new()
	act_b2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b2.prologue = func(_a): return [[act_a1, act_a2, act_a3]]
	act_b2.init("ActB2", theater)

	var act_b3 := Utilities.SingleTickAct.new()
	act_b3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b3.prologue = func(_a): return [[act_a1, act_a2, act_a3]]
	act_b3.init("ActB3", theater)

	var main_act := Act.new()
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.prologue = func(_a): return [[act_b1, act_b2, act_b3]]
	main_act.init("MainAct", theater)

	main_act.perform()

	await wait_process_frames(1)
	await wait_process_frames(1)
	await wait_process_frames(1)

	assert_true(act_a1.get_perform_count() == 1, "Timed: ActA1 did not perform exactly once, Perform Count=" + str(act_a1.get_perform_count()))
	assert_true(act_a2.get_perform_count() == 1, "Timed: ActA2 did not perform exactly once, Perform Count=" + str(act_a2.get_perform_count()))
	assert_true(act_a3.get_perform_count() == 1, "Timed: ActA3 did not perform exactly once, Perform Count=" + str(act_a3.get_perform_count()))
	assert_true(act_b1.get_perform_count() == 1, "Timed: ActB1 did not perform exactly once, Perform Count=" + str(act_b1.get_perform_count()))
	assert_true(act_b2.get_perform_count() == 1, "Timed: ActB2 did not perform exactly once, Perform Count=" + str(act_b2.get_perform_count()))
	assert_true(act_b3.get_perform_count() == 1, "Timed: ActB3 did not perform exactly once, Perform Count=" + str(act_b3.get_perform_count()))
	assert_true(main_act.get_perform_count() == 1, "Timed: MainAct did not perform exactly once, Perform Count=" + str(main_act.get_perform_count()))
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA1"), "Timed: ActB1 performed before ActA1")
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA2"), "Timed: ActB1 performed before ActA2")
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA3"), "Timed: ActB1 performed before ActA3")
	assert_true(execution_order.find("ActB2") > execution_order.find("ActA1"), "Timed: ActB2 performed before ActA1")
	assert_true(execution_order.find("ActB2") > execution_order.find("ActA2"), "Timed: ActB2 performed before ActA2")
	assert_true(execution_order.find("ActB2") > execution_order.find("ActA3"), "Timed: ActB2 performed before ActA3")
	assert_true(execution_order.find("ActB3") > execution_order.find("ActA1"), "Timed: ActB3 performed before ActA1")
	assert_true(execution_order.find("ActB3") > execution_order.find("ActA2"), "Timed: ActB3 performed before ActA2")
	assert_true(execution_order.find("ActB3") > execution_order.find("ActA3"), "Timed: ActB3 performed before ActA3")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActB1"), "Timed: MainAct performed before ActB1")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActB2"), "Timed: MainAct performed before ActB2")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActB3"), "Timed: MainAct performed before ActB3")

	# Check chain sets cleared after perform
	Utilities.assert_chain_cleared(act_a1, "Timed: ")
	Utilities.assert_chain_cleared(act_a2, "Timed: ")
	Utilities.assert_chain_cleared(act_a3, "Timed: ")
	Utilities.assert_chain_cleared(act_b1, "Timed: ")
	Utilities.assert_chain_cleared(act_b2, "Timed: ")
	Utilities.assert_chain_cleared(act_b3, "Timed: ")
	Utilities.assert_chain_cleared(main_act, "Timed: ")

	theater.queue_free()

func test_prologue_seq_instant3x3():

	var execution_order: Array[String] = []
	var act_a1 := Act.new()
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("ActA1")

	var act_a2 := Act.new()
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("ActA2")

	var act_a3 := Act.new()
	act_a3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a3.init("ActA3")

	var act_b1 := Act.new()
	act_b1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b1.init("ActB1")

	var act_b2 := Act.new()
	act_b2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b2.init("ActB2")

	var act_b3 := Act.new()
	act_b3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b3.init("ActB3")

	var main_act := Act.new()
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.prologue = func(_a): return [[act_a1, act_a2, act_a3], [act_b1, act_b2, act_b3]]
	main_act.init("MainAct")

	main_act.perform()

	assert_true(act_a1.get_perform_count() == 1, "Instant: ActA1 did not perform exactly once in Seq() variation, Perform Count=" + str(act_a1.get_perform_count()))
	assert_true(act_a2.get_perform_count() == 1, "Instant: ActA2 did not perform exactly once in Seq() variation, Perform Count=" + str(act_a2.get_perform_count()))
	assert_true(act_a3.get_perform_count() == 1, "Instant: ActA3 did not perform exactly once in Seq() variation, Perform Count=" + str(act_a3.get_perform_count()))
	assert_true(act_b1.get_perform_count() == 1, "Instant: ActB1 did not perform exactly once in Seq() variation, Perform Count=" + str(act_b1.get_perform_count()))
	assert_true(act_b2.get_perform_count() == 1, "Instant: ActB2 did not perform exactly once in Seq() variation, Perform Count=" + str(act_b2.get_perform_count()))
	assert_true(act_b3.get_perform_count() == 1, "Instant: ActB3 did not perform exactly once in Seq() variation, Perform Count=" + str(act_b3.get_perform_count()))
	assert_true(main_act.get_perform_count() == 1, "Instant: MainAct did not perform exactly once in Seq() variation, Perform Count=" + str(main_act.get_perform_count()))
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA1"), "Instant: ActB1 performed before ActA1 in Seq() variation")
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA2"), "Instant: ActB1 performed before ActA2 in Seq() variation")
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA3"), "Instant: ActB1 performed before ActA3 in Seq() variation")
	assert_true(execution_order.find("ActB2") > execution_order.find("ActA1"), "Instant: ActB2 performed before ActA1 in Seq() variation")
	assert_true(execution_order.find("ActB2") > execution_order.find("ActA2"), "Instant: ActB2 performed before ActA2 in Seq() variation")
	assert_true(execution_order.find("ActB2") > execution_order.find("ActA3"), "Instant: ActB2 performed before ActA3 in Seq() variation")
	assert_true(execution_order.find("ActB3") > execution_order.find("ActA1"), "Instant: ActB3 performed before ActA1 in Seq() variation")
	assert_true(execution_order.find("ActB3") > execution_order.find("ActA2"), "Instant: ActB3 performed before ActA2 in Seq() variation")
	assert_true(execution_order.find("ActB3") > execution_order.find("ActA3"), "Instant: ActB3 performed before ActA3 in Seq() variation")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActB1"), "Instant: MainAct performed before ActB1 in Seq() variation")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActB2"), "Instant: MainAct performed before ActB2 in Seq() variation")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActB3"), "Instant: MainAct performed before ActB3 in Seq() variation")

	# Check chain sets cleared after perform
	Utilities.assert_chain_cleared(act_a1, "Instant: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_a2, "Instant: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_a3, "Instant: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_b1, "Instant: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_b2, "Instant: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_b3, "Instant: ", " in Seq() variation")
	Utilities.assert_chain_cleared(main_act, "Instant: ", " in Seq() variation")

func test_prologue_seq_timed3x3():

	var theater := Theater.new()
	add_child_autofree(theater)
	var execution_order: Array[String] = []
	var act_a1 := Utilities.SingleTickAct.new()
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("ActA1", theater)

	var act_a2 := Utilities.SingleTickAct.new()
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("ActA2", theater)

	var act_a3 := Utilities.SingleTickAct.new()
	act_a3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a3.init("ActA3", theater)

	var act_b1 := Utilities.SingleTickAct.new()
	act_b1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b1.init("ActB1", theater)

	var act_b2 := Utilities.SingleTickAct.new()
	act_b2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b2.init("ActB2", theater)

	var act_b3 := Utilities.SingleTickAct.new()
	act_b3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b3.init("ActB3", theater)

	var main_act := Act.new()
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.prologue = func(_a): return [[act_a1, act_a2, act_a3], [act_b1, act_b2, act_b3]]
	main_act.init("MainAct", theater)

	main_act.perform()

	await wait_process_frames(1)
	await wait_process_frames(1)
	await wait_process_frames(1)

	assert_true(act_a1.get_perform_count() == 1, "Timed: ActA1 did not perform exactly once in Seq() variation, Perform Count=" + str(act_a1.get_perform_count()))
	assert_true(act_a2.get_perform_count() == 1, "Timed: ActA2 did not perform exactly once in Seq() variation, Perform Count=" + str(act_a2.get_perform_count()))
	assert_true(act_a3.get_perform_count() == 1, "Timed: ActA3 did not perform exactly once in Seq() variation, Perform Count=" + str(act_a3.get_perform_count()))
	assert_true(act_b1.get_perform_count() == 1, "Timed: ActB1 did not perform exactly once in Seq() variation, Perform Count=" + str(act_b1.get_perform_count()))
	assert_true(act_b2.get_perform_count() == 1, "Timed: ActB2 did not perform exactly once in Seq() variation, Perform Count=" + str(act_b2.get_perform_count()))
	assert_true(act_b3.get_perform_count() == 1, "Timed: ActB3 did not perform exactly once in Seq() variation, Perform Count=" + str(act_b3.get_perform_count()))
	assert_true(main_act.get_perform_count() == 1, "Timed: MainAct did not perform exactly once in Seq() variation, Perform Count=" + str(main_act.get_perform_count()))
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA1"), "Timed: ActB1 performed before ActA1 in Seq() variation")
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA2"), "Timed: ActB1 performed before ActA2 in Seq() variation")
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA3"), "Timed: ActB1 performed before ActA3 in Seq() variation")
	assert_true(execution_order.find("ActB2") > execution_order.find("ActA1"), "Timed: ActB2 performed before ActA1 in Seq() variation")
	assert_true(execution_order.find("ActB2") > execution_order.find("ActA2"), "Timed: ActB2 performed before ActA2 in Seq() variation")
	assert_true(execution_order.find("ActB2") > execution_order.find("ActA3"), "Timed: ActB2 performed before ActA3 in Seq() variation")
	assert_true(execution_order.find("ActB3") > execution_order.find("ActA1"), "Timed: ActB3 performed before ActA1 in Seq() variation")
	assert_true(execution_order.find("ActB3") > execution_order.find("ActA2"), "Timed: ActB3 performed before ActA2 in Seq() variation")
	assert_true(execution_order.find("ActB3") > execution_order.find("ActA3"), "Timed: ActB3 performed before ActA3 in Seq() variation")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActB1"), "Timed: MainAct performed before ActB1 in Seq() variation")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActB2"), "Timed: MainAct performed before ActB2 in Seq() variation")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActB3"), "Timed: MainAct performed before ActB3 in Seq() variation")

	# Check chain sets cleared after perform
	Utilities.assert_chain_cleared(act_a1, "Timed: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_a2, "Timed: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_a3, "Timed: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_b1, "Timed: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_b2, "Timed: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_b3, "Timed: ", " in Seq() variation")
	Utilities.assert_chain_cleared(main_act, "Timed: ", " in Seq() variation")

	theater.queue_free()

func test_prologue_instant3x3x3():

	var execution_order: Array[String] = []
	var act_a1 := Act.new()
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("ActA1")

	var act_a2 := Act.new()
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("ActA2")

	var act_a3 := Act.new()
	act_a3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a3.init("ActA3")

	var act_b1 := Act.new()
	act_b1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b1.prologue = func(_a): return [[act_a1, act_a2, act_a3]]
	act_b1.init("ActB1")

	var act_b2 := Act.new()
	act_b2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b2.prologue = func(_a): return [[act_a1, act_a2, act_a3]]
	act_b2.init("ActB2")

	var act_b3 := Act.new()
	act_b3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b3.prologue = func(_a): return [[act_a1, act_a2, act_a3]]
	act_b3.init("ActB3")

	var act_c1 := Act.new()
	act_c1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c1.prologue = func(_a): return [[act_b1, act_b2, act_b3]]
	act_c1.init("ActC1")

	var act_c2 := Act.new()
	act_c2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c2.prologue = func(_a): return [[act_b1, act_b2, act_b3]]
	act_c2.init("ActC2")

	var act_c3 := Act.new()
	act_c3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c3.prologue = func(_a): return [[act_b1, act_b2, act_b3]]
	act_c3.init("ActC3")

	var main_act := Act.new()
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.prologue = func(_a): return [[act_c1, act_c2, act_c3]]
	main_act.init("MainAct")

	main_act.perform()

	assert_true(act_a1.get_perform_count() == 9, "Instant: ActA1 did not perform exactly once, Perform Count=" + str(act_a1.get_perform_count()))
	assert_true(act_a2.get_perform_count() == 9, "Instant: ActA2 did not perform exactly once, Perform Count=" + str(act_a2.get_perform_count()))
	assert_true(act_a3.get_perform_count() == 9, "Instant: ActA3 did not perform exactly once, Perform Count=" + str(act_a3.get_perform_count()))
	assert_true(act_b1.get_perform_count() == 3, "Instant: ActB1 did not perform exactly once, Perform Count=" + str(act_b1.get_perform_count()))
	assert_true(act_b2.get_perform_count() == 3, "Instant: ActB2 did not perform exactly once, Perform Count=" + str(act_b2.get_perform_count()))
	assert_true(act_b3.get_perform_count() == 3, "Instant: ActB3 did not perform exactly once, Perform Count=" + str(act_b3.get_perform_count()))
	assert_true(act_c1.get_perform_count() == 1, "Instant: ActC1 did not perform exactly once, Perform Count=" + str(act_c1.get_perform_count()))
	assert_true(act_c2.get_perform_count() == 1, "Instant: ActC2 did not perform exactly once, Perform Count=" + str(act_c2.get_perform_count()))
	assert_true(act_c3.get_perform_count() == 1, "Instant: ActC3 did not perform exactly once, Perform Count=" + str(act_c3.get_perform_count()))
	assert_true(main_act.get_perform_count() == 1, "Instant: MainAct did not perform exactly once, Perform Count=" + str(main_act.get_perform_count()))
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA1"), "Instant: ActB1 performed before ActA1")
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA2"), "Instant: ActB1 performed before ActA2")
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA3"), "Instant: ActB1 performed before ActA3")
	assert_true(execution_order.find("ActB2") > execution_order.find("ActA1"), "Instant: ActB2 performed before ActA1")
	assert_true(execution_order.find("ActB2") > execution_order.find("ActA2"), "Instant: ActB2 performed before ActA2")
	assert_true(execution_order.find("ActB2") > execution_order.find("ActA3"), "Instant: ActB2 performed before ActA3")
	assert_true(execution_order.find("ActB3") > execution_order.find("ActA1"), "Instant: ActB3 performed before ActA1")
	assert_true(execution_order.find("ActB3") > execution_order.find("ActA2"), "Instant: ActB3 performed before ActA2")
	assert_true(execution_order.find("ActB3") > execution_order.find("ActA3"), "Instant: ActB3 performed before ActA3")
	assert_true(execution_order.find("ActC1") > execution_order.find("ActB1"), "Instant: ActC1 performed before ActB1")
	assert_true(execution_order.find("ActC1") > execution_order.find("ActB2"), "Instant: ActC1 performed before ActB2")
	assert_true(execution_order.find("ActC1") > execution_order.find("ActB3"), "Instant: ActC1 performed before ActB3")
	assert_true(execution_order.find("ActC2") > execution_order.find("ActB1"), "Instant: ActC2 performed before ActB1")
	assert_true(execution_order.find("ActC2") > execution_order.find("ActB2"), "Instant: ActC2 performed before ActB2")
	assert_true(execution_order.find("ActC2") > execution_order.find("ActB3"), "Instant: ActC2 performed before ActB3")
	assert_true(execution_order.find("ActC3") > execution_order.find("ActB1"), "Instant: ActC3 performed before ActB1")
	assert_true(execution_order.find("ActC3") > execution_order.find("ActB2"), "Instant: ActC3 performed before ActB2")
	assert_true(execution_order.find("ActC3") > execution_order.find("ActB3"), "Instant: ActC3 performed before ActB3")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActC1"), "Instant: MainAct performed before ActC1")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActC2"), "Instant: MainAct performed before ActC2")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActC3"), "Instant: MainAct performed before ActC3")

	# Check chain sets cleared after perform
	Utilities.assert_chain_cleared(act_a1, "Instant: ")
	Utilities.assert_chain_cleared(act_a2, "Instant: ")
	Utilities.assert_chain_cleared(act_a3, "Instant: ")
	Utilities.assert_chain_cleared(act_b1, "Instant: ")
	Utilities.assert_chain_cleared(act_b2, "Instant: ")
	Utilities.assert_chain_cleared(act_b3, "Instant: ")
	Utilities.assert_chain_cleared(act_c1, "Instant: ")
	Utilities.assert_chain_cleared(act_c2, "Instant: ")
	Utilities.assert_chain_cleared(act_c3, "Instant: ")
	Utilities.assert_chain_cleared(main_act, "Instant: ")

func test_prologue_timed3x3x3():

	var theater := Theater.new()
	add_child_autofree(theater)
	var execution_order: Array[String] = []
	var act_a1 := Utilities.SingleTickAct.new()
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("ActA1", theater)

	var act_a2 := Utilities.SingleTickAct.new()
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("ActA2", theater)

	var act_a3 := Utilities.SingleTickAct.new()
	act_a3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a3.init("ActA3", theater)

	var act_b1 := Utilities.SingleTickAct.new()
	act_b1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b1.prologue = func(_a): return [[act_a1, act_a2, act_a3]]
	act_b1.init("ActB1", theater)

	var act_b2 := Utilities.SingleTickAct.new()
	act_b2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b2.prologue = func(_a): return [[act_a1, act_a2, act_a3]]
	act_b2.init("ActB2", theater)

	var act_b3 := Utilities.SingleTickAct.new()
	act_b3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b3.prologue = func(_a): return [[act_a1, act_a2, act_a3]]
	act_b3.init("ActB3", theater)

	var act_c1 := Utilities.SingleTickAct.new()
	act_c1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c1.prologue = func(_a): return [[act_b1, act_b2, act_b3]]
	act_c1.init("ActC1", theater)

	var act_c2 := Utilities.SingleTickAct.new()
	act_c2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c2.prologue = func(_a): return [[act_b1, act_b2, act_b3]]
	act_c2.init("ActC2", theater)

	var act_c3 := Utilities.SingleTickAct.new()
	act_c3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c3.prologue = func(_a): return [[act_b1, act_b2, act_b3]]
	act_c3.init("ActC3", theater)

	var main_act := Act.new()
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.prologue = func(_a): return [[act_c1, act_c2, act_c3]]
	main_act.init("MainAct", theater)

	main_act.perform()

	await wait_process_frames(1)
	await wait_process_frames(1)
	await wait_process_frames(1)
	await wait_process_frames(1)

	assert_true(act_a1.get_perform_count() == 1, "Timed: ActA1 did not perform exactly once, Perform Count=" + str(act_a1.get_perform_count()))
	assert_true(act_a2.get_perform_count() == 1, "Timed: ActA2 did not perform exactly once, Perform Count=" + str(act_a2.get_perform_count()))
	assert_true(act_a3.get_perform_count() == 1, "Timed: ActA3 did not perform exactly once, Perform Count=" + str(act_a3.get_perform_count()))
	assert_true(act_b1.get_perform_count() == 1, "Timed: ActB1 did not perform exactly once, Perform Count=" + str(act_b1.get_perform_count()))
	assert_true(act_b2.get_perform_count() == 1, "Timed: ActB2 did not perform exactly once, Perform Count=" + str(act_b2.get_perform_count()))
	assert_true(act_b3.get_perform_count() == 1, "Timed: ActB3 did not perform exactly once, Perform Count=" + str(act_b3.get_perform_count()))
	assert_true(act_c1.get_perform_count() == 1, "Timed: ActC1 did not perform exactly once, Perform Count=" + str(act_c1.get_perform_count()))
	assert_true(act_c2.get_perform_count() == 1, "Timed: ActC2 did not perform exactly once, Perform Count=" + str(act_c2.get_perform_count()))
	assert_true(act_c3.get_perform_count() == 1, "Timed: ActC3 did not perform exactly once, Perform Count=" + str(act_c3.get_perform_count()))
	assert_true(main_act.get_perform_count() == 1, "Timed: MainAct did not perform exactly once, Perform Count=" + str(main_act.get_perform_count()))
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA1"), "Timed: ActB1 performed before ActA1")
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA2"), "Timed: ActB1 performed before ActA2")
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA3"), "Timed: ActB1 performed before ActA3")
	assert_true(execution_order.find("ActB2") > execution_order.find("ActA1"), "Timed: ActB2 performed before ActA1")
	assert_true(execution_order.find("ActB2") > execution_order.find("ActA2"), "Timed: ActB2 performed before ActA2")
	assert_true(execution_order.find("ActB2") > execution_order.find("ActA3"), "Timed: ActB2 performed before ActA3")
	assert_true(execution_order.find("ActB3") > execution_order.find("ActA1"), "Timed: ActB3 performed before ActA1")
	assert_true(execution_order.find("ActB3") > execution_order.find("ActA2"), "Timed: ActB3 performed before ActA2")
	assert_true(execution_order.find("ActB3") > execution_order.find("ActA3"), "Timed: ActB3 performed before ActA3")
	assert_true(execution_order.find("ActC1") > execution_order.find("ActB1"), "Timed: ActC1 performed before ActB1")
	assert_true(execution_order.find("ActC1") > execution_order.find("ActB2"), "Timed: ActC1 performed before ActB2")
	assert_true(execution_order.find("ActC1") > execution_order.find("ActB3"), "Timed: ActC1 performed before ActB3")
	assert_true(execution_order.find("ActC2") > execution_order.find("ActB1"), "Timed: ActC2 performed before ActB1")
	assert_true(execution_order.find("ActC2") > execution_order.find("ActB2"), "Timed: ActC2 performed before ActB2")
	assert_true(execution_order.find("ActC2") > execution_order.find("ActB3"), "Timed: ActC2 performed before ActB3")
	assert_true(execution_order.find("ActC3") > execution_order.find("ActB1"), "Timed: ActC3 performed before ActB1")
	assert_true(execution_order.find("ActC3") > execution_order.find("ActB2"), "Timed: ActC3 performed before ActB2")
	assert_true(execution_order.find("ActC3") > execution_order.find("ActB3"), "Timed: ActC3 performed before ActB3")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActC1"), "Timed: MainAct performed before ActC1")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActC2"), "Timed: MainAct performed before ActC2")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActC3"), "Timed: MainAct performed before ActC3")

	# Check chain sets cleared after perform
	Utilities.assert_chain_cleared(act_a1, "Timed: ")
	Utilities.assert_chain_cleared(act_a2, "Timed: ")
	Utilities.assert_chain_cleared(act_a3, "Timed: ")
	Utilities.assert_chain_cleared(act_b1, "Timed: ")
	Utilities.assert_chain_cleared(act_b2, "Timed: ")
	Utilities.assert_chain_cleared(act_b3, "Timed: ")
	Utilities.assert_chain_cleared(act_c1, "Timed: ")
	Utilities.assert_chain_cleared(act_c2, "Timed: ")
	Utilities.assert_chain_cleared(act_c3, "Timed: ")
	Utilities.assert_chain_cleared(main_act, "Timed: ")

	theater.queue_free()

func test_prologue_seq_instant3x3x3():

	var execution_order: Array[String] = []
	var act_a1 := Act.new()
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("ActA1")

	var act_a2 := Act.new()
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("ActA2")

	var act_a3 := Act.new()
	act_a3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a3.init("ActA3")

	var act_b1 := Act.new()
	act_b1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b1.init("ActB1")

	var act_b2 := Act.new()
	act_b2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b2.init("ActB2")

	var act_b3 := Act.new()
	act_b3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b3.init("ActB3")

	var act_c1 := Act.new()
	act_c1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c1.init("ActC1")

	var act_c2 := Act.new()
	act_c2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c2.init("ActC2")

	var act_c3 := Act.new()
	act_c3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c3.init("ActC3")

	var main_act := Act.new()
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.prologue = func(_a): return [[act_a1, act_a2, act_a3], [act_b1, act_b2, act_b3], [act_c1, act_c2, act_c3]]
	main_act.init("MainAct")

	main_act.perform()

	assert_true(act_a1.get_perform_count() == 1, "Instant: ActA1 did not perform exactly once in Seq() variation, Perform Count=" + str(act_a1.get_perform_count()))
	assert_true(act_a2.get_perform_count() == 1, "Instant: ActA2 did not perform exactly once in Seq() variation, Perform Count=" + str(act_a2.get_perform_count()))
	assert_true(act_a3.get_perform_count() == 1, "Instant: ActA3 did not perform exactly once in Seq() variation, Perform Count=" + str(act_a3.get_perform_count()))
	assert_true(act_b1.get_perform_count() == 1, "Instant: ActB1 did not perform exactly once in Seq() variation, Perform Count=" + str(act_b1.get_perform_count()))
	assert_true(act_b2.get_perform_count() == 1, "Instant: ActB2 did not perform exactly once in Seq() variation, Perform Count=" + str(act_b2.get_perform_count()))
	assert_true(act_b3.get_perform_count() == 1, "Instant: ActB3 did not perform exactly once in Seq() variation, Perform Count=" + str(act_b3.get_perform_count()))
	assert_true(act_c1.get_perform_count() == 1, "Instant: ActC1 did not perform exactly once in Seq() variation, Perform Count=" + str(act_c1.get_perform_count()))
	assert_true(act_c2.get_perform_count() == 1, "Instant: ActC2 did not perform exactly once in Seq() variation, Perform Count=" + str(act_c2.get_perform_count()))
	assert_true(act_c3.get_perform_count() == 1, "Instant: ActC3 did not perform exactly once in Seq() variation, Perform Count=" + str(act_c3.get_perform_count()))
	assert_true(main_act.get_perform_count() == 1, "Instant: MainAct did not perform exactly once in Seq() variation, Perform Count=" + str(main_act.get_perform_count()))
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA1"), "Instant: ActB1 performed before ActA1 in Seq() variation")
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA2"), "Instant: ActB1 performed before ActA2 in Seq() variation")
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA3"), "Instant: ActB1 performed before ActA3 in Seq() variation")
	assert_true(execution_order.find("ActB2") > execution_order.find("ActA1"), "Instant: ActB2 performed before ActA1 in Seq() variation")
	assert_true(execution_order.find("ActB2") > execution_order.find("ActA2"), "Instant: ActB2 performed before ActA2 in Seq() variation")
	assert_true(execution_order.find("ActB2") > execution_order.find("ActA3"), "Instant: ActB2 performed before ActA3 in Seq() variation")
	assert_true(execution_order.find("ActB3") > execution_order.find("ActA1"), "Instant: ActB3 performed before ActA1 in Seq() variation")
	assert_true(execution_order.find("ActB3") > execution_order.find("ActA2"), "Instant: ActB3 performed before ActA2 in Seq() variation")
	assert_true(execution_order.find("ActB3") > execution_order.find("ActA3"), "Instant: ActB3 performed before ActA3 in Seq() variation")
	assert_true(execution_order.find("ActC1") > execution_order.find("ActB1"), "Instant: ActC1 performed before ActB1 in Seq() variation")
	assert_true(execution_order.find("ActC1") > execution_order.find("ActB2"), "Instant: ActC1 performed before ActB2 in Seq() variation")
	assert_true(execution_order.find("ActC1") > execution_order.find("ActB3"), "Instant: ActC1 performed before ActB3 in Seq() variation")
	assert_true(execution_order.find("ActC2") > execution_order.find("ActB1"), "Instant: ActC2 performed before ActB1 in Seq() variation")
	assert_true(execution_order.find("ActC2") > execution_order.find("ActB2"), "Instant: ActC2 performed before ActB2 in Seq() variation")
	assert_true(execution_order.find("ActC2") > execution_order.find("ActB3"), "Instant: ActC2 performed before ActB3 in Seq() variation")
	assert_true(execution_order.find("ActC3") > execution_order.find("ActB1"), "Instant: ActC3 performed before ActB1 in Seq() variation")
	assert_true(execution_order.find("ActC3") > execution_order.find("ActB2"), "Instant: ActC3 performed before ActB2 in Seq() variation")
	assert_true(execution_order.find("ActC3") > execution_order.find("ActB3"), "Instant: ActC3 performed before ActB3 in Seq() variation")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActC1"), "Instant: MainAct performed before ActC1 in Seq() variation")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActC2"), "Instant: MainAct performed before ActC2 in Seq() variation")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActC3"), "Instant: MainAct performed before ActC3 in Seq() variation")

	# Check chain sets cleared after perform
	Utilities.assert_chain_cleared(act_a1, "Instant: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_a2, "Instant: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_a3, "Instant: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_b1, "Instant: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_b2, "Instant: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_b3, "Instant: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_c1, "Instant: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_c2, "Instant: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_c3, "Instant: ", " in Seq() variation")
	Utilities.assert_chain_cleared(main_act, "Instant: ", " in Seq() variation")

func test_prologue_seq_timed3x3x3():

	var theater := Theater.new()
	add_child_autofree(theater)
	var execution_order: Array[String] = []
	var act_a1 := Utilities.SingleTickAct.new()
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("ActA1", theater)

	var act_a2 := Utilities.SingleTickAct.new()
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("ActA2", theater)

	var act_a3 := Utilities.SingleTickAct.new()
	act_a3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a3.init("ActA3", theater)

	var act_b1 := Utilities.SingleTickAct.new()
	act_b1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b1.init("ActB1", theater)

	var act_b2 := Utilities.SingleTickAct.new()
	act_b2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b2.init("ActB2", theater)

	var act_b3 := Utilities.SingleTickAct.new()
	act_b3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b3.init("ActB3", theater)

	var act_c1 := Utilities.SingleTickAct.new()
	act_c1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c1.init("ActC1", theater)

	var act_c2 := Utilities.SingleTickAct.new()
	act_c2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c2.init("ActC2", theater)

	var act_c3 := Utilities.SingleTickAct.new()
	act_c3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c3.init("ActC3", theater)

	var main_act := Act.new()
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.prologue = func(_a): return [[act_a1, act_a2, act_a3], [act_b1, act_b2, act_b3], [act_c1, act_c2, act_c3]]
	main_act.init("MainAct", theater)

	main_act.perform()

	await wait_process_frames(1)
	await wait_process_frames(1)
	await wait_process_frames(1)
	await wait_process_frames(1)

	assert_true(act_a1.get_perform_count() == 1, "Timed: ActA1 did not perform exactly once in Seq() variation, Perform Count=" + str(act_a1.get_perform_count()))
	assert_true(act_a2.get_perform_count() == 1, "Timed: ActA2 did not perform exactly once in Seq() variation, Perform Count=" + str(act_a2.get_perform_count()))
	assert_true(act_a3.get_perform_count() == 1, "Timed: ActA3 did not perform exactly once in Seq() variation, Perform Count=" + str(act_a3.get_perform_count()))
	assert_true(act_b1.get_perform_count() == 1, "Timed: ActB1 did not perform exactly once in Seq() variation, Perform Count=" + str(act_b1.get_perform_count()))
	assert_true(act_b2.get_perform_count() == 1, "Timed: ActB2 did not perform exactly once in Seq() variation, Perform Count=" + str(act_b2.get_perform_count()))
	assert_true(act_b3.get_perform_count() == 1, "Timed: ActB3 did not perform exactly once in Seq() variation, Perform Count=" + str(act_b3.get_perform_count()))
	assert_true(act_c1.get_perform_count() == 1, "Timed: ActC1 did not perform exactly once in Seq() variation, Perform Count=" + str(act_c1.get_perform_count()))
	assert_true(act_c2.get_perform_count() == 1, "Timed: ActC2 did not perform exactly once in Seq() variation, Perform Count=" + str(act_c2.get_perform_count()))
	assert_true(act_c3.get_perform_count() == 1, "Timed: ActC3 did not perform exactly once in Seq() variation, Perform Count=" + str(act_c3.get_perform_count()))
	assert_true(main_act.get_perform_count() == 1, "Timed: MainAct did not perform exactly once in Seq() variation, Perform Count=" + str(main_act.get_perform_count()))
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA1"), "Timed: ActB1 performed before ActA1 in Seq() variation")
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA2"), "Timed: ActB1 performed before ActA2 in Seq() variation")
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA3"), "Timed: ActB1 performed before ActA3 in Seq() variation")
	assert_true(execution_order.find("ActB2") > execution_order.find("ActA1"), "Timed: ActB2 performed before ActA1 in Seq() variation")
	assert_true(execution_order.find("ActB2") > execution_order.find("ActA2"), "Timed: ActB2 performed before ActA2 in Seq() variation")
	assert_true(execution_order.find("ActB2") > execution_order.find("ActA3"), "Timed: ActB2 performed before ActA3 in Seq() variation")
	assert_true(execution_order.find("ActB3") > execution_order.find("ActA1"), "Timed: ActB3 performed before ActA1 in Seq() variation")
	assert_true(execution_order.find("ActB3") > execution_order.find("ActA2"), "Timed: ActB3 performed before ActA2 in Seq() variation")
	assert_true(execution_order.find("ActB3") > execution_order.find("ActA3"), "Timed: ActB3 performed before ActA3 in Seq() variation")
	assert_true(execution_order.find("ActC1") > execution_order.find("ActB1"), "Timed: ActC1 performed before ActB1 in Seq() variation")
	assert_true(execution_order.find("ActC1") > execution_order.find("ActB2"), "Timed: ActC1 performed before ActB2 in Seq() variation")
	assert_true(execution_order.find("ActC1") > execution_order.find("ActB3"), "Timed: ActC1 performed before ActB3 in Seq() variation")
	assert_true(execution_order.find("ActC2") > execution_order.find("ActB1"), "Timed: ActC2 performed before ActB1 in Seq() variation")
	assert_true(execution_order.find("ActC2") > execution_order.find("ActB2"), "Timed: ActC2 performed before ActB2 in Seq() variation")
	assert_true(execution_order.find("ActC2") > execution_order.find("ActB3"), "Timed: ActC2 performed before ActB3 in Seq() variation")
	assert_true(execution_order.find("ActC3") > execution_order.find("ActB1"), "Timed: ActC3 performed before ActB1 in Seq() variation")
	assert_true(execution_order.find("ActC3") > execution_order.find("ActB2"), "Timed: ActC3 performed before ActB2 in Seq() variation")
	assert_true(execution_order.find("ActC3") > execution_order.find("ActB3"), "Timed: ActC3 performed before ActB3 in Seq() variation")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActC1"), "Timed: MainAct performed before ActC1 in Seq() variation")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActC2"), "Timed: MainAct performed before ActC2 in Seq() variation")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActC3"), "Timed: MainAct performed before ActC3 in Seq() variation")

	# Check chain sets cleared after perform
	Utilities.assert_chain_cleared(act_a1, "Timed: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_a2, "Timed: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_a3, "Timed: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_b1, "Timed: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_b2, "Timed: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_b3, "Timed: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_c1, "Timed: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_c2, "Timed: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_c3, "Timed: ", " in Seq() variation")
	Utilities.assert_chain_cleared(main_act, "Timed: ", " in Seq() variation")

	theater.queue_free()
