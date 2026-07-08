-- 文明庆典界面
local CivilizationCelebrationView = class("CivilizationCelebrationView",
	function() 
		return cc.Layer:create()
	end
)

function CivilizationCelebrationView:create()
	CCLoadSprite:call("loadDynamicResourceByName", "CivilizationCarnival_face")
	CCLoadSprite:call("loadDynamicResourceByName", "CiviMiracle_face")
	local view = CivilizationCelebrationView.new()
	Drequire("game.civilization.Carnival.CivilizationCelebrationView_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function CivilizationCelebrationView:initView()
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self:setScale(1)
	end
	self.ccCtrl = require("game.civilization.Carnival.CivilizationCarnivalController").getInstance()
	self.lessTime = 0 
	self:setTipsLabel()
	self:sendCmdGetData()
	return true
end

function CivilizationCelebrationView:sendCmdGetData()
	self.ccCtrl:requestCelebrationInfoData()
end

function CivilizationCelebrationView:refreshView(params)
	 local tbl = dictToLuaTable(params)
	-- dump(tbl, "CivilizationCelebrationView:refreshView", 10)
	self:setTime(tbl)
	self:setView(tbl)
end

function CivilizationCelebrationView:setTime(tbl)
	local now = WorldController:call("getInstance"):call("getTime")
	self.tipsStr = getLang("623056")
	local isAddAni = false
	if now < (tonumber(tbl.openStart) or 0) then
		self.lessTime = (tonumber(tbl.openStart) or 0) - now
	elseif now < (tonumber(tbl.openEnd) or 0) then
		self.lessTime = (tonumber(tbl.openEnd) or 0) - now
		self.tipsStr = getLang("623057")
		isAddAni = true
	elseif now < (tonumber(tbl.closeEnd) or 0) then
		self.lessTime = (tonumber(tbl.closeEnd) or 0) - now
	end
	self.lessTime = self.lessTime / 1000
	self:updateTime(1)
	self:addAni(isAddAni)
end

function CivilizationCelebrationView:setView(tbl)
	local orginBuff,sourceData = self.ccCtrl:getBuffInfo()
	if tbl.activiies then
		if not self.ccCtrl:isBuffActive() or 
		not self.ccCtrl:isItemBuyInWait(tbl) then
			tbl.activiies = "" -- 重置激活的buff
		end
		local actArr = {}
		if tbl.activiies ~= "" then
			actArr = string.split(tbl.activiies, ";")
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

	local resultData = {}
	for i=1, #sourceData do
		if sourceData[i].pId and sourceData[i].pId ~= "" then
			table.insert(resultData, #resultData+1, sourceData[i])
		end
	end
	
	self.ui:setTableViewDataSource("m_itemTableView", resultData)

	local buffData = {}
	for i=1, #orginBuff do
		local perData = {}
		perData.isActive = (self.ccCtrl.ccActStatus == self.ccCtrl.ccActStatusEnum.open)
		perData.txt = getLang(orginBuff[i])
		if perData.isActive == false then
			perData.txt = perData.txt .. getLang("623062")
		end
		table.insert(buffData, #buffData+1, perData)
	end

	for i=1, #sourceData do
		for j=1, #sourceData[i].buff do
			local perData = {}
			perData.isActive = (self.ccCtrl.ccActStatus == self.ccCtrl.ccActStatusEnum.open and sourceData[i].act ~= 0)
			perData.txt = getLang(sourceData[i].buff[j])
			if sourceData[i].act ~= 0 then -- 已购买
				perData.txt = perData.txt .. getLang("623063")
			end
			table.insert(buffData, #buffData+1, perData)
		end
	end

	self.ui:setTableViewDataSource("m_buffTableView", buffData)
end

function CivilizationCelebrationView:addAni(isAddAni)
	self.ui.m_nodeAni:removeAllChildren()
	local parConfig = {
		{name="wenmingxingyunri1.plist", pos=cc.p(0,0)},
		{name="wenmingxingyunri2.plist", pos=cc.p(0,0)},
		{name="wenmingxingyunri3.plist", pos=cc.p(0,0)},
	}
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"

	if isAddAni == true then
		for i=1, #parConfig do 
			local par = ParticleController:call("createParticleForLua", rootPath .. "skinparticle/" .. parConfig[i].name)
			par:setPosition(0, 0)
			self.ui.m_nodeAni:addChild(par)
		end
	end
end

function CivilizationCelebrationView:setTipsLabel()
    local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_layerTips:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_layerTips:addChild(scrollView)

    local ruleContent = cc.Label:createWithSystemFont(getLang("623065"), "Helvetica", 18, cc.size(viewSize.width,0))
    ruleContent:setColor(cc.c3b(184, 172, 132))
    scrollView:addChild(ruleContent)
    scrollView:setContentSize(ruleContent:getContentSize())
    scrollView:setContentOffset(cc.p(0, viewSize.height - ruleContent:getContentSize().height))
end

function CivilizationCelebrationView:onPayFinished()
	self:sendCmdGetData()
	-- 更新作用号
	DataController.LuaEffectController:pullEffectSystems()
end

function CivilizationCelebrationView:onEnter()
	registerScriptObserver(self, self.refreshView, "MsgCivilizationCelebrationInfo")
	registerScriptObserver(self, self.onPayFinished, PAYMENT_COMMAND_RETURN)
	if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end      
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false))        
    
end

function CivilizationCelebrationView:onExit()
	unregisterScriptObserver(self, "MsgCivilizationCelebrationInfo")
	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
	if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function CivilizationCelebrationView:updateTime(dt)
    if self.lessTime >= 0 and self.tipsStr then
        self.lessTime = self.lessTime - dt
        self.ui.m_tipsLabel:setString(self.tipsStr .. CC_SECTOA(self.lessTime))
	else
		if self.lessTime > -2 then 
			self:sendCmdGetData()
		end
        if self.entry then
            self:getScheduler():unscheduleScriptEntry(self.entry)
            self.entry = nil
        end
    end
end

return CivilizationCelebrationView