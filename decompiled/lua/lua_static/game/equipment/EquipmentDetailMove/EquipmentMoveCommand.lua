--[[
    EquipmentMoveCommand
	装备强化转移协议
	
	* cmd: equip.transferStrgth
		* 输入：
			*  fromUuid：要转移出的强化装备uuid
			*  toUuid：要转移入的强化装备uuid
		* 输出：
			*  fromUuid：要转移出的强化装备uuid
			*  toUuid：要转移入的强化装备uuid
			*  fromStrLevel: 转移出装备的新强化等级
			*  toStrLevel：转移入的装备的新强化等级
			*  fromEquip: 转移装备
			*  toEquip: 目标装备
]]

local EquipmentMoveCommand = class("EquipmentMoveCommand", LuaCommandBase)

function EquipmentMoveCommand.create(fromUuid, toUuid, typeList)
    local ret = EquipmentMoveCommand.new()
    ret:initWithName("equip.transferStrgth")
	ret:putParam("fromUuid", CCString:create(fromUuid))
	ret:putParam("toUuid", CCString:create(toUuid))
	ret:putParam("typeList", CCString:create(typeList))
	ret.typeList = typeList
    return ret
end

function EquipmentMoveCommand:handleReceive(dict)
    local tbl, param_dict = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

	-- dump(tbl, "EquipmentMoveCommand", 10)
	--孔位转移卸掉宝石
	if string.find(self.typeList, "1") then		
		local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()

		local function updateGemPos(uuid)
			local equipInfo = EquipmentController:call("getMyEquipInfoByUuid", uuid)
			local eGems = EquipmentGemController:getEquipGems(equipInfo:call("getGems"))
			for i = 1, 3 do
				if eGems[i] then
					eGems[i].pos = 0
				end
			end
		end
		
		updateGemPos(tbl.fromUuid)
		updateGemPos(tbl.toUuid)
	end
	
	--转移装备
	if param_dict:objectForKey("fromEquip") then
    	local data = param_dict:objectForKey("fromEquip")
    	local equipInfo = MyEquipmentInfo:call("create", data)
		EquipmentController:call("addMyEquipmentInfoToList", equipInfo)
	end

	--目标装备
	if param_dict:objectForKey("toEquip") then
    	local data = param_dict:objectForKey("toEquip")
    	local equipInfo = MyEquipmentInfo:call("create", data)
		EquipmentController:call("addMyEquipmentInfoToList", equipInfo)
	end

    CCSafeNotificationCenter:postNotification("EquipmentDetailMove:refreshView", param_dict)
    return true
end

return EquipmentMoveCommand