local NationalWarFightPeriodCell = class("NationalWarFightPeriodCell", function()
    return cc.Layer:create()
end)

NationalWarFightPeriodCell.__index = NationalWarFightPeriodCell

local ccWhite = cc.c3b(155,150,146)
local ccOrange = cc.c3b(255,150,0)
local ccGreen = cc.c3b(93,207,0)

local scoreRankTitle = {"9201140", "9201136", "9201137", "9201138", "9201139"}

local nwCtl = require("game.NationalWar.NationalWarController").getInstance()

function NationalWarFightPeriodCell:create(idx)
    local ret = NationalWarFightPeriodCell.new()
    require("game.NationalWar.NationalWarFightPeriodCell_ui"):create(ret)
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return ret:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return ret:onTouchMoved(x, y)  
        else  
            return ret:onTouchEnded(x, y)  
        end
    end
    ret:setTouchEnabled(true)
    ret:registerScriptTouchHandler(onTouch)
    ret:setSwallowsTouches(false)
    return ret
end

function NationalWarFightPeriodCell:refreshCell(info , idx)
    -- dump(info, "NationalWarFightPeriodCell:refreshCell ++", 10)
    self.m_info = info
    self.idx = self.m_info.index
    self.state = 0
    self.BG_csm_name = self.m_info.BG_csm_name 
    self.ui.m_nameLabel:setString(getLang(self.m_info.name))
    self.ui.m_iconNode:removeAllChildren()
    self.m_rewardData = {}
    self.m_buffData = {}

    local sf = CCLoadSprite:call("getSF", self.m_info.icon)
    local iconSpr = nil
    if (sf) then
        iconSpr = cc.Sprite:createWithSpriteFrame(sf)
        self.ui.m_iconNode:addChild(iconSpr)
    else
        iconSpr = CCLoadSprite:createSprite("Ativity_iconLogo_1.png")
        self.ui.m_iconNode:addChild(iconSpr)
    end
    CCCommonUtilsForLua:call("setSpriteMaxSize", iconSpr, 94, true)

    self.ui.m_timeOverLabel:setString("")
    self.ui.m_getLabel:setString(getLang("101303"))
    self.ui.m_getLabel:setVisible(true)
    self.ui.m_getLabel:setDimensions(0, 0)
    if self.idx == 0 then -- 和平阶段
        self.ui.m_starLabel:setVisible(false)
        self.ui.m_rewardNode:setVisible(false)
        self.ui.m_btnInfo:setVisible(true)
        if self.m_info.haveKing == "1" then
            self.ui.m_getLabel:setString(getLang("9200869"))
        else
            self.ui.m_getLabel:setString(getLang("9200870"))
        end
        self.ui.m_getLabel:setDimensions(400, 0)
    elseif self.idx == 5 then -- 最强王国
        self.ui.m_nameLabel:setString(getLang(self.m_info.name, getLang(scoreRankTitle[info.scoreRankState + 1])))
        self.ui.m_rewardNode:setVisible(false)
        self.ui.m_btnInfo:setVisible(true)
        self.ui.m_starLabel:setVisible(true)
        self.ui.m_starLabel:setString(getLang("9201143", info.scoreRank))
        self.ui.m_getLabel:setVisible(info.rewardId ~= "")
        self.ui.m_starListNode:setVisible(false)
    elseif self.idx == 3 then -- 王座争夺阶段
        self.ui.m_starLabel:setVisible(false)
        self.ui.m_btnInfo:setVisible(false)
        self.ui.m_rewardNode:setVisible(true)
    else
        self.ui.m_btnInfo:setVisible(false)
        self.ui.m_rewardNode:setVisible(true)
        if nwCtl:isNewTowerOpen() then
            self:setBuffViewNew()
        else
            self:setBuffView()
        end
        
        self.ui.m_starLabel:setVisible(true)
        self.ui.m_starLabel:setString(getLang("9200801"))
    end
    
    self.ui.m_starLabel:setVisible(true)
    self.ui.m_descNode:setVisible(false)
    self.ui.m_iconListNode:removeAllChildren()
    self.ui.m_iconListNode:setPositionX(self.ui.m_getLabel:getPositionX() + self.ui.m_getLabel:getContentSize().width + 20)
    self.ui.m_starListNode:setPositionX(self.ui.m_starLabel:getPositionX() + self.ui.m_starLabel:getContentSize().width)

    if self.iconlist_size == nil then 
        self.iconlist_size = self.ui.m_iconListNode:getContentSize()
    else
        self.ui.m_iconListNode:setContentSize( self.iconlist_size)
    end

    self:getRewardData()
    
    self:update(0)

    if CCLoadSprite:call("loadDynamicResourceByName", "bank_new") then
        local BG_csm_title_1 = CCLoadSprite:createSprite("BG_csm_title_1.png")
        self.ui.m_decNode2:addChild(BG_csm_title_1)
        local BG_csm_title_2 = CCLoadSprite:createSprite("BG_csm_title_2.png")
        self.ui.m_decNode1:addChild(BG_csm_title_2)

        local BG_color = CCLoadSprite:createSprite(self.BG_csm_name .. ".png")
        self.ui.m_colorNode:addChild(BG_color)

        if self.state == 1 then -- 战斗中显示动画框
            self:adBattleFireParticle() 
        end
    end
