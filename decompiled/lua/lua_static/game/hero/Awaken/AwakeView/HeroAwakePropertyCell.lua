--[[
    HeroAwakePropertyCell
    英雄觉醒-Cell
]]

local HeroAwakePropertyCell = class("HeroAwakePropertyCell", cc.Layer)

function HeroAwakePropertyCell:create(idx)
    local view = HeroAwakePropertyCell.new()
    Drequire("game.hero.Awaken.AwakeView.HeroAwakePropertyCell_ui"):create(view, 0)
    if view ~= nil and view:initView() then
        return view
    end
end

function HeroAwakePropertyCell:initView()

    return true
end

function HeroAwakePropertyCell:refreshCell(cellInfo, idx)
    if not cellInfo then
        return
    end

    self.m_data = cellInfo
    self.ui.m_infoLabel:setString(self.m_data.value.desc)
    self.ui.m_icon:setSpriteFrame(CCLoadSprite:call("loadResource", self.m_data.value.icon .. ".png"))
    CCCommonUtilsForLua:setSpriteMaxSize(self.ui.m_icon, 60, true)
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_icon, not self.m_data.hasBenefit)

    local task_go_type = self.m_data.value.task_go_type
    self.ui.m_gotoBtn:setVisible(task_go_type and task_go_type ~= "")
end

function HeroAwakePropertyCell:onClickGoTo()
    local task_go_type = self.m_data.value.task_go_type
    if task_go_type and task_go_type ~= "" then
        CCCommonUtilsForLua.jumpToTarget(self.m_data.value.task_go_type, self.m_data.value.task_go)
    end
end

return HeroAwakePropertyCell