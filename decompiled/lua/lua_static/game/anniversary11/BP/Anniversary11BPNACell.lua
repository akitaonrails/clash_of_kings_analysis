-- 周年庆BPCell新兵种
local Anniversary11BPNACell = class("Anniversary11BPNACell",function() return CCTableViewCell:new() end)
local Anniversary11BPNACtl = require("game.anniversary11.BP.Anniversary11BPNACtl").getInstance()

function Anniversary11BPNACell:create()
    local cell = Anniversary11BPNACell.new()
    Drequire("game.anniversary11.BP.Anniversary11BPNACell_ui"):create(cell)
    if cell:initView() == false then
        return nil
    end
    return cell	
end
function Anniversary11BPNACell:initView()
    self.ctrl = require("game.anniversary11.BP.Anniversary11BPNACtl").getInstance()
end

function Anniversary11BPNACell:refreshCell(info, idx)
    local curLevel = Anniversary11BPNACtl.curLevel
    self.level = not info.isLoop and tonumber(info.stage) or idx + 1
    local rewardLv = not info.isLoop and self.level or curLevel
    self.rewardLv = rewardLv
    self.info = info
    self.ui.m_labelLevel:setString(not info.isLoop and self.level or "x"..math.max(curLevel-idx,1))
    self.ui.m_labelPoint:setString(info.point)
    -- 进度
    local maxLv = self.ctrl:getMaxLv()
    local maxLvScaleY = (self.level == maxLv and not info.isLoop) and 0.5 or 1
    self.ui.m_sprProgress:setScaleY(curLevel >= self.level and maxLvScaleY or 0)
    self.ui.m_sprProgressBg:setScaleY((self.level == maxLv and not info.isLoop) and 0.5 or 1)    

    --是否已经购买礼包
    local giftIds = Anniversary11BPNACtl:getGiftIds()
    --奖励
    local rewardIds = {info.reward,info.pay_reward,info.super_pay_reward}
    local index = 1
    for i,rewardId in ipairs(rewardIds) do
        local isCanReward = curLevel >= self.level
        local isBuy = false
        if i > 1 then
            local giftId = giftIds[i-1]
            isBuy = Anniversary11BPNACtl:isGiftBuy(giftId)
            self.ui["m_btnLock"..(i-1)]:setVisible(not isBuy)
            isCanReward = isCanReward and isBuy
        end
        local rewards = GlobalData:call("getCachedRewardData", tostring(rewardId))
        local rewardArr = arrayToLuaTable(rewards)
        for key, v in pairs(rewardArr) do
            local rewardData = v
            self.ui["m_nodeSpine"..index]:removeAllChildren()
            if not table.isNilOrEmpty(rewardData) then
                local rewardState = Anniversary11BPNACtl:getRewardState(rewardLv,i)
                self.ui["m_nodeReward" .. index]:setVisible(true)
                self.ui["m_nodeGet" .. index]:setVisible(rewardState == BPRewardStatus.REWARD_STATUS_YES)
                self.ui["m_btnGet" .. index]:setEnabled(rewardState == BPRewardStatus.REWARD_STATUS_YES)
                self.ui["m_nodeHasGet" .. index]:setVisible(rewardState == BPRewardStatus.REWARD_STATUS_FINISHED)  
                self.ui["m_nodeItem" .. index]:removeAllChildren()
                LibaoCommonFunc.createRewardItemInfo(rewardData,self.ui["m_nodeItem" .. index], 105, nil, self.ui["m_lbItemNum"..index], nil, true)
                -- 可领取特效           
                if isCanReward and rewardState == BPRewardStatus.REWARD_STATUS_YES then
                    local kuangAni = utils.createSpine("anni11NA_bp_kuang"..i,"animation")
                    if kuangAni then
                        self.ui["m_nodeSpine"..index]:addChild(kuangAni)
                    end
                end
            end
            if i > 1 then
                self.ui["m_btnLock"..(index-1)]:setVisible(not isBuy)
            end
            index = index + 1
        end
    end
    self.ui.m_nodeReward3:setPositionX(index > 4 and 129 or 185)
    self.ui["m_nodeReward4"]:setVisible(index > 4)
    -- 等级背景图
    self.ui.m_sprAfter:setVisible(curLevel >= self.level)
    local isLiang = self.level == curLevel
    self.ui.m_sprCur:setVisible(isLiang)
    if not self.liangAni then
        local liangAni = utils.createSpine( "anni11NA_bp","animation")
        if liangAni then
            self.ui.m_nodeLiang:addChild(liangAni)
            self.liangAni = liangAni
        end
    end 
    if self.liangAni then
        self.liangAni:setVisible(isLiang)
    end
end

-- 点击领取
function Anniversary11BPNACell:onClickBtnGet(pSender, event)
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    for i = 1, 4 do
        self.ui["m_btnGet" .. i]:setEnabled(false)
    end
    local level = self.ctrl:checkBPOneClick() and -1 or self.rewardLv
    Anniversary11BPNACtl:reqTaskReward(level)
end

function Anniversary11BPNACell:onBuyClick(pSender)
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local giftIds = Anniversary11BPNACtl:getGiftIds()
    local unlockInfo = Anniversary11BPNACtl:getUnLockInfoByGroup(giftIds)
    local tag = pSender:getTag()
    if self.ui["m_btnLock"..tag]:isVisible() then
        CCSafeNotificationCenter:postNotification("Msg_Anniversary11BPNAOpenPayView")
    end
end

return Anniversary11BPNACell