end

function NationalWarFightPeriodCell:onEnterFrame()

end

function NationalWarFightPeriodCell:onEnter()
    self.ui.m_touchlayer:setTouchEnabled(true)
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self:update(0)

    local function onGetRewardDetailBack(ref)
		local rewardId = ""
		if ref then rewardId = ref:getCString() end
        if self.m_requestedRewardId and self.m_requestedRewardId == rewardId then		
            self:getRewardData()
            self.m_requestedRewardId = ""
		end
    end
    local t = tolua.cast(self, "cc.Node")
	local handler = t:registerHandler(onGetRewardDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
    
    local function callback1(params)
        if self.dayAward then
            self.dayAward = "0"
            self:setRewardBoxAni()
        end
	end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "NationalWarGetTowerRewardMsg")
end

function NationalWarFightPeriodCell:onExit()
    self.ui.m_touchlayer:setTouchEnabled(false)
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "NationalWarGetTowerRewardMsg")
end

function NationalWarFightPeriodCell:update(dt)
    if self.idx == 5 then -- 最强王国
        self:updateScoreRank()
        return
    end
    local nowtime = getTimeStamp() * 1000
    local showParicle = false
    if nowtime < tonumber(self.m_info.st) then
        self.ui.m_timeOverLabel:setColor(ccGreen)
        local leftTime = tonumber(self.m_info.st) - nowtime 
        self.ui.m_timeOverLabel:setString(getLang("9200853", CC_SECTOA(math.floor(leftTime / 1000))))
        self.state = 0
    elseif nowtime >= tonumber(self.m_info.st) and nowtime <= tonumber(self.m_info.et) then
        showParicle = true
        local leftTime = tonumber(self.m_info.et) - nowtime
        self.ui.m_timeOverLabel:setColor(ccOrange)
        self.ui.m_timeOverLabel:setString(getLang("9200854", CC_SECTOA(math.floor(leftTime / 1000))))
        self.state = 1
        if self.idx == 0 then -- 和平阶段
            self.ui.m_timeOverLabel:setString(getLang("9200932", CC_SECTOA(math.floor(leftTime / 1000))))
        end
    else
        self.ui.m_timeOverLabel:setColor(ccWhite)
        self.ui.m_timeOverLabel:setString(getLang("4249604"))
        self.state = 2
    end

    if showParicle then
        self:adDoorParticle()
    else
        self:rmDoorParticle()
    end
end

-- 最强王国倒计时
function NationalWarFightPeriodCell:updateScoreRank()
    local nowtime = getTimeStamp() * 1000
    if nowtime <= tonumber(self.m_info.et) then
        local leftTime = tonumber(self.m_info.et) - nowtime
        self.ui.m_timeOverLabel:setColor(ccOrange)
        self.ui.m_timeOverLabel:setString(getLang("105805", CC_SECTOA(math.floor(leftTime / 1000))))
    end
