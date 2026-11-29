# v0.5.0-alpha
# 
# MIT License
#
# Copyright (c) 2025-present Manas Ravindra Makde
# 
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
# 
# The above copyright notice and this permission notice shall be included in all
# copies or substantial portions of the Software.
# 
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.


class_name Act extends Object


# Enums
enum TickFlags {
	NONE = 0,
	TICK = 1 << 0,
	PHYSICS_TICK = 1 << 1
}
enum Status {
	NONE,
	INITIALIZING,
	PROLOGUING,
	ENTERING,
	TICKING,
	EXITING,
	CONCLUDING,
	DEINITIALIZING
}
enum Outcome {
	NONE,
	INTERRUPTED,
	FAILURE,
	PENDING,
	SUCCESS,
	RETRY
}
enum BlockType {
	INTERRUPT,
	PERSISTENT
}


# Public
signal on_pre_setup(act: Act)
signal on_post_setup(act: Act)
signal on_pre_perform_req(act: Act)
signal on_post_perform_req(act: Act, will_perform: bool)
signal on_perform_start(act: Act)
signal on_pre_prologue(act: Act)
signal on_prologue_complete(act: Act, p_act: Act, p_outcome: Outcome)
signal on_post_prologue(act: Act)
signal on_pre_enter(act: Act)
signal on_post_enter(act: Act)
signal on_pre_tick(act: Act)
signal on_post_tick(act: Act)
signal on_pre_physics_tick(act: Act)
signal on_post_physics_tick(act: Act)
signal on_pre_exit(act: Act)
signal on_post_exit(act: Act)
signal on_perform_end(act: Act)
signal on_pre_cleanup(act: Act)
signal on_post_cleanup(act: Act)
signal on_enable_changed(act: Act, new_is_enabled: bool)
signal on_block_changed(act: Act, blocking_act: Act, block_type: BlockType, did_block: bool)

var condition := Callable()  # func(act: Act) -> bool
var prologue := Callable()  # func(act: Act) -> Array[Array[Act]]
var block := Callable()  # func(act: Act) -> Dictionary[Act, BlockType]
var is_verbose := false

func init(new_name: String = "", new_theater: Theater = null):
	_init_name = new_name
	_init_theater = new_theater
	_redirect(Status.INITIALIZING)
func deinit():
	abort()
	_redirect(Status.DEINITIALIZING)
func perform() -> bool:
	return _perform_impl()
func retry():
	if(is_performing()):
		_finish(Outcome.RETRY)
	else:
		perform()
func abort():
	_finish(Outcome.INTERRUPTED)
func perform_deferred(tick_flag: TickFlags = TickFlags.PHYSICS_TICK):

	# Warn if null theater
	if(_theater == null):
		_write_log("Cannot perform deferred, Assign a theater first!")
		return


	# Warn if theater disabled
	if(!_theater.is_enabled()):
		_write_log("Cannot perform deferred, Theater is disabled!")
		return

	_theater._perform_deferred(self, tick_flag)
func retry_deferred(tick_flag: TickFlags = TickFlags.PHYSICS_TICK):

	# Warn if null theater
	if(_theater == null):
		_write_log("Cannot retry deferred, Assign a theater first!")
		return


	# Warn if theater disabled
	if(!_theater.is_enabled()):
		_write_log("Cannot retry deferred, Theater is disabled!")
		return

	_theater._retry_deferred(self, tick_flag)
func abort_deferred(tick_flag: TickFlags = TickFlags.PHYSICS_TICK):

	# Warn if null theater
	if(_theater == null):
		_write_log("Cannot abort deferred, Assign a theater first!")
		return


	# Warn if theater disabled
	if(!_theater.is_enabled()):
		_write_log("Cannot abort deferred, Theater is disabled!")
		return

	_theater._abort_deferred(self, tick_flag)
func cancel_perform_deferred():

	# Warn if null theater provided
	if(_theater == null):
		_write_log("Cannot cancel perform deferred, Assign a theater first!")
		return

	_theater._cancel_perform_deferred(self)
func cancel_retry_deferred():

	# Warn if null theater provided
	if(_theater == null):
		_write_log("Cannot cancel retry deferred, Assign a theater first!")
		return

	_theater._cancel_retry_deferred(self)
