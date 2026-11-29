extends GutTest


# 1. Is "pre prologue" signal being broadcasted (with correct arguments)?
# 1. Is "pre prologue" signal not being broadcasted when no prologue acts assigned?
# 1. Is "pre prologue" signal not being broadcasted when assigned empty prologue acts list?

# 1. Is "post prologue" signal being broadcasted (with correct arguments)?
# 1. Is "post prologue" signal not being broadcasted when no prologue acts assigned?
# 1. Is "post prologue" signal not being broadcasted when assigned empty prologue acts list?
# 1. Is "post prologue" signal not being broadcasted when null passed to prologue?
# 1. Is "post prologue" signal not being broadcasted when any prologue act fails?

# 1. Is "prologue complete" signal being broadcasted (with correct arguments)?
# 1. Is "prologue complete" signal not being broadcasted when no prologue acts assigned?
# 1. Is "prologue complete" signal not being broadcasted when assigned empty prologue acts list?
# 1. Is "prologue complete" signal not being broadcasted when null passed to prologue?
# 1. Is "prologue complete" signal not being broadcasted when any prologue act fails?

# 1. Does an act calling itself as one of the prologues get skipped?
# 1. Does an act only calling itself as prologue get skipped?

# 1. Does prologue {null} & null both fail the act?
# 1. Does Seq() {{null}}, {null} & null all fail the act?


func test_on_pre_prologue():

	# Prerequisites (arrays so lambdas can modify them)
	var was_pre_prologue_invoked := [false]
	var pre_prologue_arg1 := [null]


	# Perform Act
	var act := Act.new()
	act.prologue = func(_a): return [[Act.new()]]
	act.on_pre_prologue.connect(func(a):
		was_pre_prologue_invoked[0] = true
		pre_prologue_arg1[0] = a
	)
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(was_pre_prologue_invoked[0], "on_pre_prologue not invoked!")
	assert_true(pre_prologue_arg1[0] == act, "on_pre_prologue first argument is invalid! Arg1=`" + str(pre_prologue_arg1[0]) + "`")
func test_on_pre_prologue_broadcast_with_no_prologues():

	# Prerequisites (array so lambda can modify it)
	var was_pre_prologue_invoked := [false]


	# Perform Act
	var act := Act.new()
	act.on_pre_prologue.connect(func(_a): was_pre_prologue_invoked[0] = true)
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(!was_pre_prologue_invoked[0], "on_pre_prologue invoked despite no prologue acts assigned!")
func test_on_pre_prologue_broadcast_with_empty_prologues():

	# Prerequisites (array so lambda can modify it)
	var was_pre_prologue_invoked := [false]


	# Perform Act
	var act := Act.new()
	act.prologue = func(_a): return [[]]
	act.on_pre_prologue.connect(func(_a): was_pre_prologue_invoked[0] = true)
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(!was_pre_prologue_invoked[0], "on_pre_prologue invoked despite empty prologue list assigned!")



func test_on_post_prologue():

	# Prerequisites (arrays so lambdas can modify them)
	var was_post_prologue_invoked := [false]
	var post_prologue_arg1 := [null]


	# Perform Act
	var act := Act.new()
	act.prologue = func(_a): return [[Act.new()]]
	act.on_post_prologue.connect(func(a):
		was_post_prologue_invoked[0] = true
		post_prologue_arg1[0] = a
	)
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(was_post_prologue_invoked[0], "on_post_prologue not invoked!")
	assert_true(post_prologue_arg1[0] == act, "on_post_prologue first argument is invalid! Arg1=`" + str(post_prologue_arg1[0]) + "`")
