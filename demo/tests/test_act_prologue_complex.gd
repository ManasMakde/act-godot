extends GutTest


# 1. Does this prologue chain work:   Main.p=[[A1, A2]]   A1.p=[[C1, C2], [B1, B2]]   A2.p=[[C3, C4], [B3, B4]]
# 2. Does above prologue chain work timed?

# 3. Does this prologue chain work:   Main.p=[[A1, A2]]   A1.p=[[D1, D2], [C1, C2], [B1]]   A2.p=[[D1, D2], [C1, C2], [B1]]
# 4. Does above prologue chain work timed?

# 5. Does this prologue chain work:   Main.p=[[A1, A2]]   A1.p=[[D1, D2], [C1, C2], [B1, B2]]   A2.p=[[D1, D2], [C1, C2], [B1, B2]]
# 6. Does above prologue chain work timed?

# 7. Does this prologue chain work:   Main.p=[[A1, A2]]   A1.p=[[B1, B2]]   A2.p=[[B3, B4]]   B1.p=[[Y1, Y2], [X1, X2]]   B2.p=[[Y3, Y4], [X3, X4]]   B3.p=[[Y5, Y6], [X5, X6]]   B4.p=[[Y7, Y8], [X7, X8]]
# 8. Does above prologue chain work timed?

# 9. Does this prologue chain work:   Main.p=[[A1, A2]]   A1.p=[[D1, D2], [C1, C2], [B1, B2]]   A2.p=[[D3, D4], [C3, C4], [B3, B4]]
# 10. Does above prologue chain work timed?

# 11. Does this prologue chain work:   Main.p=[[A1, A2]]   A1.p=[[C1, C2], [B1, B2]]   A2.p=[[C3, C4], [B1, B2]]
# 12. Does above prologue chain work timed?

# 13. Does this prologue chain work:   Main.p=[[A1, A2]]   A1.p=[[D1, D2], [C1, C2], [B1, B2]]   A2.p=[[D3, D4], [C1, C2], [B1, B2]]
# 14. Does above prologue chain work timed?

# 15. Does this prologue chain work:   Main.p=[[A1, A2]]   A1.p=[[D1, D2], [C1, C2], [B1, B2]]   A2.p=[[D1, D2], [C3, C4], [B1, B2]]
# 16. Does above prologue chain work timed?


func test_prologue_complex1_instant():  # 1

	var execution_order: Array[String] = []
	var ideal_order: Array[String] = ["C1", "C2", "B1", "B2", "A1", "C3", "C4", "B3", "B4", "A2", "Main"]


	var act_c1 := Act.new()
	act_c1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c1.init("C1")

	var act_c2 := Act.new()
	act_c2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c2.init("C2")

	var act_c3 := Act.new()
	act_c3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c3.init("C3")

	var act_c4 := Act.new()
	act_c4.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c4.init("C4")



	var act_b1 := Act.new()
	act_b1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b1.init("B1")

	var act_b2 := Act.new()
	act_b2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b2.init("B2")

	var act_b3 := Act.new()
	act_b3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b3.init("B3")

	var act_b4 := Act.new()
	act_b4.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b4.init("B4")



	var act_a1 := Act.new()
	act_a1.prologue = func(_a): return [[act_c1, act_c2], [act_b1, act_b2]]
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("A1")

	var act_a2 := Act.new()
	act_a2.prologue = func(_a): return [[act_c3, act_c4], [act_b3, act_b4]]
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("A2")



	var main_act := Act.new()
	main_act.prologue = func(_a): return [[act_a1, act_a2]]
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.init("Main")


	# Perform & check twice
	for i in range(2):
		execution_order.clear()
		main_act.perform()

		var is_in_correct_order := execution_order == ideal_order
		assert_true(is_in_correct_order, "Incorrect execution order in attempt " + str(i + 1) + "\nExpected Order=[" + ", ".join(ideal_order) + "]\nOutput Order=[" + ", ".join(execution_order) + "]")

		Utilities.assert_chain_cleared(act_a1, "Instant: ")
		Utilities.assert_chain_cleared(act_a2, "Instant: ")

		Utilities.assert_chain_cleared(act_b1, "Instant: ")
		Utilities.assert_chain_cleared(act_b2, "Instant: ")
		Utilities.assert_chain_cleared(act_b3, "Instant: ")
		Utilities.assert_chain_cleared(act_b4, "Instant: ")

		Utilities.assert_chain_cleared(act_c1, "Instant: ")
		Utilities.assert_chain_cleared(act_c2, "Instant: ")
		Utilities.assert_chain_cleared(act_c3, "Instant: ")
		Utilities.assert_chain_cleared(act_c4, "Instant: ")

		Utilities.assert_chain_cleared(main_act, "Instant: ")
func test_prologue_complex1_timed():  # 2

	var theater := Theater.new()
	add_child_autofree(theater)
	var execution_order: Array[String] = []
	var max_frames := 100


	var act_c1 := Utilities.TickWaitAct.new()
	act_c1.ticks_to_wait = 3
	act_c1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c1.init("C1", theater)

	var act_c2 := Utilities.TickWaitAct.new()
	act_c2.ticks_to_wait = 1
	act_c2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c2.init("C2", theater)

	var act_c3 := Utilities.TickWaitAct.new()
	act_c3.ticks_to_wait = 5
	act_c3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c3.init("C3", theater)

	var act_c4 := Utilities.TickWaitAct.new()
	act_c4.ticks_to_wait = 2
	act_c4.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c4.init("C4", theater)



	var act_b1 := Utilities.TickWaitAct.new()
	act_b1.ticks_to_wait = 4
	act_b1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b1.init("B1", theater)

	var act_b2 := Utilities.TickWaitAct.new()
	act_b2.ticks_to_wait = 2
	act_b2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b2.init("B2", theater)

	var act_b3 := Utilities.TickWaitAct.new()
	act_b3.ticks_to_wait = 1
	act_b3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b3.init("B3", theater)

	var act_b4 := Utilities.TickWaitAct.new()
	act_b4.ticks_to_wait = 3
	act_b4.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b4.init("B4", theater)



	var act_a1 := Utilities.TickWaitAct.new()
	act_a1.ticks_to_wait = 2
	act_a1.prologue = func(_a): return [[act_c1, act_c2], [act_b1, act_b2]]
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("A1", theater)

	var act_a2 := Utilities.TickWaitAct.new()
	act_a2.ticks_to_wait = 4
	act_a2.prologue = func(_a): return [[act_c3, act_c4], [act_b3, act_b4]]
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("A2", theater)



	var main_act := Act.new()
	main_act.prologue = func(_a): return [[act_a1, act_a2]]
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.init("Main", theater)


	# Groups to compare
	var group_c12: Array[String] = ["C1", "C2"]
	var group_c34: Array[String] = ["C3", "C4"]
	var group_b12: Array[String] = ["B1", "B2"]
	var group_b34: Array[String] = ["B3", "B4"]
	var group_a1: Array[String] = ["A1"]
	var group_a2: Array[String] = ["A2"]
	var group_a: Array[String] = ["A1", "A2"]
	var group_main: Array[String] = ["Main"]


	# Perform & check twice
	for i in range(2):
		execution_order.clear()
		main_act.perform()

		# Wait until main act ends
		var frame := 0
		while(main_act.is_performing() && frame < max_frames):
			await wait_process_frames(1)
			frame += 1

		var prefix := "Timed attempt " + str(i + 1) + ": "
		assert_false(main_act.is_performing(), prefix + "Main act still performing after " + str(max_frames) + " frames!")

		Utilities.assert_group_before(self, execution_order, group_c12, group_b12, prefix)
		Utilities.assert_group_before(self, execution_order, group_b12, group_a1, prefix)
		Utilities.assert_group_before(self, execution_order, group_c34, group_b34, prefix)
		Utilities.assert_group_before(self, execution_order, group_b34, group_a2, prefix)
		Utilities.assert_group_before(self, execution_order, group_a, group_main, prefix)

		Utilities.assert_chain_cleared(act_a1, prefix)
		Utilities.assert_chain_cleared(act_a2, prefix)

		Utilities.assert_chain_cleared(act_b1, prefix)
		Utilities.assert_chain_cleared(act_b2, prefix)
		Utilities.assert_chain_cleared(act_b3, prefix)
		Utilities.assert_chain_cleared(act_b4, prefix)

		Utilities.assert_chain_cleared(act_c1, prefix)
		Utilities.assert_chain_cleared(act_c2, prefix)
		Utilities.assert_chain_cleared(act_c3, prefix)
		Utilities.assert_chain_cleared(act_c4, prefix)

		Utilities.assert_chain_cleared(main_act, prefix)

	theater.queue_free()