func cancel_abort_deferred():

	# Warn if null theater provided
	if(_theater == null):
		_write_log("Cannot cancel abort deferred, Assign a theater first!")
		return

	_theater._cancel_abort_deferred(self)
func set_enabled(new_is_enabled: bool):

	# Return if trying to reassign
	if(new_is_enabled == _is_enabled):
		return


	# Assign new value
	_is_enabled = new_is_enabled


	# Interrupt act if ongoing
	if(!new_is_enabled):
		_finish(Outcome.INTERRUPTED)


	# Broadcast enabled disabled
	on_enable_changed.emit(self, _is_enabled)
func is_performing() -> bool:
	return _status != Status.INITIALIZING && _status != Status.DEINITIALIZING && _status != Status.NONE
func is_ongoing() -> bool:
	return _status != Status.INITIALIZING && _status != Status.DEINITIALIZING && _status != Status.NONE && _status != Status.PROLOGUING
func is_retrying() -> bool:
	return _is_retrying
func is_enabled() -> bool:
	return _is_enabled
func is_blocked() -> bool:
	return !_blocked_by_acts.is_empty()
func is_blocked_by(by_act: Act) -> bool:
	return _blocked_by_acts.has(by_act)
func has_initialized() -> bool:
	return _has_initialized
func can_tick(type: int = TickFlags.TICK | TickFlags.PHYSICS_TICK) -> bool:
	return (_tick_flags & type) != 0
func get_name() -> String:
	return _name
func get_status() -> Status:
	return _status
func get_prev_status() -> Status:
	return _prev_status
func get_outcome() -> Outcome:
	return _outcome
func get_tick_flags() -> TickFlags:
	return _tick_flags
func get_blocked_by_acts() -> Dictionary[Act, bool]:
	return _blocked_by_acts
func get_acts_to_block() -> Dictionary[Act, BlockType]:
	return _acts_to_block
func get_perform_count() -> int:
	return _perform_count
func get_tick_count() -> int:
	return _tick_count
func get_physics_tick_count() -> int:
	return _physics_tick_count
func get_lifetime_perform_count() -> int:
	return _lifetime_perform_count
func get_lifetime_tick_count() -> int:
	return _lifetime_tick_count
func get_lifetime_physics_tick_count() -> int:
	return _lifetime_physics_tick_count
func get_theater() -> Theater:
	return _theater


# Protected
var _name := ""
var _can_reperform := false
var _tick_flags := TickFlags.NONE

func _setup():
	pass
func _can_perform() -> bool:
	return true
func _enter() -> Outcome:
	return Outcome.PENDING if _tick_flags != TickFlags.NONE else Outcome.SUCCESS
func _tick() -> Outcome:
	return Outcome.SUCCESS
func _physics_tick() -> Outcome:
	return Outcome.SUCCESS
func _exit():
	pass
func _cleanup():
	pass
func _finish(new_outcome: Outcome = Outcome.SUCCESS):
	_redirect(Status.CONCLUDING if _status == Status.PROLOGUING else Status.EXITING, new_outcome)
func _block_self(by_act: Act, block_type: BlockType):

	# Return incase null act
	if(by_act == null):
		_write_log("Cannot block, null act provided!")
		return


	# Return if already blocked
	if(_blocked_by_acts.has(by_act)):
		return


	# Add to blocked by list if persistent
	if(block_type == BlockType.PERSISTENT):
		_blocked_by_acts[by_act] = true


	# Finish interrupted incase performing
	_finish(Outcome.INTERRUPTED)


	# Broadcast blocked
	on_block_changed.emit(self, by_act, block_type, true)
func _unblock_self(by_act: Act):

	# Return incase null act
	if(by_act == null):
		_write_log("Cannot unblock, null act provided!")
		return


	# Return if not currently blocked by act
	if(!_blocked_by_acts.has(by_act)):
		return


	# Persistent unblocking
	_blocked_by_acts.erase(by_act)


	# Broadcast unblocked
	on_block_changed.emit(self, by_act, BlockType.PERSISTENT, false)
