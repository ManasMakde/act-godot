extends GutTest


# 1. Does prologue chain {{actA}} work?
# 1. Does prologue chain {{actA}, {actB}} work?
# 1. Does prologue chain {{actA}, {actB}, {actC}} work?


func test_prologue_instant1():

	var ideal_order: Array[String] = ["ActA", "MainAct"]
	var execution_order: Array[String] = []
	var act_a := Act.new()
	act_a.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a.init("ActA")

	var main_act := Act.new()
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.prologue = func(_a): return [[act_a]]
	main_act.init("MainAct")

	main_act.perform()

	var is_in_correct_order := execution_order == ideal_order
	assert_true(act_a.get_perform_count() == 1, "ActA did not perform, Perform Count=" + str(act_a.get_perform_count()))
	assert_true(main_act.get_perform_count() == 1, "MainAct did not perform, Perform Count=" + str(main_act.get_perform_count()))
	assert_true(is_in_correct_order, "Incorrect execution order\nExpected Order=[" + ", ".join(ideal_order) + "]\nOutput Order=[" + ", ".join(execution_order) + "]")


	# Check chain sets cleared after perform
	Utilities.assert_chain_cleared(act_a)
	Utilities.assert_chain_cleared(main_act)

func test_prologue_instant1x1():

	var execution_order: Array[String] = []
	var act_a := Act.new()
	act_a.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a.init("ActA")

	var act_b := Act.new()
	act_b.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b.prologue = func(_a): return [[act_a]]
	act_b.init("ActB")

	var main_act := Act.new()
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.prologue = func(_a): return [[act_b]]
	main_act.init("MainAct")

	main_act.perform()

	assert_true(act_a.get_perform_count() == 1, "ActA did not perform, Perform Count=" + str(act_a.get_perform_count()))
	assert_true(act_b.get_perform_count() == 1, "ActB did not perform, Perform Count=" + str(act_b.get_perform_count()))
	assert_true(main_act.get_perform_count() == 1, "MainAct did not perform, Perform Count=" + str(main_act.get_perform_count()))
	assert_true(execution_order.size() == 3 && execution_order[0] == "ActA" && execution_order[1] == "ActB" && execution_order[2] == "MainAct", "Execution order invalid")

	# Check chain sets cleared after perform
	Utilities.assert_chain_cleared(act_a)
	Utilities.assert_chain_cleared(act_b)
	Utilities.assert_chain_cleared(main_act)

func test_prologue_seq_instant1x1():

	var execution_order: Array[String] = []
	var act_a := Act.new()
	act_a.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a.init("ActA")

	var act_b := Act.new()
	act_b.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b.init("ActB")

	var main_act := Act.new()
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.prologue = func(_a): return [[act_a], [act_b]]
	main_act.init("MainAct")

	main_act.perform()

	assert_true(act_a.get_perform_count() == 1, "ActA did not perform in Seq() variation, Perform Count=" + str(act_a.get_perform_count()))
	assert_true(act_b.get_perform_count() == 1, "ActB did not perform in Seq() variation, Perform Count=" + str(act_b.get_perform_count()))
	assert_true(main_act.get_perform_count() == 1, "MainAct did not perform in Seq() variation, Perform Count=" + str(main_act.get_perform_count()))
	assert_true(execution_order.size() == 3 && execution_order[0] == "ActA" && execution_order[1] == "ActB" && execution_order[2] == "MainAct", "Execution order invalid in Seq() variation")

	# Check chain sets cleared after perform
	Utilities.assert_chain_cleared(act_a, "", " in Seq() variation")
	Utilities.assert_chain_cleared(act_b, "", " in Seq() variation")
	Utilities.assert_chain_cleared(main_act, "", " in Seq() variation")

func test_prologue_instant1x1x1():

	var execution_order: Array[String] = []
	var act_a := Act.new()
	act_a.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a.init("ActA")

	var act_b := Act.new()
	act_b.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b.prologue = func(_a): return [[act_a]]
	act_b.init("ActB")

	var act_c := Act.new()
	act_c.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c.prologue = func(_a): return [[act_b]]
	act_c.init("ActC")

	var main_act := Act.new()
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.prologue = func(_a): return [[act_c]]
	main_act.init("MainAct")

	main_act.perform()

	assert_true(act_a.get_perform_count() == 1, "ActA did not perform exactly once, Perform Count=" + str(act_a.get_perform_count()))
	assert_true(act_b.get_perform_count() == 1, "ActB did not perform exactly once, Perform Count=" + str(act_b.get_perform_count()))
	assert_true(act_c.get_perform_count() == 1, "ActC did not perform exactly once, Perform Count=" + str(act_c.get_perform_count()))
	assert_true(main_act.get_perform_count() == 1, "MainAct did not perform exactly once, Perform Count=" + str(main_act.get_perform_count()))
	assert_true(execution_order.size() == 4 && execution_order[0] == "ActA" && execution_order[1] == "ActB" && execution_order[2] == "ActC" && execution_order[3] == "MainAct", "Execution order invalid")

	# Check chain sets cleared after perform
	Utilities.assert_chain_cleared(act_a)
	Utilities.assert_chain_cleared(act_b)
	Utilities.assert_chain_cleared(act_c)
	Utilities.assert_chain_cleared(main_act)

func test_prologue_seq_instant1x1x1():

	var execution_order: Array[String] = []
	var act_a := Act.new()
	act_a.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a.init("ActA")

	var act_b := Act.new()
	act_b.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b.init("ActB")

	var act_c := Act.new()
	act_c.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c.init("ActC")

	var main_act := Act.new()
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.prologue = func(_a): return [[act_a], [act_b], [act_c]]
	main_act.init("MainAct")

	main_act.perform()

	assert_true(act_a.get_perform_count() == 1, "ActA did not perform exactly once in Seq() variation, Perform Count=" + str(act_a.get_perform_count()))
	assert_true(act_b.get_perform_count() == 1, "ActB did not perform exactly once in Seq() variation, Perform Count=" + str(act_b.get_perform_count()))
	assert_true(act_c.get_perform_count() == 1, "ActC did not perform exactly once in Seq() variation, Perform Count=" + str(act_c.get_perform_count()))
	assert_true(main_act.get_perform_count() == 1, "MainAct did not perform exactly once in Seq() variation, Perform Count=" + str(main_act.get_perform_count()))
	assert_true(execution_order.size() == 4 && execution_order[0] == "ActA" && execution_order[1] == "ActB" && execution_order[2] == "ActC" && execution_order[3] == "MainAct", "Execution order invalid in Seq() variation")

	# Check chain sets cleared after perform
	Utilities.assert_chain_cleared(act_a, "", " in Seq() variation")
	Utilities.assert_chain_cleared(act_b, "", " in Seq() variation")
	Utilities.assert_chain_cleared(act_c, "", " in Seq() variation")
	Utilities.assert_chain_cleared(main_act, "", " in Seq() variation")
