local RechargeContinuousCell = class("RechargeContinuousCell_V1",
    function()
        return cc.Layer:create()
    end
)
RechargeContinuousCell.__index = RechargeContinuousCell
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
function RechargeContinuousCell:create(idx)
    local ret = RechargeContinuousCell.new()
    Drequire("game.activity.RechargeContinuous.RechargeContinuousCell_ui"):create(ret)

    return ret
end

function RechargeContinuousCell:refreshCell(info , idx)
	dump(info, "xxxRechargeContinuousCell:refreshCell is: ")
    self.m_info = info

    local data = info.data
    for i = 1, 4 do
        local reward = data.rwdData[i]
        local baseNode = self.ui["m_Node"..i]
        if reward then
            baseNode:setVisible(true)
            local iconNode = self.ui["m_iconNode"..i]
            iconNode:removeAllChildren()
            -- LibaoCommonFunc.createRewardItemInfo(reward, iconNode, 80, nil, self.ui["m_Label"..i], nil, true, self.m_info.parent)
            LibaoCommonFunc.createRewardItemTouchNode({
                reward = reward,
                iconNode = iconNode,
                iconSize = 80,
                numLabel = self.ui["m_Label"..i],
                -- beTouch = true,   默认可以触摸
                touchParentNode = self.m_info.parent,
                })
        else
            baseNode:setVisible(false)
        end
    end

    self.ui.m_desLabel:setString(getLang("9440043", tostring(data.num), data.gold_count))        -- 9440043=活动期间，{0}日充值达到{1}US$可领取
    self.ui.m_progressLabel:setString(data.goldCount.."/"..data.gold_count)
    self.ui.m_progressLabel:setVisible(true)
    if data.goldCount >= tonumber(data.gold_count) then
        self.ui.m_progressLabel:setColor(cc.c3b(0, 215, 0))
    else
        self.ui.m_progressLabel:setColor(cc.c3b(215, 0, 0))
    end

    if data.s_status == 0 then
        -- 不可领取  
        self.ui.m_getButton:setVisible(false)
        if data.isToday == 1 then
            self.ui.m_rechargeButton:setVisible(true)
        else
            self.ui.m_rechargeButton:setVisible(false)
            self.ui.m_progressLabel:setVisible(false)
        end
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_rechargeButton, getLang("111910"))   --  111910=去充值
    elseif data.s_status == 1 then
        -- 可领取
        self.ui.m_getButton:setVisible(true)
        self.ui.m_getButton:setEnabled(false)
        self.ui.m_rechargeButton:setVisible(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang("9200713"))
    elseif data.status == 2 then
        -- 已领取
        -- self.ui.m_getButton:setVisible(true)
        -- self.ui.m_getButton:setEnabled(false)
        -- self.ui.m_rechargeButton:setVisible(false)
        -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang("140238"))      
    end
end

function RechargeContinuousCell:onGetButtonClick()
    self.ui.m_getButton:setEnabled(false)
    self.m_info.getRewardFun(self.m_info.data)
end

function RechargeContinuousCell:onRechargeButtonClick()
    LiBaoController.getInstance():showLiBaoView("showGoldBuyPanel")
end

return RechargeContinuousCell



