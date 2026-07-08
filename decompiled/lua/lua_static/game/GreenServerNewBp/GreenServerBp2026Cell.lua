-- 怀旧服新成长基金Cell

local GreenServerBp2026Cell = class("GreenServerBp2026Cell",function() return CCTableViewCell:new() end)
local GreenServerBp2026Controller = require("game.GreenServerNewBp.GreenServerBp2026Controller").getInstance()

function GreenServerBp2026Cell:create()
    local cell = GreenServerBp2026Cell.new()
    Drequire("game.GreenServerNewBp.GreenServerBp2026Cell_ui"):create(cell)
    if cell:initView() == false then
        return nil
    end
    return cell	
end

function GreenServerBp2026Cell:initView()

    return true
end

function GreenServerBp2026Cell:refreshCell(info, idx)
    self.m_info = info

    local curLevel = info.curLevel or 0
    local rewardLevel = tonumber(info.level)
    self.m_rewardLevel = rewardLevel
    self.ui.m_level:setString(tostring(rewardLevel))

    self.ui.m_pro:setVisible(curLevel >= rewardLevel)

    local isCanReward = curLevel >= rewardLevel
    local bgName = "jijin_dengji_di1.png"
    if curLevel < rewardLevel then
        bgName = "jijin_dengji_di3.png"
    elseif GreenServerBp2026Controller:isCurLevel(info.index) then
        bgName = "jijin_dengji_di2.png"
    end

    local spBg = CCLoadSprite:call("getSF", bgName)
    if spBg then
        self.ui.m_levelBg:setSpriteFrame(spBg)
    end

    --是否已经购买礼包
    local giftId = GreenServerBp2026Controller:getGiftId()
    --奖励
    local rewardIds = {info.freeReward, info.payReward}
    local index = 1
    local bShow = false
    self.ui.m_nodeReward2:setVisible(false)
    self.ui.m_nodeReward3:setVisible(false)
    self.ui.m_nodeReward2:setPositionX(82)
    self.ui.m_nodeReward3:setPositionX(203)

    for i, rewardId in ipairs(rewardIds) do
        local isBuy = false
        if i > 1 then
            isBuy = GreenServerBp2026Controller:isGiftBuy()
            self.ui["m_btnLock"..(i)]:setVisible(not isBuy)
        end
        local rewards = GlobalData:call("getCachedRewardData", tostring(rewardId))
        local rewardArr = arrayToLuaTable(rewards)

        --付费奖励如果只有1个，则
        if i > 1 and #rewardArr < 2 then
            self.ui.m_nodeReward2:setPositionX(142)
        end

        for key, v in pairs(rewardArr) do
            local rewardData = v
            self.ui["m_nodeSpine"..index]:removeAllChildren()
            if not table.isNilOrEmpty(rewardData) then
                local rewardState = GreenServerBp2026Controller:getRewardState(rewardLevel, i)
                self.ui["m_nodeReward" .. index]:setVisible(true)
                self.ui["m_nodeGet" .. index]:setVisible(rewardState == GreenServerBp2026Controller.RewardStateDefine.Yes)
                self.ui["m_btnGet" .. index]:setEnabled(rewardState == GreenServerBp2026Controller.RewardStateDefine.Yes)
                self.ui["m_nodeHasGet" .. index]:setVisible(rewardState == GreenServerBp2026Controller.RewardStateDefine.Finish)  
                self.ui["m_nodeItem" .. index]:removeAllChildren()
                LibaoCommonFunc.createRewardItemInfo(rewardData, self.ui["m_nodeItem" .. index], 120, nil, self.ui["m_lbItemNum"..index], nil, true)
                -- 可领取特效           
                if isCanReward and rewardState == GreenServerBp2026Controller.RewardStateDefine.Yes then
                    bShow = true
                    local kuangAni = utils.createSpine("anni11NA_bp_kuang"..i,"animation")
                    if kuangAni then
                        if i == 1 then
                            kuangAni:setScale(1.1)
                        end
                        self.ui["m_nodeSpine"..index]:addChild(kuangAni)
                    end
                end
            end
            if i > 1 then
                self.ui["m_btnLock"..(index)]:setVisible(not isBuy)
            end
            index = index + 1
        end
    end
    --self:showBgSpine(bShow)
end

function GreenServerBp2026Cell:showBgSpine(bShow)
    if not self.m_spine then
        self.m_spine = utils.createSpine("GreenServerNewBpLight", "animation")
        if self.m_spine then
            self.ui.m_effectNode:addChild(self.m_spine)
        end
    end
    self.m_spine:setVisible(bShow)
end

-- 点击领取
function GreenServerBp2026Cell:onClickBtnGet()
    for i = 1, 3 do
        self.ui["m_btnGet" .. i]:setEnabled(false)
    end
    local level = GreenServerBp2026Controller:checkBPOneClick() and -1 or self.m_rewardLevel
    GreenServerBp2026Controller:reqTaskReward(level)
end

function GreenServerBp2026Cell:onClickLock2()
    if self.ui.m_btnLock2:isVisible() then
        local view = Drequire("game.GreenServerNewBp.GreenServerBp2026ShowPayView"):create()
        if view then
            PopupViewController:addPopupView(view)
        end
    end
end

function GreenServerBp2026Cell:onClickLock3()
    if self.ui.m_btnLock3:isVisible() then
        local view = Drequire("game.GreenServerNewBp.GreenServerBp2026ShowPayView"):create()
        if view then
            PopupViewController:addPopupView(view)
        end
    end
end


return GreenServerBp2026Cell