func test_prologue_complex2_instant():  # 3

	var execution_order: Array[String] = []
	var ideal_order: Array[String] = ["D1", "D2", "C1", "C2", "B1", "A1", "D1", "D2", "C1", "C2", "B1", "A2", "Main"]


	var act_d1 := Act.new()
	act_d1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_d1.init("D1")

	var act_d2 := Act.new()
	act_d2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_d2.init("D2")



	var act_c1 := Act.new()
	act_c1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c1.init("C1")

	var act_c2 := Act.new()
	act_c2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c2.init("C2")



	var act_b1 := Act.new()
	act_b1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b1.init("B1")



	var act_a1 := Act.new()
	act_a1.prologue = func(_a): return [[act_d1, act_d2], [act_c1, act_c2], [act_b1]]
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("A1")

	var act_a2 := Act.new()
	act_a2.prologue = func(_a): return [[act_d1, act_d2], [act_c1, act_c2], [act_b1]]
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("A2")



	var main_act := Act.new()
	main_act.prologue = func(_a): return [[act_a1, act_a2]]
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.init("Main")


	# Perform & check twice
	for i in range(2):
		execution_order.clear()
		main_act.perform()

		var prefix := "Instant attempt " + str(i + 1) + ": "
		var is_in_correct_order := execution_order == ideal_order
		assert_true(is_in_correct_order, prefix + "Incorrect execution order, Expected Order=[" + ", ".join(ideal_order) + "]\nOutput Order=[" + ", ".join(execution_order) + "]")

		Utilities.assert_chain_cleared(act_d1, prefix)
		Utilities.assert_chain_cleared(act_d2, prefix)

		Utilities.assert_chain_cleared(act_c1, prefix)
		Utilities.assert_chain_cleared(act_c2, prefix)

		Utilities.assert_chain_cleared(act_b1, prefix)

		Utilities.assert_chain_cleared(act_a1, prefix)
		Utilities.assert_chain_cleared(act_a2, prefix)

		Utilities.assert_chain_cleared(main_act, prefix)
func test_prologue_complex2_timed():  # 4

	var theater := Theater.new()
	add_child_autofree(theater)
	var execution_order: Array[String] = []
	var max_frames := 100


	var act_d1 := Utilities.TickWaitAct.new()
	act_d1.ticks_to_wait = 2
	act_d1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_d1.init("D1", theater)

	var act_d2 := Utilities.TickWaitAct.new()
	act_d2.ticks_to_wait = 4
	act_d2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_d2.init("D2", theater)



	var act_c1 := Utilities.TickWaitAct.new()
	act_c1.ticks_to_wait = 3
	act_c1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c1.init("C1", theater)

	var act_c2 := Utilities.TickWaitAct.new()
	act_c2.ticks_to_wait = 1
	act_c2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c2.init("C2", theater)



	var act_b1 := Utilities.TickWaitAct.new()
	act_b1.ticks_to_wait = 2
	act_b1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b1.init("B1", theater)



	var act_a1 := Utilities.TickWaitAct.new()
	act_a1.ticks_to_wait = 5
	act_a1.prologue = func(_a): return [[act_d1, act_d2], [act_c1, act_c2], [act_b1]]
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("A1", theater)

	var act_a2 := Utilities.TickWaitAct.new()
	act_a2.ticks_to_wait = 1
	act_a2.prologue = func(_a): return [[act_d1, act_d2], [act_c1, act_c2], [act_b1]]
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("A2", theater)



	var main_act := Act.new()
	main_act.prologue = func(_a): return [[act_a1, act_a2]]
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.init("Main", theater)


	# Groups to compare
	var group_d: Array[String] = ["D1", "D2"]
	var group_c: Array[String] = ["C1", "C2"]
	var group_b: Array[String] = ["B1"]
	var group_a: Array[String] = ["A1", "A2"]
	var group_main: Array[String] = ["Main"]


	# Perform & check twice
	for i in range(2):
		execution_order.clear()
		main_act.perform()

		# Wait until main act ends
		var frame := 0
		while(main_act.is_performing() && frame < max_frames):
			await wait_process_frames(1)
			frame += 1

		var prefix := "Timed attempt " + str(i + 1) + ": "
		assert_false(main_act.is_performing(), prefix + "Main act still performing after " + str(max_frames) + " frames!")

		Utilities.assert_group_before(self, execution_order, group_d, group_c, prefix)
		Utilities.assert_group_before(self, execution_order, group_c, group_b, prefix)
		Utilities.assert_group_before(self, execution_order, group_b, group_a, prefix)
		Utilities.assert_group_before(self, execution_order, group_a, group_main, prefix)

		Utilities.assert_chain_cleared(act_d1, prefix)
		Utilities.assert_chain_cleared(act_d2, prefix)

		Utilities.assert_chain_cleared(act_c1, prefix)
		Utilities.assert_chain_cleared(act_c2, prefix)

		Utilities.assert_chain_cleared(act_b1, prefix)

		Utilities.assert_chain_cleared(act_a1, prefix)
		Utilities.assert_chain_cleared(act_a2, prefix)

		Utilities.assert_chain_cleared(main_act, prefix)

	theater.queue_free()


