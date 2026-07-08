
--2023春节主题页 积分领奖
local SpringFestival2023LevelCell = class("SpringFestival2023LevelCell",function() return CCTableViewCell:new() end)
local  SpringFestival2023BPCtl = require("game.SpringFestival2023.SpringFestival2023BPCtl").getInstance()

function SpringFestival2023LevelCell:create()
    local cell = SpringFestival2023LevelCell.new()
    Drequire("game.SpringFestival2023.SpringFestival2023LevelCell_ui"):create(cell)
    return cell	
end

function SpringFestival2023LevelCell:refreshCell(info, idx)
    local curLevel = SpringFestival2023BPCtl.curLevel
    self.level = not info.isLoop and tonumber(info.level) or  idx + 1
    local rewardLv = not info.isLoop and self.level or curLevel
    self.rewardLv = rewardLv
    self.info = info
    self.ui.m_labelLevel:setString(not info.isLoop and self.level or "x"..math.max(curLevel-idx,1))
    self.ui.m_labelPoint:setString(info.exp)
    -- 进度
    self.ui.m_sprProgress:setScaleY(curLevel >=  self.level and 1 or 0)
   
    --是否已经购买礼包
    local giftIds = SpringFestival2023BPCtl:getGiftIds()
    --奖励
    local rewardIds = {info.free_reward,info.pay_reward,info.super_pay_reward}
    local index = 1
    for i,rewardId in ipairs(rewardIds) do
        local isCanReward =  curLevel >=  self.level
        local isBuy = false
        if i > 1 then
            local giftId = giftIds[i-1]
            isBuy = SpringFestival2023BPCtl:isGiftBuy(giftId)
            self.ui["m_btnLock"..(i-1)]:setVisible(not isBuy)
            isCanReward = isCanReward and isBuy
        end
        local rewards = GlobalData:call("getCachedRewardData", tostring(rewardId))
       -- local rewardData = arrayToLuaTable(rewards)[1] 
        local rewardArr = arrayToLuaTable(rewards)
        for key, v in pairs(rewardArr) do
            local rewardData = v
            self.ui["m_nodeSpine"..index]:removeAllChildren()
            if not table.isNilOrEmpty(rewardData) then
                local rewardState = SpringFestival2023BPCtl:getRewardState(rewardLv,i)
                self.ui["m_nodeReward" .. index]:setVisible(true)
                self.ui["m_nodeGet" .. index]:setVisible(isCanReward and rewardState == false)    
                self.ui["m_btnGet" .. index]:setEnabled(isCanReward and rewardState == false)
                self.ui["m_nodeHasGet" .. index]:setVisible(isCanReward and rewardState == true)  
                self.ui["m_nodeItem" .. index]:removeAllChildren()
                LibaoCommonFunc.createRewardItemInfo(rewardData,self.ui["m_nodeItem" .. index], 105, nil, self.ui["m_lbItemNum"..index], nil, true)
                -- 可领取特效           
                if isCanReward and rewardState == false then
                    local kuangAni = utils.createSpine("RamadanTheme2024_bp_kuang"..i,"animation")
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
    local isLiang = curLevel >=  self.level
    self.ui.m_sprCur:setVisible(isLiang)  
    if not self.liangAni then
        local liangAni = utils.createSpine( "SpringFestival2023_bp","animation")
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
function SpringFestival2023LevelCell:onClickBtnGet(pSender, event)
    for i = 1, 3 do
        self.ui["m_btnGet" .. i]:setEnabled(false)
    end 
    SpringFestival2023BPCtl:reqTaskReward( self.rewardLv)
end

function SpringFestival2023LevelCell:onBuyClick(pSender)
    local giftIds = SpringFestival2023BPCtl:getGiftIds()
    local unlockInfo = SpringFestival2023BPCtl:getUnLockInfoByGroup(giftIds)
    local tag = pSender:getTag()
    if self.ui["m_btnLock"..tag]:isVisible() then
        local view = Drequire("game.activity.BP2021.view.BPPayView"):create(unlockInfo)
        view:setTitleName(getLang("52665725"))
        PopupViewController:addPopupView(view)
    end
    
end

return SpringFestival2023LevelCell