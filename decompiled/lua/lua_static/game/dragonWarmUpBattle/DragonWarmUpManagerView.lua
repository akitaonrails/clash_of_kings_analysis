--出战管理
local DragonWarmUpManagerView = class("DragonWarmUpManagerView",
	function()
		return PopupBaseView:create()
	end
)
DragonWarmUpManagerView.__index = DragonWarmUpManagerView

function DragonWarmUpManagerView:create(isInBattle)
	local view = DragonWarmUpManagerView.new()
	Drequire("game.dragonWarmUpBattle.DragonWarmUpManagerView_ui"):create(view, 0)
	if view:initView(isInBattle) then
		return view
	end
end

function DragonWarmUpManagerView:initView(isInBattle)
	if self:init(true, 0) then
		self:setHDPanelFlag(true)        
        if (CCLoadSprite:call("loadDynamicResourceByName", "DragonBattle_warm_face")) then
			local ad_sf = CCLoadSprite:call("getSF", "DragonBattle_AD_1.png")		
			self.ui.m_dragonBg:setSpriteFrame(ad_sf)
		end
		--m_tableView
		--请求最新数据
		DragonWarmUpManager:reqManagerListInfo()
		local addHeight = self:call("getExtendHeight")	
		self.ui.m_tableView:setPositionY(self.ui.m_tableView:getPositionY()- addHeight)
		local viewSize = self.ui.m_tableView:getViewSize()
		self.ui.m_tableView:setViewSize(cc.size(viewSize.width,viewSize.height + addHeight))				
		self:addLoadingAni()
		self.isInBattle = isInBattle
		return true
	end

	return false
end


function DragonWarmUpManagerView:addLoadingAni()
	self:removeLoadingAni()

	self.m_loadingIcon = CCLoadSprite:call("createSprite", "loading_1.png")
	self.m_loadingIcon:setAnchorPoint(ccp(0.5, 0.5))

	local cSize = self.ui.m_listNode:getContentSize()
	self.m_loadingIcon:setPosition(ccp(cSize.width / 2, cSize.height / 2))

	local rotateAction = cc.RotateTo:create(0.5, 720)
	local rotateForever = cc.RepeatForever:create(rotateAction)
	self.m_loadingIcon:runAction(rotateForever)
	self.ui.m_listNode:addChild(self.m_loadingIcon, 1000000)
end

function DragonWarmUpManagerView:removeLoadingAni()
	if (self.m_loadingIcon) then
		self.ui.m_listNode:removeChild(self.m_loadingIcon)
		self.m_loadingIcon = nil
	end
end

function DragonWarmUpManagerView:onEnter()
	self:setTitleName(getLang("140043"))
	local function callback1() self:getDataBack() end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "msg.DragonWarmUpManagerView.dataBack")

end

function DragonWarmUpManagerView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg.DragonWarmUpManagerView.dataBack")
end


function DragonWarmUpManagerView:getDataBack()
	self.m_data = DragonWarmUpManager:getManagerData() or {}
	self.m_merbers = self.m_data.members or {}
	--移除loading动画
	self:removeLoadingAni()	

	local function sort(mem1, mem2)
		if mem1.rank ~= mem2.rank then
			return mem2.rank < mem1.rank
		else
			return tonumber(mem2.power) < tonumber(mem1.power)
		end
	end
	table.sort(self.m_merbers, sort)

	self.fightNum = self.m_data.fightNum

	self.maxFightNum = self.m_data.maxFightNum

	--相关状态
	self.canSelect = self.fightNum < self.maxFightNum
	self.ui.m_allJoinBattleNum:setString(self.fightNum .. "/" .. self.maxFightNum)
	for k,v in pairs(self.m_merbers) do
		v.parent = self
	end
	self.ui:setTableViewDataSource("m_tableView",self.m_merbers)	
end

function DragonWarmUpManagerView:updateManagerTxt(uid,state)
	if state == 1 then
		self.fightNum = self.fightNum + 1
	else
		self.fightNum = self.fightNum - 1
	end
	--相关状态
	self.canSelect = self.fightNum < self.maxFightNum
	self.ui.m_allJoinBattleNum:setString(self.fightNum .. "/" .. self.maxFightNum)
	for k,v in pairs(self.m_merbers) do
		if v.uid == uid then
			v.fight = state
			v.isSelected = (v.fight ~= 0)
		end
	end
end

return DragonWarmUpManagerView
