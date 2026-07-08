local TheHeavensFormatCell = class("TheHeavensFormatCell",
    function()
        return cc.Layer:create()
    end
)

function TheHeavensFormatCell:create(data, idx, chooseTbl, unlockNum)
    local view = TheHeavensFormatCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"TheHeavensFormatCell.ccbi",0,nil,true, {"onAddClick", "onChangeClick","onLockClick"})
	if view:initView(data, idx, chooseTbl,unlockNum) then
		return view
    end
    return nil
end

function TheHeavensFormatCell:initView(data, idx, chooseTbl, unlockNum)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)

    self.thCtrl = require("game.TheHeavens.TheHeavensController").getInstance()
    self.extraParams = {}
    self:refreshNode(data, idx, chooseTbl, unlockNum)
    return true
end

function TheHeavensFormatCell:refreshNode(data, idx, chooseTbl, unlockNum)
    self.info = data
    self.headId = tostring(data.headId)
    self.lockState = data.lockState -- 0已解锁; 1未解锁
    self.headType = data.type
    self.posIdx = idx -- 槽位
    self.unlockNum = unlockNum --已解锁槽位数
    self.chooseTbl = chooseTbl

    if self.headType == 0 and idx == 1 then
        LuaScriptGuideController:getInstance():addUI("SkyExplore_Hero_1", self.ui.m_addBtn) 
    end
    self.ui.m_changeBtn:setVisible(self.lockState == 0 and self.headId~="")
    self.ui.m_lockNode:setVisible(self.lockState == 1)
    local lockBg = self.ui["m_lockBg"..self.headType]
    if lockBg then
        lockBg:setVisible(self.lockState == 1)
    end
    self.ui.m_addNode:setVisible(self.lockState == 0 and self.headId=="")
    self.ui.m_nodeHead:setVisible(self.headType == 0)
    self.ui.m_nodeDragon:setVisible(self.headType == 1)
    self.ui["m_centerBg"..self.headType]:setVisible(atoi(self.headId) > 0)
    self.ui.m_headNode:removeAllChildren()
    if atoi(self.headId) > 0 then
        local level = data.level
        local headIcon,configGroup,picParam,sprSize,headBg = nil,"","",70,nil
        if self.headType == 0 then -- 英雄
            configGroup = "general_base"
            headIcon = HeroManager.createHeroHead(self.headId)
            picParam = "type"
            local bgConfigParam = CCCommonUtilsForLua:getPropByIdGroup(configGroup, self.headId, "type")
            headBg = string.format("newHero2_head_bg_%s.png",bgConfigParam)
        else -- 龙
            configGroup = "dragon_base"
            local head_icon = CCCommonUtilsForLua:getPropByIdGroup(configGroup, self.headId, "head_icon")
            headIcon = CCLoadSprite:createSprite(head_icon .. ".png");
            picParam = "color"
            sprSize = 60
            headBg = DragonManager.getDragonColorBgById(self.headId, true)
        end
        headIcon:setAnchorPoint(0.5, 0.5)
        CCCommonUtilsForLua:setSpriteMaxSize(headIcon, sprSize, false)
        self.ui.m_headNode:addChild(headIcon)

        local name  = CCCommonUtilsForLua:getPropByIdGroup(configGroup, self.headId, "name")
        local lblName = self.headType == 0 and self.ui.m_heroName or self.ui.m_dragonName
        -- lblName:setString(string.format( "%s Lv.%d", getLang(name), level))
        lblName:setString(getLang(name))
        local sf = CCLoadSprite:call("getSF", headBg)
        if sf then
            self.ui["m_colorSprite"..self.headType]:setSpriteFrame(sf)
        end
    end

    local exploreInfo = self.thCtrl:getInfo()
    self.powerRefreshCdTime = atoi(exploreInfo.powerRefreshCdTime)
    for index = 1, 2 do
        local progressNode = self.ui["m_progressCD"..index-1]
        progressNode:setVisible(false)
    end
    self:updateTime(0)
end

function TheHeavensFormatCell:updateTime(dt)
    if self.lockState == 1 or self.headId=="" then
        return
    end

	local now = WorldController:call("getInstance"):call("getTime")
	if self.powerRefreshCdTime > 0 and self.powerRefreshCdTime > now then
        local cdLeftTime = self.powerRefreshCdTime - now
        local progress = self.ui["m_progressCD"..self.headType]
        if not self.totalCD then
            self.totalCD = math.floor(cdLeftTime/1000)
        end
        if progress then
            progress:setVisible(true)
            local totalTime = self.totalCD
            local percent =  math.floor(cdLeftTime/1000) / totalTime
            tolua.cast(progress, "cc.ProgressTimer"):setPercentage(percent*100)
        end
        self.ui.m_cdNode:setVisible(self.lockState ~= 1)
    else
        self.totalCD = nil
        self.ui.m_cdNode:setVisible(false)
    end
end

function TheHeavensFormatCell:onEnter()
	if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end      
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false))    
end

function TheHeavensFormatCell:onExit()
	if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function TheHeavensFormatCell:onAddClick(pSender, event)
    self:openSelectView(pSender, 1)
end

function TheHeavensFormatCell:onChangeClick(pSender, event)
    self:openSelectView(pSender, 2)
end

function TheHeavensFormatCell:onLockClick(pSender, event)
    if self:checkInCD() then return end
    CCCommonUtilsForLua:call("flyHint", "", "", getLang("52645228"), 3, 0, true)
end

function TheHeavensFormatCell:openSelectView(pSender,opType) -- opType: 1 add;2 change
    if self:checkInCD() then return end
    if self.thCtrl.exploreStatus ~= 0 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52027201"), 3, 0, true)
		return
	end
    if utils.delayClickBtn(pSender, 0.5) then
        return
    end

    local m_type = self.headType == 0 and SOILDERTYPE.HERO or SOILDERTYPE.DRAGON
    local selectedIds = ""
    for index, value in ipairs(self.chooseTbl) do
        local str = string.isNilOrEmpty(selectedIds) and "" or ";"
        local one = string.format("%s%s",str,value.id)
        selectedIds = selectedIds .. one
    end
    local view = Drequire("game.TheHeavens.TheHeavensSelectView"):create(m_type, self.headId, self.posIdx,selectedIds, self.unlockNum, self.extraParams)
    PopupViewController:addPopupView(view)
end

function TheHeavensFormatCell:checkInCD()
    local now = WorldController:call("getInstance"):call("getTime")
    local exploreInfo = self.thCtrl:getInfo()
    local powerRefreshCdTime = atoi(exploreInfo.powerRefreshCdTime)
    if powerRefreshCdTime > 0 and powerRefreshCdTime > now then
        -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("52585058"), 3, 0, true)
        return true
    end
    return false
end

return TheHeavensFormatCell