func test_prologue_complex3_instant():  # 5

	var execution_order: Array[String] = []
	var ideal_order: Array[String] = ["D1", "D2", "C1", "C2", "B1", "B2", "A1", "D1", "D2", "C1", "C2", "B1", "B2", "A2", "Main"]


	var act_d1 := Act.new()
	act_d1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_d1.init("D1")

	var act_d2 := Act.new()
	act_d2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_d2.init("D2")



	var act_c1 := Act.new()
	act_c1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c1.init("C1")

	var act_c2 := Act.new()
	act_c2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c2.init("C2")



	var act_b1 := Act.new()
	act_b1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b1.init("B1")

	var act_b2 := Act.new()
	act_b2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b2.init("B2")



	var act_a1 := Act.new()
	act_a1.prologue = func(_a): return [[act_d1, act_d2], [act_c1, act_c2], [act_b1, act_b2]]
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("A1")

	var act_a2 := Act.new()
	act_a2.prologue = func(_a): return [[act_d1, act_d2], [act_c1, act_c2], [act_b1, act_b2]]
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("A2")



	var main_act := Act.new()
	main_act.prologue = func(_a): return [[act_a1, act_a2]]
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.init("Main")


	# Perform & check twice
	for i in range(2):
		execution_order.clear()
		main_act.perform()

		var prefix := "Instant attempt " + str(i + 1) + ": "
		var is_in_correct_order := execution_order == ideal_order
		assert_true(is_in_correct_order, prefix + "Incorrect execution order, Expected Order=[" + ", ".join(ideal_order) + "]\nOutput Order=[" + ", ".join(execution_order) + "]")

		Utilities.assert_chain_cleared(act_d1, prefix)
		Utilities.assert_chain_cleared(act_d2, prefix)

		Utilities.assert_chain_cleared(act_c1, prefix)
		Utilities.assert_chain_cleared(act_c2, prefix)

		Utilities.assert_chain_cleared(act_b1, prefix)
		Utilities.assert_chain_cleared(act_b2, prefix)

		Utilities.assert_chain_cleared(act_a1, prefix)
		Utilities.assert_chain_cleared(act_a2, prefix)

		Utilities.assert_chain_cleared(main_act, prefix)
func test_prologue_complex3_timed():  # 6

	var theater := Theater.new()
	add_child_autofree(theater)
	var execution_order: Array[String] = []
	var max_frames := 100


	var act_d1 := Utilities.TickWaitAct.new()
	act_d1.ticks_to_wait = 2
	act_d1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_d1.init("D1", theater)

	var act_d2 := Utilities.TickWaitAct.new()
	act_d2.ticks_to_wait = 4
	act_d2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_d2.init("D2", theater)



	var act_c1 := Utilities.TickWaitAct.new()
	act_c1.ticks_to_wait = 3
	act_c1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c1.init("C1", theater)

	var act_c2 := Utilities.TickWaitAct.new()
	act_c2.ticks_to_wait = 1
	act_c2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c2.init("C2", theater)



	var act_b1 := Utilities.TickWaitAct.new()
	act_b1.ticks_to_wait = 2
	act_b1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b1.init("B1", theater)

	var act_b2 := Utilities.TickWaitAct.new()
	act_b2.ticks_to_wait = 5
	act_b2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b2.init("B2", theater)



	var act_a1 := Utilities.TickWaitAct.new()
	act_a1.ticks_to_wait = 5
	act_a1.prologue = func(_a): return [[act_d1, act_d2], [act_c1, act_c2], [act_b1, act_b2]]
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("A1", theater)

	var act_a2 := Utilities.TickWaitAct.new()
	act_a2.ticks_to_wait = 1
	act_a2.prologue = func(_a): return [[act_d1, act_d2], [act_c1, act_c2], [act_b1, act_b2]]
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("A2", theater)



	var main_act := Act.new()
	main_act.prologue = func(_a): return [[act_a1, act_a2]]
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.init("Main", theater)


	# Groups to compare
	var group_d: Array[String] = ["D1", "D2"]
	var group_c: Array[String] = ["C1", "C2"]
	var group_b: Array[String] = ["B1", "B2"]
	var group_a: Array[String] = ["A1", "A2"]
	var group_main: Array[String] = ["Main"]


	# Perform & check twice
	for i in range(2):
		execution_order.clear()
		main_act.perform()

		# Wait until main act ends
		var frame := 0
		while(main_act.is_performing() && frame < max_frames):
			await wait_process_frames(1)
			frame += 1

		var prefix := "Timed attempt " + str(i + 1) + ": "
		assert_false(main_act.is_performing(), prefix + "Main act still performing after " + str(max_frames) + " frames!")

		Utilities.assert_group_before(self, execution_order, group_d, group_c, prefix)
		Utilities.assert_group_before(self, execution_order, group_c, group_b, prefix)
		Utilities.assert_group_before(self, execution_order, group_b, group_a, prefix)
		Utilities.assert_group_before(self, execution_order, group_a, group_main, prefix)

		Utilities.assert_chain_cleared(act_d1, prefix)
		Utilities.assert_chain_cleared(act_d2, prefix)

		Utilities.assert_chain_cleared(act_c1, prefix)
		Utilities.assert_chain_cleared(act_c2, prefix)

		Utilities.assert_chain_cleared(act_b1, prefix)
		Utilities.assert_chain_cleared(act_b2, prefix)

		Utilities.assert_chain_cleared(act_a1, prefix)
		Utilities.assert_chain_cleared(act_a2, prefix)

		Utilities.assert_chain_cleared(main_act, prefix)

	theater.queue_free()


