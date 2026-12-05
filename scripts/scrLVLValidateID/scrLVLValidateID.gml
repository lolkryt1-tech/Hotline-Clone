/// @function scrLVLValidateID(_id)
/// @description Проверяет допустимость идентификатора этажа.

function scrLVLValidateID(_id)
{
    if (!is_string(_id) || _id == "")
        return false;

    var _invalid_chars = ["/", "\\", ":", "*", "?", "\"", "<", ">", "|"];

    for (var i = 0; i < array_length(_invalid_chars); i++)
    {
        if (string_pos(_invalid_chars[i], _id) > 0)
            return false;
    }

    return true;
}