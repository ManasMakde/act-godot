extends GutTest


# 1. Are "pre setup" & "post setup" signals being broadcasted (with correct arguments)?
# 2. Is setup() being invoked?
# 3. Does calling init() twice fail?
# 4. Is theater assigned after initialization?
# 5. Is name assigned after initialization?


func test_on_pre_and_post_setup():  # 1

	# Prerequisites (arrays so lambdas can modify them)
	var was_pre_setup_invoked := [false]
	var pre_setup_arg1 := [null]
	var was_post_setup_invoked := [false]
	var post_setup_arg1 := [null]


	# Perform Act
	var act := Act.new()
	act.on_pre_setup.connect(func(a):
		was_pre_setup_invoked[0] = true
		pre_setup_arg1[0] = a
	)
	act.on_post_setup.connect(func(a):
		was_post_setup_invoked[0] = true
		post_setup_arg1[0] = a
	)
	act.init("Test Act")


	# Assertions
	assert_true(was_pre_setup_invoked[0], "on_pre_setup not invoked!")
	assert_true(pre_setup_arg1[0] == act, "on_pre_setup first argument is invalid! Arg1=`" + str(pre_setup_arg1[0]) + "`")
	assert_true(was_post_setup_invoked[0], "on_post_setup not invoked!")
	assert_true(post_setup_arg1[0] == act, "on_post_setup first argument is invalid! Arg1=`" + str(pre_setup_arg1[0]) + "`")
func test_setup():  # 2

	# Perform Act
	var act := Utilities.SetupAct.new()
	act.init("Test Act")


	# Assertions
	assert_true(act.call_count == 1, "setup() not invoked exactly once! Call count=" + str(act.call_count))
func test_init_called_twice():  # 3

	# Prerequisites (arrays so lambdas can modify them)
	var pre_setup_count := [0]
	var post_setup_count := [0]

	# Perform Act
	var act := Act.new()
	act.on_pre_setup.connect(func(_a): pre_setup_count[0] += 1)
	act.on_post_setup.connect(func(_a): post_setup_count[0] += 1)
	act.init("Test Act")
	act.init("Test Act")


	# Assertions
	assert_true(pre_setup_count[0] == 1, "on_pre_setup invoked more than once despite calling init() twice! Count=" + str(pre_setup_count[0]))
	assert_true(post_setup_count[0] == 1, "on_post_setup invoked more than once despite calling init() twice! Count=" + str(post_setup_count[0]))
func test_theater_after_init():  # 4

	# Check if theater is invalid if not assigned in init
	var act1 := Act.new()
	act1.init("Test Act")
	var theater1 := act1.get_theater()


	# Check if theater is valid if assigned in init
	var valid_theater := Theater.new()
	add_child_autofree(valid_theater)
	var act2 := Act.new()
	act2.init("Test Act 2", valid_theater)
	var theater2 := act2.get_theater()


	# Assertions
	assert_true(theater1 == null, "Theater is not null despite not being passed to init()! Theater='" + str(theater1) + "'")
	assert_true(theater2 == valid_theater, "Theater is null despite being passed to init()! Theater='" + str(theater2) + "'")


	valid_theater.queue_free()
	await wait_process_frames(1)
func test_name_after_init():  # 5

	# Perform Act
	var act_name := "My Named Act"
	var act := Act.new()
	act.init(act_name)


	# Assertions
	assert_true(act.get_name() == act_name, "Name is invalid after init()! Name='" + act.get_name() + "' Original Name='" + act_name + "'")
