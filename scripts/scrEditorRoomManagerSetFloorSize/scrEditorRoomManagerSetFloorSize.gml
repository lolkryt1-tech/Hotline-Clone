/// @function scrEditorRoomManagerSetFloorSize(_room)
/// @description Устанавливает размеры рабочей области выбранного этажа.

function scrEditorRoomManagerSetFloorSize(_room)
{
    var _workspace = instance_find(objEditorWorkspace, 0);

    if (_workspace == noone)
        return false;

    _workspace.floor_width = _room.width;
    _workspace.floor_height = _room.height;

    return true;
}
