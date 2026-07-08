--[[ 
    流亡者之塔-已召回士兵列表单元格
 ]]
local ReviveViewHistorySoldiersCell = class("ReviveViewHistorySoldiersCell", function()
	return cc.Layer:create()
end)

function ReviveViewHistorySoldiersCell:create()
	local view = ReviveViewHistorySoldiersCell.new()
	Drequire("game.revive2.ReviveViewHistorySoldiersCell_ui"):create(view, 0)
	return view
end

function ReviveViewHistorySoldiersCell:refreshCell(info, idx)
	local _stamp = tonumber(info.stamp) or 0
	self.ui.m_labelTime:setString(CCCommonUtilsForLua:call("timeStampToDate", _stamp/1000))
	self.ui.m_labelItem:setString(info.item)
	self.ui.m_labelRevive:setString(CC_CMDITOA(info.revive))
end

return ReviveViewHistorySoldiersCell