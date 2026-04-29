extends Node
class_name Player

var numberOfCards: int;
var steamID: int;

var cards: Array[Card] = []; # Array of cards
var onGoing = [];
@onready var health = 12;

func _init(new_steamID:int):
	steamID = new_steamID;

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.

func _to_string() -> String:
	return str("{ Player: ", steamID, " cards: ", cards, " }");

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass


func serialize() -> PackedByteArray:
	var cardsSerialize: Array[String] = [];
	for i in cards:
		cardsSerialize.append(i.cardName)
	var data = [steamID, numberOfCards, cardsSerialize, health]
	var serealized = PackedByteArray()
	serealized.resize(128);
	serealized.encode_var(0, data)
	return serealized

func deserialize(data: PackedByteArray):
	var unpacked = data.decode_var(0)
	#var unpacked = Array(data)
	steamID = unpacked[0]
	numberOfCards = unpacked[1]
	cards = unpacked[2]
	health = unpacked[3]
