-- @Author: yanwei
-- @Date: 2020-12-18 11:10:53
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-12-18 11:10:53
-- 通用的changeCell l列表中属性全部显示
local FTIconBase = Drequire('game.formationTrain.new.FTIconBase')
local FTNewChangeCell = Drequire('game.formationTrain.new.main.FTNewChangeCell')
local FTNewChangeCell2 = class('FTNewChangeCell2', FTNewChangeCell)

function FTNewChangeCell2:create( page, btns )
	-- body
	local view = FTNewChangeCell2.new()
	CCBLoadFile('FTNewChangeCell', view)
	if view:initView(page, btns) then
		return view
	end
end

function FTNewChangeCell2:refreshCell(info , idx)
    FTNewChangeCell.refreshCell(self, info, idx)
    self:changeViewSize()
end

function FTNewChangeCell2:refreshTableView()
end

function FTNewChangeCell2:changeViewSize()
    -- 改变cell大小
    self.m_tableView:setTouchEnabled(false)
    local baseHight = 156
    local proHeight = #self.datas * 26
    local height = math.max(baseHight, proHeight)
    local dh = height-baseHight --差值

    local size = self:getContentSize()
    self.m_rootNode:setPositionY(size.height/2+dh/2)
    self.m_bg:setContentSize(cc.size(size.width, size.height+dh-3))
    self.m_nodeState:setPositionY(70+dh/2)
    self.m_nodeList:setPositionY(-98-dh/2)
    self.m_btnNode:setPositionY(-dh/2)
    self.m_sprLine:setPositionY(size.height/2+dh/2-2)
    self.m_tableView:setViewSize(cc.size(self.m_tableView:getViewSize().width, height))
    self.m_tableView:reloadData()
end

return FTNewChangeCell2