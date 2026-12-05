
depth = -90;

level_name = "";

rooms = [];

active_room_index = -1;
active_room_id = "";
start_room_id = "";

next_room_uid = 1;
next_layer_uid = 1;

is_switching = false;
is_room_loaded = false;

// === ИНИЦИАЛИЗАЦИЯ КОМНАТ ===

// Имя открываемого уровня
var _level_name = "My_Level";

scrEditorRoomManagerInitialize(_level_name);
scrEditorRoomManagerLoadInitial();
