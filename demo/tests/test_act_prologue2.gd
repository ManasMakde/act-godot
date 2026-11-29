extends GutTest


# 1. Does prologue chain {{actA1, actA2}} work?
# 1. Does prologue chain {{actA1, actA2}, {actB1, actB2}} work?
# 1. Does prologue chain {{actA1, actA2}, {actB1, actB2}, {actC1, actC2}} work?


func test_prologue_instant2():

	var execution_order: Array[String] = []
	var act_a1 := Act.new()
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("ActA1")

	var act_a2 := Act.new()
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("ActA2")

	var main_act := Act.new()
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.prologue = func(_a): return [[act_a1, act_a2]]
	main_act.init("MainAct")

	main_act.perform()

	assert_true(act_a1.get_perform_count() == 1, "ActA1 did not perform, Perform Count=" + str(act_a1.get_perform_count()))
	assert_true(act_a2.get_perform_count() == 1, "ActA2 did not perform, Perform Count=" + str(act_a2.get_perform_count()))
	assert_true(main_act.get_perform_count() == 1, "MainAct did not perform, Perform Count=" + str(main_act.get_perform_count()))
	assert_true(execution_order.find("MainAct") > execution_order.find("ActA1"), "MainAct performed before ActA1")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActA2"), "MainAct performed before ActA2")

	# Check chain sets cleared after perform
	Utilities.assert_chain_cleared(act_a1)
	Utilities.assert_chain_cleared(act_a2)
	Utilities.assert_chain_cleared(main_act)

func test_prologue_seq_instant2():

	var execution_order: Array[String] = []
	var act_a1 := Act.new()
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("ActA1")

	var act_a2 := Act.new()
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("ActA2")

	var main_act := Act.new()
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.prologue = func(_a): return [[act_a1, act_a2]]
	main_act.init("MainAct")

	main_act.perform()

	assert_true(act_a1.get_perform_count() == 1, "ActA1 did not perform in Seq() variation, Perform Count=" + str(act_a1.get_perform_count()))
	assert_true(act_a2.get_perform_count() == 1, "ActA2 did not perform in Seq() variation, Perform Count=" + str(act_a2.get_perform_count()))
	assert_true(main_act.get_perform_count() == 1, "MainAct did not perform in Seq() variation, Perform Count=" + str(main_act.get_perform_count()))
	assert_true(execution_order.find("MainAct") > execution_order.find("ActA1"), "MainAct performed before ActA1 in Seq() variation")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActA2"), "MainAct performed before ActA2 in Seq() variation")

	# Check chain sets cleared after perform
	Utilities.assert_chain_cleared(act_a1, "", " in Seq() variation")
	Utilities.assert_chain_cleared(act_a2, "", " in Seq() variation")
	Utilities.assert_chain_cleared(main_act, "", " in Seq() variation")

func test_prologue_instant2x2():

	var execution_order: Array[String] = []
	var act_a1 := Act.new()
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("ActA1")

	var act_a2 := Act.new()
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("ActA2")

	var act_b1 := Act.new()
	act_b1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b1.prologue = func(_a): return [[act_a1, act_a2]]
	act_b1.init("ActB1")

	var act_b2 := Act.new()
	act_b2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b2.prologue = func(_a): return [[act_a1, act_a2]]
	act_b2.init("ActB2")

	var main_act := Act.new()
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.prologue = func(_a): return [[act_b1, act_b2]]
	main_act.init("MainAct")

	main_act.perform()

	assert_true(act_a1.get_perform_count() == 2, "Instant: ActA1 did not perform exactly twice, Perform Count=" + str(act_a1.get_perform_count()))
	assert_true(act_a2.get_perform_count() == 2, "Instant: ActA2 did not perform exactly twice, Perform Count=" + str(act_a2.get_perform_count()))
	assert_true(act_b1.get_perform_count() == 1, "Instant: ActB1 did not perform exactly once, Perform Count=" + str(act_b1.get_perform_count()))
	assert_true(act_b2.get_perform_count() == 1, "Instant: ActB2 did not perform exactly once, Perform Count=" + str(act_b2.get_perform_count()))
	assert_true(main_act.get_perform_count() == 1, "Instant: MainAct did not perform exactly once, Perform Count=" + str(main_act.get_perform_count()))
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA1"), "Instant: ActB1 performed before ActA1")
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA2"), "Instant: ActB1 performed before ActA2")
	assert_true(execution_order.find("ActB2") > execution_order.find("ActA1"), "Instant: ActB2 performed before ActA1")
	assert_true(execution_order.find("ActB2") > execution_order.find("ActA2"), "Instant: ActB2 performed before ActA2")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActB1"), "Instant: MainAct performed before ActB1")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActB2"), "Instant: MainAct performed before ActB2")

	# Check chain sets cleared after perform
	Utilities.assert_chain_cleared(act_a1, "Instant: ")
	Utilities.assert_chain_cleared(act_a2, "Instant: ")
	Utilities.assert_chain_cleared(act_b1, "Instant: ")
	Utilities.assert_chain_cleared(act_b2, "Instant: ")
	Utilities.assert_chain_cleared(main_act, "Instant: ")