func test_on_post_prologue_with_no_prologues():

	# Prerequisites (array so lambda can modify it)
	var was_post_prologue_invoked := [false]


	# Perform Act
	var act := Act.new()
	act.on_post_prologue.connect(func(_a): was_post_prologue_invoked[0] = true)
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(!was_post_prologue_invoked[0], "on_post_prologue invoked despite no prologue acts assigned!")
func test_on_post_prologue_with_empty_prologues():

	# Prerequisites (array so lambda can modify it)
	var was_post_prologue_invoked := [false]


	# Perform Act
	var act := Act.new()
	act.prologue = func(_a): return []
	act.on_post_prologue.connect(func(_a): was_post_prologue_invoked[0] = true)
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(!was_post_prologue_invoked[0], "on_post_prologue invoked despite empty prologue list assigned!")
func test_on_post_prologue_with_null_prologue():

	# Prerequisites (array so lambda can modify it)
	var was_post_prologue_invoked := [false]


	# Perform Act
	var act := Act.new()
	act.prologue = func(_a): return [null]
	act.on_post_prologue.connect(func(_a): was_post_prologue_invoked[0] = true)
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(!was_post_prologue_invoked[0], "on_post_prologue invoked despite null prologue act!")
	assert_true(act.get_outcome() == Act.Outcome.FAILURE, "Act outcome is not failure despite null prologue act! Outcome=" + str(act.get_outcome()))
func test_on_post_prologue_when_prologue_fails():

	# Prerequisites (array so lambda can modify it)
	var was_post_prologue_invoked := [false]


	# Perform Act
	var act := Act.new()
	act.prologue = func(_a): return [[Utilities.FailingAct.new()]]
	act.on_post_prologue.connect(func(_a): was_post_prologue_invoked[0] = true)
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(!was_post_prologue_invoked[0], "on_post_prologue invoked despite prologue act failing!")
	assert_true(act.get_outcome() == Act.Outcome.FAILURE, "Act outcome is not failure despite prologue act failing! Outcome=" + str(act.get_outcome()))



func test_on_prologue_complete():

	# Prerequisites (arrays so lambdas can modify them)
	var was_prologue_complete_invoked := [false]
	var prologue_complete_arg1 := [null]
	var prologue_complete_arg2 := [null]
	var prologue_complete_arg3 := [Act.Outcome.PENDING]


	# Prologue Act
	var p_act := Act.new()
	p_act.init("Prologue Act")


	# Perform Act
	var act := Act.new()
	act.prologue = func(_a): return [[p_act]]
	act.on_prologue_complete.connect(func(a, p, o):
		was_prologue_complete_invoked[0] = true
		prologue_complete_arg1[0] = a
		prologue_complete_arg2[0] = p
		prologue_complete_arg3[0] = o
	)
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(was_prologue_complete_invoked[0], "on_prologue_complete not invoked!")
	assert_true(prologue_complete_arg1[0] == act, "on_prologue_complete first argument is invalid! Arg1=`" + str(prologue_complete_arg1[0]) + "`")
	assert_true(prologue_complete_arg2[0] == p_act, "on_prologue_complete second argument is invalid! Arg2=`" + str(prologue_complete_arg2[0]) + "`")
	assert_true(prologue_complete_arg3[0] == Act.Outcome.SUCCESS, "on_prologue_complete third argument is invalid! Arg3=`" + str(prologue_complete_arg3[0]) + "`")
func test_on_prologue_complete_with_no_prologues():

	# Prerequisites (array so lambda can modify it)
	var was_prologue_complete_invoked := [false]


	# Perform Act
	var act := Act.new()
	act.on_prologue_complete.connect(func(_a, _p, _o): was_prologue_complete_invoked[0] = true)
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(!was_prologue_complete_invoked[0], "on_prologue_complete invoked despite no prologue acts assigned!")
func test_on_prologue_complete_with_empty_prologues():

	# Prerequisites (array so lambda can modify it)
	var was_prologue_complete_invoked := [false]


	# Perform Act
	var act := Act.new()
	act.prologue = func(_a): return []
	act.on_prologue_complete.connect(func(_a, _p, _o): was_prologue_complete_invoked[0] = true)
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(!was_prologue_complete_invoked[0], "on_prologue_complete invoked despite empty prologue list assigned!")
func test_on_prologue_complete_with_null_prologue():

	# Prerequisites (array so lambda can modify it)
	var was_prologue_complete_invoked := [false]


	# Perform Act
	var act := Act.new()
	act.prologue = func(_a): return [null]
	act.on_prologue_complete.connect(func(_a, _p, _o): was_prologue_complete_invoked[0] = true)
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(!was_prologue_complete_invoked[0], "on_prologue_complete invoked despite null prologue act!")
	assert_true(act.get_outcome() == Act.Outcome.FAILURE, "Act outcome is not failure despite null prologue act! Outcome=" + str(act.get_outcome()))
