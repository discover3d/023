extends Card

# Called when the node enters the scene tree for the first time.
func _ready():
	cardType = Type.ACTION;
	cardClasses = [Effects.TARGETED, Effects.BOOSTABLE]
	super._ready()

func _init():
	cardType = Type.ACTION;
	cardClasses = [Effects.TARGETED, Effects.BOOSTABLE]
	cardName = "AttackRound"

#Override main function
func cardAction(data: Array):
	applyModifiers();
	print(str("Damage: ", modifier))


func _on_static_body_2d_input_event(viewport, event, shape_idx):
	super._on_static_body_2d_input_event(viewport, event, shape_idx)
	#Do anything to the card
