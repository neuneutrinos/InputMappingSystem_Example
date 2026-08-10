extends CharacterBody3D

enum MoveState
{
	NONE		=0b0000,
	FORWARD		=0b0001,
	BACKWARD	=0b0010,
	LEFT		=0b0100,
	RIGHT		=0b1000
}

const SPEED = 5.0
const JUMP_VELOCITY:Array[float] = [3,5,7,10]
var jump_asked:bool=false
var dash_asked:bool=false
var jump_start_time:float
var move_state:int

func _ready() -> void:
	$"../NodeInputActionMappingContext".ActivateMapping(&"mapping_move")

func get_input_direction()->Vector3:
	var v:Vector3
	v+=Vector3.FORWARD	* int(move_state&MoveState.FORWARD !=0)
	v+=Vector3.BACK		* int(move_state&MoveState.BACKWARD !=0)
	v+=Vector3.LEFT		* int(move_state&MoveState.LEFT !=0)
	v+=Vector3.RIGHT	* int(move_state&MoveState.RIGHT !=0)
	return v.normalized()

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		jump_asked=false
		velocity += get_gravity() * delta
	else:
		velocity = SPEED * get_input_direction()
		if jump_asked:
			jump_asked=false
			var delayed_time:float = Time.get_ticks_msec()/1000.0 - jump_start_time
			var jump_index:int = int((len(JUMP_VELOCITY))*min(delayed_time,0.8))
			print("jump force : ",1+jump_index,"/",len(JUMP_VELOCITY))
			velocity+=JUMP_VELOCITY[jump_index]*Vector3.UP
	move_and_slide()
	

func _on_action_triggered(iam: InputActionMapping, named_action: NamedInputAction, triggerTime: float) -> void:
	print("received :",named_action.ActionName)
	match named_action.ActionName:
		&"move_forward_start":move_state|=MoveState.FORWARD
		&"move_forward_end":move_state&=~MoveState.FORWARD
		&"move_backward_start":move_state|=MoveState.BACKWARD
		&"move_backward_end":move_state&=~MoveState.BACKWARD
		&"move_left_start":move_state|=MoveState.LEFT
		&"move_left_end":move_state&=~MoveState.LEFT
		&"move_right_start":move_state|=MoveState.RIGHT
		&"move_right_end":move_state&=~MoveState.RIGHT
		&"move_jump_start":jump_start_time=triggerTime
		&"move_jump_end":jump_asked=true
		_ : print("unhandeled :",named_action.ActionName)
