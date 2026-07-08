
local NewAllianceBossTrapView = class("NewAllianceBossTrapView", PopupBaseView)



function NewAllianceBossTrapView:create(data)
	local view = NewAllianceBossTrapView.new()
	
	Drequire("game.allianceBossNew.NewAllianceBossTrapView_ui"):create(view, 1)
	
    view:initView(data)
	return view
end

function NewAllianceBossTrapView:initView(data)
	self.ui.m_titleLabel:setString(getLang("52793269"))

	
	self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
	Drequire('game.allianceBossNew.NewAllianceBossController')
	self.ctl = NewAllianceBossController.getInstance()
	self.tabIndex = data.index

	for i = 1, 2, 1 do
        self.ui["m_tab"..i]:setEnabled(self.tabIndex ~= i)
		CCCommonUtilsForLua:setButtonTitle(self.ui["m_tab"..i], getLang("52793237")..i)
    end

	self.ctl:getCmdManager():reqBossMainInfo()

	
	
    return true
end

function NewAllianceBossTrapView:onSendCmd()
	if self.m_data[self.tabIndex].id then
		self.ctl:getCmdManager():reqTrapInfo(self.m_data[self.tabIndex].id)
	end
end


function NewAllianceBossTrapView:onClickBtnInfo()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local view = Drequire("game.allianceBossNew.NewAllianceBossAttributeView"):create(self.m_data[self.tabIndex].index)
    PopupViewController:addPopupView(view)
end

function NewAllianceBossTrapView:onCloseButtonClick()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	self:closeSelf()
end
-- 捐献
function NewAllianceBossTrapView:onDonateClick()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local data = {
        id = self.m_data[self.tabIndex].id,
		index = self.m_data[self.tabIndex].index
    }
    local view = Drequire("game.allianceBossNew.NewAllianceBossDonateView"):create(data)
    PopupViewController:addPopupView(view)
end


function NewAllianceBossTrapView:onEnter()
	gNotifierCenter:listen("allianceNewBoss.donateInfo", self.onGetData, self)
	gNotifierCenter:listen("allianceNewBoss.donate", self.onDonate, self)
 	gNotifierCenter:listen("allianceNewBoss.bossMainInfo", self.updateView, self)
	--gNotifierCenter:listen("get_next_data", self.onSendCmd, self)
	
end

function NewAllianceBossTrapView:onExit()
	
	gNotifierCenter:ignore("allianceNewBoss.donate", self.onDonate, self)
	gNotifierCenter:ignore("allianceNewBoss.donateInfo", self.onGetData, self)
	gNotifierCenter:ignore("allianceNewBoss.bossMainInfo", self.updateView, self)
end

function NewAllianceBossTrapView:updateView(params)
    if table.isNilOrEmpty(params) then
		return
	end

	self.m_data = {}
    local config = self.ctl:getTerritoryConfig()
    local cf = nil
    for key, v in pairs(config) do
		local data = {
			id = nil,
			index = tonumber(v.index),
			endTime = 0
		}
        
		for k, value in pairs(params.bossInfo) do
			if tonumber(value.num) == tonumber(v.index) then
				data.id = params.bossInfo[tonumber(v.index)].uid
				data.endTime = params.bossInfo[tonumber(v.index)].endTime
			end
		end
			
		self.m_data[tonumber(v.index)] = data
	end
	self:refreshView()
end

function NewAllianceBossTrapView:refreshView()
	local config = self.ctl:territoryConfigByIndex(self.tabIndex)
	local itemArr = string.split(config.donate_goods,";")

	local iconName = CCCommonUtilsForLua:call("getPropByIdGroup","goods",itemArr[1],"icon").. ".png"
	local description = luaXmlController:getPropByIdGroup("goods", itemArr[1], "description")
	local name = luaXmlController:getPropByIdGroup("goods", itemArr[1], "name")
	local color = CCCommonUtilsForLua:call("getPropByIdGroup","goods", itemArr[1], "color")
    local iconBg = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", tonumber(color)))
    CCCommonUtilsForLua:setSpriteMaxSize(iconBg, 108, true)
    self.ui.m_itemNode:addChild(iconBg)

	local frame = CCLoadSprite:call("createSprite", iconName)
	CCCommonUtilsForLua:call("setSpriteMaxSize", frame, 108, true)
	self.ui.m_itemNode:addChild(frame)

	self.ui.m_itemDesLab:setString(getLang("52793243",getLang(name)))
	self.ui.m_donte:setString(getLang("52793244"))


    self.ui.m_donateBtn:setEnabled(tonumber(self.m_data[self.tabIndex].endTime) <= 0)

	self:onSendCmd()
	self.ui.m_reward:setScale(0.5)
	self.ui.m_reward:setSpriteFrame(CCLoadSprite:call("loadResource", "item302.png"))
