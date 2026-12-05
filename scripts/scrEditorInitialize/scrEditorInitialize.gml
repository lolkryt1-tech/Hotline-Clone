
/// @function scrEditorInitialize()
/// @description Инициализирует основные данные редактора и две независимые системы истории.

function scrEditorInitialize()
{
    // === ДАННЫЕ УРОВНЯ ===

    level_data = {
        floors: []
    };

    // === СОСТОЯНИЕ РЕДАКТОРА ===

    editor_state = {
        current_floor_index: 0,
        active_tool: "SELECT",
        active_layer_id: -1,
        selected_items: []
    };

    // === ИНТЕРФЕЙС ===

    editor_ui = {
        asset_browser: {
            is_open: true,
            active_tab: "BUILD"
        },

        tools: {
            is_open: true
        },

        inspector: {
            is_open: true
        }
    };

    // === ИСТОРИЯ ДЕЙСТВИЙ ===

    if (!variable_instance_exists(id, "editor_history")
    || !is_struct(editor_history))
    {
        editor_history = {
            // Локальная история активного этажа
            actions: [],
            position: 0,

            // Общие обработчики действий
            handlers: [],

            // Глобальная история уровня
            global_actions: [],
            global_position: 0,

            // UID этажа, чья локальная история загружена
            active_room_uid: 0
        };
    }
    else
    {
        // Локальная история

        if (!variable_struct_exists(editor_history, "actions")
        || !is_array(editor_history.actions))
        {
            editor_history.actions = [];
        }

        if (!variable_struct_exists(editor_history, "position"))
            editor_history.position = 0;

        // Обработчики

        if (!variable_struct_exists(editor_history, "handlers")
        || !is_array(editor_history.handlers))
        {
            editor_history.handlers = [];
        }

        // Глобальная история

        if (!variable_struct_exists(editor_history, "global_actions")
        || !is_array(editor_history.global_actions))
        {
            editor_history.global_actions = [];
        }

        if (!variable_struct_exists(editor_history, "global_position"))
            editor_history.global_position = 0;

        // Активный этаж

        if (!variable_struct_exists(editor_history, "active_room_uid"))
            editor_history.active_room_uid = 0;
    }

    editor_initialized = true;

    return true;
}