end

function NationalWarFightPeriodCell:rmDoorParticle()
    self.ui.m_p1Node:removeAllChildren()
    self.ui.m_p2Node:removeAllChildren()
end

function NationalWarFightPeriodCell:adBattleFireParticle()
    local sp = CCLoadSprite:createSprite("BG_csm_fire.png")
    --保护
    if sp:getContentSize().width > 10 then
        local x, y = self.ui.m_bg:getPosition()
        local size = self.ui.m_bg:getContentSize()
        local bg = CCLoadSprite:call("createScale9Sprite", "BG_csm_fire.png")
        bg:setContentSize(cc.size(size.width + 36, size.height + 36))
        bg:setPosition(x, y)
        self.ui.m_fireBgNode:removeAllChildren()
        self.ui.m_fireBgNode:addChild(bg)

        local path = cc.FileUtils:getInstance():getWritablePath() .. "dresource/CSBEffect/"
        local format = path .. "zcfire_%d"
        for index = 1, 16 do 
            if self.ui["m_fireNode" .. index] then
                local path = string.format(format , index)
                local par = ParticleController:call("createParticleForLua", path)
                self.ui["m_fireNode" .. index]:removeAllChildren()
                self.ui["m_fireNode" .. index]:addChild(par)
            end
        end
    end
end

function NationalWarFightPeriodCell:adDoorParticle()
    local childrenCount = self.ui.m_p2Node:getChildrenCount()
    Dprint("childrenCount", childrenCount)
    if childrenCount > 0 then return end

    if CCLoadSprite:call("loadDynamicResourceByName", "bank_new") then
        local particleTypeName = "xuanwo_1_"

        if self.BG_csm_name == "BG_csm_door_pvp_dead" then
            particleTypeName = "xuanwo_1_"
        elseif self.BG_csm_name == "BG_csm_door_pve" then
            particleTypeName = "xuanwo_2_"
        elseif self.BG_csm_name == "BG_csm_door_pvp_alive" then
            particleTypeName = "xuanwo_3_"
        end

        for i = 1, 2 do
            local particle = ParticleController:call("createParticle", particleTypeName .. i)
            self.ui.m_p1Node:addChild(particle)
        end
        local particle = ParticleController:call("createParticle", particleTypeName .. "6")
        self.ui.m_p2Node:addChild(particle)
    end
end

function NationalWarFightPeriodCell:onTouchBegan(x, y)
    self.m_touchPoint = cc.p(x, y)
    if (not isTouchInside(self.ui.m_touchlayer, x, y)) or isTouchInside(self.ui.m_iconListNode,x,y) or self.idx == 0 then 
        return false
    end

    if (self.ui.m_touchlayer and isTouchInside(self.ui.m_touchlayer, x, y)) then
        self:setScale(0.98)
        return true
    end
    return false
end

function NationalWarFightPeriodCell:onTouchMoved(x, y)
end

function NationalWarFightPeriodCell:onTouchEnded(x, y)
    self:setScale(1)
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10 or self.idx == 0) then return end
    if isTouchInside(self.ui.m_touchlayer, x, y) then
        local params = {
            type = self.idx,
            data = self.m_info,
            state = self.state, -- 当前战斗阶段
        }

        -- 国战优化
        if nwCtl:isNewTowerOpen() and (self.idx == 1 or self.idx == 2) then
            local view = Drequire("game.NationalWar.NationalWarBuildingOccupyViewNew"):create(params)
            PopupViewController:call("addPopupInView", view)
        elseif nwCtl:isScoreRankOpen() and self.idx == 5 then -- 最强王国
            if self.m_info.scoreRankState == 0 then -- 结束阶段
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("9201156"))
            else
                local view = Drequire("game.NationalWar.NationalWarScoreRankView"):create()
                PopupViewController:call("addPopupInView", view)
            end
        else
            local view = Drequire("game.NationalWar.NationalWarBuildingOccupyView"):create(params)
            PopupViewController:call("addPopupInView", view)
        end
    end
