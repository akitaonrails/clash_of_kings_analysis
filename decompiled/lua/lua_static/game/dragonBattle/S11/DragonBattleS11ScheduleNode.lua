-- 巨龙s11赛程
local DragonBattleS11ScheduleNode = class("DragonBattleS11ScheduleNode",
	function() 
		return cc.Layer:create()
	end
)

function DragonBattleS11ScheduleNode:create(param)
    CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS11_julongyure_face")
	local view = DragonBattleS11ScheduleNode.new()
	Drequire("game.dragonBattle.S11.DragonBattleS11ScheduleNode_ui"):create(view, 0)
	if view:initView(param) then
		return view
	end
end

function DragonBattleS11ScheduleNode:initView(param)
	self.dbs10Ctrl = require("game.dragonBattle.S10.DragonBattleS10Controller").getInstance()
	self.dbs11Ctrl = require("game.dragonBattle.S11.DragonBattleS11Controller").getInstance()

	self.scheduleCfg = self.dbs11Ctrl:getScheduleCfg()
    self.param = param
	self.nowIdx = -1
	self.selectedIdx = -1
	
	self:setViewSchedule(param, self.scheduleCfg)
	return true
end

function DragonBattleS11ScheduleNode:setViewSchedule(param, data)
    -- self.ui.m_openNode:setVisible(true)
    -- self.ui.m_unOpenNode:setVisible(false)
    self.ui.m_barNode:removeAllChildren()
    self.ui.m_proNode:removeAllChildren()
    self.ui.m_textNode:removeAllChildren()
    local max = #data

    local nowTime = getTimeStamp()
    local startTime = 0
    local endTime = 0
    if #data > 0 then
        startTime = atoi(data[1].timestamp)
        endTime = atoi(data[max].timestamp)
    end

    local curStateEndTime = 0
    local getEndTime = false
    for k, v in ipairs(data) do
        if startTime == 0 then
            startTime = atoi(v.timestamp)
        end

        if nowTime < atoi(v.timestamp) and not getEndTime then 
            getEndTime = true
            curStateEndTime = atoi(v.timestamp)
        end
    end

    local now = 0
    for index, nInfo in ipairs(data) do
        if nowTime > atoi(nInfo.timestamp) then
            now = index
        end
    end
	self.curStateEndIdx = now >= max and max or (now+1)
	self.nowIdx = now
	-- Dprint('self.nowIdx :' , self.nowIdx, "curStateEndIdx:", self.curStateEndIdx )

    local size = self.ui.m_proBg:getContentSize()
    local dis = size.width / (max - 1)
    local originX = 0
    local disExt = 0
	for index = 1, max do
        local iconData = data[index]
		if param.showText then
			local textNode = cc.Node:create()
			textNode:setPositionX(originX)
			self.ui.m_textNode:addChild(textNode)
			self:initText(textNode, iconData, dis - 5 )
		end
        
        -- icon
        -- local picBgName = atoi(iconData.timestamp) < nowTime and "DBS11_julong_btn_003.png" or "DBS11_julong_btn_03.png"
        local picBgName = "DBS11_julong_btn_03.png"
		local barIconBg = CCLoadSprite:call("createSprite", picBgName)
        barIconBg:setPositionX(originX)
		barIconBg:setTag(1000+index)
        self.ui.m_barNode:addChild(barIconBg)
        -- iconData
        local iconStr = iconData.icon .. ".png"
        local barIcon = getSafeSprite(iconStr, "DBS11_julong_icon_01.png")
        barIcon:setPositionX(originX)
        self.ui.m_barIconNode:addChild(barIcon)

		if param.iconCallBack then
			--创建button
			local barIconTouchBtn = cc.ControlButton:create()
			barIconTouchBtn:setPreferredSize(barIconBg:getContentSize())
			barIconTouchBtn:setPositionX(originX)
			self.ui.m_barNode:addChild(barIconTouchBtn)
			barIconTouchBtn:setTag(index)
			barIconTouchBtn:addHandleOfControlEvent(function(pSender, event) self:iconCallBack(pSender, event) end, CCControlEventTouchUpInside)
			-- barIconTouchBtn:setEnabled(atoi(iconData.timestamp) < nowTime)
		end
		
        -- if index == now-1 and data[index+1] then
        --     local timeBegin = data[index].timestamp
        --     local timeEnd = data[index+1].timestamp
        --     disExt = dis * (nowTime - timeBegin) / (timeEnd - timeBegin)
		-- 	self:addParticle(originX+disExt)
        -- end

        originX = originX + dis
    end

    self.ui.m_pSpriteBg:setVisible(param.showBg)

	self:updateScheduleState(param.selectedIdx, -1, true)