func _block_others():

	# Return if no block assigned
	if(block.is_null()):
		return


	# Get acts to block
	_acts_to_block.clear()
	var block_out = block.call(self)
	if(block_out == null):
		return
	_acts_to_block.assign(block_out)


	# Iterate and block others
	var curr_lifetime_perform_count := _lifetime_perform_count
	for act in _acts_to_block:
		if(act == self):
			continue

		act._block_self(self, _acts_to_block[act])
		if(_status != Status.PROLOGUING || curr_lifetime_perform_count != _lifetime_perform_count): return  # Guard
func _unblock_others():

	# Return if nothing to unblock
	if(_acts_to_block.is_empty()):
		return


	# Iterate and unblock others
	for act in _acts_to_block:
		if(act == self):
			continue

		act._unblock_self(self)


	# Reset acts to block
	_acts_to_block.clear()
func _write_log(message: String):

	if(!is_verbose):
		return

	Theater._write_log("[" + _name + "] " + message)


# Private
var _theater: Theater = null
var _status := Status.NONE
var _prev_status := Status.NONE
var _outcome := Outcome.NONE

var _init_name := ""
var _init_theater: Theater = null
var _has_initialized := false
var _is_enabled := true
var _is_retrying := false

var _acts_to_block: Dictionary[Act, BlockType] = {}
var _blocked_by_acts: Dictionary[Act, bool] = {}  # (Treat as HashSet)

var _requested_by: Dictionary[Act, bool] = {}  # (Key: head_act, Value: did_complete)
var _prologue_groups: Dictionary[Act, Array] = {}  # (Key: head_act)
var _epilogue_groups: Dictionary = {}  # (Key: head_act)
var _continue_epilogues: Array[Act] = []
var _epilogue_outcomes: Dictionary[Act, Outcome] = {}

var _has_mod_request := false
var _has_mod_prologues := false

var _perform_count := 0
var _tick_count := 0
var _physics_tick_count := 0

var _lifetime_perform_count := 0
var _lifetime_tick_count := 0
var _lifetime_physics_tick_count := 0

static func _build_prologue_chain(of_act: Act) -> bool:

	# Return if no prologue assigned
	if(of_act.prologue.is_null()):
		return true


	# Return if null
	var prologue_out = of_act.prologue.call(of_act)
	if(prologue_out == null):
		of_act._write_log("Cannot build prologue chain, prologue returned null!")
		return false


	# Return if any null in prologue
	var is_empty := true
	var last_group_index := -1
	for i in range(prologue_out.size() - 1, -1, -1):

		# Return if any null
		var p_array = prologue_out[i]
		if(p_array == null || p_array.has(null)):
			of_act._write_log("Failed to build prologue chain, List of index " + str(i) + " contains a null!")
			return false


		# Skip if empty list
		if(p_array.size() != 0):
			is_empty = false
			last_group_index = i


	# Return if prologue
	if(is_empty):
		return true


	# Create chain
	var prev_array = null
	for i in range(prologue_out.size() - 1, -1, -1):

		# Skip empty lists
		var p_array: Array = prologue_out[i]
		if(p_array.size() == 0):
			continue


		# Link self
		if(prev_array == null):
			of_act._prologue_groups[of_act] = p_array


		# Link prologues
		var prev_count: int = prev_array.size() if prev_array != null else 0
		for j in range(prev_count):
			var prev_act: Act = prev_array[j]
			if(!prev_act._prologue_groups.has(of_act)):
				prev_act._prologue_groups[of_act] = p_array


		# Link epilogues
		for j in range(p_array.size()):

			# Return if already past prologuing phase
			var p_act: Act = p_array[j]
			if(p_act.is_ongoing() && i != last_group_index):
				of_act._write_log("Failed to build prologue chain, Prologue " + p_act.get_name() + " in list " + str(i) + " index " + str(j) + " is already past prologuing!")
				_clear_prologue_chain(of_act)
				return false


			# Skip if already added
			if(p_act._epilogue_groups.has(of_act)):
				continue


			p_act._epilogue_groups[of_act] = prev_array


		# Store previous array
		prev_array = p_array


	# Add self to request
	of_act._requested_by[of_act] = false


	return true
