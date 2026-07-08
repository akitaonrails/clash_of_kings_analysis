local Glory6NewArmyCommand = class("Glory6NewArmyCommand")
local Glory6Manager = require("game.Glory6.Glory6Manager")
--使用经验道具进行强化
local Glory6StrengthenByToolCmd = class("Glory6StrengthenByToolCmd", LuaCommandBase)
function Glory6StrengthenByToolCmd.req(uuid,itemUuid)
    local ret = Glory6StrengthenByToolCmd.new()
    ret:initWithName("strengthen.itemUpgrade")
    ret:putParam("uuid", CCString:create(uuid))
    ret:putParam("itemUuid",CCString:create(itemUuid))
    ret:send()
    return ret
end

function Glory6StrengthenByToolCmd:handleReceive(dict)
    local tbl,params = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end
    CCSafeNotificationCenter:postNotification("msg.Glory6StrengthenExpGoodsView.refreshView",params)
    return true
end

--祷告祝福
local Glory6StrengthenBlessBuffCmd = class("Glory6StrengthenBlessBuffCmd", LuaCommandBase)
function Glory6StrengthenBlessBuffCmd.req()
    local ret = Glory6StrengthenBlessBuffCmd.new()
    ret:initWithName("strengthen.bless")
    ret:send()
    return ret
end

function Glory6StrengthenBlessBuffCmd:handleReceive(dict)
    local tbl,params = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end
    Glory6Manager.updateBlessData(tbl)
    CCSafeNotificationCenter:postNotification("Glory6_strengthen_bless")
    return true
end
------------------------------------------------
function Glory6NewArmyCommand:reqStrengthenByTool(uuid,itemUuid)
    Glory6StrengthenByToolCmd.req(uuid,itemUuid)
end

function Glory6NewArmyCommand:reqChangeBlessBuff()
    Glory6StrengthenBlessBuffCmd.req()
end

return Glory6NewArmyCommand