func test_prologue_timed2x2():

	var theater := Theater.new()
	add_child_autofree(theater)
	var execution_order: Array[String] = []
	var act_a1 := Utilities.SingleTickAct.new()
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("ActA1", theater)

	var act_a2 := Utilities.SingleTickAct.new()
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("ActA2", theater)

	var act_b1 := Utilities.SingleTickAct.new()
	act_b1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b1.prologue = func(_a): return [[act_a1, act_a2]]
	act_b1.init("ActB1", theater)

	var act_b2 := Utilities.SingleTickAct.new()
	act_b2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b2.prologue = func(_a): return [[act_a1, act_a2]]
	act_b2.init("ActB2", theater)

	var main_act := Act.new()
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.prologue = func(_a): return [[act_b1, act_b2]]
	main_act.init("MainAct", theater)

	main_act.perform()

	await wait_process_frames(1)
	await wait_process_frames(1)
	await wait_process_frames(1)

	print("execution order=>" + ", ".join(execution_order))

	assert_true(act_a1.get_perform_count() == 1, "Timed: ActA1 did not perform exactly once, Perform Count=" + str(act_a1.get_perform_count()))
	assert_true(act_a2.get_perform_count() == 1, "Timed: ActA2 did not perform exactly once, Perform Count=" + str(act_a2.get_perform_count()))
	assert_true(act_b1.get_perform_count() == 1, "Timed: ActB1 did not perform exactly once, Perform Count=" + str(act_b1.get_perform_count()))
	assert_true(act_b2.get_perform_count() == 1, "Timed: ActB2 did not perform exactly once, Perform Count=" + str(act_b2.get_perform_count()))
	assert_true(main_act.get_perform_count() == 1, "Timed: MainAct did not perform exactly once, Perform Count=" + str(main_act.get_perform_count()))
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA1"), "Timed: ActB1 performed before ActA1")
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA2"), "Timed: ActB1 performed before ActA2")
	assert_true(execution_order.find("ActB2") > execution_order.find("ActA1"), "Timed: ActB2 performed before ActA1")
	assert_true(execution_order.find("ActB2") > execution_order.find("ActA2"), "Timed: ActB2 performed before ActA2")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActB1"), "Timed: MainAct performed before ActB1")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActB2"), "Timed: MainAct performed before ActB2")

	# Check chain sets cleared after perform
	Utilities.assert_chain_cleared(act_a1, "Timed: ")
	Utilities.assert_chain_cleared(act_a2, "Timed: ")
	Utilities.assert_chain_cleared(act_b1, "Timed: ")
	Utilities.assert_chain_cleared(act_b2, "Timed: ")
	Utilities.assert_chain_cleared(main_act, "Timed: ")

	theater.queue_free()

