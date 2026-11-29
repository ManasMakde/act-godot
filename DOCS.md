# 🎭 Act Godot Documentation v0.5.0-alpha

## ⚙️ Act Class

| Enums   | Constants |
|---------|----------|
| [TickFlags](#tickflags) | `NONE`, `TICK`, `PHYSICS_TICK` |
| [Status](#status) | `NONE`, `INITIALIZING`, `PROLOGUING`, `ENTERING`, `TICKING`, `EXITING`, `CONCLUDING`, `DEINITIALIZING` |
| [Outcome](#outcome) | `NONE`, `INTERRUPTED`, `FAILURE`, `PENDING`, `SUCCESS`, `RETRY` |
| [BlockType](#blocktype) | `INTERRUPT`, `PERSISTENT` |


| Signature    | Signals |
|--------------|-------|
| \(act: Act\) | [on_pre_setup](#on_pre_setup) |
| \(act: Act\) | [on_post_setup](#on_post_setup) |
| \(act: Act\) | [on_pre_perform_req](#on_pre_perform_req) |
| \(act: Act,<br> will_perform: bool\) | [on_post_perform_req](#on_post_perform_req) |
| \(act: Act\) | [on_perform_start](#on_perform_start_act) |
| \(act: Act\) | [on_pre_prologue](#on_pre_prologue) |
| \(act: Act,<br> p_act: Act,<br> p_outcome: [Outcome](#outcome)\) | [on_prologue_complete](#on_prologue_complete) |
| \(act: Act\) | [on_post_prologue](#on_post_prologue) |
| \(act: Act\) | [on_pre_enter](#on_pre_enter) |
| \(act: Act\) | [on_post_enter](#on_post_enter) |
| \(act: Act\) | [on_pre_tick](#on_pre_tick) |
| \(act: Act\) | [on_post_tick](#on_post_tick) |
| \(act: Act\) | [on_pre_physics_tick](#on_pre_physics_tick) |
| \(act: Act\) | [on_post_physics_tick](#on_post_physics_tick) |
| \(act: Act\) | [on_pre_exit](#on_pre_exit) |
| \(act: Act\) | [on_post_exit](#on_post_exit) |
| \(act: Act\) | [on_perform_end](#on_perform_end_act) |
| \(act: Act\) | [on_pre_cleanup](#on_pre_cleanup) |
| \(act: Act\) | [on_post_cleanup](#on_post_cleanup) |
| \(act: Act,<br> new_is_enabled: bool\) | [on_enable_changed](#on_enable_changed) |
| \(act: Act,<br> blocking_act: Act,<br> block_type: [BlockType](#blocktype),<br>did_block: bool\) | [on_block_changed](#on_block_changed) |


| Access | Type | Properties |
|--------|------|--------------|
| public | Callable | [condition](#condition) |
| public | Callable | [prologue](#prologue) |
| public | Callable | [block](#block) |
| public | bool | [is_verbose](#is_verbose) |
| protected | String | [_name](#_name) |
| protected | bool | [_can_reperform](#_can_reperform) |
| protected | [TickFlags](#tickflags) | [_tick_flags](#_tick_flags) |


| Access | Type | Methods |
|--------|------|--------------|
| public | void | [init](#init)(new_name := "", new_theater: Theater = null) |
| public | void | [deinit](#deinit)() |
| public | bool | [perform](#perform)() |
| public | void | [retry](#retry)() |
| public | void | [abort](#abort)() |
| public | void | [perform_deferred](#perform_deferred)(tick_flag := [TickFlags](#tickflags).PHYSICS_TICK) |
| public | void | [retry_deferred](#retry_deferred)(tick_flag := [TickFlags](#tickflags).PHYSICS_TICK) |
| public | void | [abort_deferred](#abort_deferred)(tick_flag := [TickFlags](#tickflags).PHYSICS_TICK) |
| public | void | [cancel_perform_deferred](#cancel_perform_deferred)() |
| public | void | [cancel_retry_deferred](#cancel_retry_deferred)() |
| public | void | [cancel_abort_deferred](#cancel_abort_deferred)() |
| public | void | [set_enabled](#set_enabled)(new_is_enabled: bool) |
| public | bool | [is_performing](#is_performing)() |
| public | bool | [is_ongoing](#is_ongoing)() |
| public | bool | [is_retrying](#is_retrying)() |
| public | bool | [is_enabled](#is_enabled)() |
| public | bool | [is_blocked](#is_blocked)() |
| public | bool | [is_blocked_by](#is_blocked_by)(by_act: Act) |
| public | bool | [has_initialized](#has_initialized)() |
| public | bool | [can_tick](#can_tick)(type := [TickFlags](#tickflags).TICK \| [TickFlags](#tickflags).PHYSICS_TICK) |
| public | String | [get_name](#get_name)() |
| public | [Status](#status) | [get_status](#get_status)() |
| public | [Status](#status) | [get_prev_status](#get_prev_status)() |
| public | [Outcome](#outcome) | [get_outcome](#get_outcome)() |
| public | [TickFlags](#tickflags) | [get_tick_flags](#get_tick_flags)() |
| public | Dictionary[Act, bool] | [get_blocked_by_acts](#get_blocked_by_acts)() |
| public | Dictionary[Act, [BlockType](#blocktype)] | [get_acts_to_block](#get_acts_to_block)() |
| public | int | [get_perform_count](#get_perform_count)() |
| public | int | [get_tick_count](#get_tick_count)() |
| public | int | [get_physics_tick_count](#get_physics_tick_count)() |
| public | int | [get_lifetime_perform_count](#get_lifetime_perform_count)() |
| public | int | [get_lifetime_tick_count](#get_lifetime_tick_count)() |
| public | int | [get_lifetime_physics_tick_count](#get_lifetime_physics_tick_count)() |
| public | Theater | [get_theater](#get_theater)() |
| protected | void | [_setup](#_setup)() <abbr title="">Virtual</abbr> |
| protected | bool | [_can_perform](#_can_perform)() <abbr title="">Virtual</abbr> |
| protected | [Outcome](#outcome) | [_enter](#_enter)() <abbr title="">Virtual</abbr> |
| protected | [Outcome](#outcome) | [_tick](#_tick)() <abbr title="">Virtual</abbr> |
| protected | [Outcome](#outcome) | [_physics_tick](#_physics_tick)() <abbr title="">Virtual</abbr> |
| protected | void | [_exit](#_exit)() <abbr title="">Virtual</abbr> |
| protected | void | [_cleanup](#_cleanup)() <abbr title="">Virtual</abbr> |
| protected | void | [_finish](#_finish)(new_outcome := [Outcome](#outcome).SUCCESS) |
| protected | void | [_block_self](#_block_self)(by_act: Act, block_type: [BlockType](#blocktype)) <abbr title="">Virtual</abbr> |
| protected | void | [_unblock_self](#_unblock_self)(by_act: Act) <abbr title="">Virtual</abbr> |
| protected | void | [_block_others](#_block_others)() <abbr title="">Virtual</abbr> |
| protected | void | [_unblock_others](#_unblock_others)() <abbr title="">Virtual</abbr> |
| protected | void | [_write_log](#_write_log)(message: String) <abbr title="">Virtual</abbr> |


<br/>


## ⚙️ Theater Class

| Signature    | Signals |
|--------------|-------|
| \(theater: Theater,<br> new_enabled: bool\) | [on_enable_changed](#on_enable_changed_theater) |
| \(theater: Theater,<br> act: Act\) | [on_act_status_change](#on_act_status_change) |


| Access | Type | Methods |
|--------|------|--------------|
| public | void | [perform_all](#perform_all)() |
| public | void | [retry_all](#retry_all)() |
| public | void | [abort_all](#abort_all)() |
| public | void | [set_enabled](#set_enabled_theater)(new_enabled: bool) |
| public | bool | [has_act](#has_act)(act: Act) |
| public | bool | [is_enabled](#is_enabled_theater)() |
| public | bool | [are_any_performing](#are_any_performing)() |
| public | Dictionary[Act, bool] | [get_all_performing_acts](#get_all_performing_acts)() |
| public | Dictionary[Act, bool] | [get_all_acts](#get_all_acts)() |


<br/>


## 📖 Act Descriptions

### <a id="tickflags"></a> enum TickFlags
- `NONE`: Indicates no ticking should occur.
- `TICK`: Indicates [`Node._process()`][Godot-Process] should be invoked for the act.
- `PHYSICS_TICK`: Indicates [`Node._physics_process()`][Godot-PhysicsProcess] should be invoked for the act.


---


### <a id="status"></a> enum Status
- `NONE`: Indicates the act is not ongoing.  
- `INITIALIZING`: Indicates the act is initializing i.e. [`_setup()`](#_setup) is invoked.  
- `PROLOGUING`: Indicates the act is waiting on pending prologues to complete.  
- `ENTERING`: Indicates the act is carrying out its core behaviour.  
- `TICKING`: Indicates the act is ticking within any or all of its [`_tick()`](#_tick) or [`_physics_tick()`](#_physics_tick) methods.
- `EXITING`: Indicates the act's core behaviour has ended. Can only be reached if `ENTERING` happened first.  
- `CONCLUDING`: (For internal use) Indicates the act is wrapping up after performing regardless of whether `ENTERING` happened first or not.
- `DEINITIALIZING`: Indicates the act is deinitializing i.e. [`_cleanup()`](#_cleanup) is invoked.  


---


### <a id="outcome"></a> enum Outcome
- `NONE`: Indicates the act has not performed yet.  
- `INTERRUPTED`: Indicates the act was interrupted externally while performing.  
- `FAILURE`: Indicates the act failed to complete its core behaviour.  
- `PENDING`: Indicates the act is still pending for its core behaviour to complete.  
- `SUCCESS`: Indicates the act successfully completed its core behaviour.  
- `RETRY`:  Indicates the act is retrying its core behaviour.  


---


### <a id="blocktype"></a> enum BlockType
- `INTERRUPT`: Merely interrupts the act (if ongoing) just when the blocker act starts performing.
- `PERSISTENT`: Keeps the act blocked for the entire duration of the blocker act performing.  


---


### <a id="on_pre_setup"></a> signal on_pre_setup(act: Act)
Emitted just before [`_setup()`](#_setup) method is called.


---


### <a id="on_post_setup"></a> signal on_post_setup(act: Act)
Emitted just after [`_setup()`](#_setup) method has been called.


---


### <a id="on_pre_perform_req"></a> signal on_pre_perform_req(act: Act)
Emitted whenever a perform is requested, before checking if the act can perform.


---


### <a id="on_post_perform_req"></a> signal on_post_perform_req(act: Act, will_perform: bool)
Emitted whenever a perform is requested, after checking if the act can perform.  
`will_perform` is `true` if the perform condition is met.


---


### <a id="on_perform_start_act"></a> signal on_perform_start(act: Act)
Emitted just as [`perform()`](#perform) has started, before prologuing.


---


### <a id="on_pre_prologue"></a> signal on_pre_prologue(act: Act)
Emitted just before prologue acts start performing.  
Will not be emitted if act has no prologues.


---


### <a id="on_prologue_complete"></a> signal on_prologue_complete(act: Act, p_act: Act, p_outcome: [Outcome](#outcome))
Emitted whenever a single prologue act has completed.


---


### <a id="on_post_prologue"></a> signal on_post_prologue(act: Act)
Emitted just after all prologue acts have performed.  
Will not be emitted if act has no prologues or If any of the prologues failed.


---


### <a id="on_pre_enter"></a> signal on_pre_enter(act: Act)
Emitted just before [`_enter()`](#_enter) method is called.


---


### <a id="on_post_enter"></a> signal on_post_enter(act: Act)
Emitted just after [`_enter()`](#_enter) method has been called.


---


### <a id="on_pre_tick"></a> signal on_pre_tick(act: Act)
Emitted just before [`_tick()`](#_tick) method is called.


---


### <a id="on_post_tick"></a> signal on_post_tick(act: Act)
Emitted just after [`_tick()`](#_tick) method has been called.


---


### <a id="on_pre_physics_tick"></a> signal on_pre_physics_tick(act: Act)
Emitted just before [`_physics_tick()`](#_physics_tick) method is called.


---


### <a id="on_post_physics_tick"></a> signal on_post_physics_tick(act: Act)
Emitted just after [`_physics_tick()`](#_physics_tick) method has been called.


---


### <a id="on_pre_exit"></a> signal on_pre_exit(act: Act)
Emitted just before [`_exit()`](#_exit) method is called.


---


### <a id="on_post_exit"></a> signal on_post_exit(act: Act)
Emitted just after [`_exit()`](#_exit) method has been called.


---


### <a id="on_perform_end_act"></a> signal on_perform_end(act: Act)
Emitted just as [`perform()`](#perform) has completely ended.


---


### <a id="on_pre_cleanup"></a> signal on_pre_cleanup(act: Act)
Emitted just before [`_cleanup()`](#_cleanup) method is called.


---


### <a id="on_post_cleanup"></a> signal on_post_cleanup(act: Act)
Emitted just after [`_cleanup()`](#_cleanup) method has been called.


---


### <a id="on_enable_changed"></a> signal on_enable_changed(act: Act, new_is_enabled: bool)
Emitted whenever the act has been enabled/disabled.


---


### <a id="on_block_changed"></a> signal on_block_changed(act: Act, blocking_act: Act, block_type: [BlockType](#blocktype), did_block: bool)
Emitted whenever the act has been blocked/unblocked.


---


### <a id="condition"></a> var condition: Callable
`Default: Callable()`  
`Signature: func(act: Act) -> bool`  

Used when overriding [`_can_perform()`](#_can_perform) isn't sufficient and an additional external condition is required.  
```gdscript
func _physics_process(_delta):
	jump_act.perform()

func _ready():
	jump_act.condition = func(act: Act) -> bool:
		return Input.is_action_just_pressed("jump")  # Only jump when jump input is pressed
	jump_act.init("Jump Act", theater)
```


---


### <a id="prologue"></a> var prologue: Callable
`Default: Callable()`  
`Signature: func(act: Act) -> Array[Array]: return []`  

If assigned, Then all acts returned by this function will be performed before this main act.  
 
The return value of the function is a nested array.  
The outer array are all the act groups to be performed in sequence.   
The inner array are acts which will all be performed in parallel.  
If `null` is anywhere in the return value then the main act will fail.  
If `prologue` itself is not assigned then prologuing is skipped.  
If any of the prologue acts fail or are interrupted, then the main act itself will also fail or be interrupted.   

Example 1:
```gdscript
my_main_act.prologue = func(act: Act) -> Array[Array]:
	return [
		[my_act_a1, my_act_a2],
		[my_act_b1, my_act_b2, my_act_b3],
		[my_act_c1],
	]
```

First `a1` & `a2` will enter in parallel,  
After both are completed only then `b1`, `b2` & `b3` will enter,  
After all 3 are completed only then `c1` will enter,  
Then finally `main` will enter.  

Example 2:  
```gdscript
my_main_act.prologue = func(act: Act) -> Array[Array]:
	return [null]
	# or return [[null]]
	# or return [[my_act_a1, null]]
```
In this case `main` will fail.

Example 3:
```gdscript
my_main_act.prologue = func(act: Act) -> Array[Array]:
	return []
#
# or
#
# my_main_act.prologue = Callable()
```
In this case `main` will directly continue to enter.  


---


### <a id="block"></a> var block: Callable
`Default: Callable()`  
`Signature: func(act: Act) -> Dictionary[Act, BlockType]`  

If assigned, Then all acts returned by this function will be blocked by this act when it starts performing.  
```gdscript
func _ready():
	theater = get_node("Theater")
	damaged_act.block = func(act: Act) -> Dictionary[Act, Act.BlockType]:
		return { walk_act: Act.BlockType.PERSISTENT }  # Walking is blocked while player is taking damage
	damaged_act.init("Damaged Act", theater)
```


---


### <a id="is_verbose"></a> var is_verbose: bool
`Default: false`  

Controls whether or not to print warnings. Set to `false` to silence them.


---


### <a id="_name"></a> var _name: String
`Default: ""`  

Name of the act, Mainly useful for debugging purposes.


---


### <a id="_can_reperform"></a> var _can_reperform: bool
`Default: false` 

> **Note:** Should only be assigned inside the [`_setup()`](#_setup) method.  

If `true` then calling `perform()` on an ongoing act will abort the act interruptively and then perform.  
If `false` then current ongoing perform must be completed/aborted manually before calling `perform()` again.


---


### <a id="_tick_flags"></a> var _tick_flags: [TickFlags](#tickflags)
`Default: TickFlags.NONE`  

> **Note:** Should only be assigned inside the [`_setup()`](#_setup) method.  

Determines which tick methods are to be called. Look into [`_enter()`](#_enter) & [`TickFlags`](#tickflags) to learn more.


---


### <a id="init"></a> func init(new_name := "", new_theater: Theater = null)
This method is used to initialize the act. Generally this will be called in [`Node._ready()`][Godot-Ready] though it can be used elsewhere if required.  
```gdscript
func _ready():
	theater = get_node("Theater")
	my_act.on_pre_enter.connect(func(act: Act):
		print("Before Entering")
	)
	my_act.prologue = func(act: Act) -> Array[Array]:
		return [[some_act]]
	my_act.my_var = 10
	my_act.init("My Act", theater)
```
i.e. You should ideally set all Signals, Prologues, Blocks, Conditions, Onetime Properties, etc before you call `init()`.  
Calling `init()` will internally call your overridden `_setup()` method.


---


### <a id="deinit"></a> func deinit()
This method is used to deinitialize the act & it must be called before the act is destroyed.  
Generally this will be called in [`Node._exit_tree()`][Godot-ExitTree].  
```gdscript
func _exit_tree():
	my_act.deinit()
```
Calling `deinit()` will abort the act if it was performing, then internally call your overridden `_cleanup()` method.  
It also resets [`condition`](#condition), [`prologue`](#prologue) & [`block`](#block) to `Callable()` however signals remain unaffected.


---


### <a id="perform"></a> func perform() -> bool
Call this method when you want your defined act behaviour to run. This will start the perform lifecycle of the act. Returns `false` if act could not perform.  
```gdscript
func _physics_process(_delta):
	move_act.direction = get_direction()
	move_act.perform()
```


---


### <a id="retry"></a> func retry()
If the act is performing then this function will finish the act with [Outcome.RETRY](#outcome) which will cause the act to reperform. 
If the act is not performing this will simply call [`perform()`](#perform).   


---


### <a id="abort"></a> func abort()
This will finish the act if its performing with [Outcome.INTERRUPTED](#outcome).  
Won't do anything if the act was not performing.


---


### <a id="perform_deferred"></a> func perform_deferred(tick_flag := TickFlags.PHYSICS_TICK)
> **Note:** Requires a `Theater` to be assigned & enabled.

This will delay off the [`perform()`](#perform) until the next tick. Useful to avoid infinite recursion when trying to reperform an act.


---


### <a id="retry_deferred"></a> func retry_deferred(tick_flag := TickFlags.PHYSICS_TICK)
> **Note:** Requires a `Theater` to be assigned & enabled.

This will delay off the [`retry()`](#retry) until the next tick.


---


### <a id="abort_deferred"></a> func abort_deferred(tick_flag := TickFlags.PHYSICS_TICK)
> **Note:** Requires a `Theater` to be assigned & enabled.

This will delay off the [`abort()`](#abort) until the next tick.


---


### <a id="cancel_perform_deferred"></a> func cancel_perform_deferred()
> **Note:** Requires a `Theater` to be assigned.

This will cancel the requested [`perform_deferred()`](#perform_deferred) if not already performed yet.  


---


### <a id="cancel_retry_deferred"></a> func cancel_retry_deferred()
> **Note:** Requires a `Theater` to be assigned.

This will cancel the requested [`retry_deferred()`](#retry_deferred) if not already retried yet.  


---


### <a id="cancel_abort_deferred"></a> func cancel_abort_deferred()
> **Note:** Requires a `Theater` to be assigned.

This will cancel the requested [`abort_deferred()`](#abort_deferred) if not already aborted yet.  


---


### <a id="set_enabled"></a> func set_enabled(new_is_enabled: bool)
Disables/Enables the act i.e. If an act is disabled then it can no longer [`perform()`](#perform) and any act that was ongoing will be interrupted.
```gdscript
my_act.set_enabled(false)  # Disable act
my_act.set_enabled(true)  # Enable act
```


---


### <a id="is_performing"></a> func is_performing() -> bool
Returns `true` if the act is currently performing.


---


### <a id="is_ongoing"></a> func is_ongoing() -> bool
Returns `true` if the act is currently performing but is past prologuing i.e. is carrying out the core behaviour.


---


### <a id="is_retrying"></a> func is_retrying() -> bool
Returns `true` if the act is currently performing due to a retry.


---


### <a id="is_enabled"></a> func is_enabled() -> bool
Returns `true` if the act is currently enabled.


---


### <a id="is_blocked"></a> func is_blocked() -> bool
Returns `true` if the act is currently blocked by 1 or more other acts.


---


### <a id="is_blocked_by"></a> func is_blocked_by(by_act: Act) -> bool
Checks if the act is currently blocked by given act.  


---


### <a id="has_initialized"></a> func has_initialized() -> bool
Returns `true` if the act has been [initialized](#init). Resets to `false` once [deinitialized](#deinit)


---


### <a id="can_tick"></a> func can_tick(type := TickFlags.TICK | TickFlags.PHYSICS_TICK) -> bool
Returns `true` if the act can tick on the given flag type(s).


---


### <a id="get_name"></a> func get_name() -> String
Returns the name of the act as passed to [`init()`](#init).  
Mainly useful for debugging purposes.


---


### <a id="get_status"></a> func get_status() -> [Status](#status)
Returns the current [Status](#status) of the act.


---


### <a id="get_prev_status"></a> func get_prev_status() -> [Status](#status)
Returns the previous [Status](#status) the act was in before the current one.


---


### <a id="get_outcome"></a> func get_outcome() -> [Outcome](#outcome)
Returns the outcome of the last perform of the act.  


---


### <a id="get_tick_flags"></a> func get_tick_flags() -> [TickFlags](#tickflags)
Returns the assigned [`_tick_flags`](#_tick_flags)


---


### <a id="get_blocked_by_acts"></a> func get_blocked_by_acts() -> Dictionary[Act, bool]
Returns all the acts currently blocking this act. (Treat as a set)


---


### <a id="get_acts_to_block"></a> func get_acts_to_block() -> Dictionary[Act, [BlockType](#blocktype)]
Returns all the acts this act is currently blocking along with their [BlockType](#blocktype).  


---


### <a id="get_perform_count"></a> func get_perform_count() -> int
Returns how many times the act has performed since [initialized](#init). Resets once [deinitialized](#deinit).


---


### <a id="get_tick_count"></a> func get_tick_count() -> int
Returns how many times [`_tick()`](#_tick) has been invoked since [initialized](#init). Resets once [deinitialized](#deinit).


---


### <a id="get_physics_tick_count"></a> func get_physics_tick_count() -> int
Returns how many times [`_physics_tick()`](#_physics_tick) has been invoked since [initialized](#init). Resets once [deinitialized](#deinit).


---


### <a id="get_lifetime_perform_count"></a> func get_lifetime_perform_count() -> int
Returns how many times the act has performed since its existence. Never resets.


---


### <a id="get_lifetime_tick_count"></a> func get_lifetime_tick_count() -> int
Returns how many times [`_tick()`](#_tick) has been invoked since the act existed. Never resets.


---


### <a id="get_lifetime_physics_tick_count"></a> func get_lifetime_physics_tick_count() -> int
Returns how many times [`_physics_tick()`](#_physics_tick) has been invoked since the act existed. Never resets.


---


### <a id="get_theater"></a> func get_theater() -> Theater
Returns the `Theater` the act belongs to, returns null if theater not assigned.


---


### <a id="_setup"></a> func _setup()
> **Note:** This method is only meant to be overridden never invoked, Except when using `super._setup()`.

This method is meant to be overridden and should contain your initialization logic inside it.
```gdscript
class_name MyAct extends Act

var rigid_body: RigidBody2D

func _setup():
	_can_reperform = true
	_tick_flags = TickFlags.TICK
	rigid_body = get_theater().get_node("RigidBody2D")
	# etc etc
```


---


### <a id="_can_perform"></a> func _can_perform() -> bool
> **Note:** This method is only meant to be overridden never invoked, Except when using `super._can_perform()`.

This method is meant to be overridden and should contain conditions on whether or not `perform()` can be called.
```gdscript
class_name RunAct extends Act

func _can_perform() -> bool:
	return is_on_ground()  # Cannot run if not on ground
```


---


### <a id="_enter"></a> func _enter() -> [Outcome](#outcome)

> **Note:** This method is only meant to be overridden never invoked, Except when using `super._enter()`.

This method is meant to be overridden and should contain the core behaviour of the act.  
The return value dictates the outcome of the act. Possible return values are:  
- `Outcome.FAILURE`  
- `Outcome.PENDING`  
- `Outcome.SUCCESS`  
- `Outcome.RETRY`   
Do not return `Outcome.INTERRUPTED` that is reserved for external cancellation.

```gdscript
class_name RunAct extends Act

func _enter() -> Outcome:
	var did_move: bool

	# Run logic here...

	return Outcome.SUCCESS if did_move else Outcome.FAILURE
```

If you want to use any of the tick methods [`_tick()`](#_tick), [`_physics_tick()`](#_physics_tick) you must:
1. Assign [`_tick_flags`](#_tick_flags) with something other than [`TickFlags.NONE`](#tickflags).
1. Return [`Outcome.PENDING`](#outcome) in `_enter()`, returning anything else will lead to [`_exit()`](#_exit).

```gdscript
class_name GotoAct extends Act

func _setup():
	_tick_flags = TickFlags.PHYSICS_TICK

func _enter() -> Outcome:

	if at_destination():  # Return as success if already at destination
		return Outcome.SUCCESS

	return Outcome.PENDING

func _physics_tick() -> Outcome:

	# Move logic here...

	# Returning pending continues ticking, returning anything else makes the act proceed into _exit()
	return Outcome.SUCCESS if reached_destination() else Outcome.PENDING
```

If `Outcome.PENDING` is returned without the intent of ticking, [`_finish()`](#_finish) must be called so the act can proceed to [`_exit()`](#_exit).  
```gdscript
class_name EmoteAct extends Act

func _enter() -> Outcome:

	play_animation()

	on_animation_ended.connect(func(did_play: bool):
		_finish(Outcome.SUCCESS if did_play else Outcome.FAILURE)
	)

	return Outcome.PENDING
```
Return `Outcome.RETRY` if you want the act to perform again without continuing with epilogue acts first.


---


### <a id="_tick"></a> func _tick() -> [Outcome](#outcome)
> **Note:** This method is only meant to be overridden never invoked, Except when using `super._tick()`.  
> Also Requires a `Theater` to be assigned & enabled.

This method is meant to be overridden and should contain the visual frame ticking logic of the act.  
Look into [`_enter()`](#_enter) to understand how the return value works.


---


### <a id="_physics_tick"></a> func _physics_tick() -> [Outcome](#outcome)
> **Note:** This method is only meant to be overridden never invoked, Except when using `super._physics_tick()`.  
> Also Requires a `Theater` to be assigned & enabled.

This method is meant to be overridden and should contain the physics frame ticking logic of the act.  
Look into [`_enter()`](#_enter) to understand how the return value works.


---


### <a id="_exit"></a> func _exit()
> **Note:** This method is only meant to be overridden never invoked, Except when using `super._exit()`.

This method is meant to be overridden and should contain the finalization logic after [Entering](#_enter).  
```gdscript
class_name MoveAct extends Act

var direction := Vector2.ZERO

func _enter() -> Outcome:
	# ...
	return Outcome.PENDING

func _exit():
	direction = Vector2.ZERO
```


---


### <a id="_cleanup"></a> func _cleanup()
> **Note:** This method is only meant to be overridden never invoked, Except when using `super._cleanup()`.

This method is meant to be overridden and should contain your deinitialization logic inside it.
```gdscript
class_name MyAct extends Act

var rigid_body: RigidBody2D

func _cleanup():
	rigid_body = null
	# etc etc
```


---


### <a id="_finish"></a> func _finish(new_outcome := Outcome.SUCCESS)
This method is only meant to be invoked in [`_enter()`](#_enter) or any of the ticking methods. It should not be overridden.  


---


### <a id="_block_self"></a> func _block_self(by_act: Act, block_type: [BlockType](#blocktype))
This method is used internally, Only kept incase some special functionality needs to be hooked when act is being blocked. 
```gdscript
class_name MyAct extends Act

func _block_self(by_act: Act, block_type: BlockType):

	super._block_self(by_act, block_type)

	# Custom functionality
```


---


### <a id="_unblock_self"></a> func _unblock_self(by_act: Act)
This method is used internally, Only kept incase some special functionality needs to be hooked when act is being unblocked. 
```gdscript
class_name MyAct extends Act

func _unblock_self(by_act: Act):

	super._unblock_self(by_act)

	# Custom functionality
```


---


### <a id="_block_others"></a> func _block_others()
This method is used internally, Only kept incase some special functionality needs to be hooked when act is blocking others. 
```gdscript
class_name MyAct extends Act

func _block_others():

	super._block_others()

	# Custom functionality
```


---


### <a id="_unblock_others"></a> func _unblock_others()
This method is used internally, Only kept incase some special functionality needs to be hooked when act is unblocking others. 
```gdscript
class_name MyAct extends Act

func _unblock_others():

	super._unblock_others()

	# Custom functionality
```


---


### <a id="_write_log"></a> func _write_log(message: String)
Used internally to log warning messages when [is_verbose](#is_verbose) is `true`. Only kept incase some special functionality needs to be hooked when a warning is logged.


---


<br/>


## 📖 Theater Descriptions

### <a id="on_enable_changed_theater"></a> signal on_enable_changed(theater: Theater, new_enabled: bool)
Emitted whenever theater has been enabled/disabled.  
Also emitted when the `Theater` node enters/exits the scene tree.


---


### <a id="on_act_status_change"></a> signal on_act_status_change(theater: Theater, act: Act)
Emitted whenever any act associated with the theater has its status changed.


---


### <a id="perform_all"></a> func perform_all()
Performs all acts associated with the theater.


---


### <a id="retry_all"></a> func retry_all()
Retries all acts associated with the theater.


---


### <a id="abort_all"></a> func abort_all()
Aborts all acts associated with the theater.


---


### <a id="set_enabled_theater"></a> func set_enabled(new_enabled: bool)
Disables/Enables theater i.e. If a theater is disabled then all acts assigned to it can no longer [`perform()`](#perform), any act that was ongoing will be interrupted and any pending deferred calls will be cancelled.
```gdscript
theater.set_enabled(false)  # Disable theater
theater.set_enabled(true)  # Enable theater
```


---


### <a id="has_act"></a> func has_act(act: Act) -> bool
Checks if the given act is associated with the theater.  


---


### <a id="is_enabled_theater"></a> func is_enabled() -> bool
Returns `true` if theater is currently enabled.


---


### <a id="are_any_performing"></a> func are_any_performing() -> bool
Checks if any acts associated with the theater are currently performing.  


---


### <a id="get_all_performing_acts"></a> func get_all_performing_acts() -> Dictionary[Act, bool]
Returns all acts associated with the theater that are currently performing. (Treat as a set)


---


### <a id="get_all_acts"></a> func get_all_acts() -> Dictionary[Act, bool]
Returns all the acts assigned to the theater. (Treat as a set)


[Godot-Ready]: https://docs.godotengine.org/en/stable/classes/class_node.html#class-node-private-method-ready
[Godot-Process]: https://docs.godotengine.org/en/stable/classes/class_node.html#class-node-private-method-process
[Godot-PhysicsProcess]: https://docs.godotengine.org/en/stable/classes/class_node.html#class-node-private-method-physics-process
[Godot-ExitTree]: https://docs.godotengine.org/en/stable/classes/class_node.html#class-node-private-method-exit-tree
