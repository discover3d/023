extends Node2D

@onready var hand2D = $Hand2D

@export var HAND_WIDTH = 400.0;
@export var HEIGHT_WIDTH = 30;
@export var spread_curve:Curve;
@export var height_curve:Curve;
@export var rotation_curve: Curve;

# Networking
var playersDoneLoading = [];

# Game State
var playedCards: Array[Card] = []; # Cards already played, has Class card
var ongoingCards: Array = []; # Effects that are persistent, has Effect class
var deckOfCards: Array[Card] = []; # Only owners should ever touch this, it's the shuffled deck
var players: Dictionary = {}; # Players, has Players class, that has num of cards and turns
var turn = 0; # Turn order, should be no bigger than players.size()
const NUM_OF_CARDS = 5; # Starting number of cards
const Player = preload("res://core/Player/Player.gd")

# Called when the node enters the scene tree for the first time.
func _ready():
	
	var Attack = load("res://cards/AttackRound/AttackRound.tscn").instantiate()
	var Amplify = load("res://cards/AmplifyRound/AmplifyRound.tscn").instantiate()
	var Amplify2 = load("res://cards/AmplifyRound/AmplifyRound.tscn").instantiate()
	Attack.modifiers = [Amplify, Amplify2];
	Attack.cardAction([Attack, []])
	
	#Register the commands and all that
	SteamNetwork.register_rpcs(self,
		[
			["_done_loading", SteamNetwork.PERMISSION.CLIENT_ALL],
			["_remove_loading_screen", SteamNetwork.PERMISSION.SERVER],
			["_giveCard", SteamNetwork.PERMISSION.SERVER]
		]
	)
	
	#If we're not the owner, we just wanna tell the server we're done loading in the game
	# Probabyl do this at the end
	#Then once we're done loading all the cards, we can go in and be done with the loading
	
	if(!SteamLobby.is_owner()):
		SteamNetwork.rpc_on_server(self, "_done_loading")
		#SteamNetwork.rpc_on_server(self, "_create")
	else:
		# We are the owner
		#Create deck
		pass


func _process(delta):
	pass


func loadCardsIn():
	deckOfCards = CardManager.giveRandomCards(60);
	
	for player in SteamLobby.get_lobby_members():
		players[player] = (Player.new(player))
		for i in range(NUM_OF_CARDS):
			var randCard: Card = CardManager.giveRandomCard();
			
			players[player].cards.append(randCard);
			SteamNetwork.rpc_on_client(player , self, "_giveCard", [randCard.cardName])


######### LOADING STUFF
#Cleint calls this whenever they are done loading;
func _done_loading(senderID: int):
	playersDoneLoading.push_back(senderID);
	print("Client done loading")


func _on_loading_timer_timeout():
	if(SteamLobby.is_owner()):
		#If we're owner, we wanna check if all our players are done; Assume server is always done
		if(SteamLobby.get_lobby_members().size() == playersDoneLoading.size()+1):
			#If so, disable the timer and remove the loading screen
			SteamNetwork.rpc_all_clients(self, "_remove_loading_screen")
			loadCardsIn()
			$LoadingTimer.stop()
		else:
			$LoadingTimer.start(1);

func _remove_loading_screen(senderID: int):
	$LoadingScreen.set_visible(false);
	hand2D.set_visible(true);

########## LOADING DONE

######### DEAL WITH HANDS AND CARDS ###
func removeSelectedFromCards():
	for card in hand2D.get_children():
		card.setSelected(false);

func updateCardtoHand2D(card: Card):
	card.setCard2D()
	var hand_ratio = 0.5;
	if(hand2D.get_child_count() > 1):
		hand_ratio = float(card.get_index()) / float(hand2D.get_child_count()-1)
	card.global_position = hand2D.global_position
	card.global_position.x += spread_curve.sample(hand_ratio) * HAND_WIDTH
	card.global_position.y += height_curve.sample(hand_ratio) * HEIGHT_WIDTH * 1
	card.target_transform = rotation_curve.sample(hand_ratio) * 0.3 * -1
	card.z_index = spread_curve.sample(hand_ratio) 
	
#### HAND DEALING DONE

### Multiplayer FUNCTIONS ###

#Give card to a player from the server, client should never call this for himself.
func _giveCard(senderID: int, cardName: String):
	var card: Card = CardManager.getCard(cardName);
	card.setCard2D();
	card.card_selected.connect(removeSelectedFromCards)
	card.update_position_to_hand.connect(updateCardtoHand2D);
	hand2D.add_child(card);

#The game isn't a one and done deal, you play the cards in whatever format you want


# Cards will have either a reaction or action, effect
# There will be statuses immune, ongoing, and forced
# There will be turns and rounds
# Some effects will be waited until next turn or smth
# There might be actions "in play" which I'm assuming as an action will mean it's on going, or if it's a reaction it's any action
# Add maybe the ability to modify cards's action no matter what
# you can do any amount of actions, but you can still only have 5 cards drawn max
# Multiplayer will be hard on this
# Cards with people on them can target self
# Cards with the two up arrows can be boosted
# Maybe make a line system, where clicking a card will be added to the line of cards, and then executed from left to right

# Make system to help deal with this.
# ACTION, MODIFIER, or REACTION
# Status effects ONGOING, FORCED, BOOSTABLE, TARGETED, MULTIEFFECT
# ACTIONs will be their own seperate thing; every pile can only have one action
# MODIFIERs will go on top and below ACTIONs, and will stack if the card has the BOOSTABLE or TARGETED feature
# REACTIONS will happen whenver you get targeted, you will have the option to play a card
# Keep track of each player, will save them in the Game, or maybe a seperate file called GameState
# Round will start whenever every player goes once
# Game state will be the most important part of this because it will be all controlled by owner and just shared
# Cards can have two effects: make UI for when this is true
# When cards get a target, they get access to the Player class because the game will
# hand them that info whenver played, also make UI for picking a Player if we have
# a TARGETED card

