local CrownAdvanceTipEventObj = {}

function CrownAdvanceTipEventObj:canTipsEventShow( )
	local crownManager = require("game.crown.CrownManager")
	local crownList = crownManager.crown_list
	if crownList == nil then return false end
	
	self.crownIdx = 0
	
	local maxClass = 0
	for idx, crown in ipairs(crownList) do
		if atoi(crown.class) > maxClass and crown.nextLvDesc then
			maxClass = atoi(crown.class)
			self.crownIdx = idx
		end
	end

	--都满阶
	if self.crownIdx == 0 then return false end

	local upLevel = crownManager.getCrownUpperLimitByClassAndId(maxClass, crownList[self.crownIdx].crownId)
	local nowLevel = crownList[self.crownIdx].level
	--Dprint("upLevel,nowLevel,self.crownIdx", upLevel, nowLevel, self.crownIdx)
	if nowLevel == upLevel then
		local goods = ""
		if crownManager.isNewCrown() then 
            goods = crownManager.getCrownGoods(maxClass, crownList[self.crownIdx].subClass, crownManager.crown_list[self.crownIdx].crownId)
        else
			goods = crownManager.getCrownGoodsByClassAndId(maxClass, crownList[self.crownIdx].crownId)
        end

		--Dprint("goods", goods)
		local solts = splitString(goods, ";")
		if #solts == 2 then
			local needItemId = atoi(solts[1])
			local needItemNum = atoi(solts[2])
			local tinfo = ToolController:call("getToolInfoForLua", needItemId)
        	local count = tinfo and tinfo:call("getCNT") or 0
        	--Dprint("count", count, needItemNum)
        	return count >= needItemNum
		else
			return false
		end
	else
		return false
	end
end

function CrownAdvanceTipEventObj:tipsEventGoto( )
	local view = nil 
	if require("game.crown.CrownManager").isNewCrown() then 
		view = Drequire("game.crown.CrownTopView"):create()
	else
		view = Drequire("game.crown.CrownMainView"):create(self.crownIdx or 1)
	end
	PopupViewController:addPopupInView(view)
end

return CrownAdvanceTipEventObj