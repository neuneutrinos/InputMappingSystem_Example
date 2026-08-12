extends CharacterBody3D

#move state is an enum flag
enum MoveState
{
	NONE		=0b0000,
	FORWARD		=0b0001,
	BACKWARD	=0b0010,
	LEFT		=0b0100,
	RIGHT		=0b1000
}


const SPEED = 5.0
#different jump speed
const JUMP_VELOCITY:Array[float] = [3,5,7,10]
#need handle a jump ?
var jump_asked:bool=false
#usage to kow how many time the jump is charged
var jump_start_time:float
#move state to determine how the character move
var move_state:int

func _ready() -> void:
	#activate "mapping_move" input mapping.
	#deactivate it and the character stop responding.
	$"../NodeInputActionMappingContext".ActivateMapping(&"move_iam")

func get_input_direction()->Vector3:
	var v:Vector3=Vector3.ZERO
	#apply move state
	v+=Vector3.FORWARD	* int(move_state&MoveState.FORWARD !=0)
	v+=Vector3.BACK		* int(move_state&MoveState.BACKWARD !=0)
	v+=Vector3.LEFT		* int(move_state&MoveState.LEFT !=0)
	v+=Vector3.RIGHT	* int(move_state&MoveState.RIGHT !=0)
	return v.normalized()

#get wich jump velocity to use
func get_jump_velocity_index(elapsed_time:float):
		return int((len(JUMP_VELOCITY))*min(elapsed_time,0.8))

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		jump_asked=false
		velocity += get_gravity() * delta
	else:
		#here only apply movement on floor
		velocity = SPEED * get_input_direction()
		if jump_asked:
			jump_asked=false
			var elapsed_time:float = Time.get_ticks_msec()/1000.0 - jump_start_time
			var jump_index:int = get_jump_velocity_index(elapsed_time)
			print("jump force : ",1+jump_index,"/",len(JUMP_VELOCITY))
			velocity+=JUMP_VELOCITY[jump_index]*Vector3.UP
	move_and_slide()

#associate an action name with an action (state modification here)
func _on_action_triggered(iam: InputActionMapping, named_action: NamedInputAction, triggerTime: float) -> void:
	print("received :",named_action.ActionName)
	match named_action.ActionName:
		#if you don't understand |= and &= operator , see bitwise operator usage
		&"move_forward_start":	move_state|=MoveState.FORWARD
		&"move_forward_end":	move_state&=~MoveState.FORWARD
		&"move_backward_start":	move_state|=MoveState.BACKWARD
		&"move_backward_end":	move_state&=~MoveState.BACKWARD
		&"move_left_start":		move_state|=MoveState.LEFT
		&"move_left_end":		move_state&=~MoveState.LEFT
		&"move_right_start":	move_state|=MoveState.RIGHT
		&"move_right_end":		move_state&=~MoveState.RIGHT
		&"move_jump_start":		jump_start_time=triggerTime
		&"move_jump_end":		jump_asked=true
		_ : print("unhandeled :",named_action.ActionName)