static func _clear_prologue_chain(of_act: Act):

	# Return if no self prologues
	if(!of_act._prologue_groups.has(of_act)):
		return


	# Remove self from request
	of_act._requested_by.erase(of_act)


	# Store and unlink self
	var p_array = of_act._prologue_groups[of_act]
	of_act._prologue_groups.erase(of_act)


	# Iterate through groups
	while(p_array != null):

		# Iterate through prologues of groups
		var next_array = null
		for p_act: Act in p_array:

			# Get next group
			if(next_array == null && p_act._prologue_groups.has(of_act)):
				next_array = p_act._prologue_groups[of_act]


			# Unlink prologue, epilogue & request
			p_act._prologue_groups.erase(of_act)
			p_act._epilogue_groups.erase(of_act)
			p_act._requested_by.erase(of_act)

			p_act._has_mod_prologues = true
			p_act._has_mod_request = true


		# Move onto next
		p_array = next_array
static func _are_prologues_completed(of_act: Act) -> bool:

	# Iterate over all prologues of requested
	for head_act in of_act._requested_by:

		# Skip if no prologues for head
		if(!of_act._prologue_groups.has(head_act)):
			continue


		# Return false if any not completed
		var prologues: Array = of_act._prologue_groups[head_act]
		for p_act: Act in prologues:
			if(!p_act._requested_by.has(head_act) || !p_act._requested_by[head_act]):
				return false


	return true
static func _finish_prologues(of_act: Act, self_only: bool = false):

	# Return if no self prologues
	if(self_only && !of_act._prologue_groups.has(of_act)):
		return


	# Reset mod flag
	of_act._has_mod_prologues = false


	# Iterate prologues
	var p_outcome := Outcome.INTERRUPTED if of_act._outcome == Outcome.RETRY else of_act._outcome
	for head_act in of_act._prologue_groups:

		# Skip if self only
		if(self_only && head_act != of_act):
			continue


		# Finish prologues of requested
		var prologues: Array = of_act._prologue_groups[head_act]
		for p_act: Act in prologues:

			# Skip if not requested or has already completed request
			if(!p_act._requested_by.has(head_act) || p_act._requested_by[head_act]):
				continue

			p_act._finish(p_outcome)


		# Restart if prologues modified
		if(of_act._has_mod_prologues):
			_finish_prologues(of_act, self_only)
			return
static func _shift_epilogues(of_act: Act):

	for head_act in of_act._requested_by:

		# Skip if already completed
		var did_complete: bool = of_act._requested_by[head_act]
		if(did_complete):
			continue


		# Add head itself
		var e_array = of_act._epilogue_groups[head_act]
		if(e_array == null):
			if(of_act._epilogue_outcomes.has(head_act)):
				continue

			of_act._continue_epilogues.append(head_act)
			of_act._epilogue_outcomes[head_act] = of_act._outcome

			continue


		# Add epilogues
		for e_act: Act in e_array:
			if(of_act._epilogue_outcomes.has(e_act)):
				continue

			of_act._continue_epilogues.append(e_act)
			of_act._epilogue_outcomes[e_act] = of_act._outcome

func _set_status(new_status: Status):

	# Return if reassigning same status
	if(new_status == _status):
		return


	# Store previous status & Assign new
	_prev_status = _status
	_status = new_status


	# Let theater know act status has changed
	if(_theater != null):
		_theater._act_status_change(self)
func _can_perform_impl(new_is_retrying: bool = false) -> bool:

	# Return if in between initialization
	if(_status == Status.INITIALIZING || _status == Status.DEINITIALIZING):
		_write_log("Cannot perform, act is in between initializing or deinitializing!")
		return false


	# Return if exiting or concluding
	if(!new_is_retrying && (_status == Status.EXITING || _status == Status.CONCLUDING)):
		_write_log("Cannot perform, act is between exiting or concluding!")
		return false


	# Return if disabled
	if(!_is_enabled):
		_write_log("Cannot perform, act is disabled!")
		return false


	# Return if theater is disabled
	if(_theater != null && !_theater.is_enabled()):
		_write_log("Cannot perform, theater is disabled!")
		return false


	# Return if blocked
	if(is_blocked()):
		_write_log("Cannot perform, act is blocked!")
		return false


	# Return if already performing
	if(!new_is_retrying && !_can_reperform && is_performing()):
		_write_log("Cannot perform, act is performing!")
		return false


	# Return if any external condition is false
	if(!condition.is_null() && !condition.call(self)):
		return false


	return _can_perform()
