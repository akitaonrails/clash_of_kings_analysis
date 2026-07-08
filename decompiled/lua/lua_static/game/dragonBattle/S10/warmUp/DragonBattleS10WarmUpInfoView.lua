
-- 巨龙S10预热活动信息界面
local DragonBattleS10WarmUpInfoView = class("DragonBattleS10WarmUpInfoView",
	function()
		return PopupBaseView:create()
	end
)

function DragonBattleS10WarmUpInfoView:create(param)
	local view = DragonBattleS10WarmUpInfoView.new()
	Drequire("game.dragonBattle.S10.warmUp.DragonBattleS10WarmUpInfoView_ui"):create(view, 1)
	if view:initView(param) then
		return view
	end
end

function DragonBattleS10WarmUpInfoView:initView(param)
	self.dbs10Ctrl = require("game.dragonBattle.S10.DragonBattleS10Controller").getInstance()
	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
	self.param = param
	self:setView()

	return true
end

function DragonBattleS10WarmUpInfoView:setView()
	self.ui.m_node1:setVisible(self.param.showType == 1)
	self.ui.m_node2:setVisible(self.param.showType == 2)
	self.ui.m_node3:setVisible(self.param.showType == 3)
	if self.param.showType == 1 then
		self.ui.m_lblTitle1:setString(self.param.title)
		self:addExplainDes()
	elseif self.param.showType == 2 then
		self.ui.m_lblTitle2:setString(self.param.title)
		self.mainGroup = 1
		self.mainMaxGroup = 1
		self:initMain()
	elseif self.param.showType == 3 then
		self.ui.m_lblTitle3:setString(self.param.title)
        self.ui.m_lblTitle4:setString(self.param.title2)
		self.ui.m_layerReward:removeAllChildren()
		local tn = utils.getMultiRewardNode(self.param.rewardData,{540,"icon_kuang.png",
			60,75,1,{cc.c3b(255, 255, 255),18} })
		self.ui.m_layerReward:addChild(tn)
	end
	
end

function DragonBattleS10WarmUpInfoView:onEnter( )
	self.entry = scheduleLuaScriptFunc(self, self.onEnterFrame)
end

function DragonBattleS10WarmUpInfoView:onExit( )
	if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

function DragonBattleS10WarmUpInfoView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode3, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function DragonBattleS10WarmUpInfoView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function DragonBattleS10WarmUpInfoView:onCloseButtonClick()
	self:call("closeSelf")
end

function DragonBattleS10WarmUpInfoView:addExplainDes()
	local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_layerContent:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_layerContent:addChild(scrollView)

    local ruleContent = cc.Label:createWithSystemFont(getLang(self.param.des), "Helvetica", 18, cc.size(viewSize.width,0))
    ruleContent:setColor(cc.c3b(184, 172, 132))
    scrollView:addChild(ruleContent)
    scrollView:setContentSize(ruleContent:getContentSize())
    scrollView:setContentOffset(cc.p(0, viewSize.height - ruleContent:getContentSize().height))
end

function DragonBattleS10WarmUpInfoView:getNowTime()
    return getTimeStamp()
end

function DragonBattleS10WarmUpInfoView:refreshConfig()
    if not self.xmlData then
        self.xmlData = CCCommonUtilsForLua:getGroupByKey("wa_schedules8")
    end

    local dataCnt = table.countKey(self.xmlData,function ( cur )
		return atoi(cur.tab) == self.mainGroup
    end)
   
    local count = 0
    self.groupMap = {}
    local now = self:getNowTime()
    self.lastTitle = {}
    for _, data in ipairs4ScatteredT(self.xmlData) do
        self.mainMaxGroup = math.max(atoi(data.tab), self.mainMaxGroup)
        if atoi(data.tab) == self.mainGroup then
            local endTime = atoi(data.timeStamp)
            if now < endTime then
                if self.group == -1 then
                    if count > 0 then
                        self.group = atoi(data.group)
                    else
                        self.group = 0
                    end
    
                    self.endTime = endTime
                end
            end
    
            self.groupMap[data.group] = self.groupMap[data.group] or {}
            table.insert(self.groupMap[data.group], data)
    
            count = count + 1
    
            if count == dataCnt then
                self.lastTitle = splitString(data.title, ";")
    
                if self.group == -1 then
                    self.group = atoi(data.group)
                    self.endTime = -1
                end
            end
    
            if atoi(data.group) > self.maxGroup then
                self.maxGroup = atoi(data.group)
            end
        end
    end
end