func test_prologue_complex4_instant():  # 7

	var execution_order: Array[String] = []
	var ideal_order: Array[String] = [
		"Y1", "Y2", "X1", "X2", "B1",
		"Y3", "Y4", "X3", "X4", "B2",
		"A1",
		"Y5", "Y6", "X5", "X6", "B3",
		"Y7", "Y8", "X7", "X8", "B4",
		"A2",
		"Main"
	]


	# Local helper to create acts
	var make_act := func(act_name: String) -> Act:
		var act := Act.new()
		act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
		act.init(act_name)
		return act


	var act_x1: Act = make_act.call("X1")
	var act_x2: Act = make_act.call("X2")
	var act_x3: Act = make_act.call("X3")
	var act_x4: Act = make_act.call("X4")
	var act_x5: Act = make_act.call("X5")
	var act_x6: Act = make_act.call("X6")
	var act_x7: Act = make_act.call("X7")
	var act_x8: Act = make_act.call("X8")

	var act_y1: Act = make_act.call("Y1")
	var act_y2: Act = make_act.call("Y2")
	var act_y3: Act = make_act.call("Y3")
	var act_y4: Act = make_act.call("Y4")
	var act_y5: Act = make_act.call("Y5")
	var act_y6: Act = make_act.call("Y6")
	var act_y7: Act = make_act.call("Y7")
	var act_y8: Act = make_act.call("Y8")



	var act_b1: Act = make_act.call("B1")
	act_b1.prologue = func(_a): return [[act_y1, act_y2], [act_x1, act_x2]]

	var act_b2: Act = make_act.call("B2")
	act_b2.prologue = func(_a): return [[act_y3, act_y4], [act_x3, act_x4]]

	var act_b3: Act = make_act.call("B3")
	act_b3.prologue = func(_a): return [[act_y5, act_y6], [act_x5, act_x6]]

	var act_b4: Act = make_act.call("B4")
	act_b4.prologue = func(_a): return [[act_y7, act_y8], [act_x7, act_x8]]



	var act_a1: Act = make_act.call("A1")
	act_a1.prologue = func(_a): return [[act_b1, act_b2]]

	var act_a2: Act = make_act.call("A2")
	act_a2.prologue = func(_a): return [[act_b3, act_b4]]



	var main_act: Act = make_act.call("Main")
	main_act.prologue = func(_a): return [[act_a1, act_a2]]


	# All acts to check
	var all_acts: Array[Act] = [
		act_x1, act_x2, act_x3, act_x4, act_x5, act_x6, act_x7, act_x8,
		act_y1, act_y2, act_y3, act_y4, act_y5, act_y6, act_y7, act_y8,
		act_b1, act_b2, act_b3, act_b4,
		act_a1, act_a2,
		main_act
	]


	# Perform & check twice
	for i in range(2):
		execution_order.clear()
		main_act.perform()

		var prefix := "Instant attempt " + str(i + 1) + ": "
		var is_in_correct_order := execution_order == ideal_order
		assert_true(is_in_correct_order, prefix + "Incorrect execution order, Expected Order=[" + ", ".join(ideal_order) + "]\nOutput Order=[" + ", ".join(execution_order) + "]")

		for act in all_acts:
			Utilities.assert_chain_cleared(act, prefix)
func test_prologue_complex4_timed():  # 8

	var theater := Theater.new()
	add_child_autofree(theater)
	var execution_order: Array[String] = []
	var max_frames := 200


	# Local helper to create acts
	var make_act := func(act_name: String, ticks: int) -> Utilities.TickWaitAct:
		var act := Utilities.TickWaitAct.new()
		act.ticks_to_wait = ticks
		act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
		act.init(act_name, theater)
		return act


	var act_x1: Utilities.TickWaitAct = make_act.call("X1", 2)
	var act_x2: Utilities.TickWaitAct = make_act.call("X2", 4)
	var act_x3: Utilities.TickWaitAct = make_act.call("X3", 1)
	var act_x4: Utilities.TickWaitAct = make_act.call("X4", 3)
	var act_x5: Utilities.TickWaitAct = make_act.call("X5", 5)
	var act_x6: Utilities.TickWaitAct = make_act.call("X6", 2)
	var act_x7: Utilities.TickWaitAct = make_act.call("X7", 3)
	var act_x8: Utilities.TickWaitAct = make_act.call("X8", 1)

	var act_y1: Utilities.TickWaitAct = make_act.call("Y1", 3)
	var act_y2: Utilities.TickWaitAct = make_act.call("Y2", 1)
	var act_y3: Utilities.TickWaitAct = make_act.call("Y3", 4)
	var act_y4: Utilities.TickWaitAct = make_act.call("Y4", 2)
	var act_y5: Utilities.TickWaitAct = make_act.call("Y5", 1)
	var act_y6: Utilities.TickWaitAct = make_act.call("Y6", 5)
	var act_y7: Utilities.TickWaitAct = make_act.call("Y7", 2)
	var act_y8: Utilities.TickWaitAct = make_act.call("Y8", 3)



	var act_b1: Utilities.TickWaitAct = make_act.call("B1", 2)
	act_b1.prologue = func(_a): return [[act_y1, act_y2], [act_x1, act_x2]]

	var act_b2: Utilities.TickWaitAct = make_act.call("B2", 4)
	act_b2.prologue = func(_a): return [[act_y3, act_y4], [act_x3, act_x4]]

	var act_b3: Utilities.TickWaitAct = make_act.call("B3", 1)
	act_b3.prologue = func(_a): return [[act_y5, act_y6], [act_x5, act_x6]]

	var act_b4: Utilities.TickWaitAct = make_act.call("B4", 3)
	act_b4.prologue = func(_a): return [[act_y7, act_y8], [act_x7, act_x8]]



	var act_a1: Utilities.TickWaitAct = make_act.call("A1", 2)
	act_a1.prologue = func(_a): return [[act_b1, act_b2]]

	var act_a2: Utilities.TickWaitAct = make_act.call("A2", 4)
	act_a2.prologue = func(_a): return [[act_b3, act_b4]]



	var main_act := Act.new()
	main_act.prologue = func(_a): return [[act_a1, act_a2]]
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.init("Main", theater)


	# Groups to compare
	var group_y12: Array[String] = ["Y1", "Y2"]
	var group_x12: Array[String] = ["X1", "X2"]
	var group_y34: Array[String] = ["Y3", "Y4"]
	var group_x34: Array[String] = ["X3", "X4"]
	var group_y56: Array[String] = ["Y5", "Y6"]
	var group_x56: Array[String] = ["X5", "X6"]
	var group_y78: Array[String] = ["Y7", "Y8"]
	var group_x78: Array[String] = ["X7", "X8"]
	var group_b1: Array[String] = ["B1"]
	var group_b2: Array[String] = ["B2"]
	var group_b3: Array[String] = ["B3"]
	var group_b4: Array[String] = ["B4"]
	var group_b12: Array[String] = ["B1", "B2"]
	var group_b34: Array[String] = ["B3", "B4"]
	var group_a1: Array[String] = ["A1"]
	var group_a2: Array[String] = ["A2"]
	var group_a: Array[String] = ["A1", "A2"]
	var group_main: Array[String] = ["Main"]


	# All acts to check
	var all_acts: Array[Act] = [
		act_x1, act_x2, act_x3, act_x4, act_x5, act_x6, act_x7, act_x8,
		act_y1, act_y2, act_y3, act_y4, act_y5, act_y6, act_y7, act_y8,
		act_b1, act_b2, act_b3, act_b4,
		act_a1, act_a2,
		main_act
	]


	# Perform & check twice
	for i in range(2):
		execution_order.clear()
		main_act.perform()

		# Wait until main act ends
		var frame := 0
		while(main_act.is_performing() && frame < max_frames):
			await wait_process_frames(1)
			frame += 1

		var prefix := "Timed attempt " + str(i + 1) + ": "
		assert_false(main_act.is_performing(), prefix + "Main act still performing after " + str(max_frames) + " frames!")

		Utilities.assert_group_before(self, execution_order, group_y12, group_x12, prefix)
		Utilities.assert_group_before(self, execution_order, group_x12, group_b1, prefix)
		Utilities.assert_group_before(self, execution_order, group_y34, group_x34, prefix)
		Utilities.assert_group_before(self, execution_order, group_x34, group_b2, prefix)
		Utilities.assert_group_before(self, execution_order, group_y56, group_x56, prefix)
		Utilities.assert_group_before(self, execution_order, group_x56, group_b3, prefix)
		Utilities.assert_group_before(self, execution_order, group_y78, group_x78, prefix)
		Utilities.assert_group_before(self, execution_order, group_x78, group_b4, prefix)
		Utilities.assert_group_before(self, execution_order, group_b12, group_a1, prefix)
		Utilities.assert_group_before(self, execution_order, group_b34, group_a2, prefix)
		Utilities.assert_group_before(self, execution_order, group_a, group_main, prefix)

		for act in all_acts:
			Utilities.assert_chain_cleared(act, prefix)

	theater.queue_free()


