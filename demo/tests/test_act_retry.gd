extends GutTest


# 1. Does retry outcome make the act retry perform?
# 2. Does retry() work externally?
# 3. Does retry cancel prologues?
# 4. Does retry not cancel epilogues?
# 5. Does retry() perform the act even if not performing?
# 6. Does failing to retry change the outcome to failure?


func test_retry_outcome():  # 1

	# Perform Act
	var act := Utilities.RetryAct.new()
	act.is_verbose = true
	act.retry_limit = 1
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(act.enter_call_count == 2, "enter() did not run again after internal retry! Call count=" + str(act.enter_call_count))
	assert_true(act.get_perform_count() == 2, "Act did not perform again after internal retry! Perform Count=" + str(act.get_perform_count()))
	assert_true(act.get_outcome() == Act.Outcome.SUCCESS, "Act did not end with success after retrying! Outcome=" + str(act.get_outcome()))
func test_retry_external():  # 2

	# Perform Act
	var act := Utilities.WaitInfiniAct.new()
	act.init("Test Act")
	act.perform()
	act.retry()


	# Assertions
	assert_true(act.get_perform_count() == 2, "Act did not perform again after calling retry() externally! Perform Count=" + str(act.get_perform_count()))
	assert_true(act.get_status() == Act.Status.ENTERING, "Act did not re enter after retrying! Status=" + str(act.get_status()))
func test_retry_cancels_prologues():  # 3

	# Perform Act
	var did_prologue := [false]  # Array so lambda can modify it
	var prologue_act := Utilities.ManualFinishAct.new()
	prologue_act.init("Prologue Act")
	var act := Utilities.WaitInfiniAct.new()
	act.prologue = func(_a):
		if(did_prologue[0]):
			return []
		did_prologue[0] = true
		return [[prologue_act]]
	act.init("Test Act")
	act.perform()
	act.retry()


	# Assertions
	assert_true(prologue_act.get_perform_count() == 1, "Prologue act did not exactly once! Perform Count=" + str(prologue_act.get_perform_count()))
	assert_true(prologue_act.get_outcome() == Act.Outcome.INTERRUPTED, "Prologue act was not interrupted after retry! Outcome=" + str(prologue_act.get_outcome()))
	assert_false(prologue_act.is_performing(), "Prologue act is still performing after retry cancelled it!")
	assert_true(act.get_status() == Act.Status.ENTERING, "Act did not skip cancelled prologue and enter! Status=" + str(act.get_status()))
func test_retry_does_not_cancel_epilogues():  # 4

	# Perform Act
	var prologue_act := Utilities.WaitInfiniAct.new()
	prologue_act.init("Prologue Act")
	var act := Utilities.WaitInfiniAct.new()
	act.prologue = func(_a): return [[prologue_act]]
	act.init("Test Act")
	act.perform()

	var status_before_retry := act.get_status()
	prologue_act.retry()
	var status_after_retry := act.get_status()


	# Assertions
	assert_true(status_before_retry == Act.Status.PROLOGUING, "Act did not wait on prologue before retry! Status=" + str(status_before_retry))
	assert_true(status_after_retry == Act.Status.PROLOGUING, "Act got cancelled after prologue retried! Status=" + str(status_after_retry))
	assert_true(act.is_performing(), "Act stopped being performing after prologue retried!")
func test_retry_performs_when_not_performing():  # 5

	# Perform Act
	var act := Utilities.EnterAct.new()
	act.init("Test Act")
	act.retry()


	# Assertions
	assert_true(act.get_perform_count() == 1, "Act did not perform after calling retry() while not performing! Perform Count=" + str(act.get_perform_count()))
	assert_true(act.call_count == 1, "enter() was not invoked after retry() while not performing! Call count=" + str(act.call_count))
func test_retry_failure_changes_outcome():  # 6

	# Perform Act
	var act := Utilities.RetryOnceThenFailAct.new()
	act.init("Test Act")
	act.perform()


	# Assertions
	assert_true(act.get_outcome() == Act.Outcome.FAILURE, "Outcome did not change to failure after failing to retry! Outcome=" + str(act.get_outcome()))
	assert_false(act.is_performing(), "Act is still performing despite failing to retry!")
