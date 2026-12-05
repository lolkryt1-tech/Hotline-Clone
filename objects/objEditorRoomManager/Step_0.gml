// === СОХРАНЕНИЕ TLS ===

if (keyboard_check_pressed(ord("P")))
{
    if (is_room_loaded)
    {
        var _saved = scrEditorSaveTLS(
            level_name,
            active_room_id
        );

        if (_saved)
        {
            rooms[active_room_index].exists = true;
            show_debug_message("ROOM SAVED: " + active_room_id);
        }
        else
        {
            show_debug_message("ROOM SAVE FAILED: " + active_room_id);
        }
    }
}

// === ЗАГРУЗКА TLS ===

if (keyboard_check_pressed(ord("L")))
{
    if (is_room_loaded)
    {
        var _loaded = scrEditorLoadTLS(
            level_name,
            active_room_id
        );

        show_debug_message("TLS LOAD RESULT: " + string(_loaded));
    }
}

// === СОЗДАНИЕ НОВОГО ЭТАЖА ===

if (keyboard_check_pressed(ord("N")))
{
    var _created = scrEditorRoomManagerCreateRoom();

    if (_created)
        show_debug_message("ROOM CREATED");
    else
        show_debug_message("ROOM CREATE FAILED");
}


// === УДАЛЕНИЕ ТЕКУЩЕГО ЭТАЖА ===

if (keyboard_check_pressed(vk_delete))
{
    var _deleted = scrEditorRoomManagerDeleteRoom();

    if (_deleted)
        show_debug_message("ROOM DELETED");
    else
        show_debug_message("ROOM DELETE FAILED");
}


// === ПЕРЕКЛЮЧЕНИЕ КОМНАТ ===

if (is_room_loaded && !is_switching)
{
    for (var i = 0; i < 9; i++)
    {
        if (keyboard_check_pressed(ord("1") + i))
        {
            if (i < array_length(rooms))
            {
                var _room_id = rooms[i].id;

                scrEditorRoomManagerSwitch(_room_id);
            }

            break;
        }
    }
}