func test_prologue_complex5_instant():  # 9

	var execution_order: Array[String] = []
	var ideal_order: Array[String] = ["D1", "D2", "C1", "C2", "B1", "B2", "A1", "D3", "D4", "C3", "C4", "B3", "B4", "A2", "Main"]


	var act_d1 := Act.new()
	act_d1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_d1.init("D1")

	var act_d2 := Act.new()
	act_d2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_d2.init("D2")

	var act_d3 := Act.new()
	act_d3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_d3.init("D3")

	var act_d4 := Act.new()
	act_d4.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_d4.init("D4")



	var act_c1 := Act.new()
	act_c1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c1.init("C1")

	var act_c2 := Act.new()
	act_c2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c2.init("C2")

	var act_c3 := Act.new()
	act_c3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c3.init("C3")

	var act_c4 := Act.new()
	act_c4.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c4.init("C4")



	var act_b1 := Act.new()
	act_b1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b1.init("B1")

	var act_b2 := Act.new()
	act_b2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b2.init("B2")

	var act_b3 := Act.new()
	act_b3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b3.init("B3")

	var act_b4 := Act.new()
	act_b4.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b4.init("B4")



	var act_a1 := Act.new()
	act_a1.prologue = func(_a): return [[act_d1, act_d2], [act_c1, act_c2], [act_b1, act_b2]]
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("A1")

	var act_a2 := Act.new()
	act_a2.prologue = func(_a): return [[act_d3, act_d4], [act_c3, act_c4], [act_b3, act_b4]]
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("A2")



	var main_act := Act.new()
	main_act.prologue = func(_a): return [[act_a1, act_a2]]
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.init("Main")


	# Perform & check twice
	for i in range(2):
		execution_order.clear()
		main_act.perform()

		var prefix := "Instant attempt " + str(i + 1) + ": "
		var is_in_correct_order := execution_order == ideal_order
		assert_true(is_in_correct_order, prefix + "Incorrect execution order, Expected Order=[" + ", ".join(ideal_order) + "]\nOutput Order=[" + ", ".join(execution_order) + "]")

		Utilities.assert_chain_cleared(act_d1, prefix)
		Utilities.assert_chain_cleared(act_d2, prefix)
		Utilities.assert_chain_cleared(act_d3, prefix)
		Utilities.assert_chain_cleared(act_d4, prefix)

		Utilities.assert_chain_cleared(act_c1, prefix)
		Utilities.assert_chain_cleared(act_c2, prefix)
		Utilities.assert_chain_cleared(act_c3, prefix)
		Utilities.assert_chain_cleared(act_c4, prefix)

		Utilities.assert_chain_cleared(act_b1, prefix)
		Utilities.assert_chain_cleared(act_b2, prefix)
		Utilities.assert_chain_cleared(act_b3, prefix)
		Utilities.assert_chain_cleared(act_b4, prefix)

		Utilities.assert_chain_cleared(act_a1, prefix)
		Utilities.assert_chain_cleared(act_a2, prefix)

		Utilities.assert_chain_cleared(main_act, prefix)
func test_prologue_complex5_timed():  # 10

	var theater := Theater.new()
	add_child_autofree(theater)
	var execution_order: Array[String] = []
	var max_frames := 100


	var act_d1 := Utilities.TickWaitAct.new()
	act_d1.ticks_to_wait = 2
	act_d1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_d1.init("D1", theater)

	var act_d2 := Utilities.TickWaitAct.new()
	act_d2.ticks_to_wait = 4
	act_d2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_d2.init("D2", theater)

	var act_d3 := Utilities.TickWaitAct.new()
	act_d3.ticks_to_wait = 1
	act_d3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_d3.init("D3", theater)

	var act_d4 := Utilities.TickWaitAct.new()
	act_d4.ticks_to_wait = 3
	act_d4.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_d4.init("D4", theater)



	var act_c1 := Utilities.TickWaitAct.new()
	act_c1.ticks_to_wait = 3
	act_c1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c1.init("C1", theater)

	var act_c2 := Utilities.TickWaitAct.new()
	act_c2.ticks_to_wait = 1
	act_c2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c2.init("C2", theater)

	var act_c3 := Utilities.TickWaitAct.new()
	act_c3.ticks_to_wait = 5
	act_c3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c3.init("C3", theater)

	var act_c4 := Utilities.TickWaitAct.new()
	act_c4.ticks_to_wait = 2
	act_c4.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c4.init("C4", theater)



	var act_b1 := Utilities.TickWaitAct.new()
	act_b1.ticks_to_wait = 4
	act_b1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b1.init("B1", theater)

	var act_b2 := Utilities.TickWaitAct.new()
	act_b2.ticks_to_wait = 2
	act_b2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b2.init("B2", theater)

	var act_b3 := Utilities.TickWaitAct.new()
	act_b3.ticks_to_wait = 1
	act_b3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b3.init("B3", theater)

	var act_b4 := Utilities.TickWaitAct.new()
	act_b4.ticks_to_wait = 3
	act_b4.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b4.init("B4", theater)



	var act_a1 := Utilities.TickWaitAct.new()
	act_a1.ticks_to_wait = 2
	act_a1.prologue = func(_a): return [[act_d1, act_d2], [act_c1, act_c2], [act_b1, act_b2]]
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("A1", theater)

	var act_a2 := Utilities.TickWaitAct.new()
	act_a2.ticks_to_wait = 4
	act_a2.prologue = func(_a): return [[act_d3, act_d4], [act_c3, act_c4], [act_b3, act_b4]]
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("A2", theater)



	var main_act := Act.new()
	main_act.prologue = func(_a): return [[act_a1, act_a2]]
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.init("Main", theater)


	# Groups to compare
	var group_d12: Array[String] = ["D1", "D2"]
	var group_d34: Array[String] = ["D3", "D4"]
	var group_c12: Array[String] = ["C1", "C2"]
	var group_c34: Array[String] = ["C3", "C4"]
	var group_b12: Array[String] = ["B1", "B2"]
	var group_b34: Array[String] = ["B3", "B4"]
	var group_a1: Array[String] = ["A1"]
	var group_a2: Array[String] = ["A2"]
	var group_a: Array[String] = ["A1", "A2"]
	var group_main: Array[String] = ["Main"]


	# Perform & check twice
	for i in range(2):
		execution_order.clear()
		main_act.perform()

		# Wait until main act ends
		var frame := 0
		while(main_act.is_performing() && frame < max_frames):
			await wait_process_frames(1)
			frame += 1

		var prefix := "Timed attempt " + str(i + 1) + ": "
		assert_false(main_act.is_performing(), prefix + "Main act still performing after " + str(max_frames) + " frames!")

		Utilities.assert_group_before(self, execution_order, group_d12, group_c12, prefix)
		Utilities.assert_group_before(self, execution_order, group_c12, group_b12, prefix)
		Utilities.assert_group_before(self, execution_order, group_b12, group_a1, prefix)
		Utilities.assert_group_before(self, execution_order, group_d34, group_c34, prefix)
		Utilities.assert_group_before(self, execution_order, group_c34, group_b34, prefix)
		Utilities.assert_group_before(self, execution_order, group_b34, group_a2, prefix)
		Utilities.assert_group_before(self, execution_order, group_a, group_main, prefix)

		Utilities.assert_chain_cleared(act_d1, prefix)
		Utilities.assert_chain_cleared(act_d2, prefix)
		Utilities.assert_chain_cleared(act_d3, prefix)
		Utilities.assert_chain_cleared(act_d4, prefix)

		Utilities.assert_chain_cleared(act_c1, prefix)
		Utilities.assert_chain_cleared(act_c2, prefix)
		Utilities.assert_chain_cleared(act_c3, prefix)
		Utilities.assert_chain_cleared(act_c4, prefix)

		Utilities.assert_chain_cleared(act_b1, prefix)
		Utilities.assert_chain_cleared(act_b2, prefix)
		Utilities.assert_chain_cleared(act_b3, prefix)
		Utilities.assert_chain_cleared(act_b4, prefix)

		Utilities.assert_chain_cleared(act_a1, prefix)
		Utilities.assert_chain_cleared(act_a2, prefix)

		Utilities.assert_chain_cleared(main_act, prefix)

	theater.queue_free()