func test_prologue_seq_instant2x2():

	var ideal_order: Array[String] = ["ActA1", "ActA2", "ActB1", "ActB2", "MainAct"]
	var execution_order: Array[String] = []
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

	var main_act := Act.new()
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.prologue = func(_a): return [[act_a1, act_a2], [act_b1, act_b2]]
	main_act.init("MainAct")

	main_act.perform()

	var is_in_correct_order := execution_order == ideal_order
	assert_true(is_in_correct_order, "Incorrect execution order\nExpected Order=[" + ", ".join(ideal_order) + "]\nOutput Order=[" + ", ".join(execution_order) + "]")

	assert_true(act_a1.get_perform_count() == 1, "Instant: ActA1 did not perform exactly once in Seq() variation, Perform Count=" + str(act_a1.get_perform_count()))
	assert_true(act_a2.get_perform_count() == 1, "Instant: ActA2 did not perform exactly once in Seq() variation, Perform Count=" + str(act_a2.get_perform_count()))
	assert_true(act_b1.get_perform_count() == 1, "Instant: ActB1 did not perform exactly once in Seq() variation, Perform Count=" + str(act_b1.get_perform_count()))
	assert_true(act_b2.get_perform_count() == 1, "Instant: ActB2 did not perform exactly once in Seq() variation, Perform Count=" + str(act_b2.get_perform_count()))
	assert_true(main_act.get_perform_count() == 1, "Instant: MainAct did not perform exactly once in Seq() variation, Perform Count=" + str(main_act.get_perform_count()))


	# Check chain sets cleared after perform
	Utilities.assert_chain_cleared(act_a1, "Instant: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_a2, "Instant: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_b1, "Instant: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_b2, "Instant: ", " in Seq() variation")
	Utilities.assert_chain_cleared(main_act, "Instant: ", " in Seq() variation")

func test_prologue_seq_timed2x2():

	var theater := Theater.new()
	add_child_autofree(theater)
	var execution_order: Array[String] = []
	var act_a1 := Utilities.SingleTickAct.new()
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("ActA1", theater)

	var act_a2 := Utilities.SingleTickAct.new()
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("ActA2", theater)

	var act_b1 := Utilities.SingleTickAct.new()
	act_b1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b1.init("ActB1", theater)

	var act_b2 := Utilities.SingleTickAct.new()
	act_b2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b2.init("ActB2", theater)

	var main_act := Act.new()
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.prologue = func(_a): return [[act_a1, act_a2], [act_b1, act_b2]]
	main_act.init("MainAct", theater)

	main_act.perform()

	await wait_process_frames(1)
	await wait_process_frames(1)
	await wait_process_frames(1)

	assert_true(act_a1.get_perform_count() == 1, "Timed: ActA1 did not perform exactly once in Seq() variation, Perform Count=" + str(act_a1.get_perform_count()))
	assert_true(act_a2.get_perform_count() == 1, "Timed: ActA2 did not perform exactly once in Seq() variation, Perform Count=" + str(act_a2.get_perform_count()))
	assert_true(act_b1.get_perform_count() == 1, "Timed: ActB1 did not perform exactly once in Seq() variation, Perform Count=" + str(act_b1.get_perform_count()))
	assert_true(act_b2.get_perform_count() == 1, "Timed: ActB2 did not perform exactly once in Seq() variation, Perform Count=" + str(act_b2.get_perform_count()))
	assert_true(main_act.get_perform_count() == 1, "Timed: MainAct did not perform exactly once in Seq() variation, Perform Count=" + str(main_act.get_perform_count()))
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA1"), "Timed: ActB1 performed before ActA1 in Seq() variation")
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA2"), "Timed: ActB1 performed before ActA2 in Seq() variation")
	assert_true(execution_order.find("ActB2") > execution_order.find("ActA1"), "Timed: ActB2 performed before ActA1 in Seq() variation")
	assert_true(execution_order.find("ActB2") > execution_order.find("ActA2"), "Timed: ActB2 performed before ActA2 in Seq() variation")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActB1"), "Timed: MainAct performed before ActB1 in Seq() variation")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActB2"), "Timed: MainAct performed before ActB2 in Seq() variation")

	# Check chain sets cleared after perform
	Utilities.assert_chain_cleared(act_a1, "Timed: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_a2, "Timed: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_b1, "Timed: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_b2, "Timed: ", " in Seq() variation")
	Utilities.assert_chain_cleared(main_act, "Timed: ", " in Seq() variation")

	theater.queue_free()

func test_prologue_instant2x2x2():

	var execution_order: Array[String] = []
	var act_a1 := Act.new()
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("ActA1")

	var act_a2 := Act.new()
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("ActA2")

	var act_b1 := Act.new()
	act_b1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b1.prologue = func(_a): return [[act_a1, act_a2]]
	act_b1.init("ActB1")

	var act_b2 := Act.new()
	act_b2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b2.prologue = func(_a): return [[act_a1, act_a2]]
	act_b2.init("ActB2")

	var act_c1 := Act.new()
	act_c1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c1.prologue = func(_a): return [[act_b1, act_b2]]
	act_c1.init("ActC1")

	var act_c2 := Act.new()
	act_c2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c2.prologue = func(_a): return [[act_b1, act_b2]]
	act_c2.init("ActC2")

	var main_act := Act.new()
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.prologue = func(_a): return [[act_c1, act_c2]]
	main_act.init("MainAct")

	main_act.perform()

	assert_true(act_a1.get_perform_count() == 4, "Instant: ActA1 did not perform exactly 4 times, Perform Count=" + str(act_a1.get_perform_count()))
	assert_true(act_a2.get_perform_count() == 4, "Instant: ActA2 did not perform exactly 4 times, Perform Count=" + str(act_a2.get_perform_count()))
	assert_true(act_b1.get_perform_count() == 2, "Instant: ActB1 did not perform exactly 2 times, Perform Count=" + str(act_b1.get_perform_count()))
	assert_true(act_b2.get_perform_count() == 2, "Instant: ActB2 did not perform exactly 2 times, Perform Count=" + str(act_b2.get_perform_count()))
	assert_true(act_c1.get_perform_count() == 1, "Instant: ActC1 did not perform exactly once, Perform Count=" + str(act_c1.get_perform_count()))
	assert_true(act_c2.get_perform_count() == 1, "Instant: ActC2 did not perform exactly once, Perform Count=" + str(act_c2.get_perform_count()))
	assert_true(main_act.get_perform_count() == 1, "Instant: MainAct did not perform exactly once, Perform Count=" + str(main_act.get_perform_count()))
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA1"), "Instant: ActB1 performed before ActA1")
	assert_true(execution_order.find("ActC1") > execution_order.find("ActB1"), "Instant: ActC1 performed before ActB1")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActC1"), "Instant: MainAct performed before ActC1")

	# Check chain sets cleared after perform
	Utilities.assert_chain_cleared(act_a1, "Instant: ")
	Utilities.assert_chain_cleared(act_a2, "Instant: ")
	Utilities.assert_chain_cleared(act_b1, "Instant: ")
	Utilities.assert_chain_cleared(act_b2, "Instant: ")
	Utilities.assert_chain_cleared(act_c1, "Instant: ")
	Utilities.assert_chain_cleared(act_c2, "Instant: ")
	Utilities.assert_chain_cleared(main_act, "Instant: ")

func test_prologue_timed2x2x2():

	var theater := Theater.new()
	add_child_autofree(theater)
	var execution_order: Array[String] = []
	var act_a1 := Utilities.SingleTickAct.new()
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("ActA1", theater)

	var act_a2 := Utilities.SingleTickAct.new()
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("ActA2", theater)

	var act_b1 := Utilities.SingleTickAct.new()
	act_b1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b1.prologue = func(_a): return [[act_a1, act_a2]]
	act_b1.init("ActB1", theater)

	var act_b2 := Utilities.SingleTickAct.new()
	act_b2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b2.prologue = func(_a): return [[act_a1, act_a2]]
	act_b2.init("ActB2", theater)

	var act_c1 := Utilities.SingleTickAct.new()
	act_c1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c1.prologue = func(_a): return [[act_b1, act_b2]]
	act_c1.init("ActC1", theater)

	var act_c2 := Utilities.SingleTickAct.new()
	act_c2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c2.prologue = func(_a): return [[act_b1, act_b2]]
	act_c2.init("ActC2", theater)

	var main_act := Act.new()
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.prologue = func(_a): return [[act_c1, act_c2]]
	main_act.init("MainAct", theater)

	main_act.perform()

	await wait_process_frames(1)
	await wait_process_frames(1)
	await wait_process_frames(1)
	await wait_process_frames(1)

	assert_true(act_a1.get_perform_count() == 1, "Timed: ActA1 did not perform exactly once, Perform Count=" + str(act_a1.get_perform_count()))
	assert_true(act_a2.get_perform_count() == 1, "Timed: ActA2 did not perform exactly once, Perform Count=" + str(act_a2.get_perform_count()))
	assert_true(act_b1.get_perform_count() == 1, "Timed: ActB1 did not perform exactly once, Perform Count=" + str(act_b1.get_perform_count()))
	assert_true(act_b2.get_perform_count() == 1, "Timed: ActB2 did not perform exactly once, Perform Count=" + str(act_b2.get_perform_count()))
	assert_true(act_c1.get_perform_count() == 1, "Timed: ActC1 did not perform exactly once, Perform Count=" + str(act_c1.get_perform_count()))
	assert_true(act_c2.get_perform_count() == 1, "Timed: ActC2 did not perform exactly once, Perform Count=" + str(act_c2.get_perform_count()))
	assert_true(main_act.get_perform_count() == 1, "Timed: MainAct did not perform exactly once, Perform Count=" + str(main_act.get_perform_count()))
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA1"), "Timed: ActB1 performed before ActA1")
	assert_true(execution_order.find("ActC1") > execution_order.find("ActB1"), "Timed: ActC1 performed before ActB1")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActC1"), "Timed: MainAct performed before ActC1")

	# Check chain sets cleared after perform
	Utilities.assert_chain_cleared(act_a1, "Timed: ")
	Utilities.assert_chain_cleared(act_a2, "Timed: ")
	Utilities.assert_chain_cleared(act_b1, "Timed: ")
	Utilities.assert_chain_cleared(act_b2, "Timed: ")
	Utilities.assert_chain_cleared(act_c1, "Timed: ")
	Utilities.assert_chain_cleared(act_c2, "Timed: ")
	Utilities.assert_chain_cleared(main_act, "Timed: ")

	theater.queue_free()

func test_prologue_seq_instant2x2x2():

	var execution_order: Array[String] = []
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
	main_act.prologue = func(_a): return [[act_a1, act_a2], [act_b1, act_b2], [act_c1, act_c2]]
	main_act.init("MainAct")

	main_act.perform()

	assert_true(act_a1.get_perform_count() == 1, "Instant: ActA1 did not perform exactly once in Seq() variation, Perform Count=" + str(act_a1.get_perform_count()))
	assert_true(act_a2.get_perform_count() == 1, "Instant: ActA2 did not perform exactly once in Seq() variation, Perform Count=" + str(act_a2.get_perform_count()))
	assert_true(act_b1.get_perform_count() == 1, "Instant: ActB1 did not perform exactly once in Seq() variation, Perform Count=" + str(act_b1.get_perform_count()))
	assert_true(act_b2.get_perform_count() == 1, "Instant: ActB2 did not perform exactly once in Seq() variation, Perform Count=" + str(act_b2.get_perform_count()))
	assert_true(act_c1.get_perform_count() == 1, "Instant: ActC1 did not perform exactly once in Seq() variation, Perform Count=" + str(act_c1.get_perform_count()))
	assert_true(act_c2.get_perform_count() == 1, "Instant: ActC2 did not perform exactly once in Seq() variation, Perform Count=" + str(act_c2.get_perform_count()))
	assert_true(main_act.get_perform_count() == 1, "Instant: MainAct did not perform exactly once in Seq() variation, Perform Count=" + str(main_act.get_perform_count()))
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA1"), "Instant: ActB1 performed before ActA1 in Seq() variation")
	assert_true(execution_order.find("ActC1") > execution_order.find("ActB1"), "Instant: ActC1 performed before ActB1 in Seq() variation")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActC1"), "Instant: MainAct performed before ActC1 in Seq() variation")

	# Check chain sets cleared after perform
	Utilities.assert_chain_cleared(act_a1, "Instant: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_a2, "Instant: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_b1, "Instant: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_b2, "Instant: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_c1, "Instant: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_c2, "Instant: ", " in Seq() variation")
	Utilities.assert_chain_cleared(main_act, "Instant: ", " in Seq() variation")

func test_prologue_seq_timed2x2x2():

	var theater := Theater.new()
	add_child_autofree(theater)
	var execution_order: Array[String] = []
	var act_a1 := Utilities.SingleTickAct.new()
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("ActA1", theater)

	var act_a2 := Utilities.SingleTickAct.new()
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("ActA2", theater)

	var act_b1 := Utilities.SingleTickAct.new()
	act_b1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b1.init("ActB1", theater)

	var act_b2 := Utilities.SingleTickAct.new()
	act_b2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b2.init("ActB2", theater)

	var act_c1 := Utilities.SingleTickAct.new()
	act_c1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c1.init("ActC1", theater)

	var act_c2 := Utilities.SingleTickAct.new()
	act_c2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c2.init("ActC2", theater)

	var main_act := Act.new()
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.prologue = func(_a): return [[act_a1, act_a2], [act_b1, act_b2], [act_c1, act_c2]]
	main_act.init("MainAct", theater)

	main_act.perform()

	await wait_process_frames(1)
	await wait_process_frames(1)
	await wait_process_frames(1)
	await wait_process_frames(1)

	assert_true(act_a1.get_perform_count() == 1, "Timed: ActA1 did not perform exactly once in Seq() variation, Perform Count=" + str(act_a1.get_perform_count()))
	assert_true(act_a2.get_perform_count() == 1, "Timed: ActA2 did not perform exactly once in Seq() variation, Perform Count=" + str(act_a2.get_perform_count()))
	assert_true(act_b1.get_perform_count() == 1, "Timed: ActB1 did not perform exactly once in Seq() variation, Perform Count=" + str(act_b1.get_perform_count()))
	assert_true(act_b2.get_perform_count() == 1, "Timed: ActB2 did not perform exactly once in Seq() variation, Perform Count=" + str(act_b2.get_perform_count()))
	assert_true(act_c1.get_perform_count() == 1, "Timed: ActC1 did not perform exactly once in Seq() variation, Perform Count=" + str(act_c1.get_perform_count()))
	assert_true(act_c2.get_perform_count() == 1, "Timed: ActC2 did not perform exactly once in Seq() variation, Perform Count=" + str(act_c2.get_perform_count()))
	assert_true(main_act.get_perform_count() == 1, "Timed: MainAct did not perform exactly once in Seq() variation, Perform Count=" + str(main_act.get_perform_count()))
	assert_true(execution_order.find("ActB1") > execution_order.find("ActA1"), "Timed: ActB1 performed before ActA1 in Seq() variation")
	assert_true(execution_order.find("ActC1") > execution_order.find("ActB1"), "Timed: ActC1 performed before ActB1 in Seq() variation")
	assert_true(execution_order.find("MainAct") > execution_order.find("ActC1"), "Timed: MainAct performed before ActC1 in Seq() variation")

	# Check chain sets cleared after perform
	Utilities.assert_chain_cleared(act_a1, "Timed: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_a2, "Timed: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_b1, "Timed: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_b2, "Timed: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_c1, "Timed: ", " in Seq() variation")
	Utilities.assert_chain_cleared(act_c2, "Timed: ", " in Seq() variation")
	Utilities.assert_chain_cleared(main_act, "Timed: ", " in Seq() variation")

	theater.queue_free()
