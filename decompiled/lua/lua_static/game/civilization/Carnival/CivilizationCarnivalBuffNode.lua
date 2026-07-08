--显示在先祖之魂界面上的buffNode
local CivilizationCarnivalBuffNode = class("CivilizationCarnivalBuffNode", cc.Node)

function CivilizationCarnivalBuffNode:create(param)
    local node = CivilizationCarnivalBuffNode.new()
    node:initView(param)  
end

function CivilizationCarnivalBuffNode:initView(param)
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self.m_parentNode = param:objectForKey("parentNode")
    self.ccCtrl = require("game.civilization.Carnival.CivilizationCarnivalController").getInstance()
    self.m_parentNode:removeAllChildren()
    self.m_parentNode:addChild(self)
    self:refreshNode()
end

function CivilizationCarnivalBuffNode:refreshNode()
    local orginBuff,sourceData = self.ccCtrl:getBuffInfo()
	if self.ccCtrl.m_activiies then
		if not self.ccCtrl:isBuffActive() then
			self.ccCtrl.m_activiies = "" -- 重置激活的buff
		end
		local actArr = {}
		if self.ccCtrl.m_activiies ~= "" then
			actArr = string.split(self.ccCtrl.m_activiies, ";")
		end
		for i=1, #sourceData do 
			sourceData[i].canBuy = 0
			if i == #actArr + 1 then
				sourceData[i].canBuy = 1
			end 
			for j=1, #actArr do
				if actArr[j] == sourceData[i].pId then
					sourceData[i].act = 1
				end
			end
		end
	end

	self:createBuffView(orginBuff, sourceData)
	
    self:update(1)
end

function CivilizationCarnivalBuffNode:addGoToButton(pos)
	local btn = CCControlButton:create(CCLoadSprite:call("createScale9Sprite", "BTN_lvanniu.png"))
	btn:setPreferredSize(cc.size(180, 60))
	CCCommonUtilsForLua:setButtonTitle(btn, getLang("623052"))
	btn:setScale(0.6)
    btn:addHandleOfControlEvent(function ( pSender )
        pSender:setTouchEnabled(false)
        pSender:runAction(utils.getDelayAction(0.5,function (  )
            pSender:setTouchEnabled(true)
        end))
        PopupViewController:call("removeAllPopupView")
        local view = Drequire("game.civilization.Carnival.CivilizationCarnivalView"):create()
		PopupViewController:addPopupInView(view)
    end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
    self:addChild(btn)
    btn:setPosition(pos)
end

function CivilizationCarnivalBuffNode:createBuffView(orginBuff, sourceData)
	self:removeAllChildren()
	local posEx = -75
	local scrollViewSize = cc.size(self.m_parentNode:getContentSize().width + posEx, self.m_parentNode:getContentSize().height)
	local scrollView = cc.ScrollView:create()
	scrollView:setViewSize(scrollViewSize)
    scrollView:setDirection(kCCScrollViewDirectionVertical)
	self:addChild(scrollView)
	local scrollContentHeight = 0
	local tempY = 0
    local addY = 35
    local extX = 20
	local node_arr = {}
	local node_arr_temp = {}
    local labelDimen = scrollViewSize.width - extX*2
    
    self.m_title = cc.Label:createWithSystemFont("", "Helvetica", 24, cc.size(labelDimen,0))
    scrollView:addChild(self.m_title)
    self.m_title:setColor(cc.c3b(255, 229, 13))
    tempY = tempY + addY
    scrollContentHeight = scrollContentHeight + addY
	table.insert(node_arr, #node_arr+1, self.m_title)

	for i=1, #orginBuff do
		local str = getLang(orginBuff[i])
		local label = cc.Label:createWithSystemFont(str, "Helvetica", 22, cc.size(labelDimen,0))
		local color = cc.c3b(93, 207, 0)
		if self.ccCtrl.ccActStatus ~= self.ccCtrl.ccActStatusEnum.open then
			color = cc.c3b(125, 125, 125)
			label:setSystemFontSize(18)
			label:setString(str .. getLang("623062"))
		else
			-- 创建一个同样的label，加粗字体用
			local labeltemp = cc.Label:createWithSystemFont(str, "Helvetica", 22, cc.size(labelDimen,0))
			labeltemp:setColor(color)
			scrollView:addChild(labeltemp)
			table.insert(node_arr_temp, #node_arr_temp+1, labeltemp)
		end
        label:setColor(color)
		scrollView:addChild(label)
        tempY = tempY + addY
        scrollContentHeight = scrollContentHeight + addY
        table.insert(node_arr, #node_arr+1, label)
	end

	for i=1, #sourceData do
		for j=1, #sourceData[i].buff do
			local str = getLang(sourceData[i].buff[j])
			local label = cc.Label:createWithSystemFont(str, "Helvetica", 22, cc.size(labelDimen,0))
			local color = cc.c3b(93, 207, 0)
			if sourceData[i].act == 0 or self.ccCtrl.ccActStatus ~= self.ccCtrl.ccActStatusEnum.open then
				color = cc.c3b(125, 125, 125)
				label:setSystemFontSize(18)
			else
				-- 创建一个同样的label，加粗字体用
				local labeltemp = cc.Label:createWithSystemFont(str, "Helvetica", 22, cc.size(labelDimen,0))
				labeltemp:setColor(color)
				scrollView:addChild(labeltemp)
				table.insert(node_arr_temp, #node_arr_temp+1, labeltemp)
				label:setString(str .. getLang("623063"))
				labeltemp:setString(str .. getLang("623063"))
			end
            label:setColor(color)
			scrollView:addChild(label)
            tempY = tempY + addY
            scrollContentHeight = scrollContentHeight + addY
            table.insert(node_arr, #node_arr+1, label)
		end
    end

    for i=1, #node_arr do
		tempY = tempY - addY
		node_arr[i]:setPosition(cc.p(extX, tempY))
	
		local str = node_arr[i]:getString()
		for  k=1, #node_arr_temp do
			local tempStr = node_arr_temp[k]:getString()
			if tempStr == str then
				node_arr_temp[k]:setPosition(cc.p(extX, tempY))
			end
		end
	end

	scrollView:setContentSize(cc.size(scrollViewSize.width, scrollContentHeight))
	scrollView:setContentOffset(cc.p(0, scrollViewSize.height - scrollContentHeight))
	if scrollViewSize.height >= scrollContentHeight then
		scrollView:setTouchEnabled(false)
	else
		scrollView:setTouchEnabled(true)
	end

	self:addGoToButton(cc.p(self.m_parentNode:getContentSize().width + posEx, self.m_parentNode:getContentSize().height/2))
end

function CivilizationCarnivalBuffNode:onEnter()
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function CivilizationCarnivalBuffNode:onExit()
    if self.m_entryId then
		self:getScheduler():unscheduleScriptEntry(self.m_entryId)
		self.m_entryId = nil
	end
end

function CivilizationCarnivalBuffNode:update(dt)
    local now = WorldController:call("getInstance"):call("getTime")
    if now >= self.ccCtrl.m_openStart and now < self.ccCtrl.m_openEnd and self.m_title then
        local timeLeft = self.ccCtrl.m_openEnd - now 
        self.m_title:setString(getLang("623054") .. CC_SECTOA(timeLeft/1000))
    else
        -- self:setVisible(false)
    end
end

return CivilizationCarnivalBuffNode