end
	
function NewAllianceBossTrapView:onGetData(params)
	if table.isNilOrEmpty(params) then
		return
	end
	local curTime = getTimeStamp() 
	
	local iconName = CCCommonUtilsForLua:call("getPropByIdGroup","goods","36014112","icon").. ".png"
	local count = params.reward[1].value
	self.ui.m_reward:setSpriteFrame(CCLoadSprite:call("loadResource", iconName))
	self.ui.m_rewardValueLab:setString("x"..count)
	self.ui.m_reward:setPositionX(self.ui.m_donte:getPositionX() + self.ui.m_donte:getContentSize().width+20)
	self.ui.m_rewardValueLab:setPositionX(self.ui.m_reward:getPositionX() + self.ui.m_reward:getContentSize().width*0.25)
	self:refreshData(params)

	
	-- local up_effect_arr = trap_effect_arr[level + 2]
	-- self.ui.m_attributeDesLab:setString(desc)
	-- self.ui.m_effectValueLab:setString()
	-- self.ui.m_upEffectValueLab:setString(tostring(level+1))
	local config = self.ctl:territoryConfigByIndex(self.m_data[self.tabIndex].index)
	local itemArr = string.split(config.donate_goods,";")
	self.m_itemId = tonumber(itemArr[1])
	self:refreshToolInfo()
end

function NewAllianceBossTrapView:onDonate(params)
	self:refreshData(params)
	self:refreshToolInfo()
end

