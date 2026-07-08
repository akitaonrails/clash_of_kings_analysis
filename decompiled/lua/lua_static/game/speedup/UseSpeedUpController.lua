--[[ 
    使用加速道具控制类
    2019.6.18   Awen
 ]]

local UseSpeedUpController = class("UseSpeedUpController")
---------------------------------------------------- 
 
local _instance = nil
function UseSpeedUpController.getInstance()
    if _instance == nil then
        _instance = UseSpeedUpController.new()
    end
    return _instance
end

-- 接收CPP调用
function UseSpeedUpController:fireEventRef(newKey, dict)
    Dprint("UseSpeedUpController:fireEventRef", newKey)
    if newKey == "openUI" then
        local _data = dictToLuaTable(dict)
        self:openUI(_data.type, _data.buildingKey, _data.qid)
    end
end

function UseSpeedUpController:openUI(type, buildingKey, qid)
	local view = Drequire('game.speedup.UseSpeedUpView').create(type, buildingKey, qid)
	PopupViewController:addPopupInView(view)
end

return UseSpeedUpController