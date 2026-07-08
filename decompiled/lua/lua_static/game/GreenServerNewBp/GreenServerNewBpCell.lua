-- 怀旧服新成长基金Cell

local GreenServerNewBpCell = class("GreenServerNewBpCell",function() return CCTableViewCell:new() end)
local GreenServerNewBpController = require("game.GreenServerNewBp.GreenServerNewBpController").getInstance()

function GreenServerNewBpCell:create()
    local cell = GreenServerNewBpCell.new()
    Drequire("game.GreenServerNewBp.GreenServerNewBpCell_ui"):create(cell)
    if cell:initView() == false then
        return nil
    end
    return cell	
end

function GreenServerNewBpCell:initView()

    return true
end

function GreenServerNewBpCell:refreshCell(info, idx)
    self.m_info = info

    local curLevel = FunBuildController:call("getMainCityLv")
    if curLevel == 30 then
        curLevel = curLevel + FunBuildController:call("getMainCityHonorLv")
    end

    local rewardLevel = tonumber(info.level)
    self.m_rewardLevel = rewardLevel
    self.ui.m_level:setString(tostring(rewardLevel))

    self.ui.m_pro:setVisible(curLevel >= rewardLevel)

    local isCanReward = curLevel >= rewardLevel
    local bgName = "jijin_dengji_di1.png"
    if curLevel < rewardLevel then
        bgName = "jijin_dengji_di3.png"
    elseif GreenServerNewBpController:isCurLevel(info.index) then
        bgName = "jijin_dengji_di2.png"
    end

    local spBg = CCLoadSprite:call("getSF", bgName)
    if spBg then
        self.ui.m_levelBg:setSpriteFrame(spBg)
    end

    --是否已经购买礼包
    local giftId = GreenServerNewBpController:getGiftId()
    --奖励
    local rewardIds = {info.freeReward, info.payReward}
    local index = 1
    local bShow = false
    for i, rewardId in ipairs(rewardIds) do

        local isBuy = false
        if i > 1 then
            isBuy = GreenServerNewBpController:isGiftBuy()
            self.ui["m_btnLock"..(i)]:setVisible(not isBuy)
        end
        local rewards = GlobalData:call("getCachedRewardData", tostring(rewardId))
        local rewardArr = arrayToLuaTable(rewards)
        for key, v in pairs(rewardArr) do
            local rewardData = v
            self.ui["m_nodeSpine"..index]:removeAllChildren()
            if not table.isNilOrEmpty(rewardData) then
                local rewardState = GreenServerNewBpController:getRewardState(rewardLevel, i)
                self.ui["m_nodeReward" .. index]:setVisible(true)
                self.ui["m_nodeGet" .. index]:setVisible(rewardState == GreenServerNewBpController.RewardStateDefine.Yes)
                self.ui["m_btnGet" .. index]:setEnabled(rewardState == GreenServerNewBpController.RewardStateDefine.Yes)
                self.ui["m_nodeHasGet" .. index]:setVisible(rewardState == GreenServerNewBpController.RewardStateDefine.Finish)  
                self.ui["m_nodeItem" .. index]:removeAllChildren()
                LibaoCommonFunc.createRewardItemInfo(rewardData, self.ui["m_nodeItem" .. index], 120, nil, self.ui["m_lbItemNum"..index], nil, true)
                -- 可领取特效           
                if isCanReward and rewardState ~= GreenServerNewBpController.RewardStateDefine.Finish then
                    bShow = true
                    local kuangAni = utils.createSpine("anni11NA_bp_kuang"..i,"animation")
                    if kuangAni then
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
    self:showBgSpine(bShow)
end

function GreenServerNewBpCell:showBgSpine(bShow)
    if not self.m_spine then
        self.m_spine = utils.createSpine("GreenServerNewBpLight", "animation")
        if self.m_spine then
            self.ui.m_effectNode:addChild(self.m_spine)
        end
    end
    self.m_spine:setVisible(bShow)
end

-- 点击领取
function GreenServerNewBpCell:onClickBtnGet()
    for i = 1, 3 do
        self.ui["m_btnGet" .. i]:setEnabled(false)
    end
    local level = GreenServerNewBpController:checkBPOneClick() and -1 or self.m_rewardLevel
    GreenServerNewBpController:reqTaskReward(level)
end

function GreenServerNewBpCell:onClickLock2()
    if self.ui.m_btnLock2:isVisible() then
        local view = Drequire("game.GreenServerNewBp.GreenServerNewBpShowPayView"):create()
        PopupViewController:addPopupView(view)
    end
end

function GreenServerNewBpCell:onClickLock3()
    if self.ui.m_btnLock3:isVisible() then
        local view = Drequire("game.GreenServerNewBp.GreenServerNewBpShowPayView"):create()
        PopupViewController:addPopupView(view)
    end
end


return GreenServerNewBpCell