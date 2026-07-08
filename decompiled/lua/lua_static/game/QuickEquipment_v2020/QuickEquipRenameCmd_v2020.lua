--[[
    QuickEquipRenameCmd_v2020_v2020
    一键切换 - 分组改名
]]

local QuickEquipmentController_v2020 = require("game.QuickEquipment_v2020.QuickEquipmentController_v2020").getInstance()

local QuickEquipRenameCmd_v2020 = class('QuickEquipRenameCmd_v2020', LuaCommandBase)
function QuickEquipRenameCmd_v2020.create(index, name)
    local ret = QuickEquipRenameCmd_v2020.new()
    ret:initWithName("oneKeyLoad.comment")
    ret:putParam("index", CCInteger:create(index))
    ret:putParam("comment", CCString:create(name))
    
    ret.v_groupIndex = index
    ret.v_groupName = name
    return ret
end

function QuickEquipRenameCmd_v2020:handleReceive( dict )
    local tbl = self:parseMsg(dict)
    if type(tbl) == 'boolean' then
        return tbl
    end

    QuickEquipmentController_v2020.getInstance():ackRenameGroup(self.v_groupIndex, self.v_groupName)
end

return QuickEquipRenameCmd_v2020