func test_prologue_complex6_instant():  # 11

	var execution_order: Array[String] = []
	var ideal_order: Array[String] = ["C1", "C2", "B1", "B2", "A1", "C3", "C4", "B1", "B2", "A2", "Main"]


	var act_c1 := Act.new()
	act_c1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c1.init("C1")

	var act_c2 := Act.new()
	act_c2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c2.init("C2")

	var act_c3 := Act.new()
	act_c3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c3.init("C3")

	var act_c4 := Act.new()
	act_c4.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c4.init("C4")



	var act_b1 := Act.new()
	act_b1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b1.init("B1")

	var act_b2 := Act.new()
	act_b2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b2.init("B2")



	var act_a1 := Act.new()
	act_a1.prologue = func(_a): return [[act_c1, act_c2], [act_b1, act_b2]]
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("A1")

	var act_a2 := Act.new()
	act_a2.prologue = func(_a): return [[act_c3, act_c4], [act_b1, act_b2]]
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("A2")



	var main_act := Act.new()
	main_act.prologue = func(_a): return [[act_a1, act_a2]]
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.init("Main")


	# Perform & check twice
	for i in range(2):
		execution_order.clear()
		main_act.perform()

		var prefix := "Instant attempt " + str(i + 1) + ": "
		var is_in_correct_order := execution_order == ideal_order
		assert_true(is_in_correct_order, prefix + "Incorrect execution order, Expected Order=[" + ", ".join(ideal_order) + "]\nOutput Order=[" + ", ".join(execution_order) + "]")

		Utilities.assert_chain_cleared(act_c1, prefix)
		Utilities.assert_chain_cleared(act_c2, prefix)
		Utilities.assert_chain_cleared(act_c3, prefix)
		Utilities.assert_chain_cleared(act_c4, prefix)

		Utilities.assert_chain_cleared(act_b1, prefix)
		Utilities.assert_chain_cleared(act_b2, prefix)

		Utilities.assert_chain_cleared(act_a1, prefix)
		Utilities.assert_chain_cleared(act_a2, prefix)

		Utilities.assert_chain_cleared(main_act, prefix)
func test_prologue_complex6_timed():  # 12

	var theater := Theater.new()
	add_child_autofree(theater)
	var execution_order: Array[String] = []
	var max_frames := 100


	var act_c1 := Utilities.TickWaitAct.new()
	act_c1.ticks_to_wait = 3
	act_c1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c1.init("C1", theater)

	var act_c2 := Utilities.TickWaitAct.new()
	act_c2.ticks_to_wait = 1
	act_c2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c2.init("C2", theater)

	var act_c3 := Utilities.TickWaitAct.new()
	act_c3.ticks_to_wait = 5
	act_c3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c3.init("C3", theater)

	var act_c4 := Utilities.TickWaitAct.new()
	act_c4.ticks_to_wait = 2
	act_c4.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c4.init("C4", theater)



	var act_b1 := Utilities.TickWaitAct.new()
	act_b1.ticks_to_wait = 4
	act_b1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b1.init("B1", theater)

	var act_b2 := Utilities.TickWaitAct.new()
	act_b2.ticks_to_wait = 2
	act_b2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b2.init("B2", theater)



	var act_a1 := Utilities.TickWaitAct.new()
	act_a1.ticks_to_wait = 2
	act_a1.prologue = func(_a): return [[act_c1, act_c2], [act_b1, act_b2]]
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("A1", theater)

	var act_a2 := Utilities.TickWaitAct.new()
	act_a2.ticks_to_wait = 4
	act_a2.prologue = func(_a): return [[act_c3, act_c4], [act_b1, act_b2]]
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("A2", theater)



	var main_act := Act.new()
	main_act.prologue = func(_a): return [[act_a1, act_a2]]
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.init("Main", theater)


	# Groups to compare
	var group_c12: Array[String] = ["C1", "C2"]
	var group_c34: Array[String] = ["C3", "C4"]
	var group_b: Array[String] = ["B1", "B2"]
	var group_a1: Array[String] = ["A1"]
	var group_a2: Array[String] = ["A2"]
	var group_a: Array[String] = ["A1", "A2"]
	var group_main: Array[String] = ["Main"]


	# Perform & check twice
	for i in range(2):
		execution_order.clear()
		main_act.perform()

		# Wait until main act ends
		var frame := 0
		while(main_act.is_performing() && frame < max_frames):
			await wait_process_frames(1)
			frame += 1

		var prefix := "Timed attempt " + str(i + 1) + ": "
		assert_false(main_act.is_performing(), prefix + "Main act still performing after " + str(max_frames) + " frames!")

		Utilities.assert_group_before(self, execution_order, group_c12, group_b, prefix)
		Utilities.assert_group_before(self, execution_order, group_c34, group_b, prefix)
		Utilities.assert_group_before(self, execution_order, group_b, group_a1, prefix)
		Utilities.assert_group_before(self, execution_order, group_b, group_a2, prefix)
		Utilities.assert_group_before(self, execution_order, group_a, group_main, prefix)

		Utilities.assert_chain_cleared(act_c1, prefix)
		Utilities.assert_chain_cleared(act_c2, prefix)
		Utilities.assert_chain_cleared(act_c3, prefix)
		Utilities.assert_chain_cleared(act_c4, prefix)

		Utilities.assert_chain_cleared(act_b1, prefix)
		Utilities.assert_chain_cleared(act_b2, prefix)

		Utilities.assert_chain_cleared(act_a1, prefix)
		Utilities.assert_chain_cleared(act_a2, prefix)

		Utilities.assert_chain_cleared(main_act, prefix)

	theater.queue_free()


