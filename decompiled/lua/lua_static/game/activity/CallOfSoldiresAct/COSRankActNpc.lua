local COSRankActNpc = class("COSRankActNpc",
	function()
		return cc.Layer:create()
	end
)
COSRankActNpc.__index = COSRankActNpc

function COSRankActNpc.create(actId)
	local view = COSRankActNpc.new(actId)
	if view:initView()then
		return view
	end
	return nil
end

function COSRankActNpc:ctor(actId)
	self.ctl = CityNpcController.getInstance():getNpcInfo(actId) -- COSDataController.getInstance()
end

function COSRankActNpc:initView()
	self.touchnodeAngel = cc.Node:create()
    self.touchnodeAngel:setAnchorPoint(0.5, 0.5)
    self.touchnodeAngel:setContentSize(80, 160)
	--addTestLayerColor(self.touchnodeAngel,255)

	self:addChild(self.touchnodeAngel)

	self.m_nodeRoot = cc.Node:create()
	self:addChild(self.m_nodeRoot)

	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
	self:registerScriptHandler(onNodeEvent)

	self.startTouchPt = cc.p(0, 0)
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self:registerScriptTouchHandler(touchHandle)
	self:setTouchEnabled(true)
	self:setSwallowsTouches(false)

	self:setLocalZOrder(2100)
	self:updateUI()
	self:setAnchorPoint(0, 0)
	self:setContentSize(cc.size(0, 0))

	return true
end

function COSRankActNpc:onEnter()
	registerScriptObserver(self, self.updateUI, 'msg.activity.init')
	registerScriptObserver(self,self.updateUI,'msg.COSRankActNpc.refresh')
	registerScriptObserver(self,self.getPushMsg,'msg.COSDataChange.refreshView')
end

function COSRankActNpc:onExit()
	unregisterScriptObserver(self, "msg.activity.init")
	unregisterScriptObserver(self, "msg.COSRankActNpc.refresh")	
	unregisterScriptObserver(self, "msg.COSDataChange.refreshView")
end

function COSRankActNpc:updateUI()
	Dprint("COSRankActNpc:updateUI")
	if self.ctl:isOpen() then
		self:setVisible(true)
		self.m_nodeRoot:removeAllChildren()
		
		local _npcData = self.ctl:getNpcData()
		CCLoadSprite:call("loadDynamicResourceByName", _npcData.dynamicRes)
		Dprint("COSRankActNpc:updateUI ", _npcData.x, _npcData.y, _npcData.scale, _npcData.dynamicRes)
		--骨骼动画
		local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
		local _spineJson = _rootPath .. "trainingTroop.json"
		local _spineAtlas = _rootPath .. "sk_TrainingTroopSpine_face.atlas"
		if cc.FileUtils:getInstance():isFileExist(_spineAtlas) and cc.FileUtils:getInstance():isFileExist(_spineJson) then
			local _animationObj = IFSkeletonAnimation:call("create", _spineJson, _spineAtlas)
			if _animationObj then
				_animationObj:setAnimation(0, "animation", true)
				_animationObj:setPosition(cc.p(0, -100))
				_animationObj:setScale(_npcData.scale)
				self.m_nodeRoot:addChild(_animationObj)
			end
			-- 头顶气泡		
			local headbg = self.ctl:getRes() and self.ctl:getRes().headBg or "BG_zhuangbeikuang_bai.png"	
			self.leaderHeadNode = cc.Node:create()			
			self.m_nodeRoot:addChild(self.leaderHeadNode)
			self.leaderHeadNode:setPosition(ccp(0,50))
			local leaderInfo = self.ctl:getLeaderInfo()
			if true then -- or leaderInfo and leaderInfo.uid ~= "" then		
				local headNode = cc.Node:create()
				local headBG = CCLoadSprite:createSprite(headbg)
				local headBG2 = CCLoadSprite:createSprite("BG_zhuangbeiwaikuang.png")
				
				
				headNode:addChild(headBG)
				headNode:addChild(headBG2)
				local headIconSize = 95
				local pos = cc.p(0,0)
				if self.ctl:getRes() and self.ctl:getRes().wangguan then
					local wangguan = CCLoadSprite:createSprite(self.ctl:getRes().wangguan)
					wangguan:setScale(0.4)
					
					headNode:addChild(wangguan)
					wangguan:setPosition(cc.p(0,78))
					headBG:setScale(0.8)
					headBG2:setScale(0.8)
					headIconSize = 76					
					headNode:setPosition(cc.p(0,-12))
				end
				if leaderInfo and leaderInfo.uid then
					local info_pic      = leaderInfo.pic
					local info_picVer   = tonumber(leaderInfo.picVer)
					local info_uid      = leaderInfo.uid
					local info_picfraId = leaderInfo.picfraId
					
					local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, headIconSize)
					headNode:addChild(headIcon)
					

				end

				local BG_LU = CCLoadSprite:createSprite("BG_yingxiongdengji.png")
				local BG_RU = CCLoadSprite:createSprite("BG_yingxiongdengji.png")				
				BG_LU:setAnchorPoint(ccp(1,0.5))
				BG_LU:setFlipX(true)
				BG_RU:setAnchorPoint(ccp(0,0.5))
				BG_LU:setPositionY(-35)
				BG_RU:setPositionY(-35)	
				headNode:addChild(BG_LU)
				headNode:addChild(BG_RU)
				headNode:setScale(0.85)			
				if leaderInfo and leaderInfo.name then
					local label0 = CCLabelIF:call("create1", leaderInfo.name)
					label0:call("setFontSize", 20)
					label0:call("setColor",cc.c3b(236,220,170))
					label0:setPositionY(-35)
					headNode:addChild(label0)
				end


				local BG_L = CCLoadSprite:createSprite("BG_yingxiongdengji.png")
				local BG_R = CCLoadSprite:createSprite("BG_yingxiongdengji.png")				
				BG_L:setAnchorPoint(ccp(1,0.5))
				BG_L:setFlipX(true)
				BG_L:setScaleX(1.5)
				BG_R:setScaleX(1.5)
				BG_R:setAnchorPoint(ccp(0,0.5))
				BG_L:setPositionY(-150)
				BG_R:setPositionY(-150)

				local actDialog = self.ctl:getNpcTitle() or "182171"
				local label = CCLabelIF:call("create1", getLang(actDialog))
				label:call("setFontSize", 20)
				label:call("setColor",cc.c3b(236,220,170))				
				label:setPositionY(-150)
				self.leaderHeadNode:addChild(BG_L)
				self.leaderHeadNode:addChild(BG_R)
				self.leaderHeadNode:addChild(headNode)
				self.leaderHeadNode:addChild(label)
			end
		end

		-- 默认图
		if self.m_nodeRoot:getChildrenCount() == 0 then
			local _icon = CCLoadSprite:createSprite("icon_equip.png")
			if _icon then
				_icon:setPosition(cc.p(0, 0))
				self.m_nodeRoot:addChild(_icon)
			end
		end
		self:setPosition(cc.p( _npcData.x, _npcData.y))
	else
		self:setVisible(false)
	end
