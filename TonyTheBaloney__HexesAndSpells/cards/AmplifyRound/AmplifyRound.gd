extends Card

# Called when the node enters the scene tree for the first time.
func _ready():
	cardType = Type.MODIFIER;
	cardClasses = []

	super._ready()

func _init():
	cardType = Type.MODIFIER;
	cardClasses = []
	cardName = "AmplifyRound"

#Replacing Card function
# Adds modifier +1 to card
func cardAction(data: Array):
	var modifyCard: Card = modifierDataToCard(data);
	# Do whatever to the card here
	modifyCard.modifier += modifier;
	return


func _on_static_body_2d_input_event(viewport, event, shape_idx):
	super._on_static_body_2d_input_event(viewport, event, shape_idx)
	#Do anything to the card