end

function NationalWarFightPeriodCell:onRewardButtonClick()
    -- 国战优化
    if nwCtl:isNewTowerOpen() and (self.idx == 1 or self.idx == 2) then
        local view = Drequire("game.NationalWar.NationalWarFightOccupyRewardNew"):create(self.m_rewardData, self.m_buffData, self.hasTowerNum, self.dayAward)
        if view then PopupViewController:addPopupView(view) end
    else
        local view = Drequire("game.NationalWar.NationalWarFightOccupyReward"):create(self.m_rewardData, self.m_buffData)
        if view then PopupViewController:addPopupView(view) end
    end
end

function NationalWarFightPeriodCell:onBtnInfo()
	local params = {}
    params.title = getLang("102271")
    if self.idx == 0 then -- 和平阶段
        params.info = getLang("9200871") 
    elseif self.idx == 5 then -- 最强王国
        params.info = getLang("9201142") 
    end    
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function NationalWarFightPeriodCell:getRewardData( )
    local reward = GlobalData:call("getCachedRewardData", tostring(self.m_info.rewardId))
    local rewardData = arrayToLuaTable(reward)
    self.m_rewardData = rewardData
    local rewardNum = #rewardData
	if rewardNum > 0 then
        self:setRewardView(rewardData)
	else
		self.m_requestedRewardId = self.m_info.rewardId
		GlobalData:call("requestRewardData", self.m_info.rewardId)
    end   
end

function NationalWarFightPeriodCell:setRewardView(rewardData)
    -- dump(rewardData, "NationalWarFightPeriodCell:setRewardView")
    local iconSize = 40
    if #rewardData > 0 then
        for i = 1, 3 do
            if rewardData[i] then
                local itemData = {
                    type = 0,
                    itemId = rewardData[i].value.id,
                    num = tonumber(rewardData[i].value.num)
                }
                local icon_node = CCNode:create()
                LibaoCommonFunc.createItemInfoShow(itemData, icon_node, iconSize,nil,nil,nil,true,self.ui.m_iconListNode)
                local rwardStr = CCCommonUtilsForLua:call("getIcon", tostring(itemData.itemId))
                local ricon = CCLoadSprite:call("createSprite", rwardStr, CCLoadSpriteType.CCLoadSpriteType_GOODS)
                CCCommonUtilsForLua:call("setSpriteMaxSize", ricon, iconSize, true)
                self.ui.m_iconListNode:addChild(icon_node)
                ricon:setAnchorPoint(cc.p(0,0))
                ricon:setPositionX(iconSize * (i - 1))
                icon_node:setPosition(cc.p((iconSize + 10) * (i - 1) + iconSize/2,iconSize/2))

                local bg = icon_node:getChildByTag(GOODS_BG_TAG)
                if bg then
                    local color = CCCommonUtilsForLua:call("getPropById", tostring(itemData.itemId), "color")
                    local bgPath = getItemBgByColor(atoi(color))
                    bg:setSpriteFrame(CCLoadSprite:call("loadResource", bgPath))
                end

                local icon_bg = CCLoadSprite:call("createSprite", "BG_zhuangbeiwaikuang.png")
                icon_bg:setScale(0.48)
                icon_node:addChild(icon_bg)
            end
        end
    else
        self.ui.m_iconListNode:setContentSize(CCSize(0,0))
        self.ui.m_getLabel:setVisible(false)
    end
end