func test_prologue_complex7_instant():  # 13

	var execution_order: Array[String] = []
	var ideal_order: Array[String] = ["D1", "D2", "C1", "C2", "B1", "B2", "A1", "D3", "D4", "C1", "C2", "B1", "B2", "A2", "Main"]


	var act_d1 := Act.new()
	act_d1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_d1.init("D1")

	var act_d2 := Act.new()
	act_d2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_d2.init("D2")

	var act_d3 := Act.new()
	act_d3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_d3.init("D3")

	var act_d4 := Act.new()
	act_d4.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_d4.init("D4")



	var act_c1 := Act.new()
	act_c1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c1.init("C1")

	var act_c2 := Act.new()
	act_c2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c2.init("C2")



	var act_b1 := Act.new()
	act_b1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b1.init("B1")

	var act_b2 := Act.new()
	act_b2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b2.init("B2")



	var act_a1 := Act.new()
	act_a1.prologue = func(_a): return [[act_d1, act_d2], [act_c1, act_c2], [act_b1, act_b2]]
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("A1")

	var act_a2 := Act.new()
	act_a2.prologue = func(_a): return [[act_d3, act_d4], [act_c1, act_c2], [act_b1, act_b2]]
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("A2")



	var main_act := Act.new()
	main_act.prologue = func(_a): return [[act_a1, act_a2]]
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.init("Main")


	# Perform & check twice
	for i in range(2):
		execution_order.clear()
		main_act.perform()

		var prefix := "Instant attempt " + str(i + 1) + ": "
		var is_in_correct_order := execution_order == ideal_order
		assert_true(is_in_correct_order, prefix + "Incorrect execution order, Expected Order=[" + ", ".join(ideal_order) + "]\nOutput Order=[" + ", ".join(execution_order) + "]")

		Utilities.assert_chain_cleared(act_d1, prefix)
		Utilities.assert_chain_cleared(act_d2, prefix)
		Utilities.assert_chain_cleared(act_d3, prefix)
		Utilities.assert_chain_cleared(act_d4, prefix)

		Utilities.assert_chain_cleared(act_c1, prefix)
		Utilities.assert_chain_cleared(act_c2, prefix)

		Utilities.assert_chain_cleared(act_b1, prefix)
		Utilities.assert_chain_cleared(act_b2, prefix)

		Utilities.assert_chain_cleared(act_a1, prefix)
		Utilities.assert_chain_cleared(act_a2, prefix)

		Utilities.assert_chain_cleared(main_act, prefix)
func test_prologue_complex7_timed():  # 14

	var theater := Theater.new()
	add_child_autofree(theater)
	var execution_order: Array[String] = []
	var max_frames := 100


	var act_d1 := Utilities.TickWaitAct.new()
	act_d1.ticks_to_wait = 2
	act_d1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_d1.init("D1", theater)

	var act_d2 := Utilities.TickWaitAct.new()
	act_d2.ticks_to_wait = 4
	act_d2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_d2.init("D2", theater)

	var act_d3 := Utilities.TickWaitAct.new()
	act_d3.ticks_to_wait = 1
	act_d3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_d3.init("D3", theater)

	var act_d4 := Utilities.TickWaitAct.new()
	act_d4.ticks_to_wait = 3
	act_d4.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_d4.init("D4", theater)



	var act_c1 := Utilities.TickWaitAct.new()
	act_c1.ticks_to_wait = 3
	act_c1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c1.init("C1", theater)

	var act_c2 := Utilities.TickWaitAct.new()
	act_c2.ticks_to_wait = 1
	act_c2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c2.init("C2", theater)



	var act_b1 := Utilities.TickWaitAct.new()
	act_b1.ticks_to_wait = 4
	act_b1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b1.init("B1", theater)

	var act_b2 := Utilities.TickWaitAct.new()
	act_b2.ticks_to_wait = 2
	act_b2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b2.init("B2", theater)



	var act_a1 := Utilities.TickWaitAct.new()
	act_a1.ticks_to_wait = 2
	act_a1.prologue = func(_a): return [[act_d1, act_d2], [act_c1, act_c2], [act_b1, act_b2]]
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("A1", theater)

	var act_a2 := Utilities.TickWaitAct.new()
	act_a2.ticks_to_wait = 4
	act_a2.prologue = func(_a): return [[act_d3, act_d4], [act_c1, act_c2], [act_b1, act_b2]]
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("A2", theater)



	var main_act := Act.new()
	main_act.prologue = func(_a): return [[act_a1, act_a2]]
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.init("Main", theater)


	# Groups to compare
	var group_d12: Array[String] = ["D1", "D2"]
	var group_d34: Array[String] = ["D3", "D4"]
	var group_c: Array[String] = ["C1", "C2"]
	var group_b: Array[String] = ["B1", "B2"]
	var group_a1: Array[String] = ["A1"]
	var group_a2: Array[String] = ["A2"]
	var group_a: Array[String] = ["A1", "A2"]
	var group_main: Array[String] = ["Main"]


	# Perform & check twice
	for i in range(2):
		execution_order.clear()
		main_act.perform()

		# Wait until main act ends
		var frame := 0
		while(main_act.is_performing() && frame < max_frames):
			await wait_process_frames(1)
			frame += 1

		var prefix := "Timed attempt " + str(i + 1) + ": "
		assert_false(main_act.is_performing(), prefix + "Main act still performing after " + str(max_frames) + " frames!")

		Utilities.assert_group_before(self, execution_order, group_d12, group_c, prefix)
		Utilities.assert_group_before(self, execution_order, group_d34, group_c, prefix)
		Utilities.assert_group_before(self, execution_order, group_c, group_b, prefix)
		Utilities.assert_group_before(self, execution_order, group_b, group_a1, prefix)
		Utilities.assert_group_before(self, execution_order, group_b, group_a2, prefix)
		Utilities.assert_group_before(self, execution_order, group_a, group_main, prefix)

		Utilities.assert_chain_cleared(act_d1, prefix)
		Utilities.assert_chain_cleared(act_d2, prefix)
		Utilities.assert_chain_cleared(act_d3, prefix)
		Utilities.assert_chain_cleared(act_d4, prefix)

		Utilities.assert_chain_cleared(act_c1, prefix)
		Utilities.assert_chain_cleared(act_c2, prefix)

		Utilities.assert_chain_cleared(act_b1, prefix)
		Utilities.assert_chain_cleared(act_b2, prefix)

		Utilities.assert_chain_cleared(act_a1, prefix)
		Utilities.assert_chain_cleared(act_a2, prefix)

		Utilities.assert_chain_cleared(main_act, prefix)

	theater.queue_free()


