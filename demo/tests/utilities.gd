class_name Utilities extends GutTest


static func assert_chain_cleared(act: Act, prefix: String = "", suffix: String = ""):
	# var name = act.get_name()
	# assert_true(act._prologue_groups.size() == 0, prefix + name + " _prologue_groups not cleared" + suffix + "!")
	# assert_true(act._epilogue_groups.size() == 0, prefix + name + " _epilogue_groups not cleared" + suffix + "!")
	# assert_true(act._continue_epilogues.size() == 0, prefix + name + " _continue_epilogues not cleared" + suffix + "!")
	pass
static func assert_group_before(test: GutTest, order: Array, before_group: Array, after_group: Array, prefix: String = ""):
	for before in before_group:
		for after in after_group:
			var before_index := order.find(before)
			var after_index := order.find(after)
			test.assert_true(before_index >= 0 && after_index >= 0, prefix + before + " or " + after + " never executed! Output Order=[" + ", ".join(order) + "]")
			test.assert_true(before_index < after_index, prefix + before + " did not execute before " + after + "! Output Order=[" + ", ".join(order) + "]")


class SetupAct extends Act:
	var call_count := 0
	func _setup():
		call_count += 1
class CanPerformAct extends Act:
	var call_count := 0
	func _can_perform() -> bool:
		call_count += 1
		return super()
class EnterAct extends Act:
	var call_count := 0
	func _enter() -> Outcome:
		call_count += 1
		return super()
class TickAct extends Act:
	var call_count := 0
	func _setup():
		_tick_flags = TickFlags.TICK
	func _tick() -> Outcome:
		call_count += 1
		return Outcome.PENDING
class PhysicsTickAct extends Act:
	var call_count := 0
	func _setup():
		_tick_flags = TickFlags.PHYSICS_TICK
	func _physics_tick() -> Outcome:
		call_count += 1
		return Outcome.PENDING
class ExitAct extends Act:
	var call_count := 0
	func _exit():
		call_count += 1
class CleanupAct extends Act:
	var call_count := 0
	func _cleanup():
		call_count += 1
class WaitInfiniAct extends Act:
	func _enter() -> Outcome:
		return Outcome.PENDING
class ReperformableAct extends Act:
	func _setup():
		_can_reperform = true
class NonReperformableInfiAct extends Act:
	func _setup():
		_can_reperform = false

	func _enter() -> Outcome:
		return Outcome.PENDING
class ReperformableInfiAct extends Act:
	var override_tick_flag := TickFlags.NONE
	func _setup():
		_can_reperform = true
		_tick_flags = override_tick_flag
	func _enter() -> Outcome:
		return Outcome.PENDING
class FalseCanPerformAct extends Act:
	func _can_perform() -> bool:
		return false
	func _enter() -> Outcome:
		return Outcome.PENDING
class FailingAct extends Act:
	func _enter() -> Outcome:
		return Outcome.FAILURE
class SingleTickAct extends Act:
	func _setup():
		_tick_flags = TickFlags.TICK

	func _tick() -> Outcome:
		return Outcome.SUCCESS if get_tick_count() >= 1 else Outcome.PENDING
class ManualFinishAct extends Act:
	var can_reperform_override := false
	var override_tick_flags := TickFlags.NONE
	func manual_finish(outcome: Outcome = Outcome.SUCCESS):
		_finish(outcome)
	func _setup():
		_can_reperform = can_reperform_override
		_tick_flags = override_tick_flags
	func _enter() -> Outcome:
		return Outcome.PENDING
class NoneTickAct extends Act:
	func _setup():
		_tick_flags = TickFlags.NONE
class RetryAct extends Act:
	var enter_call_count := 0
	var retry_limit := 1
	func _enter() -> Outcome:
		enter_call_count += 1
		return Outcome.RETRY if enter_call_count <= retry_limit else Outcome.SUCCESS
class RetryOnceThenFailAct extends Act:
	var enter_call_count := 0
	func _enter() -> Outcome:
		enter_call_count += 1
		return Outcome.RETRY if enter_call_count == 1 else Outcome.SUCCESS
	func _can_perform() -> bool:
		return enter_call_count == 0  # Block retry attempt after first enter
class RetryingCheckAct extends Act:
	var retrying_in_setup := false
	var retrying_in_enter := false
	var retrying_in_tick := false
	var retrying_in_physics_tick := false
	var retrying_in_exit := false
	var retrying_in_cleanup := false


	func _setup():
		_can_reperform = true
		_tick_flags = (Act.TickFlags.TICK | Act.TickFlags.PHYSICS_TICK) as TickFlags
		retrying_in_setup = is_retrying()
	func _enter() -> Outcome:
		retrying_in_enter = is_retrying()
		return Outcome.PENDING
	func _tick() -> Outcome:
		retrying_in_tick = is_retrying()
		return Outcome.PENDING
	func _physics_tick() -> Outcome:
		retrying_in_physics_tick = is_retrying()
		return Outcome.PENDING
	func _exit():
		retrying_in_exit = is_retrying()
	func _cleanup():
		retrying_in_cleanup = is_retrying()