end

function COSRankActNpc:onTouchBegan(x, y)
	if SceneController:call("isHFViewPortModel") then
		return false
	end

	self.startTouchPt = cc.p(x, y)
	if  self:isVisible() and self.touchnodeAngel then
		if isTouchInside(self.touchnodeAngel, x ,y) then
			return true
		end
		-- if isTouchInside(self.m_bubbleBg, x ,y) then
		-- 	self.m_bubbleBg:stopAllActions()
		-- 	self.m_bubbleBg:setVisible(false)
		-- 	return true
		-- end
	end

	return false
end

function COSRankActNpc:onTouchEnded(x, y)
	-- 判断点击或者拖动，如果是拖动，则不打开界面
	if cc.pGetDistance(self.startTouchPt, cc.p(x, y)) <= 10 then
		if self.ctl:isOpen() then
			-- self.ctl:fireEventRef("openUIInCity")
			-- XEvtTimer:post("CityNpcClicked", self.ctl:getActId())
			self.ctl:onEventClick()
		else
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))	--146313=功能暂未开放，敬请期待！
		end
	end
end

function COSRankActNpc:getPushMsg(dict)
    if dict == nil then
        return
    end
    local data = dictToLuaTable(dict)
    -- dump(data,"hxq COSRankActNpc data is ")
    --n:死亡士兵数量
    --s|long|服务器总积分，与原先的n同级，n也变成了long型
    local num = tonumber(data.n) or 0
    if num > 0 then  
        self:showFlyHint(num)    
    end
end

function COSRankActNpc:showFlyHint(num)
	self.m_nodeRoot:removeChildByTag(2022)
	local BG_node = cc.Node:create()
	BG_node:setTag(2022)
	local BG_LU = CCLoadSprite:createSprite("BG_yingxiongdengji.png")
	local BG_RU = CCLoadSprite:createSprite("BG_yingxiongdengji.png")				
	BG_LU:setAnchorPoint(ccp(1,0.5))
	BG_LU:setFlipX(true)
	BG_LU:setScaleY(1.4)
	BG_LU:setScaleX(4)
	BG_RU:setAnchorPoint(ccp(0,0.5))
	BG_LU:setPositionY(0)
	BG_RU:setPositionY(0)
	BG_RU:setScaleX(4)
	BG_RU:setScaleY(1.4)
	BG_node:addChild(BG_LU)
	BG_node:addChild(BG_RU)

	self.m_nodeRoot:addChild(BG_node)
	local flyLabel = CCLabelIF:call("create1",getLang("182213",num))
	flyLabel:call("setFontSize", 22)
	flyLabel:call("setColor",cc.c3b(222,12,12))				
	flyLabel:setTag(2021)
	BG_node:addChild(flyLabel)

	BG_node:setPosition(ccp(0,160))
	BG_node:setScale(1)
	local move_to = cc.MoveTo:create(1.2,ccp(0,200))
	local scale_to = cc.ScaleTo:create(0.1,1.3,1.3)
	local scale_back = cc.ScaleTo:create(1.5,1,1)
	local function callBack()
		self.m_nodeRoot:removeChildByTag(2022)
	end
	local callFunc1 = cc.CallFunc:create(callBack)
	local spwan = cc.Spawn:create(move_to,scale_to)
	local seq = cc.Sequence:create(spwan,scale_back,callFunc1)
	BG_node:runAction(seq)

end

return COSRankActNpc





