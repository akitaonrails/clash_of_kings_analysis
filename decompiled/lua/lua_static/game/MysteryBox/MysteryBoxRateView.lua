-- @Author:fenghaibin 
-- @Date: 2020-07-15
-- @Description: 神秘宝箱详细信息概率展示页
local superClass = require("game.CommonPopup.RewardListRateView")
local MysteryBoxRateView = class("MysteryBoxRateView",superClass)

function MysteryBoxRateView:create(rwdData, totalRate)
    local view = MysteryBoxRateView.new()
    Drequire("game.CommonPopup.RewardListRateView_ui"):create(view, 0)
    if view:initView(rwdData, totalRate) then
        return view
    end
end

function MysteryBoxRateView:initView(rwdData, totalRate)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_confirmBtn, getLang("confirm"))
    local sumRate = 0
    if totalRate then
        sumRate = totalRate
    else
        for index, reward in ipairs(rwdData) do
            if reward.value and reward.value.rate then
                sumRate = sumRate + atoi(reward.value.rate)
            end
        end
    end
    for index, reward in ipairs(rwdData) do
        reward.sumRate = sumRate
    end
    self:registerTouchFuncs()
    self:call("setModelLayerOpacity",0)
    self.ui.m_titleLabel:setString(getLang("101553"))
    self.ui:setTableViewDataSource("m_pTableView1", rwdData)
    return true
end

return MysteryBoxRateView