extends Node2D
class_name Card

#Signals
signal card_selected;
signal card_playing(card);
signal update_position_to_hand(card);
signal update_position_to_field(card);

# Game Variables
@export var modifier = 0; #Modifier number
@onready var cardType: Type;
@onready var cardClasses:Array = [] #Array of Effects
var modifiers: Array = [] # Array of modifiers, should have the MODIFIER type

#Type of Cards
enum Type {
	ACTION, 
	MODIFIER, 
	REACTION
}

#Effects or classifications
enum Effects{
	ONGOING, 
	FORCED, 
	BOOSTABLE, 
	TARGETED, 
	MULTIEFFECT
}




var inField = false
var dragging = false
var selected = false;

#Animation

@export var ANIM_SPEED = 3;
var target_transform:float = 0;
var mouse_to_center = Vector2.ZERO;
@export var cardName: String = "Card";
@onready var card2D = $Sprite2D;
@onready var rest_point: Vector2; #Default hands
@onready var rest_nodes: Array = []; #Node of places to put it in


# Called when the node enters the scene tree for the first time.
func _ready():
	card2D.set_global_scale(Vector2(0.5,0.5));
	rest_nodes = get_tree().get_nodes_in_group("zone")
	rest_point = get_parent().global_position;
	

func setInField(boolean: bool):
	inField = boolean;

func setSelected(select: bool):
	selected = select;

func setCard2D():
	get_node("Sprite2D").set_visible(true);
	#get_node("Sprite3D").set_visible(false);

func setCard3D():
	get_node("Sprite2D").set_visible(false);
	#get_node("Sprite3D").set_visible(true);


# Modifiers will have [Card] to affect
# Attacks will have [self, [Player1, Player2]], card being itself
# Traips will have [self, [Player2], CardActionAffected]
# Default Card Actions
func cardAction(data: Array):
	return

func modifierDataToCard(data: Array) -> Card:
	return data[0];

func attackDataToCard(data: Array) -> Card:
	return data[0];

func attackDataToPlayers(data: Array) -> Array:
	return data[1];

func trapDataToCard(data: Array) -> Card:
	return data[0];

func trapDataToPlayer(data: Array) -> Player:
	return data[1];

func trapDataToAffectedAction(data: Array) -> Card:
	return data[2];


#Proxy http://127.0.0.1:8086/proxy.pac

#### Physics Handling and Input Handling ####
### Deal with cards later ###
## One problem we might find is that there's a problem now that
## We only moved the 2D sprite, not the whole card. 
## To Fix, how about instead we move the whole card as a whole since
## It's all 2D anyways

## Another thing is to figure out the system for modular effects

#This is so close, figure out why it's not working, maybe children??
func _physics_process(delta):
	if(!inField and !dragging):
		pass # We are confirmed in hand, doesn't need to be selected
		renderCardInHand(delta)
		if(selected):
			cardSelected(delta)
		else:
			renderCardAngleInHand(delta)
	elif(dragging):
		global_position = mouse_to_center + get_global_mouse_position()
		pass #Dragging cards
	elif(inField):
		#global_position = rest_points
		#emit_signal("update_position_to_field", self)
		pass # We are in field
	pass

func applyModifiers():
	for modify in modifiers:
		# Modify is a Card class
		#Only should have modifier cards but let's check anyways
		if(modify.cardType == Type.MODIFIER):
			modify.cardAction([self]);


func cardSelected(delta): # Modify card so that it looks like you clicked it
	position.y -= 50;
	rotation = 0;
	z_index = 2;

func renderCardAngleInHand(delta): # Modify card so that it has that angle
	rotation = lerp(rotation, target_transform, ANIM_SPEED * delta )

func renderInField(delta):
	pass

func renderCardInHand(delta):
	pass
	emit_signal("update_position_to_hand", self);


func _on_static_body_2d_input_event(viewport, event, shape_idx):
	if (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed):
		mouse_to_center = global_position - get_global_mouse_position()
		dragging = false
		var shortest_dist = 125
		for child in rest_nodes:
			var distance = global_position.distance_to(child.global_position)
			if distance < shortest_dist:
				print("A")
				if(child.checkValidAddCard(self)):
					print("B")
					child.setCard(self);
					child.select()
					rest_point = child.global_position 
					shortest_dist = distance
					return
					
	if (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		if(!inField or !dragging):
			if(!selected):
				event.pressed = false;
				emit_signal("card_selected")
				setSelected(true);
			else:
				event.pressed = false;
				dragging = true;
				setSelected(false)


func serialize() -> PackedByteArray:
	var data = [modifier, cardType, modifiers, cardName]
	var serealized = PackedByteArray()
	serealized.resize(128);
	serealized.encode_var(0, data)
	return serealized

func deserialize(data: PackedByteArray):
	var unpacked = data.decode_var(0)
	#var unpacked = Array(data)
	modifier = unpacked[0]
	cardType = unpacked[1]
	modifiers = unpacked[2]
	cardName = unpacked[3]