function DragonBattleS10WarmUpInfoView:refreshView()
    if self.group == 0 then
        self.ui.m_openNode:setVisible(false)
        self.ui.m_unOpenNode:setVisible(true)
        self:initUnOpenNode()
    else
        self.ui.m_openNode:setVisible(true)
        self.ui.m_unOpenNode:setVisible(false)
        self:initOpenNode()
        self:refreshBtn()
    end
end

function DragonBattleS10WarmUpInfoView:refreshStage()
    self:refreshConfig()
    self:refreshView()
    -- self:refreshMainBtn()
end

function DragonBattleS10WarmUpInfoView:initUnOpenNode()
    local k4 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_S8", "k4")
    local k5 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_S8", "k5")
    local k6 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_S8", "k6")
    self.k7 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_S8", "k7")

    self.ui.m_uText1:setString(getLang(k4))
    self.ui.m_uText2:setString(getLang(k5))
    self.ui.m_uText3:setString(getLang(k6))
end

function DragonBattleS10WarmUpInfoView:initOpenNode()
    self.ui.m_barNode:removeAllChildren()
    self.ui.m_proNode:removeAllChildren()
    self.ui.m_textNode:removeAllChildren()

    local data = self.groupMap[tostring(self.group)] or {}
    local max = table.getn(data)

    local getEndTime = false
    for k, v in ipairs(data) do
        if self:getNowTime() < atoi(v.timeStamp) and not getEndTime then
            getEndTime = true
            self.endTime = atoi(v.timeStamp)
        end
    end

    local now = 0
    if self.endTime > 0 then
        for index, nInfo in ipairs(data) do
            if atoi(nInfo.timeStamp) == self.endTime then
                now = index

                local titles = splitString(nInfo.title, ";")
                
                if titles[1] then
                    self.ui.m_text1:setString(getLang(titles[1]))
                else
                    self.ui.m_text1:setString("")
                end
                
                if titles[2] then
                    self.ui.m_text2:setString(getLang(titles[2]))
                else
                    self.ui.m_text2:setString("")
                end
                break
            end
        end

        if self.endTime > atoi(data[max].timeStamp) then now = max + 1 end
    else
        now = max + 1
    end

    local size = self.ui.m_proBg:getContentSize()
    local dis = size.width / (max - 1)

    local originX = 0
    local disExt = 0
	for index = 1, max do

		local dotBg = CCLoadSprite:call("createScale9Sprite", "line_white.png")
		dotBg:setContentSize(cc.size(2, size.height - 2))
        CCCommonUtilsForLua:setSpriteGray(dotBg, true)
		dotBg:setPositionX(originX)
		self.ui.m_proNode:addChild(dotBg)

        local textNode = cc.Node:create()
        textNode:setPositionX(originX)
        self.ui.m_textNode:addChild(textNode)
        self:initText(textNode, data[index], dis - 5 )

        if index < now-1 and index ~= max then
            local pro = CCLoadSprite:call("createScale9Sprite", "PRO_lvse.png")
            pro:setAnchorPoint(ccp(0, 0.5))
            pro:setContentSize(cc.size(dis, size.height - 5))
            pro:setPositionX(originX)
            self.ui.m_barNode:addChild(pro)
        elseif now-1 == index and data[index+1] then
            local timeBegin = data[index].timeStamp
            local timeEnd = data[index+1].timeStamp
            local nowTime = self:getNowTime()
            disExt = dis * (nowTime - timeBegin) / (timeEnd - timeBegin)
            local proExt = CCLoadSprite:call("createScale9Sprite", "PRO_lvse.png")
            proExt:setAnchorPoint(ccp(0, 0.5))
            proExt:setContentSize(cc.size(disExt, size.height - 5))
            proExt:setPositionX(originX)
            self.ui.m_barNode:addChild(proExt)
        end

        if index < now or now > max then
			local dot = CCLoadSprite:call("createSprite", "PRO_diban01.png")
            dot:setPositionX(originX)
			self.ui.m_proNode:addChild(dot)
        end

        if index == now-1 and data[index+1] then
			self:addParticle(originX+disExt)
        end

        originX = originX + dis
    end
end

function DragonBattleS10WarmUpInfoView:addParticle( originX)
	local prefix = "Feedback_"
	local count = 4
	for i = 2, count do
		local particle = ParticleController:call("createParticle", prefix .. i)
		particle:setPositionType(1)
		particle:setContentSize(cc.size(1000, 1000))
		particle:setPositionX(originX)
		self.ui.m_proNode:addChild(particle)
	end
