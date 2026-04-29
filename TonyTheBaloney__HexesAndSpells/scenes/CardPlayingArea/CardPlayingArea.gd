extends Node2D

signal correct()
@export var correctBool = false
var actionCard: Card;
var cards: Array[Card] = []
@export var renderMesh: Mesh;
@export var renderTexture: Texture;

func _draw():

	#modulate.a = 0.05
	#draw_mesh(renderMesh, renderTexture)
	#draw_circle(Vector2.ZERO, 75, Color(0.2, 1.0, 0.7, 0.8))
	draw_mesh(renderMesh, renderTexture, Transform2D.IDENTITY, Color(0.2, 1.0, 0.7, 0.8))
	
func select():
	for child in get_tree().get_nodes_in_group("zone"):
		child.deselect()
	if correctBool:
		emit_signal("correct")
	actionCard.setInField(true)

func updateCardPos(card):
	var index = cards.find(card)
	if(index != -1):
		card.global_position = card.rest_point
		card.global_position.y += index * 10
		card.z_index = index
		pass
	pass

func _process(delta):
	var i = 0;
	for card in get_children():
		card.global_position = card.rest_point;
		card.global_position.y += i * 40
		card.z_index = i
		i+=1;

func checkValidAddCard(new_card: Card) -> bool:
	pass
	if(actionCard == null):
		return new_card.cardType == Card.Type.ACTION
	else:
		return new_card.cardType != Card.Type.ACTION
	return false;

func setCard(new_card: Card):
	new_card.get_parent().remove_child(new_card)
	add_child(new_card)
	if(cards.size() < 1):
		actionCard = new_card
	cards.append(new_card)
	
	#actionCard.update_position_to_field.connect(updateCardPos)

func deselect():
	pass