func _perform_impl(new_is_retrying: bool = false) -> bool:

	# Store retrying status
	var was_retrying := _is_retrying
	_is_retrying = new_is_retrying


	# Broadcast pre & post perform requested
	on_pre_perform_req.emit(self)
	var will_perform := _can_perform_impl(new_is_retrying)
	on_post_perform_req.emit(self, will_perform)


	# Return if perform condition failed
	if(!will_perform):
		_is_retrying = was_retrying
		return false


	# Finish if in between performing
	_finish(Outcome.INTERRUPTED)


	# Increment perform count & lifetime perform count
	_perform_count += 1
	_lifetime_perform_count += 1


	# Start prologuing
	_redirect(Status.PROLOGUING, Outcome.RETRY if new_is_retrying else Outcome.PENDING)


	return true
func _prologue_impl():

	# Guard
	if(_status != Status.PROLOGUING):
		return


	# Broadcast performing started
	var curr_lifetime_perform_count := _lifetime_perform_count
	on_perform_start.emit(self)
	if(_status != Status.PROLOGUING || curr_lifetime_perform_count != _lifetime_perform_count): return  # Guard


	# Create chain
	if(!_build_prologue_chain(self)):
		_redirect(Status.CONCLUDING, Outcome.FAILURE)
		return
	if(_status != Status.PROLOGUING || curr_lifetime_perform_count != _lifetime_perform_count): return


	# Block all other acts
	_block_others()
	if(_status != Status.PROLOGUING || curr_lifetime_perform_count != _lifetime_perform_count): return


	# Skip if no act requested prologues
	if(_requested_by.is_empty()):
		_redirect(Status.ENTERING)  # Intentionally before pre prologue signal
		return


	# Broadcast pre prologue
	on_pre_prologue.emit(self)
	if(_status != Status.PROLOGUING || curr_lifetime_perform_count != _lifetime_perform_count): return


	# Perform all prologues
	_perform_prologues()
func _perform_prologues():

	# Guard
	if(_status != Status.PROLOGUING):
		return


	# Save life time count & Reset modified request
	var curr_lifetime_perform_count := _lifetime_perform_count
	_has_mod_request = false
	_has_mod_prologues = false


	# Iterate all head acts
	for head_act in _requested_by:

		# Skip if no prologues
		if(!_prologue_groups.has(head_act)):
			continue


		# Iterate all prologue acts of head
		var prologues: Array = _prologue_groups[head_act]
		for p_act: Act in prologues:
			var did_perform := true
			if(p_act._requested_by.has(head_act)):  # Skip if already performed
				pass
			elif(p_act.is_performing()):  # Cascade if already performing
				p_act._requested_by[head_act] = false
				p_act._perform_prologues()
				p_act._has_mod_request = true
			else:  # Perform
				p_act._has_mod_request = true
				p_act._requested_by[head_act] = false
				did_perform = p_act._perform_impl()


			# Guard
			if(_status != Status.PROLOGUING || curr_lifetime_perform_count != _lifetime_perform_count): return


			# Fail if prologue could not perform
			if(!did_perform):
				_redirect(Status.CONCLUDING, Outcome.FAILURE)
				return


			# Break if prologue modified
			if(_has_mod_prologues):
				_perform_prologues()
				return


			# Break if request modified
			if(_has_mod_request):
				return


	# Try entering
	_continue_prologue(self, Outcome.SUCCESS)
	if(_status != Status.PROLOGUING || curr_lifetime_perform_count != _lifetime_perform_count): return  # Guard
