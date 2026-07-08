-------------------------------------------- NewRecallUnActivityCell Start --------------------------------------------
local NewRecallUnActivityCell = class("NewRecallUnActivityCell", function()
    return cc.Layer:create()
end)
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

function NewRecallUnActivityCell:create(idx)
    local ret = NewRecallUnActivityCell.new()
    Drequire("game.activity.NewRecall.NewRecallUnActivityCell_ui"):create(ret)

    return ret
end

-- curDay = tonumber(data.curDay),
-- todayGet = tonumber(data.todayGet),
-- dayIndex = i,
-- reward = rewards,
-- parent = self.ui.m_aListNode,
function NewRecallUnActivityCell:refreshCell(info , idx)
    self.m_info = info
    if info.dayIndex == info.curDay then
        -- 今天
        if info.todayGet == 1 then
            self.ui.m_yesSprite:setVisible(true)
            self.ui.m_getButton:setVisible(false)
        else
            self.ui.m_yesSprite:setVisible(false)
            self.ui.m_getButton:setVisible(true)
            self.ui.m_getButton:setEnabled(true)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang("138029"))
        end
    else
        self.ui.m_yesSprite:setVisible(false)
        self.ui.m_getButton:setVisible(false)
    end

    self.ui.m_desLabel:setString(getLang("106036",info.dayIndex)) -- 106036 第{0}天

    local tbl = {}
    for i, rewardItem in pairs(info.reward) do
        tbl[#tbl + 1] = {
            reward = LibaoCommonFunc.setRewardToItemData(rewardItem),
            parent = info.parent,
            touchFunc = info.touchFunc,
        }
    end
    self.ui:setTableViewDataSource("m_iconListTableView", tbl)

end

function NewRecallUnActivityCell:onGetButtonClick()
    NewRecallController:getDailyReward()
end


-------------------------------------------- NewRecallUnActivityCell End --------------------------------------------

return NewRecallUnActivityCell