end

function DragonBattleS10WarmUpInfoView:refreshBtn()
    if self.group == 1 and self.group == self.maxGroup then
        self.ui.m_leftBtn:setVisible(false)
        self.ui.m_rightBtn:setVisible(false)
    elseif self.group == 1 then
        self.ui.m_leftBtn:setVisible(false)
        self.ui.m_rightBtn:setVisible(true)
    elseif self.group == self.maxGroup then
        self.ui.m_leftBtn:setVisible(true)
        self.ui.m_rightBtn:setVisible(false)
    else
        self.ui.m_leftBtn:setVisible(true)
        self.ui.m_rightBtn:setVisible(true)
    end
end

function DragonBattleS10WarmUpInfoView:initText(node, data, dis)
    local originY = 40 
    local date = os.date("!%m-%d", atoi(data.timeStamp)+86400)
    local text = cc.Label:createWithSystemFont(date, "Helvetica", 16, cc.size(dis, 0))
    text:setColor(cc.c3b(255, 255, 255))
    text:setAnchorPoint(ccp(0.5, 1))
    text:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
    text:setPositionY(originY)
    node:addChild(text)
    originY = originY - 60

    local titles = splitString(data.title, ";")

    if titles[1] then
        local text1 = cc.Label:createWithSystemFont(getLang(titles[1]), "Helvetica", 16, cc.size(dis, 0))
        text1:setColor(cc.c3b(236, 220, 170))
        text1:setAnchorPoint(ccp(0.5, 1))
        text1:setPositionY(originY)
        text1:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
        -- node:addChild(text1)
        -- originY = originY - text1:getContentSize().height
    end
    
    if titles[2] then
        local text2 = cc.Label:createWithSystemFont(getLang(titles[2]), "Helvetica", 16, cc.size(dis, 0))
        text2:setColor(cc.c3b(236, 220, 170))
        text2:setAnchorPoint(ccp(0.5, 1))
        text2:setPositionY(originY)
        text2:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
        node:addChild(text2)
        originY = originY - text2:getContentSize().height
    end
end

function DragonBattleS10WarmUpInfoView:onEnterFrame()
	if self.param.showType ~= 2 then
		return
	end
    local now = self:getNowTime()
    if self.endTime > 0 then
        local remain = self.endTime - now
        if self.group == 0 then
            self.ui.m_uText4:setString(getLang(self.k7, format_time(remain)))
        else
            self.ui.m_text4:setString(format_time(remain))
        end

        if remain < 0 then self:refreshStage() end
    else
        if self.lastTitle[1] then
            self.ui.m_text1:setString(getLang(self.lastTitle[1]))
        end

        if self.lastTitle[2] then
            self.ui.m_text2:setString(getLang(self.lastTitle[2]))
        end

        self.ui.m_text4:setString(getLang("660802"))
    end
end

function DragonBattleS10WarmUpInfoView:onClickLeft()
    self.group = self.group - 1
    self:refreshView()
    self:refreshBtn()
end

function DragonBattleS10WarmUpInfoView:onClickRight()
    self.group = self.group + 1
    self:refreshView()
    self:refreshBtn()
end

function DragonBattleS10WarmUpInfoView:onClickMainLeft()
	self.mainGroup = self.mainGroup - 1
    self:initMain()
end

function DragonBattleS10WarmUpInfoView:onClickMainRight()
    self.mainGroup = self.mainGroup + 1
    self:initMain()
end

function DragonBattleS10WarmUpInfoView:initMain()
    self.group = -1
    self.maxGroup = 0
    self.endTime = 0
    self.finalDialog = {}
    self.groupMap = {}
    self:refreshStage()
end

function DragonBattleS10WarmUpInfoView:refreshMainBtn()
    if self.mainGroup == 1 and self.mainGroup == self.mainMaxGroup then
        self.ui.m_mainLeftBtn:setVisible(false)
        self.ui.m_mainRightBtn:setVisible(false)
    elseif self.mainGroup == 1 then
        self.ui.m_mainLeftBtn:setVisible(false)
        self.ui.m_mainRightBtn:setVisible(true)
    elseif self.mainGroup == self.mainMaxGroup then
        self.ui.m_mainLeftBtn:setVisible(true)
        self.ui.m_mainRightBtn:setVisible(false)
    else
        self.ui.m_mainLeftBtn:setVisible(true)
        self.ui.m_mainRightBtn:setVisible(true)
    end
end

return DragonBattleS10WarmUpInfoView