function NewAllianceBossTrapView:refreshData(params)
	local config = self.ctl:territoryConfigByIndex(self.m_data[self.tabIndex].index)
	local exp_arr = string.split(config.trap_level,"|")
	local level = 0
	for i = 1, #exp_arr, 1 do
		if i == 1 and tonumber(params.trapProgress) < tonumber(exp_arr[i]) then
			level = 0
		elseif i ~= 1 and tonumber(params.trapProgress) > tonumber(exp_arr[i-1]) and tonumber(params.trapProgress) < tonumber(exp_arr[i]) then
			level = i - 1
		end
	end

	local next_level = level+1
	if tonumber(params.trapProgress) >= tonumber(exp_arr[#exp_arr]) then
		level = #exp_arr
		next_level = #exp_arr
	end
	local scale = tonumber(params.trapProgress)/tonumber(exp_arr[next_level])
	self.ui.m_sprProcess:setScaleX(scale > 1 and 1 or scale)
	local trapProgress = tonumber(params.trapProgress) > tonumber(exp_arr[next_level]) and tonumber(exp_arr[next_level]) or tonumber(params.trapProgress)
	self.ui.m_labelProcess:setString(trapProgress.."/"..exp_arr[next_level])

	local color = isMax and cc.c3b(188, 188, 188) or cc.c3b(18, 195, 37)
	self.ui.m_maxSpr:setVisible(false)
	self.ui.m_maxSpr1:setVisible(false)
	if level == next_level then
		self.ui.m_arrowSpr:setVisible(false)
		self.ui.m_levelLab:setString("")
		self.ui.m_maxSpr:setVisible(true)
		self.ui.m_labelProcess:setString("")
		self.ui.m_maxSpr1:setVisible(true)
	else
		self.ui.m_levelLab:setString(tostring(level))
		self.ui.m_arrowSpr:setVisible(true)
	end
	self.ui.m_upLevelLab:setColor(color)
	self.ui.m_upLevelLab:setString(tostring(next_level))

	local effect =  nil
	local trap_effect_arr = string.split(config.trap_effect,"|")
	if config.trap_effect and #trap_effect_arr >= level  then
		local cur_effect_arr = level == 0 and "" or trap_effect_arr[level]
		local effect_arr = string.split(cur_effect_arr,",")
		effect = effect_arr
	end


	local count  = 0
	local n_effect  =  nil
	if config.trap_effect and #trap_effect_arr >= next_level  then
		local n_effect_arr = trap_effect_arr[next_level]
		local n_effect_arr = string.split(n_effect_arr,",")	
		n_effect = n_effect_arr
		count = #n_effect_arr 
	end

	local trap_damage_bonus = string.split(config.trap_damage_bonus,"|")
	local n = count
	if #trap_damage_bonus >= next_level  then
		n  = 1 + n
	end
	local addH = math.min(n,2 )

	self.ui.m_listNode:removeAllChildren()
	self.trap_effect_arr = trap_effect_arr
	self.ui.m_listNode:setContentSize(cc.size(self.ui.m_listNode:getContentSize().width,50 + addH * 20))
	local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(self.ui.m_listNode:getContentSize())
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    scrollView:setTouchEnabled(true)
    self.ui.m_listNode:addChild(scrollView)
    self.m_scrollView = scrollView
	self.ui.m_effectBg:setContentSize(cc.size(self.ui.m_effectBg:getContentSize().width,130 + addH * 20))

	self.ui.m_labNode:setPositionY(-184 - addH * 15)
	self.ui.m_donateBtn:setPositionY(-253 - addH * 15)

	local height = 0
	for i = 1, count, 1 do
		local e = level == 0 and 0 or string.split(effect[i],";")
		local n_e = string.split(n_effect[i],";")
		local desc = getLang(DataController.LuaEffectController:getEffectDescStrNew(n_e[1]))
		local v = e == 0 and 0 or e[2]
	    local value = DataController.LuaEffectController:getEffectFormatStr(n_e[1],v,"%d")
		local value1 = DataController.LuaEffectController:getEffectFormatStr(n_e[1],n_e[2],"%d")
		self:createLabel(desc,value,value1,height,level == #exp_arr)
		height = height + 30
	end
	if #trap_damage_bonus >= next_level  then
		local value = string.format("%d", 0) .. "%"  
		local value1 = string.format("%d", trap_damage_bonus[next_level]*100) .. "%" 
		if level > 0 then
			value = string.format("%d", trap_damage_bonus[level]*100) .. "%"  
		end
		self:createLabel(getLang("52793247"),value,value1,height,level == #exp_arr)
		height = height + 30
	end

	self.m_scrollView:setContentSize(cc.size(self.ui.m_listNode:getContentSize().width,height))
	self.m_scrollView:setContentOffset(ccp(0,self.ui.m_listNode:getContentSize().height - height ))

	if level == #exp_arr then
		--self.ui.m_donateBtn:setEnabled(false)
	end
end

function NewAllianceBossTrapView:refreshToolInfo()
	local toolInfo = ToolController:call("getToolInfoForLua", tonumber(self.m_itemId))
    if toolInfo then	
		local count = toolInfo:call("getCNT")
		
		self.ui.m_stateDesLab:setString(count)
		local width = self.ui.m_pLabelTTF66:getContentSize().width + self.ui.m_stateDesLab:getContentSize().width+5
		self.ui.m_labNode:setContentSize(cc.size(width,50))
		self.ui.m_pLabelTTF66:setPositionX(0)
		self.ui.m_stateDesLab:setPositionX(self.ui.m_pLabelTTF66:getContentSize().width+5)
	end
end

function NewAllianceBossTrapView:createLabel(des,v,v1,y,isMax)
	

	local lb = cc.Label:create()
	lb:setString(des)
	lb:setColor(cc.c3b(188, 188, 188))
	lb:setPosition(ccp(25,y))
	self.m_scrollView:addChild(lb);
	lb:setSystemFontSize(18);
	lb:setAnchorPoint(ccp(0, 0))
	lb:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
	lb:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)

	
	local color = isMax and cc.c3b(188, 188, 188) or cc.c3b(18, 195, 37)
	local lb2 = cc.Label:create()
	lb2:setString(v1)
	lb2:setPosition(ccp(525,y))
	self.m_scrollView:addChild(lb2);
	lb2:setSystemFontSize(20);
	lb2:setColor(color)
	lb2:setAnchorPoint(ccp(1, 0))
	lb2:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
	lb2:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)

	if isMax == false then
		local line = CCLoadSprite:call("createSprite","Recharge_jiantou.png")
		line:setAnchorPoint(ccp(0.5, 0))
		line:setScale(0.5)
		line:setPosition(ccp(lb2:getPositionX() - lb2:getContentSize().width - 40,y))
		self.m_scrollView:addChild(line)

		local lb1 = cc.Label:create()
		lb1:setString(v)
		lb1:setPosition(ccp(lb2:getPositionX() - lb2:getContentSize().width - 60,y))
		lb1:setColor(cc.c3b(188, 188, 188))
		self.m_scrollView:addChild(lb1);
		lb1:setSystemFontSize(20);
		lb1:setAnchorPoint(ccp(1, 0))
		lb1:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
		lb1:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
	end
	

	
end

function NewAllianceBossTrapView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_pLayerColor37, x, y) then
        self.touchType = 1
        return true
    end
    return false
end

function NewAllianceBossTrapView:onTouchMoved(x, y)

end

function NewAllianceBossTrapView:onTouchEnded(x, y)
    if self.touchType == 1 and not touchInside(self.ui.m_pLayerColor37, x, y) then
       self:closeSelf()
    end
end

function NewAllianceBossTrapView:onTabClick(pSender, event)
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local tag = pSender:getTag()
    if tag == self.tabIndex then
		return
	end
	self.tabIndex = tag
	for i = 1, 2, 1 do
        self.ui["m_tab"..i]:setEnabled(tag ~= i)
    end
	self:refreshView()
end

return NewAllianceBossTrapView