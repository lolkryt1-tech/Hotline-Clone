
/// @function scrEditorWorkspaceCommitRectanglePreview()
/// @description Подтверждает временное стирание прямоугольной области.

function scrEditorWorkspaceCommitRectanglePreview()
{
    // Оставляем Tilemap в текущем очищенном состоянии.
    // Снимок больше не понадобится.

    rectangle_preview_cells = [];

    if (ds_exists(rectangle_preview_lookup, ds_type_grid))
        ds_grid_clear(rectangle_preview_lookup, 0);

    rectangle_preview_layer = -1;

    rectangle_preview_min_x = -1;
    rectangle_preview_max_x = -1;
    rectangle_preview_min_y = -1;
    rectangle_preview_max_y = -1;
}