class PerformingCheckAct extends Act:
	var performing_in_setup := false
	var performing_in_enter := false
	var performing_in_tick := false
	var performing_in_physics_tick := false
	var performing_in_exit := false
	var performing_in_cleanup := false
	func force_finish(outcome: Outcome = Outcome.SUCCESS):
		_finish(outcome)


	func _setup():
		_tick_flags = (Act.TickFlags.TICK | Act.TickFlags.PHYSICS_TICK) as TickFlags
		performing_in_setup = is_performing()
	func _enter() -> Outcome:
		performing_in_enter = is_performing()
		return Outcome.PENDING
	func _tick() -> Outcome:
		performing_in_tick = is_performing()
		return Outcome.PENDING
	func _physics_tick() -> Outcome:
		performing_in_physics_tick = is_performing()
		return Outcome.PENDING
	func _exit():
		performing_in_exit = is_performing()
	func _cleanup():
		performing_in_cleanup = is_performing()
class OngoingCheckAct extends Act:
	var ongoing_in_setup := false
	var ongoing_in_enter := false
	var ongoing_in_tick := false
	var ongoing_in_physics_tick := false
	var ongoing_in_exit := false
	var ongoing_in_cleanup := false
	func force_finish(outcome: Outcome = Outcome.SUCCESS):
		_finish(outcome)


	func _setup():
		_tick_flags = (Act.TickFlags.TICK | Act.TickFlags.PHYSICS_TICK) as TickFlags
		ongoing_in_setup = is_ongoing()
	func _enter() -> Outcome:
		ongoing_in_enter = is_ongoing()
		return Outcome.PENDING
	func _tick() -> Outcome:
		ongoing_in_tick = is_ongoing()
		return Outcome.PENDING
	func _physics_tick() -> Outcome:
		ongoing_in_physics_tick = is_ongoing()
		return Outcome.PENDING
	func _exit():
		ongoing_in_exit = is_ongoing()
	func _cleanup():
		ongoing_in_cleanup = is_ongoing()
class StatusCheckAct extends Act:
	var status_in_setup := Status.NONE
	var status_in_enter := Status.NONE
	var status_in_tick := Status.NONE
	var status_in_physics_tick := Status.NONE
	var status_in_exit := Status.NONE
	var status_in_cleanup := Status.NONE
	func force_finish(outcome: Outcome = Outcome.SUCCESS):
		_finish(outcome)


	func _setup():
		_tick_flags = (Act.TickFlags.TICK | Act.TickFlags.PHYSICS_TICK) as TickFlags
		status_in_setup = get_status()
	func _enter() -> Outcome:
		status_in_enter = get_status()
		return Outcome.PENDING
	func _tick() -> Outcome:
		status_in_tick = get_status()
		return Outcome.PENDING
	func _physics_tick() -> Outcome:
		status_in_physics_tick = get_status()
		return Outcome.PENDING
	func _exit():
		status_in_exit = get_status()
	func _cleanup():
		status_in_cleanup = get_status()
class PrevStatusCheckAct extends Act:
	var prev_status_in_setup := Status.NONE
	var prev_status_in_enter := Status.NONE
	var prev_status_in_tick := Status.NONE
	var prev_status_in_physics_tick := Status.NONE
	var prev_status_in_exit := Status.NONE
	var prev_status_in_cleanup := Status.NONE
	func force_finish(outcome: Outcome = Outcome.SUCCESS):
		_finish(outcome)


	func _setup():
		_tick_flags = (Act.TickFlags.TICK | Act.TickFlags.PHYSICS_TICK) as TickFlags
		prev_status_in_setup = get_prev_status()
	func _enter() -> Outcome:
		prev_status_in_enter = get_prev_status()
		return Outcome.PENDING
	func _tick() -> Outcome:
		prev_status_in_tick = get_prev_status()
		return Outcome.PENDING
	func _physics_tick() -> Outcome:
		prev_status_in_physics_tick = get_prev_status()
		return Outcome.PENDING
	func _exit():
		prev_status_in_exit = get_prev_status()
	func _cleanup():
		prev_status_in_cleanup = get_prev_status()
class TickWaitAct extends Act:
	var ticks_to_wait := 1
	var _ticks_waited := 0
	func _setup():
		_tick_flags = TickFlags.TICK
	func _enter() -> Outcome:
		_ticks_waited = 0
		return Outcome.PENDING
	func _tick() -> Outcome:
		_ticks_waited += 1
		return Outcome.SUCCESS if _ticks_waited >= ticks_to_wait else Outcome.PENDING
