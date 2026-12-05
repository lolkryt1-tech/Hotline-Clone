// === ДАННЫЕ УРОВНЯ ===

level_name = "My_Level";
room_id = "lvl0";

room_loaded = false;
loading = false;

// === GAMEPLAY: TILESET DEFINITIONS ===

tileset_definitions = [
    {
        tileset: tlFloors,
        depth_offset: -2,
        tilemap_order: 0
    },
    {
        tileset: tlRugs,
        depth_offset: -1,
        tilemap_order: 1
    },
    {
        tileset: tlTiles,
        depth_offset: 0,
        tilemap_order: 2
    },
    {
        tileset: tlEdges,
        depth_offset: 1,
        tilemap_order: 3
    }
];

// === GAMEPLAY: TILE LAYERS ===

tile_layers = [];

// === ДАННЫЕ ЗАГРУЖЕННОЙ КОМНАТЫ ===

room_data = undefined;

// === РАЗМЕРЫ TILEMAP ===

map_width = 0;
map_height = 0;


// === ЗАГРУЗКА ИГРОВОЙ КОМНАТЫ ===
scrGameRoomSwitch(room_id);