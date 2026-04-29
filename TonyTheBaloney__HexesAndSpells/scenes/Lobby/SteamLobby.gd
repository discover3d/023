extends Control

@onready var playerList: ItemList = $LobbyManager/LobbyMembers/MemberList
var MAX_PLAYERS = 4;



# Called when the node enters the scene tree for the first time.
func _ready():
	SteamLobby.update_lobby_list.connect(_on_lobby_chat_update)
	SteamNetwork.register_rpcs(self,
		[
			["_ready_client", SteamNetwork.PERMISSION.CLIENT_ALL],
			["_move_to_scene", SteamNetwork.PERMISSION.SERVER],
		]
	)




func _on_lobby_chat_update():
	updatePlayerList();

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

var readyPlayers = {};


#Only go to server
func _ready_client(sender_id: int, ready: bool):
	if(ready):
		readyPlayers[sender_id] = ready;
	if(SteamLobby.is_owner() and readyPlayers.size()+1 == Steam.getNumLobbyMembers(SteamLobby.get_lobby_id())):
		#We are assuming that readyPlayers is always +1 because the owner is always ready
		$StartGameButton.set_disabled(false)
	

func _move_to_scene(sender_id: int, scene: String):
	get_tree().change_scene_to_file(scene);

#Everyone side
func setReadyButton():
	if(SteamLobby.in_lobby()):
		if(SteamLobby.is_owner()):
			$StartGameButton.set_visible(true);
			$ReadyButton.set_visible(false);
			_ready_client(-1, false);
		else:
			$StartGameButton.set_visible(false);
			$ReadyButton.set_visible(true);
	else:
		$ReadyButton.set_visible(false);
		$StartGameButton.set_visible(false);

func updatePlayerList():
	var players : Dictionary = SteamLobby.get_lobby_members()
	setReadyButton();

	playerList.clear()
	for player in players:
		var steamID = player
		var steamName:String = Steam.getFriendPersonaName(player);
		var HANDLE1: int = Steam.getMediumFriendAvatar(steamID)
		
		var IMAGE: Dictionary = Steam.getImageSize(HANDLE1)
		var IMAGE_DATA: Dictionary = Steam.getImageRGBA(HANDLE1)

		var AVATAR: Image = Image.new()
		var AVATAR_TEXTURE: ImageTexture = ImageTexture.new()
		AVATAR = AVATAR.create(IMAGE['width'], IMAGE['height'], false, Image.FORMAT_RGBA8)
		
		var size = 64
		for y in range(0, size):
			for x in range(0, size):
				var pixel: int = 4 * (x + y * size)
				var r: float = float(IMAGE_DATA['buffer'][pixel]) / 255
				var g: float = float(IMAGE_DATA['buffer'][pixel+1]) / 255
				var b: float = float(IMAGE_DATA['buffer'][pixel+2]) / 255
				var a: float = float(IMAGE_DATA['buffer'][pixel+3]) / 255
				AVATAR.set_pixel(x, y, Color(r, g, b, a))
		AVATAR_TEXTURE = ImageTexture.create_from_image(AVATAR)
		## Use 26:00
		playerList.add_item(steamName, AVATAR_TEXTURE, false)


func _on_create_lobby_pressed():
	if(!SteamLobby.in_lobby()):
		SteamLobby.create_lobby(SteamLobby.lobby_status.Friends, MAX_PLAYERS)
	else:
		print("Already in Lobby!")


func _on_leave_button_pressed():
	SteamLobby.leave_lobby();


func _on_exit_button_pressed():
	SteamLobby.leave_lobby();
	get_tree().change_scene_to_file("res://scenes/MainMenu/MainMenu.tscn")


func _on_copy_button_pressed():
	if(SteamLobby.in_lobby()):
		DisplayServer.clipboard_set(str(SteamLobby.get_lobby_id()))

func _on_join_clipboard_button_pressed():
	if(DisplayServer.clipboard_get().is_valid_int()):
		SteamLobby.join_lobby(int(DisplayServer.clipboard_get()))
		


func _on_start_game_button_pressed():
	var scene:String = "res://scenes/MainGame2D/Game2D.tscn"
	SteamNetwork.rpc_all_clients(self, "_move_to_scene", [scene])

func _on_ready_button_pressed():
	SteamNetwork.rpc_on_server(self, "_ready_client", [true])
