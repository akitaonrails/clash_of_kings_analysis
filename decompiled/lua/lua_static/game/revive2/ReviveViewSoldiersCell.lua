--[[ 
    流亡者之塔-待召回士兵列表单元格
 ]]
local ReviveViewSoldiersCell = class("ReviveViewSoldiersCell", function()
	return cc.Layer:create()
end)

function ReviveViewSoldiersCell:create()
	local view = ReviveViewSoldiersCell.new()
	Drequire("game.revive2.ReviveViewSoldiersCell_ui"):create(view, 0)
	return view
end

function ReviveViewSoldiersCell:refreshCell(info, idx)
	local _name = CCCommonUtilsForLua:getPropByIdGroup("arms",info.id, "name")
	self.ui.m_labelName:setString(getLang(_name))

	local _num = atoi(info.value)
	self.ui.m_labelNum:setString(CC_CMDITOA(_num))

	self.ui.m_nodeIcon:removeAllChildren()

	local iconStr = CCCommonUtilsForLua:call("getPropByIdGroup","arms",info.id,"icon")
    iconStr = string.format("%s_small.png", iconStr)
	local icon = SoldierIconCell:call("create", iconStr, 80, info.id, true, 0)
	self.ui.m_nodeIcon:addChild(icon)
end

return ReviveViewSoldiersCell