--[[
    StrongestLordEventCell
    最强领主-活动主页面-获取积分途径Cell
]]

local StrongestLordEventCell = class("StrongestLordEventCell", function()
	return cc.Layer:create()
end)

function StrongestLordEventCell:create()
	local view = StrongestLordEventCell.new()
	Drequire("game.WelfareIntegrate.StrongestLord.StrongestLordEventCell_ui"):create(view, 0)
	return view
end

function StrongestLordEventCell:refreshCell(info, idx)
	local name = CCCommonUtilsForLua:call("getNameById", info)
    self.ui.m_nameTxt:setString(name)
    local point = CCCommonUtilsForLua:call("getPropById", info, "points")
    self.ui.m_pointTxt:setString(point)
end

return StrongestLordEventCell