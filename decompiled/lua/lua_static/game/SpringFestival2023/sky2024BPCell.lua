
--十周年斋月主题页 积分领奖
local sky2024BPCell = class("sky2024BP",function() return CCTableViewCell:new() end)
local  SpringFestival2023BPCtl = require("game.SpringFestival2023.SpringFestival2023BPCtl").getInstance()
function sky2024BPCell:create()
    local cell = sky2024BPCell.new()
    Drequire("game.SpringFestival2023.sky2024BPCell_ui"):create(cell)
    return cell	
end

function sky2024BPCell:refreshCell(info, idx)
    local levelData = SpringFestival2023BPCtl:getBPLevelConfigs()
    local curLevel = SpringFestival2023BPCtl.curLevel
    local maxLv = SpringFestival2023BPCtl.maxLv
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
    local isLiang = curLevel ==  self.level
    self.ui.m_sprCur:setVisible(curLevel <  self.level) 
    self.ui.m_sprAfter:setVisible(curLevel >=  self.level) 
    
    if not self.liangAni then
        local liangAni --= utils.createSpine( "sk_2024BP","animation")
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local skin_file = table.concat({rootPath,"sk_SpringFestivalThemeSky_bplight.atlas"}) 
        local skin_json = table.concat({rootPath,"SpringFestivalThemeSky_bplight.json"})
        if cc.FileUtils:getInstance():isFileExist(skin_file) 
        and cc.FileUtils:getInstance():isFileExist(skin_json) then            
            liangAni = IFSkeletonAnimation:call("create", skin_json, skin_file)
            if liangAni then
                --animationObj:setPosition(0,-250)
                liangAni:setToSetupPose()
                liangAni:setAnimation(0, "animation", true)
                self.ui.m_nodeLiang:addChild(liangAni)
                self.liangAni = liangAni           
            end
        end
    end 
    if self.liangAni then
        self.liangAni:setVisible(isLiang)
    end
    local color = curLevel >=  self.level and cc.c3b(0,0,0) or cc.c3b(255,255,255)
    self.ui.m_labelLevel:setColor(color)
  
    local levelData = SpringFestival2023BPCtl:getBPLevelConfigs()
    local spr_name = idx == #levelData - 1 and "bpzhaiyue13.png" or "bpzhaiyue12.png"
    self.ui.m_bg:setSpriteFrame(CCLoadSprite:call("loadResource", spr_name))
    
end




-- 点击领取
function sky2024BPCell:onClickBtnGet(pSender, event)
    for i = 1, 3 do
        self.ui["m_btnGet" .. i]:setEnabled(false)
    end 
    SpringFestival2023BPCtl:reqTaskReward( self.rewardLv)
end

function sky2024BPCell:onBuyClick(pSender)
    local giftIds = SpringFestival2023BPCtl:getGiftIds()
    local unlockInfo = SpringFestival2023BPCtl:getUnLockInfoByGroup(giftIds)
    local tag = pSender:getTag()
    if self.ui["m_btnLock"..tag]:isVisible() then
        local view = Drequire("game.activity.BP2021.view.BPPayView"):create(unlockInfo)
        view:setTitleName(getLang("52665725"))
        PopupViewController:addPopupView(view)
    end
    
end

return sky2024BPCell