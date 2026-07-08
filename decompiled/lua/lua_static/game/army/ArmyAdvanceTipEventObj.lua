local ArmyAdvanceTipEventObj = {}

local armyType2buildIndx = {
	["0"] = 423000,	--兵营
	["1"] = 424000,	--马厩
	["2"] = 425000,	--靶场
	["3"] = 426000,	--战车
}

function ArmyAdvanceTipEventObj:canTipsEventShow( )
	local armyController = require("game.army.ArmyController")
	self.tabIdx = -1
	local maxLv = -1
	if armyController:cacheData() then
		for k, v in ipairs4ScatteredT(armyType2buildIndx) do
			local lv, nextLv = armyController:getTotalLv(atoi(k))
			if lv > maxLv and lv < nextLv then --lv >= nextLv代表满级
				maxLv = lv
				self.tabIdx = atoi(k)
			end
		end

		if self.tabIdx < 0 then return false end

		local _, _, cost, costExtra, _ = armyController:getExpCost(self.tabIdx, maxLv)
		local slot = string.split(cost, ';')
		if slot and #slot == 2 then
			local toolInfo = ToolController:call("getToolInfoByIdForLua", atoi(slot[1]))
			local ownNum = toolInfo:call("getCNT")
			local needNum = slot[2] + atoi(costExtra)
			return ownNum >= needNum
		else
			return false
		end
	else
		armyController:reqOpenUiData()
		return false
	end
end

function ArmyAdvanceTipEventObj:tipsEventGoto( )
	local buildIndex = self.tabIdx and armyType2buildIndx[tostring(self.tabIdx)] or 423000
	local view = Drequire("game.army.ArmyUpView").create(buildIndex)
	PopupViewController:call("addPopupInView", view)
end

return ArmyAdvanceTipEventObj