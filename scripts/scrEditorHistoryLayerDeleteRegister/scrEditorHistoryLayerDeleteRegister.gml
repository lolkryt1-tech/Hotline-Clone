/// @function scrEditorHistoryLayerDeleteRegister()
/// @description Регистрирует обработчики удаления логического слоя.

function scrEditorHistoryLayerDeleteRegister()
{
    return scrEditorHistoryRegister(
        "LAYER_DELETE",
        scrEditorHistoryLayerDeleteUndo,
        scrEditorHistoryLayerDeleteRedo
    );
}