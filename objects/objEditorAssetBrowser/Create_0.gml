
/// === ASSET BROWSER ===

// === РАЗМЕРЫ ОКНА ===
var _gui_w = display_get_gui_width();
var _gui_h = display_get_gui_height();

window_width = min(680, _gui_w - 32);
window_height = min(470, _gui_h - 32);

// === ПОЛОЖЕНИЕ ОКНА ===
window_x = _gui_w - window_width - 24;
window_y = _gui_h - window_height - 24;

// === ПЕРЕМЕЩЕНИЕ ===
is_dragging = false;
drag_offset_x = 0;
drag_offset_y = 0;

// === РАЗМЕРЫ ЭЛЕМЕНТОВ ===
header_height = 26;
tabs_height = 30;
close_size = 22;

// === BUILD: TYPE ===
build_type = "TILES";

// === BUILD: TILESET DISPLAY ===
tileset_display_scale = 2;

tileset_scroll_x = 0;
tileset_scroll_y = 0;

// === ПЕРЕТАСКИВАНИЕ TILESET ===
tileset_pan_dragging = false;
tileset_pan_start_x = 0;
tileset_pan_start_y = 0;
tileset_pan_start_scroll_x = 0;
tileset_pan_start_scroll_y = 0;

// === ВЫБОР ТАЙЛА ===
hover_tile_x = -1;
hover_tile_y = -1;

selected_tile_x = -1;
selected_tile_y = -1;
selected_tile_index = -1;

// === BUILD: TILESET DEFINITIONS ===
tileset_definitions = [
    {
        tileset: tlFloors,
        sprite: sprFloors,
        depth_offset: -2,
        tilemap_order: 0
    },
    {
        tileset: tlRugs,
        sprite: sprRugs,
        depth_offset: -1,
        tilemap_order: 1
    },
    {
        tileset: tlTiles,
        sprite: sprTiles,
        depth_offset: -0,
        tilemap_order: 2
    },
	{
        tileset: tlEdges,
        sprite: sprEdges,
        depth_offset:  1,
        tilemap_order: 3
    }
];

// === BUILD: TILESET DATA ===

tileset_ids = [];
tileset_names = [];
tileset_sprite_ids = [];

for (var i = 0; i < array_length(tileset_definitions); i++)
{
    var _definition = tileset_definitions[i];

    array_push(tileset_ids, _definition.tileset);
    array_push(tileset_names, tileset_get_name(_definition.tileset));
    array_push(tileset_sprite_ids, _definition.sprite);
}

// === ВЫБРАННЫЙ TILESET ===
selected_tileset_index = 0;
selected_tileset = array_length(tileset_names) > 0 ? tileset_names[0] : "";
selected_tileset_sprite = array_length(tileset_sprite_ids) > 0 ? tileset_sprite_ids[0] : -1;
tileset_dropdown_open = false;

// === ТРАНСФОРМАЦИЯ ТАЙЛА ===
tile_transform_flip = false;
tile_transform_mirror = false;
tile_transform_rotation = 0;

// === BUILD: TILESET INFO ===
tileset_index = array_length(tileset_ids) > 0 ? tileset_ids[0] : -1;
tileset_info = tileset_index != -1 ? tileset_get_info(tileset_index) : undefined;

// === BUILD: TILESET TEXTURE ===
tileset_texture = tileset_index != -1 ? tileset_get_texture(tileset_index) : -1;
tileset_uvs = tileset_index != -1 ? tileset_get_uvs(tileset_index) : [];

tileset_texel_width = tileset_texture != -1 ? texture_get_texel_width(tileset_texture) : 0;
tileset_texel_height = tileset_texture != -1 ? texture_get_texel_height(tileset_texture) : 0;


// === BUILD: TILE LAYERS ===

tile_layers = [
    {uid: 1, name: "Tiles", visible: true, locked: false, tilemaps: []},
    {uid: 2, name: "Edges", visible: true, locked: false, tilemaps: []}
];

next_layer_uid = 3;

active_layer = 0;


// === РАЗМЕРЫ TILEMAP ===

var _workspace = instance_find(objEditorWorkspace, 0);

if (_workspace == noone)
{
    show_debug_message("ERROR: objEditorWorkSpace не найден при создании Asset Browser.");
}
else
{
    var _map_width = _workspace.floor_width div 16;
    var _map_height = _workspace.floor_height div 16;

    var _floor_origin_x = _workspace.floor_x;
    var _floor_origin_y = _workspace.floor_y;


    // === СОЗДАНИЕ TILEMAP ===
    for (var i = 0; i < array_length(tile_layers); i++)
    {
        var _base_depth = -101 - i * 4;

        tile_layers[i].tilemaps = array_create(array_length(tileset_definitions));

        for (var j = 0; j < array_length(tileset_definitions); j++)
        {
            var _definition = tileset_definitions[j];

            var _tileset_name = tileset_get_name(_definition.tileset);
            var _layer_depth = _base_depth + _definition.depth_offset;

            var _editor_layer = layer_create(
                _layer_depth,
                "Editor_TL" + string(i + 1) + "_" + _tileset_name
            );

            var _tilemap = layer_tilemap_create(
                _editor_layer,
                _floor_origin_x,
                _floor_origin_y,
                _definition.tileset,
                _map_width,
                _map_height
            );

            tile_layers[i].tilemaps[_definition.tilemap_order] = {
                tileset: _definition.tileset,
                layer_id: _editor_layer,
                tilemap_id: _tilemap
            };
        }
    }
}


// === ПРОКРУТКА TILE LAYERS ===
layers_scroll = 0;
layers_visible_count = 3;
layers_row_height = 26;

layers_scroll_dragging = false;
layers_scroll_drag_offset = 0;


// === ПЕРЕИМЕНОВАНИЕ TILE LAYERS ===
rename_active = false;
rename_layer_index = -1;

last_layer_click = -1;
last_layer_click_time = 0;

rename_double_click_time = 350;

// === УДАЛЕНИЕ TILE LAYERS ===
delete_confirm_active = false;
delete_confirm_index = -1;

// === ПЕРЕТАСКИВАНИЕ TILE LAYERS ===
layer_dragging = false;
layer_drag_candidate = -1;
layer_drag_start_x = 0;
layer_drag_start_y = 0;
layer_drag_mouse_y = 0;
layer_drag_target = -1;

// === ПОДСКАЗКИ ИНСТРУМЕНТОВ ===
tooltip_target = "";
tooltip_timer = 0;
tooltip_delay = 30;
tooltip_alpha = 0;
