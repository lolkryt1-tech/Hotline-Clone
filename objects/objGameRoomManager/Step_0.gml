
/// === ТЕСТОВОЕ ПЕРЕКЛЮЧЕНИЕ КОМНАТ ===

// === ПЕРЕКЛЮЧЕНИЕ ПО F8 ===

if (keyboard_check_pressed(vk_f8))
{
    var _target_room = "lvl0";

    if (room_id == "lvl0")
    {
        _target_room = "lvl1";
    }

    scrGameRoomSwitch(_target_room);
}

// === ВОЗВРАТ В РЕДАКТОР ===

if (keyboard_check_pressed(vk_f6))
{
	scrDestroyManagers();
    room_goto(rmLevelEditor);
	instance_destroy();
}
