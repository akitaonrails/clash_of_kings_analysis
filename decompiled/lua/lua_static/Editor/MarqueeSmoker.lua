--@author:MM
--@data:2017.03.08
--@desc:部分针对Marquee的操作。

--#pre
local Drequire = Drequire
local Dprint = Dprint
local EditorConfig = Drequire("Editor.EditorConfig")
local CustomUtility = Drequire("Editor.CustomUtility")
local type = type
local cc = cc

--#class
local MarqueeSmoker = {}

--#function
--设置Marquee的文本，同时适配style，波斯/阿拉伯是比较奇葩的。
function MarqueeSmoker:setText(marquee, dialogId, ...)
    local text = CustomUtility:GetLang(dialogId, ...)
    marquee:setString(text)
    CustomUtility:FitMarqueeStyle(marquee)
end

return MarqueeSmoker
