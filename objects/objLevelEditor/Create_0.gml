window_mouse_set_locked(false);
window_set_cursor(cr_arrow);
draw_set_font(-1);

scrEditorInitialize();

scrEditorHistoryTileCellsRegister();
scrEditorHistoryLayerDeleteRegister();

// === СОЗДАНИЕ КОМПОНЕНТОВ ===

if (!instance_exists(objEditorWorkspace))
    instance_create_depth(x, y, 10, objEditorWorkspace);

if (!instance_exists(objEditorAssetBrowser))
    instance_create_depth(x, y, -100, objEditorAssetBrowser);

if (!instance_exists(objEditorRoomManager))
    instance_create_depth(x, y, -90, objEditorRoomManager);
