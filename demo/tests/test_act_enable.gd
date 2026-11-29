extends GutTest


# 1. Is enable changed signal broadcasted with correct arguments when enabled disabled?
# 2. Does disabling abort the act?


func test_on_enable_changed():  # 1

	# Prerequisites (arrays so lambdas can modify them)
	var was_enable_changed_invoked := [false]
	var enable_changed_arg1 := [null]
	var enable_changed_arg2 := [true]


	# Perform Act
	var act := Act.new()
	act.on_enable_changed.connect(func(a, new_is_enabled):
		was_enable_changed_invoked[0] = true
		enable_changed_arg1[0] = a
		enable_changed_arg2[0] = new_is_enabled
	)
	act.init("Test Act")
	act.set_enabled(false)


	# Assertions disable
	assert_true(was_enable_changed_invoked[0], "on_enable_changed not invoked on disable!")
	assert_true(enable_changed_arg1[0] == act, "on_enable_changed first argument is invalid! Arg1='" + str(enable_changed_arg1[0]) + "'")
	assert_true(enable_changed_arg2[0] == false, "on_enable_changed second argument is invalid on disable! Arg2='" + str(enable_changed_arg2[0]) + "'")


	# Reset and enable back
	was_enable_changed_invoked[0] = false
	act.set_enabled(true)


	# Assertions enable
	assert_true(was_enable_changed_invoked[0], "on_enable_changed not invoked on enable!")
	assert_true(enable_changed_arg2[0] == true, "on_enable_changed second argument is invalid on enable! Arg2='" + str(enable_changed_arg2[0]) + "'")
func test_disabling_aborts_act():  # 2

	# Perform Act
	var act := Utilities.WaitInfiniAct.new()
	act.init("Test Act")
	act.perform()

	var was_performing := act.is_performing()

	act.set_enabled(false)

	var is_performing_after_disable := act.is_performing()


	# Assertions
	assert_true(was_performing, "Act was not performing before disable!")
	assert_false(is_performing_after_disable, "Act was not aborted on disable!")
