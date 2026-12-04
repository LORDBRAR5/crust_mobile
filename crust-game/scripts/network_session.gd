extends Node
class_name CrustNetworkSession

signal status_changed(message: String)
signal peer_joined(peer_id: int)
signal peer_left(peer_id: int)
signal snapshot_received(players: Dictionary)

const SERVER_ID := 1
const PLAYER_SPEED := 5.0
const SNAPSHOT_INTERVAL := 0.05

var is_server := false
var connected := false
var status := "Offline"
var _snapshot_clock := 0.0
var _server_players: Dictionary = {}
var _local_input := Vector2.ZERO
var _local_yaw := 0.0

func _ready() -> void:
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)

func host(port: int = 9080) -> Error:
	leave()
	var socket := WebSocketMultiplayerPeer.new()
	var result := socket.create_server(port, "0.0.0.0")
	if result != OK:
		_set_status("Host failed: %s" % error_string(result))
		return result
	multiplayer.multiplayer_peer = socket
	is_server = true
	connected = true
	_server_players.clear()
	_server_players[SERVER_ID] = _new_player_state(Vector3.ZERO)
	_set_status("Hosting WebSocket match on port %d" % port)
	return OK

func join(address: String) -> Error:
	leave()
	if address.strip_edges().is_empty():
		_set_status("Enter a server address")
		return ERR_INVALID_PARAMETER
	var url := address.strip_edges()
	if not url.begins_with("ws://") and not url.begins_with("wss://"):
		url = "wss://" + url
	var socket := WebSocketMultiplayerPeer.new()
	var result := socket.create_client(url)
	if result != OK:
		_set_status("Connection failed: %s" % error_string(result))
		return result
	multiplayer.multiplayer_peer = socket
	is_server = false
	connected = false
	_set_status("Connecting to " + url)
	return OK

func leave() -> void:
	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	is_server = false
	connected = false
	_server_players.clear()
	_local_input = Vector2.ZERO
	_set_status("Offline")

func set_local_input(move: Vector2, yaw: float) -> void:
	_local_input = move.limit_length(1.0)
	_local_yaw = yaw
	if connected and not is_server:
		submit_input.rpc_id(SERVER_ID, _local_input, _local_yaw)

func _physics_process(delta: float) -> void:
	if not is_server or not connected:
		return
	for peer_key in _server_players.keys():
		var peer_id := int(peer_key)
		var state: Dictionary = _server_players[peer_id]
		var move: Vector2 = state.get("input", Vector2.ZERO)
		var position: Vector3 = state.get("position", Vector3.ZERO)
		var yaw: float = state.get("yaw", 0.0)
		var direction := Vector3(move.x, 0.0, move.y).rotated(Vector3.UP, yaw)
		position += direction * PLAYER_SPEED * delta
		state["position"] = position
		_server_players[peer_id] = state
	_snapshot_clock += delta
	if _snapshot_clock >= SNAPSHOT_INTERVAL:
		_snapshot_clock = 0.0
		var snapshot := _server_players.duplicate(true)
		receive_snapshot.rpc(snapshot)
		snapshot_received.emit(snapshot)

func _new_player_state(spawn: Vector3) -> Dictionary:
	return {"position": spawn, "yaw": 0.0, "input": Vector2.ZERO, "health": 100}

func _on_peer_connected(peer_id: int) -> void:
	if not is_server:
		return
	var spawn := Vector3(float((_server_players.size() % 4) * 3), 0.0, -8.0)
	_server_players[peer_id] = _new_player_state(spawn)
	peer_joined.emit(peer_id)
	receive_snapshot.rpc(_server_players.duplicate(true))
	_set_status("Player %d joined" % peer_id)

func _on_peer_disconnected(peer_id: int) -> void:
	if is_server:
		_server_players.erase(peer_id)
		receive_snapshot.rpc(_server_players.duplicate(true))
	peer_left.emit(peer_id)
	_set_status("Player %d left" % peer_id)

func _on_connected_to_server() -> void:
	connected = true
	_set_status("Connected to match server")

func _on_connection_failed() -> void:
	leave()
	_set_status("Could not connect to match server")

func _on_server_disconnected() -> void:
	leave()
	_set_status("Match server disconnected")

func _set_status(message: String) -> void:
	status = message
	status_changed.emit(message)

@rpc("any_peer", "call_remote", "unreliable")
func submit_input(move: Vector2, yaw: float) -> void:
	if not is_server:
		return
	var sender := multiplayer.get_remote_sender_id()
	if not _server_players.has(sender):
		return
	var state: Dictionary = _server_players[sender]
	state["input"] = move.limit_length(1.0)
	state["yaw"] = yaw
	_server_players[sender] = state

@rpc("authority", "call_remote", "unreliable")
func receive_snapshot(snapshot: Dictionary) -> void:
	if is_server:
		return
	snapshot_received.emit(snapshot)
