--@author:MM
--@data:2017.02.16
--@desc:一些Editor中的配置。

--class
local EditorConfig = EditorConfig or {}

--const
EditorConfig.EDITOR = 1
EditorConfig.GAME = 2

--field
EditorConfig.mode = EditorConfig.GAME
EditorConfig.uiSuffix = "_ui"

function EditorConfig:cheers()
    --test code here
end

return EditorConfig