func test_prologue_complex8_instant():  # 15

	var execution_order: Array[String] = []
	var ideal_order: Array[String] = ["D1", "D2", "C1", "C2", "B1", "B2", "A1", "D1", "D2", "C3", "C4", "B1", "B2", "A2", "Main"]


	var act_d1 := Act.new()
	act_d1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_d1.init("D1")

	var act_d2 := Act.new()
	act_d2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_d2.init("D2")



	var act_c1 := Act.new()
	act_c1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c1.init("C1")

	var act_c2 := Act.new()
	act_c2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c2.init("C2")

	var act_c3 := Act.new()
	act_c3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c3.init("C3")

	var act_c4 := Act.new()
	act_c4.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c4.init("C4")



	var act_b1 := Act.new()
	act_b1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b1.init("B1")

	var act_b2 := Act.new()
	act_b2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b2.init("B2")



	var act_a1 := Act.new()
	act_a1.prologue = func(_a): return [[act_d1, act_d2], [act_c1, act_c2], [act_b1, act_b2]]
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("A1")

	var act_a2 := Act.new()
	act_a2.prologue = func(_a): return [[act_d1, act_d2], [act_c3, act_c4], [act_b1, act_b2]]
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("A2")



	var main_act := Act.new()
	main_act.prologue = func(_a): return [[act_a1, act_a2]]
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.init("Main")


	# Perform & check twice
	for i in range(2):
		execution_order.clear()
		main_act.perform()

		var prefix := "Instant attempt " + str(i + 1) + ": "
		var is_in_correct_order := execution_order == ideal_order
		assert_true(is_in_correct_order, prefix + "Incorrect execution order, Expected Order=[" + ", ".join(ideal_order) + "]\nOutput Order=[" + ", ".join(execution_order) + "]")

		Utilities.assert_chain_cleared(act_d1, prefix)
		Utilities.assert_chain_cleared(act_d2, prefix)

		Utilities.assert_chain_cleared(act_c1, prefix)
		Utilities.assert_chain_cleared(act_c2, prefix)
		Utilities.assert_chain_cleared(act_c3, prefix)
		Utilities.assert_chain_cleared(act_c4, prefix)

		Utilities.assert_chain_cleared(act_b1, prefix)
		Utilities.assert_chain_cleared(act_b2, prefix)

		Utilities.assert_chain_cleared(act_a1, prefix)
		Utilities.assert_chain_cleared(act_a2, prefix)

		Utilities.assert_chain_cleared(main_act, prefix)
func test_prologue_complex8_timed():  # 16

	var theater := Theater.new()
	add_child_autofree(theater)
	var execution_order: Array[String] = []
	var max_frames := 100


	var act_d1 := Utilities.TickWaitAct.new()
	act_d1.ticks_to_wait = 2
	act_d1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_d1.init("D1", theater)

	var act_d2 := Utilities.TickWaitAct.new()
	act_d2.ticks_to_wait = 4
	act_d2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_d2.init("D2", theater)



	var act_c1 := Utilities.TickWaitAct.new()
	act_c1.ticks_to_wait = 3
	act_c1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c1.init("C1", theater)

	var act_c2 := Utilities.TickWaitAct.new()
	act_c2.ticks_to_wait = 1
	act_c2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c2.init("C2", theater)

	var act_c3 := Utilities.TickWaitAct.new()
	act_c3.ticks_to_wait = 5
	act_c3.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c3.init("C3", theater)

	var act_c4 := Utilities.TickWaitAct.new()
	act_c4.ticks_to_wait = 2
	act_c4.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_c4.init("C4", theater)



	var act_b1 := Utilities.TickWaitAct.new()
	act_b1.ticks_to_wait = 4
	act_b1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b1.init("B1", theater)

	var act_b2 := Utilities.TickWaitAct.new()
	act_b2.ticks_to_wait = 2
	act_b2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_b2.init("B2", theater)



	var act_a1 := Utilities.TickWaitAct.new()
	act_a1.ticks_to_wait = 2
	act_a1.prologue = func(_a): return [[act_d1, act_d2], [act_c1, act_c2], [act_b1, act_b2]]
	act_a1.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a1.init("A1", theater)

	var act_a2 := Utilities.TickWaitAct.new()
	act_a2.ticks_to_wait = 4
	act_a2.prologue = func(_a): return [[act_d1, act_d2], [act_c3, act_c4], [act_b1, act_b2]]
	act_a2.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	act_a2.init("A2", theater)



	var main_act := Act.new()
	main_act.prologue = func(_a): return [[act_a1, act_a2]]
	main_act.on_pre_enter.connect(func(a): execution_order.append(a.get_name()))
	main_act.init("Main", theater)


	# Groups to compare
	var group_d: Array[String] = ["D1", "D2"]
	var group_c12: Array[String] = ["C1", "C2"]
	var group_c34: Array[String] = ["C3", "C4"]
	var group_b: Array[String] = ["B1", "B2"]
	var group_a1: Array[String] = ["A1"]
	var group_a2: Array[String] = ["A2"]
	var group_a: Array[String] = ["A1", "A2"]
	var group_main: Array[String] = ["Main"]


	# Perform & check twice
	for i in range(2):
		execution_order.clear()
		main_act.perform()

		# Wait until main act ends
		var frame := 0
		while(main_act.is_performing() && frame < max_frames):
			await wait_process_frames(1)
			frame += 1

		var prefix := "Timed attempt " + str(i + 1) + ": "
		assert_false(main_act.is_performing(), prefix + "Main act still performing after " + str(max_frames) + " frames!")

		Utilities.assert_group_before(self, execution_order, group_d, group_c12, prefix)
		Utilities.assert_group_before(self, execution_order, group_d, group_c34, prefix)
		Utilities.assert_group_before(self, execution_order, group_c12, group_b, prefix)
		Utilities.assert_group_before(self, execution_order, group_c34, group_b, prefix)
		Utilities.assert_group_before(self, execution_order, group_b, group_a1, prefix)
		Utilities.assert_group_before(self, execution_order, group_b, group_a2, prefix)
		Utilities.assert_group_before(self, execution_order, group_a, group_main, prefix)

		Utilities.assert_chain_cleared(act_d1, prefix)
		Utilities.assert_chain_cleared(act_d2, prefix)

		Utilities.assert_chain_cleared(act_c1, prefix)
		Utilities.assert_chain_cleared(act_c2, prefix)
		Utilities.assert_chain_cleared(act_c3, prefix)
		Utilities.assert_chain_cleared(act_c4, prefix)

		Utilities.assert_chain_cleared(act_b1, prefix)
		Utilities.assert_chain_cleared(act_b2, prefix)

		Utilities.assert_chain_cleared(act_a1, prefix)
		Utilities.assert_chain_cleared(act_a2, prefix)

		Utilities.assert_chain_cleared(main_act, prefix)

	theater.queue_free()
