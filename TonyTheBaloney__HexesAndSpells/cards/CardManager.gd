extends Node

## Cards will be held in an arrays ##

var cards = {
	"AttackRound" = preload("res://cards/AttackRound/AttackRound.tscn"),
	"AmplifyRound" = preload("res://cards/AmplifyRound/AmplifyRound.tscn"),
}


func getCard(cardName: String) -> Card:
	return cards[cardName].instantiate();

func giveRandomCard() -> Card:
	randomize()
	var randCards = cards.values();
	randCards.shuffle()
	return randCards[0].instantiate();

func giveRandomCards(num: int) -> Array:
	randomize();
	var randCards = cards.values();
	randCards.shuffle()
	var returnCards: Array = [];
	for i in range(num):
		returnCards.append(randCards[0].instantiate());
		randCards.shuffle();
	return returnCards;



# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