func _continue_prologue(p_act: Act, p_outcome: Outcome):

	# Guard
	if(_status != Status.PROLOGUING):
		return


	# Save life time count
	var curr_lifetime_perform_count := _lifetime_perform_count


	# Broadcast prologue completed
	if(p_act != self):
		on_prologue_complete.emit(self, p_act, p_outcome)
		if(_status != Status.PROLOGUING || curr_lifetime_perform_count != _lifetime_perform_count): return  # Guard


	# Conclude if prologue act did not succeed
	if(p_outcome != Outcome.SUCCESS):
		_redirect(Status.CONCLUDING, p_outcome)
		return


	# Wait for all prologues to complete
	if(!_are_prologues_completed(self)):
		return


	# Broadcast post prologue
	on_post_prologue.emit(self)
	if(_status != Status.PROLOGUING || curr_lifetime_perform_count != _lifetime_perform_count): return  # Guard


	# Redirect to enter
	_redirect(Status.ENTERING)
func _enter_impl():

	# Guard
	if(_status != Status.ENTERING):
		return


	# Broadcast pre enter
	var curr_lifetime_perform_count := _lifetime_perform_count
	on_pre_enter.emit(self)
	if(_status != Status.ENTERING || curr_lifetime_perform_count != _lifetime_perform_count): return  # Guard


	# Core enter
	var new_outcome := _enter()
	if(_status != Status.ENTERING || curr_lifetime_perform_count != _lifetime_perform_count): return  # Guard


	# Broadcast post enter
	on_post_enter.emit(self)
	if(_status != Status.ENTERING || curr_lifetime_perform_count != _lifetime_perform_count): return  # Guard


	# Redirect to exit
	if(new_outcome != Outcome.PENDING):
		_redirect(Status.EXITING, new_outcome)
		return


	# Return if no ticking
	if(_tick_flags == TickFlags.NONE):
		return


	# Return if no theater assigned for ticking
	if(_theater == null):
		_write_log("Cannot tick, Assign a theater first!")
		return


	# Redirect to ticking
	_redirect(Status.TICKING)
func _tick_impl():

	# Guard
	if(_status != Status.TICKING):
		return


	# Increment tick count
	_tick_count += 1
	_lifetime_tick_count += 1


	# Save life time count
	var curr_lifetime_perform_count := _lifetime_perform_count


	# Broadcast pre tick
	on_pre_tick.emit(self)
	if(_status != Status.TICKING || curr_lifetime_perform_count != _lifetime_perform_count): return  # Guard


	# Core tick
	var new_outcome := _tick()
	if(_status != Status.TICKING || curr_lifetime_perform_count != _lifetime_perform_count): return  # Guard


	# Broadcast post tick
	on_post_tick.emit(self)
	if(_status != Status.TICKING || curr_lifetime_perform_count != _lifetime_perform_count): return  # Guard


	# Check if exit was requested
	if(new_outcome != Outcome.PENDING):
		_redirect(Status.EXITING, new_outcome)
func _physics_tick_impl():

	# Guard
	if(_status != Status.TICKING):
		return


	# Increment physics tick count
	_physics_tick_count += 1
	_lifetime_physics_tick_count += 1


	# Save life time count
	var curr_lifetime_perform_count := _lifetime_perform_count


	# Broadcast pre physics tick
	on_pre_physics_tick.emit(self)
	if(_status != Status.TICKING || curr_lifetime_perform_count != _lifetime_perform_count): return  # Guard


	# Core tick
	var new_outcome := _physics_tick()
	if(_status != Status.TICKING || curr_lifetime_perform_count != _lifetime_perform_count): return  # Guard


	# Broadcast post physics tick
	on_post_physics_tick.emit(self)
	if(_status != Status.TICKING || curr_lifetime_perform_count != _lifetime_perform_count): return  # Guard


	# Check if exit was requested
	if(new_outcome != Outcome.PENDING):
		_redirect(Status.EXITING, new_outcome)
func _exit_impl():

	# Stop ticking
	if(_theater != null):
		_theater._unstage_tick(self)


	# Broadcast pre exit
	on_pre_exit.emit(self)


	# Core exit
	_exit()


	# Broadcast post exit
	on_post_exit.emit(self)


	# Redirect to concluding
	_redirect(Status.CONCLUDING)
