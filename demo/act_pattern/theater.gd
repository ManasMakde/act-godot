# v0.4.0-alpha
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


class_name Theater extends Node


# Public Signals
signal on_enable_changed(theater: Theater, new_enabled: bool)
signal on_act_status_change(theater: Theater, act: Act)


# Public Methods
func perform_all():

	# Copy over all acts
	_perform_acts.merge(_all_acts)


	# Perform all acts
	while(!_perform_acts.is_empty()):
		var act := _get_first(_perform_acts)
		_perform_acts.erase(act)
		act.perform()


	# Clear acts
	_perform_acts.clear()
func retry_all():

	# Copy over all acts
	_retry_acts.merge(_all_acts)


	# Retry all acts
	while(!_retry_acts.is_empty()):
		var act := _get_first(_retry_acts)
		_retry_acts.erase(act)
		act.retry()


	# Clear acts
	_retry_acts.clear()
func abort_all():

	# Copy over all acts
	_abort_acts.merge(_all_acts)


	# Abort all acts
	while(!_abort_acts.is_empty()):
		var act := _get_first(_abort_acts)
		_abort_acts.erase(act)
		act.abort()


	# Clear acts
	_abort_acts.clear()
func set_enabled(new_enabled: bool):

	# Return if reassigning same value
	if(new_enabled == _is_enabled):
		return


	# Assign new value
	var old_is_enabled := is_enabled()
	_is_enabled = new_enabled


	# Return if final value not changed
	var new_is_enabled := is_enabled()
	if(old_is_enabled == new_is_enabled):
		return


	# Abort all if disabled
	if(!new_is_enabled):
		abort_all()
		_cancel_all_perform_deferred()
		_cancel_all_retry_deferred()
		_cancel_all_abort_deferred()


	# Broadcast
	on_enable_changed.emit(self, new_is_enabled)
func has_act(act: Act) -> bool:
	return _all_acts.has(act)
func is_enabled() -> bool:
	return _is_enabled && is_inside_tree()
func are_any_performing() -> bool:
	return !_performing_acts.is_empty()
func get_all_performing_acts() -> Dictionary[Act, bool]:
	return _performing_acts
func get_all_acts() -> Dictionary[Act, bool]:
	return _all_acts


# Private Enums
enum Operation {
	PERFORM,
	RETRY,
	ABORT
}


# Private Properties
var _all_acts: Dictionary[Act, bool] = {}  # (Treat as HashSet)
var _performing_acts: Dictionary[Act, bool] = {}  # (Treat as HashSet)

var _perform_acts: Dictionary[Act, bool] = {}  # (Treat as HashSet)
var _retry_acts: Dictionary[Act, bool] = {}  # (Treat as HashSet)
var _abort_acts: Dictionary[Act, bool] = {}  # (Treat as HashSet)

var _perform_defer_acts: Dictionary[Act, Act.TickFlags] = {}
var _retry_defer_acts: Dictionary[Act, Act.TickFlags] = {}
var _abort_defer_acts: Dictionary[Act, Act.TickFlags] = {}
var _tick_acts: Dictionary[Act, bool] = {}  # (Treat as HashSet)

var _performing_defer_acts: Dictionary[Act, Act.TickFlags] = {}
var _retrying_defer_acts: Dictionary[Act, Act.TickFlags] = {}
var _aborting_defer_acts: Dictionary[Act, Act.TickFlags] = {}
var _ticking_acts: Dictionary[Act, bool] = {}  # (Treat as HashSet)

var _is_enabled := true


# Private Staging Methods
func _add_act(new_act: Act):

	# Return if null act
	if(new_act == null):
		return


	_all_acts[new_act] = true
func _remove_act(old_act: Act):

	# Return if null act
	if(old_act == null):
		return


	# Unstage everything
	_unstage_tick(old_act)
	_cancel_perform_deferred(old_act)
	_cancel_retry_deferred(old_act)
	_cancel_abort_deferred(old_act)
	_performing_acts.erase(old_act)
	_perform_acts.erase(old_act)
	_retry_acts.erase(old_act)
	_abort_acts.erase(old_act)
	_all_acts.erase(old_act)
func _act_status_change(act: Act):

	if(act.is_performing()):
		_performing_acts[act] = true
	else:
		_performing_acts.erase(act)

	on_act_status_change.emit(self, act)
func _perform_deferred(act: Act, flag: Act.TickFlags):

	# Return if invalid act or Invalid flag or Reassigning
	if(act == null || flag == Act.TickFlags.NONE || (_perform_defer_acts.has(act) && _perform_defer_acts[act] == flag)):
		return

	_perform_defer_acts[act] = flag
	_performing_defer_acts.erase(act)
func _retry_deferred(act: Act, flag: Act.TickFlags):

	# Return if invalid act or Invalid flag or Reassigning
	if(act == null || flag == Act.TickFlags.NONE || (_retry_defer_acts.has(act) && _retry_defer_acts[act] == flag)):
		return

	_retry_defer_acts[act] = flag
	_retrying_defer_acts.erase(act)
func _abort_deferred(act: Act, flag: Act.TickFlags):

	# Return if invalid act or Invalid flag or Reassigning
	if(act == null || flag == Act.TickFlags.NONE || (_abort_defer_acts.has(act) && _abort_defer_acts[act] == flag)):
		return

	_abort_defer_acts[act] = flag
	_aborting_defer_acts.erase(act)
func _cancel_perform_deferred(act: Act):

	if(act == null):
		return

	_perform_defer_acts.erase(act)
	_performing_defer_acts.erase(act)
func _cancel_retry_deferred(act: Act):

	if(act == null):
		return

	_retry_defer_acts.erase(act)
	_retrying_defer_acts.erase(act)
