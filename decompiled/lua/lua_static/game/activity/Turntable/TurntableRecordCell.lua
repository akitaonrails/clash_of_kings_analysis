--[[ 
	战损玩家促活活动-抽奖记录单元格
	2019.4.3	Awen
 ]]
local TurntableRecordCell = class("TurntableRecordCell", function()
	return cc.Layer:create()
end)
TurntableRecordCell.__index = TurntableRecordCell

function TurntableRecordCell:create()
	local view = TurntableRecordCell.new()
	Drequire("game.activity.Turntable.TurntableRecordCell_ui"):create(view, 0)
	return view
end

function TurntableRecordCell:refreshCell(info, idx)
    -- 白色  1  c7beb3 199, 190, 179 
    -- 绿色  2  56e578 86, 229, 120
    -- 蓝色  3  4599f8 69, 153, 248
    -- 紫色  4  af49ea 175, 73, 234
    -- 橙色  5  e8771f 232, 119, 31
    -- 金色  6  edd538 237, 213, 56

    local _txtColor = cc.c3b(34, 107, 47)
    local color = info.color
    if color == "1" then
        _txtColor = cc.c3b(199, 190, 179)
    elseif color == "2" then
        _txtColor=(cc.c3b(86, 229, 120))
    elseif color == "3" then
        _txtColor=(cc.c3b(69, 153, 248))
    elseif color == "4" then
        _txtColor=(cc.c3b(175, 73, 234))
    elseif color == "5" then
        _txtColor=(cc.c3b(232, 119, 31))
    elseif color == "6" then
        _txtColor=(cc.c3b(237, 213, 56))
    end

	self.ui.m_label1:setColor(_txtColor)
	self.ui.m_label2:setColor(_txtColor)

	local tInfo= ToolController:call("getToolInfoByIdForLua", tonumber(info.item_id))
	local name = tInfo:call("getName")
	self.ui.m_label1:setString(tInfo:call("getName"))

	self.ui.m_label2:setString(CC_CMDITOA(tonumber(info.num)))
end


return TurntableRecordCell