func test_on_prologue_complete_when_prologue_fails():

	# Prerequisites (arrays so lambdas can modify them)
	var was_prologue_complete_invoked := [false]
	var prologue_complete_outcome := [Act.Outcome.PENDING]


	# Perform Act
	var act := Act.new()
	act.prologue = func(_a): return [[Utilities.FailingAct.new()]]
	act.on_prologue_complete.connect(func(_a, _p, o):
		was_prologue_complete_invoked[0] = true
		prologue_complete_outcome[0] = o
	)
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(was_prologue_complete_invoked[0], "on_prologue_complete not invoked despite prologue act failing!")
	assert_true(prologue_complete_outcome[0] == Act.Outcome.FAILURE, "on_prologue_complete outcome is not failure! Outcome=" + str(prologue_complete_outcome[0]))
	assert_true(act.get_outcome() == Act.Outcome.FAILURE, "Act outcome is not failure despite prologue act failing! Outcome=" + str(act.get_outcome()))


# func test_self_as_only_prologue_skipped():

# 	# Perform Act
# 	var act := Act.new()
# 	act.prologue = func(a): return [[a]]
# 	act.init("Test Act")
# 	act.perform()


# 	# Assertions
# 	assert_true(act.get_outcome() == Act.Outcome.SUCCESS, "Act could not perform when passing only itself as prologue!")
# func test_self_as_prologue_skipped():

# 	# Prologue Act (array so lambda can modify it)
# 	var did_prologue_perform := [false]
# 	var p_act := Act.new()
# 	p_act.on_pre_enter.connect(func(_a):
# 		did_prologue_perform[0] = true
# 	)
# 	p_act.init("Prologue Act")


# 	# Perform Act (array so lambda can modify it)
# 	var did_enter := [false]
# 	var act := Act.new()
# 	act.prologue = func(a): return [[a, p_act]]
# 	act.on_pre_enter.connect(func(_a):
# 		did_enter[0] = true
# 	)
# 	act.init("Test Act")
# 	act.perform()


# 	# Assertions
# 	assert_true(did_enter[0], "Act could not perform when passing itself as one of the prologues!")
# 	assert_true(did_prologue_perform[0], "Passing self as prologue interfered with other prologue")



func test_prologue_null():

	# Null prologue list
	var null_list_act := Act.new()
	null_list_act.prologue = func(_a): return null
	null_list_act.init("Test Act")
	null_list_act.perform()

	# Assertions
	assert_true(null_list_act.get_outcome() == Act.Outcome.FAILURE, "Act did not fail when prologue returned null! Outcome=" + str(null_list_act.get_outcome()))


	# Prologue list containing null
	var null_in_list_act := Act.new()
	null_in_list_act.prologue = func(_a): return [null]
	null_in_list_act.init("Test Act")
	null_in_list_act.perform()

	# Assertions
	assert_true(null_in_list_act.get_outcome() == Act.Outcome.FAILURE, "Act did not fail when prologue list contained null! Outcome=" + str(null_in_list_act.get_outcome()))
func test_seq_prologue_null():

	# Seq with inner list containing null
	var inner_null_act := Act.new()
	inner_null_act.prologue = func(_a): return [[null]]
	inner_null_act.init("Test Act")
	inner_null_act.perform()

	# Assertions
	assert_true(inner_null_act.get_outcome() == Act.Outcome.FAILURE, "Act did not fail for Seq() with inner null! Outcome=" + str(inner_null_act.get_outcome()))


	# Seq with null inner list
	var null_inner_list_act := Act.new()
	null_inner_list_act.prologue = func(_a): return [null]
	null_inner_list_act.init("Test Act")
	null_inner_list_act.perform()

	# Assertions
	assert_true(null_inner_list_act.get_outcome() == Act.Outcome.FAILURE, "Act did not fail for Seq() with null inner list! Outcome=" + str(null_inner_list_act.get_outcome()))


	# Seq with null passed directly
	var null_direct_act := Act.new()
	null_direct_act.prologue = func(_a): return null
	null_direct_act.init("Test Act")
	null_direct_act.perform()

	# Assertions
	assert_true(null_direct_act.get_outcome() == Act.Outcome.FAILURE, "Act did not fail for Seq(null)! Outcome=" + str(null_direct_act.get_outcome()))
