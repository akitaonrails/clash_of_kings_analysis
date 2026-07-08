--[[
    EpochInfoCell
    纪元信息Cell
]]

local EpochInfoCell = class("EpochInfoCell", CCTableViewCell)

function EpochInfoCell:create(param, parentView)
	local view = EpochInfoCell.new()
	Drequire("game.Epoch.EpochInfoCell_ui"):create(view, param.viewSize)
	if view:initView(param, parentView) then
		return view
	end
end

function EpochInfoCell:initView(param, parentView)
    self.m_controller = require("game.Epoch.EpochController").getInstance()
    self.m_epochInfo = param.itemData
    self.ui.m_tableView:setTouchEnabled(false)
    self:refreshCell(param)
    return true
end

function EpochInfoCell:refreshCell(data)
    self.m_idx = data.index
    self.m_epochInfo = data.itemData

    self.ui.m_epochName:setString(getLang(self.m_epochInfo:getEpochName()))
    self.ui.m_epochDesc:setString(getLang(self.m_epochInfo:getEpochDesc()))
    self.ui.m_epochSprite:setSpriteFrame(CCLoadSprite:call("loadResource", self.m_epochInfo:getEpochImage()))

    -- 刷新进度条
    local progressData = self.m_epochInfo:getProgressData()
    self.ui:setTableViewDataSource("m_tableView", progressData)

    if self.m_controller:isEpochArrived(self.m_epochInfo:getEpochId()) then
        if self.m_controller:isCurrentEpoch(self.m_epochInfo:getEpochId()) then
            self.ui.m_arrivedLabel:setString(getLang("52145739")) -- 52145739=激活中
            CCCommonUtilsForLua:setSpriteGray(self.ui.m_arrivedSprite, false)
        else
            self.ui.m_arrivedLabel:setString(getLang("52145740")) -- 52145740=已达成
            CCCommonUtilsForLua:setSpriteGray(self.ui.m_arrivedSprite, false)
        end
    else
        self.ui.m_arrivedLabel:setString(getLang("52145738")) -- 52145738=未解锁
        CCCommonUtilsForLua:setSpriteGray(self.ui.m_arrivedSprite, true)
    end
end

function EpochInfoCell:onEnter()

end

function EpochInfoCell:onExit()

end

return EpochInfoCell