end

function DragonBattleS11ScheduleNode:initText(node, data, dis)
    local originY = 50 
    local date = os.date("!%m-%d", atoi(data.timestamp))
    local text = cc.Label:createWithSystemFont(date, "Helvetica", 16, cc.size(dis, 0))
    text:setColor(cc.c3b(204, 240, 236))
    text:setAnchorPoint(ccp(0.5, 1))
    text:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
    text:setPositionY(originY)
    node:addChild(text)
    originY = originY - 80

    local titleName = data.name
    if titleName then
        local text2 = cc.Label:createWithSystemFont(getLang(titleName), "Helvetica", 16, cc.size(dis, 0))
        text2:setColor(cc.c3b(204, 240, 236))
        text2:setAnchorPoint(ccp(0.5, 1))
        text2:setPositionY(originY)
        text2:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
        node:addChild(text2)
        originY = originY - text2:getContentSize().height
    end
end

function DragonBattleS11ScheduleNode:addParticle(originX)
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    local plistPath = rootPath.."skinparticle/"
	local particle = ParticleController:call("createParticleForLua", plistPath.."julong_yure_huo")
    if particle then
		particle:setPositionType(1)
		particle:setContentSize(cc.size(100, 100))
		particle:setPositionX(originX)
		self.ui.m_proNode:addChild(particle)
	end
end

function DragonBattleS11ScheduleNode:iconCallBack(pSender, event) 
    local tag = pSender:getTag()
    local startTime = 0
    if self.scheduleCfg and self.scheduleCfg[tag] then
        startTime = atoi(self.scheduleCfg[tag].timestamp)
    end
    if startTime ~= 0 and getTimeStamp() < startTime then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52525620"),3,0,true)
		return
    end
    self.param.iconCallBack(pSender, event)
end

function DragonBattleS11ScheduleNode:updateScheduleState(selectedIdx, parIdx, isUpdProgress)
	-- Dprint("selectedIdx:", selectedIdx, self.selectedIdx)
	if not selectedIdx then
		return
	end
	local max = self.scheduleCfg and #self.scheduleCfg or 6
	if selectedIdx > max then
		selectedIdx = max
	end
	-- self.selectedIdx = selectedIdx
	self.ui.m_proNode:removeAllChildren()
	local size = self.ui.m_proBg:getContentSize()
	local dis = size.width / (max - 1)
    local originX = 0
	for index = 1, max do
		local barIconBg = self.ui.m_barNode:getChildByTag(1000+index)
		if barIconBg then
			local picBgName = selectedIdx == index and "DBS11_julong_btn_003.png" or "DBS11_julong_btn_03.png"
			barIconBg:setSpriteFrame(CCLoadSprite:call("loadResource", picBgName))
		end
		if parIdx == index then
			self:addParticle(originX)
		end
		originX = originX + dis
	end

    if isUpdProgress and selectedIdx ~= -1 then
        local proWidth = size.width * (selectedIdx-1) / (max-1)
	    self:updateProgress(proWidth)
    end
end

function DragonBattleS11ScheduleNode:updateProgress(proWidth)
    local preSize = self.ui.m_progressSpr:getContentSize()
    self.ui.m_progressSpr:setContentSize(cc.size(proWidth, preSize.height))
    self.ui.m_progressSpr:setVisible(true)
end

function DragonBattleS11ScheduleNode:getNowStateIdx()
    return self.nowIdx
end

function DragonBattleS11ScheduleNode:getNextEndStateIdx()
    return self.curStateEndIdx
end

function DragonBattleS11ScheduleNode:onEnter()
end

function DragonBattleS11ScheduleNode:onExit()
end

return DragonBattleS11ScheduleNode