-------------------------------------------- CivilizationDetailRuleCell Start --------------------------------------------
local CivilizationDetailRuleCell = class("CivilizationDetailRuleCell", function()
    return cc.Layer:create()
end)

function CivilizationDetailRuleCell:create(idx)
    local ret = CivilizationDetailRuleCell.new()
    Drequire("game.civilization.prestige.CivilizationDetailRuleCell_ui"):create(ret)
    return ret
end

function CivilizationDetailRuleCell:refreshCell(info , idx)

	self.ui.m_Label1:setString(getLang(info.reputation_action_dialog))
	local curRep = tonumber(info.current_reputation)
	local effect2270 = CCCommonUtilsForLua:call("getEffectValueByNum",2270) -- 2270:声望获取加成
	local effect2271 = CCCommonUtilsForLua:call("getEffectValueByNum",2271) -- 2271:杀兵声望加成
	local effect2272 = CCCommonUtilsForLua:call("getEffectValueByNum",2272) -- 2272:杀怪声望加成
	local addPercentage = effect2270
	if info.actionType == 1 then --击杀野怪
		addPercentage = addPercentage + effect2272
	elseif info.actionType == 3 then --击杀士兵
		addPercentage = addPercentage + effect2271
	end
	curRep = math.floor(curRep * (1 + addPercentage / 100))
	if curRep > 0 then
   		curRep = "+" .. curRep
   	end
	self.ui.m_Label2:setString(CC_CMDITOA(curRep))
	
	curRep = tonumber(info.other_reputation)
	curRep = math.floor(curRep*(1 + addPercentage / 100))
	if curRep > 0 then
   		curRep = "+" .. curRep
   	end
	self.ui.m_Label3:setString(CC_CMDITOA(curRep))
	curRep = tonumber(info.reputation_point)
	if curRep > 0 then
   		curRep = "+" .. curRep
   	end
	self.ui.m_Label4:setString(CC_CMDITOA(curRep))
end

function CivilizationDetailRuleCell:onEnter()
end

function CivilizationDetailRuleCell:onExit()
end

-------------------------------------------- CivilizationDetailRuleCell End --------------------------------------------

return CivilizationDetailRuleCell