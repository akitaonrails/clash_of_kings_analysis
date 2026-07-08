-- 特殊月卡/周卡Cell
local GreenServerCardCell = class("GreenServerCardCell", function() return CCTableViewCell:new() end)


local RewardState = {
    Doing = 0, -- 进行中
    Complete = 1, -- 可领奖
    Reveived = 2, -- 已领取
}

local CardType = {
    WeekCard = 1, -- 周卡
    MonthCard = 2, -- 月卡
}

function GreenServerCardCell:create()
    local cell = GreenServerCardCell.new()
    Drequire("game.GreenServerCard.GreenServerCardCell_ui"):create(cell)
    if cell:initView() == false then
        return nil
    end
    return cell
end

function GreenServerCardCell:initView()
    return true
end

function GreenServerCardCell:refreshCell(info, idx)
    self.m_info = info
    local cardType = info.ctrl:getCardType()

    if cardType == CardType.MonthCard then
        local taskId = info.taskInfo and tostring(info.taskInfo.taskId)
        local desc =  luaXmlController:getPropByIdGroup("luaxml_green_card_task", taskId, "desc")

        local targetNum = info.taskInfo.targetNum or ""
        self.ui.m_targetLabel1:setString(getLang(desc, targetNum))
        self.ui.m_targetLabel2:setString("")
    else
        self.ui.m_targetLabel1:setString(getLang("53119804"))
        self.ui.m_targetLabel2:setString(tostring(info.point or 0))

        local posX = self.ui.m_targetLabel1:getPositionX()
        local size = self.ui.m_targetLabel1:getContentSize()
        self.ui.m_targetLabel2:setPositionX(posX + size.width + 5)
    end

    -- 当前进度 / 目标进度
    local cur
    local target
    if cardType == CardType.MonthCard then
        self.ui.m_pointLabel1:setString(tostring(info.taskInfo and info.taskInfo.curNum or 0))
        self.ui.m_pointLabel2:setString("/"..tostring(info.taskInfo and info.taskInfo.targetNum or 0))
        cur = info.taskInfo and info.taskInfo.curNum or 0
        target = info.taskInfo and info.taskInfo.targetNum or 0
    else
        cur = info.ctrl:getScore()
        self.ui.m_pointLabel1:setString(tostring(cur or 0))
        target = info.point
        self.ui.m_pointLabel2:setString("/"..tostring(target or 0))
    end
    if tonumber(cur) >= tonumber(target) then
        self.ui.m_pointLabel1:setColor(ccc3(18, 195, 38))
    else
        self.ui.m_pointLabel1:setColor(ccc3(213, 43, 43))
    end

    local state = tonumber(info.state) or 0
    -- 免费奖励道具节点
    self.ui.m_freeNode:removeAllChildren()
    if info.reward then
        local rewards = GlobalData:call("getCachedRewardData", info.reward)
        if rewards then
            local rewardData = arrayToLuaTable(rewards)
            if rewardData and rewardData[1] then
                local node = self:createItemNode(rewardData[1], state)
                self.ui.m_freeNode:addChild(node)
            end
        end
    end

    -- 付费奖励道具节点
    local payState = tonumber(info.payState) or 0
    self.ui.m_payNode:removeAllChildren()
    if info.payReward then
        local rewards = GlobalData:call("getCachedRewardData", info.payReward)
        if rewards then
            local rewardData = arrayToLuaTable(rewards)
            if rewardData and rewardData[1] then
                local node = self:createItemNode(rewardData[1], payState)
                self.ui.m_payNode:addChild(node)
            end
        end
    end

    -- 领取按钮状态
    local isBuy = info.ctrl:getData().isPay == "1"
    local allGot = state == RewardState.Reveived and payState == RewardState.Reveived
    self.m_canContinueReceive = (state == RewardState.Reveived and not isBuy)
    local canGet = state == RewardState.Complete or (isBuy and payState == RewardState.Complete) or self.m_canContinueReceive
    self.ui.m_receiveBtn:setEnabled(canGet)

    if allGot then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_receiveBtn, getLang("101312"))
    elseif self.m_canContinueReceive then -- 177197 继续领取
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_receiveBtn, getLang("177197"))
        self.ui.m_receiveBtn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite", "Common666_butten_cheng_xiao2.png"), CCControlStateNormal)
        self.ui.m_receiveBtn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite", "Common666_butten_cheng_xiao2.png"), CCControlStateHighlighted)
    else
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_receiveBtn, getLang("140555"))
        self.ui.m_receiveBtn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite", "Common666_butten_lv_xiao2.png"), CCControlStateNormal)
        self.ui.m_receiveBtn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite", "Common666_butten_lv_xiao2.png"), CCControlStateHighlighted)
    end
end

function GreenServerCardCell:createItemNode(itemData, state)
    local gotIcon = (state == RewardState.Reveived) and "Common666_green_yes.png" or nil
    return utils.createRewardItemNode(itemData, 80, 15, gotIcon)
end

-- 点击领取
function GreenServerCardCell:onClickReceive()
    if not self.m_info or not self.m_info.ctrl then return end
    if self.m_canContinueReceive then
        local data = self.m_info.ctrl:getData()
        local giftId = data and data.gifts
        if giftId then
            local view = Drequire("game.GreenServerCard.GreenServerCardShowPayView"):create(self.m_info.ctrl, giftId)
            PopupViewController:addPopupView(view)
        end
    else
        self.m_info.ctrl:reqReward()
    end
end

return GreenServerCardCell
