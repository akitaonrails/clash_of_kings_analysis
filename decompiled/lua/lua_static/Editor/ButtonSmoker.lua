--@author:MM
--@data:2017.02.16
--@desc:用来激活Button的调用，在Editor和Game中有不同的表现。

--pre
local Drequire = Drequire
local Dprint = Dprint
local EditorConfig = Drequire("Editor.EditorConfig")
local CustomUtility = Drequire("Editor.CustomUtility")
local type = type
local cc = cc

--class
local ButtonSmoker = {}

--打开 窗口级 UI。
--path:将要打开的view的路径。
function ButtonSmoker:openUiInWindow(ui, path, pSender, event)
    --技术习惯在create使用参数来创建view，那么game环境的openUi就不实现了，交给按钮的回调事件吧。
    -- local filePath = path
    -- local VIEW_LUA = Drequire(filePath)
    -- if VIEW_LUA then
    --     local view = VIEW_LUA:create()
    --     CustomUtility:OpenUiInWindow(view)
    -- else
    --     Dprint("ButtonSmoker:openUiInWindow error! file not exists! filePath=", filePath)
    -- end
end

--打开 全屏级 UI。
--path:将要打开的view的路径。
function ButtonSmoker:openUiInScreen(ui, path, pSender, event)
    --技术习惯在create使用参数来创建view，那么game环境的openUi就不实现了，交给按钮的回调事件吧。
    -- local filePath = path
    -- local VIEW_LUA = Drequire(filePath)
    -- if VIEW_LUA then
    --     local view = VIEW_LUA:create()
    --     CustomUtility:OpenUiInScreen(view)
    -- else
    --     Dprint("ButtonSmoker:openUiInScreen error! file not exists! filePath=", filePath)
    -- end
end

--关闭ui自己。
function ButtonSmoker:closeUi(ui, pSender, event)
    --或许需要改为由技术在forwardFuntion里自行控制关闭ui，先代理处理。
    -- CustomUtility:CloseUi(ui)
end

--没有任何事件的按钮，直接转发给ui.owner。
function ButtonSmoker:forwardFunction(ui, funcName, pSender, event)
    if ui.owner and "function" == type(ui.owner[funcName]) then
        ui.owner[funcName](ui.owner, pSender, event)
    end
end

--设置按钮的文本。
function ButtonSmoker:setText(btn, dialogId, ...)
    local text = CustomUtility:GetLang(dialogId, ...)
    btn:setTitleForState(text, cc.CONTROL_STATE_NORMAL)
    btn:setTitleForState(text, cc.CONTROL_STATE_HIGH_LIGHTED)
    btn:setTitleForState(text, cc.CONTROL_STATE_DISABLED)
    -- btn:setTitleForState(text, cc.CONTROL_STATE_SELECTED) --no need
end

--全部抽象事件。
-- function ButtonSmoker:rockAction()
-- end

return ButtonSmoker