func _cancel_abort_deferred(act: Act):

	if(act == null):
		return

	_abort_defer_acts.erase(act)
	_aborting_defer_acts.erase(act)
func _cancel_all_perform_deferred():
	_perform_defer_acts.clear()
	_performing_defer_acts.clear()
func _cancel_all_retry_deferred():
	_retry_defer_acts.clear()
	_retrying_defer_acts.clear()
func _cancel_all_abort_deferred():
	_abort_defer_acts.clear()
	_aborting_defer_acts.clear()
func _stage_tick(act: Act):
	if(act == null || act.get_status() != Act.Status.TICKING):
		return

	_tick_acts[act] = true
func _unstage_tick(act: Act):
	if(act == null):
		return

	_tick_acts.erase(act)
	_ticking_acts.erase(act)


# Private Static Methods
static func _write_log(message: String):
	push_warning(message)
static func _get_first(collection: Dictionary) -> Act:
	for key in collection:
		return key

	return null
static func _tick_staged_acts(acts: Dictionary[Act, bool], ticking_acts: Dictionary[Act, bool], flag: Act.TickFlags):

	# Return if no acts to tick
	if(ticking_acts.is_empty()):
		return


	# Iterate and invoke ticks
	while(!ticking_acts.is_empty()):

		# Get act
		var act := _get_first(ticking_acts)
		ticking_acts.erase(act)
		acts[act] = true


		# Continue if cannot tick
		if(!act.can_tick(flag)):
			continue


		# Invoke tick
		if((flag & Act.TickFlags.TICK) != 0):
			act._tick_impl()
		elif((flag & Act.TickFlags.PHYSICS_TICK) != 0):
			act._physics_tick_impl()
static func _invoke_on_acts(acts: Dictionary[Act, Act.TickFlags], invoking_acts: Dictionary[Act, Act.TickFlags], operation: Operation, flag: Act.TickFlags):

	# Return if no acts to operate
	if(invoking_acts.is_empty()):
		return


	# Iterate and invoke operations
	while(!invoking_acts.is_empty()):

		# Get act
		var act := _get_first(invoking_acts)
		var act_flag: Act.TickFlags = invoking_acts[act]
		invoking_acts.erase(act)


		# Continue if not to invoke
		if((act_flag & flag) == 0):
			acts[act] = act_flag
			continue


		# Invoke operation
		if(operation == Operation.PERFORM):
			act.perform()
		elif(operation == Operation.RETRY):
			act.retry()
		elif(operation == Operation.ABORT):
			act.abort()


# Private Override Methods
func _process(_delta: float):

	# Tick all acts
	var tick_temp := _tick_acts  # Reference swap so no act can be readded
	_tick_acts = _ticking_acts
	_ticking_acts = tick_temp
	_tick_staged_acts(_tick_acts, _ticking_acts, Act.TickFlags.TICK)


	# Perform deferred
	var perform_temp := _perform_defer_acts  # Reference swap so no act can be readded
	_perform_defer_acts = _performing_defer_acts
	_performing_defer_acts = perform_temp
	_invoke_on_acts(_perform_defer_acts, _performing_defer_acts, Operation.PERFORM, Act.TickFlags.TICK)


	# Retry deferred
	var retry_temp := _retry_defer_acts  # Reference swap so no act can be readded
	_retry_defer_acts = _retrying_defer_acts
	_retrying_defer_acts = retry_temp
	_invoke_on_acts(_retry_defer_acts, _retrying_defer_acts, Operation.RETRY, Act.TickFlags.TICK)


	# Abort deferred
	var abort_temp := _abort_defer_acts  # Reference swap so no act can be readded
	_abort_defer_acts = _aborting_defer_acts
	_aborting_defer_acts = abort_temp
	_invoke_on_acts(_abort_defer_acts, _aborting_defer_acts, Operation.ABORT, Act.TickFlags.TICK)
func _physics_process(_delta: float):

	# Physics tick all acts
	var tick_temp := _tick_acts  # Reference swap so no act can be readded
	_tick_acts = _ticking_acts
	_ticking_acts = tick_temp
	_tick_staged_acts(_tick_acts, _ticking_acts, Act.TickFlags.PHYSICS_TICK)


	# Perform deferred
	var perform_temp := _perform_defer_acts  # Reference swap so no act can be readded
	_perform_defer_acts = _performing_defer_acts
	_performing_defer_acts = perform_temp
	_invoke_on_acts(_perform_defer_acts, _performing_defer_acts, Operation.PERFORM, Act.TickFlags.PHYSICS_TICK)


	# Retry deferred
	var retry_temp := _retry_defer_acts  # Reference swap so no act can be readded
	_retry_defer_acts = _retrying_defer_acts
	_retrying_defer_acts = retry_temp
	_invoke_on_acts(_retry_defer_acts, _retrying_defer_acts, Operation.RETRY, Act.TickFlags.PHYSICS_TICK)


	# Abort deferred
	var abort_temp := _abort_defer_acts  # Reference swap so no act can be readded
	_abort_defer_acts = _aborting_defer_acts
	_aborting_defer_acts = abort_temp
	_invoke_on_acts(_abort_defer_acts, _aborting_defer_acts, Operation.ABORT, Act.TickFlags.PHYSICS_TICK)
func _enter_tree():
	if(_is_enabled):
		on_enable_changed.emit(self, is_enabled())
func _exit_tree():
	abort_all()
	_cancel_all_perform_deferred()
	_cancel_all_retry_deferred()
	_cancel_all_abort_deferred()
	if(_is_enabled):
		on_enable_changed.emit(self, false)
func _notification(what: int):
	if(what == NOTIFICATION_PREDELETE):
		abort_all()
		_cancel_all_perform_deferred()
		_cancel_all_retry_deferred()
		_cancel_all_abort_deferred()
