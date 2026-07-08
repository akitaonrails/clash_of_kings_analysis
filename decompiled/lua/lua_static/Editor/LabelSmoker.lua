--@author:MM
--@data:2017.02.18
--@desc:部分针对Label的操作。

--#pre
local Drequire = Drequire
local Dprint = Dprint
local EditorConfig = Drequire("Editor.EditorConfig")
local CustomUtility = Drequire("Editor.CustomUtility")
local type = type
local cc = cc

--#class
local LabelSmoker = {}

--#function
--设置Label的文本。
function LabelSmoker:setText(label, dialogId, ...)
    local text = CustomUtility:GetLang(dialogId, ...)
    label:setString(text)
end

return LabelSmoker
