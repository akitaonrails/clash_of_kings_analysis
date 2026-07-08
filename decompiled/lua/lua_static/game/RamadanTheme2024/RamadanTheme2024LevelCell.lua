
--十周年斋月主题页 积分领奖
local RamadanTheme2024LevelCell = class("RamadanTheme2024LevelCell",function() return CCTableViewCell:new() end)
local  RamadanTheme2024BPCtl = require("game.RamadanTheme2024.RamadanTheme2024BPCtl").getInstance()

function RamadanTheme2024LevelCell:create()
    local cell = RamadanTheme2024LevelCell.new()
    Drequire("game.RamadanTheme2024.RamadanTheme2024LevelCell_ui"):create(cell)
    return cell	
end

function RamadanTheme2024LevelCell:refreshCell(info, idx)
    local curLevel = RamadanTheme2024BPCtl.curLevel
    self.level = not info.isLoop and tonumber(info.level) or  idx + 1
    local rewardLv = not info.isLoop and self.level or curLevel
    self.rewardLv = rewardLv
    self.info = info
    self.ui.m_labelLevel:setString(not info.isLoop and self.level or "x"..math.max(curLevel-idx,1))
    self.ui.m_labelPoint:setString(info.exp)
    -- 进度
    self.ui.m_sprProgress:setScaleY(curLevel >=  self.level and 1 or 0)
   
    --是否已经购买礼包
    local giftIds = RamadanTheme2024BPCtl:getGiftIds()
    --奖励
    local rewardIds = {info.free_reward,info.pay_reward,info.super_pay_reward}
    local index = 1
    for i,rewardId in ipairs(rewardIds) do
        local isCanReward =  curLevel >=  self.level
        local isBuy = false
        if i > 1 then
            local giftId = giftIds[i-1]
            isBuy = RamadanTheme2024BPCtl:isGiftBuy(giftId)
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
                local rewardState = RamadanTheme2024BPCtl:getRewardState(rewardLv,i)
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
    local isLiang = curLevel ==  self.level
    self.ui.m_sprCur:setVisible(curLevel <  self.level) 
    self.ui.m_sprAfter:setVisible(curLevel >  self.level) 
    if not self.liangAni then
        local liangAni = utils.createSpine( "RamadanTheme2024_bp","animation")
        if liangAni then
            self.ui.m_nodeLiang:addChild(liangAni)
            liangAni:setPosition(ccp(-4, -10))
            self.liangAni = liangAni
        end
    end 
    if self.liangAni then
        self.liangAni:setVisible(isLiang)
    end
    local color = curLevel >=  self.level and cc.c3b(255,255,255) or cc.c3b(238,228,198)
    self.ui.m_labelLevel:setColor(color)
  
    local levelData = RamadanTheme2024BPCtl:getBPLevelConfigs()
    local spr_name = idx == #levelData - 1 and "bpzhaiyue13.png" or "bpzhaiyue12.png"
    self.ui.m_bg:setSpriteFrame(CCLoadSprite:call("loadResource", spr_name))
    
end

-- 点击领取
function RamadanTheme2024LevelCell:onClickBtnGet(pSender, event)
    for i = 1, 3 do
        self.ui["m_btnGet" .. i]:setEnabled(false)
    end 
    RamadanTheme2024BPCtl:reqTaskReward( self.rewardLv)
end

function RamadanTheme2024LevelCell:onBuyClick(pSender)
    local giftIds = RamadanTheme2024BPCtl:getGiftIds()
    local unlockInfo = RamadanTheme2024BPCtl:getUnLockInfoByGroup(giftIds)
    local tag = pSender:getTag()
    if self.ui["m_btnLock"..tag]:isVisible() then
        local view = Drequire("game.activity.BP2021.view.BPPayView"):create(unlockInfo)
        view:setTitleName(getLang("52665725"))
        PopupViewController:addPopupView(view)
    end
    
end

return RamadanTheme2024LevelCell