function NationalWarFightPeriodCell:setBuffView()
    self.ui.m_starListNode:setVisible(true)
    self.ui.m_starListNode:removeAllChildren()
    if self.m_info.towers then
        for i=1, #self.m_info.towers do
            local oneData = {
                pic = "",
                scale = 0.5,
                name = "",
                desc = "",
            }
            local oneTower = self.m_info.towers[i]
            oneData.pic = CCCommonUtilsForLua:call("getPropByIdGroup", "ek_building", tostring(oneTower.bId), "buff_icon")
            local buff_dialog = CCCommonUtilsForLua:call("getPropByIdGroup", "ek_building", tostring(oneTower.bId), "buff_dialog")
            local buff_value = CCCommonUtilsForLua:call("getPropByIdGroup", "ek_building", tostring(oneTower.bId), "buff_value")
            oneData.desc = getLang(buff_dialog, buff_value)
            table.insert( self.m_buffData, #self.m_buffData +1, oneData)
            local cell = Drequire("game.NationalWar.NationalWarBuffCell"):create()
            cell:refreshCell(oneData, i-1)
            cell:setPosition(ccp(45*(i-1), -25))
            self.ui.m_starListNode:addChild(cell)
        end
    end
end

function NationalWarFightPeriodCell:setBuffViewNew()
    self.ui.m_starListNode:setVisible(true)
    self.ui.m_starListNode:removeAllChildren()
    local selfServerId = 0
    if nwCtl:isInNationalServerMap() then
        selfServerId = PlayerInfoController:getCrossFightSrcServerId()
    else
        selfServerId = PlayerInfoController:getSelfServerId()
    end
    self.hasTowerNum = 0 -- 占领的塔数目
    self.dayAward = self.m_info.dayAward or "0"
    self:setRewardBoxAni()
    if self.m_info.towers then
        local buffArr = {}
        local selfTowerId = "0"
        for i=1, #self.m_info.towers do
            local oneTower = self.m_info.towers[i]
            -- 自己本国最开始拥有的塔的buff类型
            if tonumber(oneTower.ekServer) == selfServerId then
                selfTowerId = oneTower.bId
            end

            -- 判断是否是自己王国占领的塔
            if self:isSelfKingdomBuffTower(oneTower, selfServerId) then 
                self.hasTowerNum = self.hasTowerNum + 1
            end
        end
        buffArr = self:getBuffArrByTowerNum(selfTowerId)
        local i = 1
        for k, v in pairs(buffArr) do
            local oneData = {pic = v.icon, scale = 0.5, name = "", desc = getLang(v.dialog, tostring(v.value)), value = v.value, type = v.type}
            table.insert( self.m_buffData, #self.m_buffData +1, oneData)
            local cell = Drequire("game.NationalWar.NationalWarBuffCell"):create()
            cell:refreshCell(oneData, i-1)
            cell:setPosition(ccp(45*(i-1), -25))
            self.ui.m_starListNode:addChild(cell)
            i = i+1
        end
    end
end

-- 取塔数对应的buff值
function NationalWarFightPeriodCell:getBuffArrByTowerNum(selfTowerId)
    local baseValue, addValue, limitTower = nwCtl:getTowerGoodsRewardValue()
    self.hasTowerNum = math.min(self.hasTowerNum, limitTower)
    local buffArr = {}
    if self.hasTowerNum == 0 then -- 0 塔时显示selfTowerId基础值
        local buffStr = CCCommonUtilsForLua:call("getPropByIdGroup", "ek_building", tostring(selfTowerId), "buff_show")
        local temp_arr_1 = string.split(buffStr, "|")
        for j=1, #temp_arr_1 do
            local temp_arr_2 = string.split(temp_arr_1[j], ";")
            local buffType = temp_arr_2[4]
            local dialog = temp_arr_2[1]
            buffArr[dialog] = {
                dialog=dialog, 
                value=self:getBuffBaseNum(buffType, tonumber(temp_arr_2[2])),
                icon=temp_arr_2[3], 
                type=tonumber(buffType)
            }
            
            if buffType ~= "2" and buffType ~= "3" then  -- 采集和打野的基础值是90，其余为0
                buffArr[dialog].value = 0
            end
        end
    else
        -- 现阶段各个塔的buff效果配置一样
        local buffStr = CCCommonUtilsForLua:call("getPropByIdGroup", "ek_building", tostring(selfTowerId), "buff_show")
        local temp_arr_1 = string.split(buffStr, "|")
        for j=1, #temp_arr_1 do
            local temp_arr_2 = string.split(temp_arr_1[j], ";")
            local buffType = temp_arr_2[4]
            local dialog = temp_arr_2[1]
            buffArr[dialog] = {
                dialog=dialog, 
                value=self:getBuffBaseNum(buffType, tonumber(temp_arr_2[2])),
                icon=temp_arr_2[3], 
                type=tonumber(buffType)
            }
            buffArr[dialog].value = buffArr[dialog].value + self:getBuffIncreaseNum(buffType)* self.hasTowerNum
        end

    end
    return buffArr
end

-- 判断是否是自己王国已经占领的塔
function NationalWarFightPeriodCell:isSelfKingdomBuffTower(oneTower, selfServerId)
    local isOwner = false
    local timeConfig = tonumber(self.m_info.timeConfig) 
    local endTime = math.min(tonumber(oneTower.oet), tonumber(oneTower.et))
    local startTime = math.max(tonumber(oneTower.ost), tonumber(oneTower.st))
    local now = WorldController:call("getInstance"):call("getTime")
    if oneTower.os == "0" then
        if tonumber(oneTower.ekServer) == selfServerId then -- 自己的塔，没人占领
            isOwner = true
        end
    else
        if tonumber(oneTower.ekServer) == selfServerId then -- 自己的塔
            if now > endTime then
                if tonumber(oneTower.os) == selfServerId then
                    isOwner = true -- 未被占领
                else
                    local occupyTime = endTime - startTime
                    if occupyTime < timeConfig then -- 未被占领
                        isOwner = true 
                    end
                end
            else
                isOwner = true -- 未被占领
            end
        else -- 不是自己的塔
            if now > endTime and tonumber(oneTower.os) == selfServerId then
                local occupyTime = endTime - startTime
                if occupyTime >= timeConfig then -- 占领别人的塔
                    isOwner = true 
                end
            end
        end
    end

    return isOwner
end

function NationalWarFightPeriodCell:getBuffBaseNum(buffType, buffNum)
    local baseValue = 0
    if buffType == "2"  then 
        local k1 = CCCommonUtilsForLua:call("getParamByGroupAndKey", "ek_setting", "name", "ek_tower_effect", "k1")
        baseValue = tonumber(k1)
    elseif buffType == "3" then
        local k2 = CCCommonUtilsForLua:call("getParamByGroupAndKey", "ek_setting", "name", "ek_tower_effect", "k2")
        baseValue = tonumber(k2)
    elseif buffType == "4" then
        local k4 = CCCommonUtilsForLua:call("getParamByGroupAndKey", "ek_setting", "name", "ek_tower_effect", "k4")
        baseValue = tonumber(k4)
    else
        baseValue = buffNum
    end
    return baseValue
end

-- 获取buff的增长值
function NationalWarFightPeriodCell:getBuffIncreaseNum(buffType)
    local addValue = 0
    local k1 = CCCommonUtilsForLua:call("getParamByGroupAndKey", "ek_setting", "name", "ek_tower_buff", "k1")
    local temp_arr_1 = string.split(k1, "|")
    for i=1, #temp_arr_1 do
        local temp_arr_2 = string.split(temp_arr_1[i], ";")
        if temp_arr_2[1] == tostring(buffType) then
            addValue = tonumber(temp_arr_2[3])
        end
    end
    return addValue
end

function NationalWarFightPeriodCell:setRewardBoxAni()
    self.ui.m_nodeBoxAni:removeAllChildren()
    if self.dayAward == "1" then
        local particle1 = ParticleController:call("createParticle", "Rose_3")
        local particle2 = ParticleController:call("createParticle", "VIPGlow_3")
        self.ui.m_nodeBoxAni:addChild(particle1)
        self.ui.m_nodeBoxAni:addChild(particle2)
    end
end

return NationalWarFightPeriodCell