func _concluding_impl():

	# Finish self prologues
	_finish_prologues(self, true)


	# Clear chain this act created
	_clear_prologue_chain(self)


	# Unblock all other acts
	_unblock_others()


	# Retry
	if(_outcome == Outcome.RETRY):

		# Retry performing
		if(_perform_impl(true)):
			return


		# Change outcome to failure
		_outcome = Outcome.FAILURE


	# Finish all other prologues
	_finish_prologues(self)


	# Shift all epilogues
	_shift_epilogues(self)


	# Mark requests as completed
	for head in _epilogue_groups:
		if(_requested_by.has(head)):
			_requested_by[head] = true


	# Redirect to None
	_redirect(Status.NONE)
func _redirect(new_status: Status, new_outcome: Outcome = Outcome.PENDING):

	# None/Retrying Conclude -> prologue
	if((_status == Status.NONE || (_status == Status.CONCLUDING && new_outcome == Outcome.RETRY)) && new_status == Status.PROLOGUING):
		_outcome = Outcome.PENDING
		_set_status(Status.PROLOGUING)
		_prologue_impl()

	# Prologue -> Enter
	elif(_status == Status.PROLOGUING && new_status == Status.ENTERING):
		_set_status(Status.ENTERING)
		_enter_impl()

	# Enter -> Tick
	elif(_status == Status.ENTERING && new_status == Status.TICKING):
		_set_status(Status.TICKING)
		_theater._stage_tick(self)

	# Enter/Tick -> Exit
	elif((_status == Status.ENTERING || _status == Status.TICKING) && new_status == Status.EXITING):
		_outcome = new_outcome
		_set_status(Status.EXITING)
		_exit_impl()

	# Prologue/Exit -> Conclude
	elif((_status == Status.PROLOGUING || _status == Status.EXITING) && new_status == Status.CONCLUDING):
		_outcome = new_outcome if _status == Status.PROLOGUING else _outcome
		_set_status(Status.CONCLUDING)
		_concluding_impl()

	# Conclude -> None
	elif(_status == Status.CONCLUDING && new_status == Status.NONE):
		_set_status(Status.NONE)
		_is_retrying = false


		# Broadcast perform end
		on_perform_end.emit(self)


		# Continue all epilogues
		while(!_continue_epilogues.is_empty()):
			var last_index := _continue_epilogues.size() - 1
			var e_act := _continue_epilogues[last_index]
			var e_outcome := _epilogue_outcomes[e_act]
			_continue_epilogues.remove_at(last_index)
			_epilogue_outcomes.erase(e_act)
			e_act._continue_prologue(self, e_outcome)



	# None -> Initialize
	elif(_status == Status.NONE && new_status == Status.INITIALIZING && !_has_initialized):
		_set_status(Status.INITIALIZING)


		# Assign new name
		if(_init_name != ""):
			_name = _init_name


		# Assign new owning theater
		if(_init_theater != null):
			_theater = _init_theater
			_theater._add_act(self)


		# Broadcast pre setup
		on_pre_setup.emit(self)


		# Core setup
		_setup()


		# Mark as initialized
		_has_initialized = true


		# Reset status
		_set_status(Status.NONE)


		# Broadcast post setup
		on_post_setup.emit(self)

	# None -> Deinitialize
	elif(_status == Status.NONE && new_status == Status.DEINITIALIZING && _has_initialized):
		_set_status(Status.DEINITIALIZING)


		# Broadcast pre cleanup
		on_pre_cleanup.emit(self)


		# Core cleanup
		_cleanup()


		# Unassign owning theater
		if(_theater != null):
			_theater._remove_act(self)


		# Reset all
		condition = Callable()
		prologue = Callable()
		block = Callable()
		_name = ""
		_theater = null
		_outcome = Outcome.NONE

		_has_initialized = false
		_is_retrying = false

		_acts_to_block.clear()

		_has_mod_request = false
		_has_mod_prologues = false

		_perform_count = 0
		_tick_count = 0
		_physics_tick_count = 0


		# Reset status
		_set_status(Status.NONE)


		# Broadcast post cleanup
		on_post_cleanup.emit(self)
func _to_string() -> String: 
	return _name # For easier debugging in editor
