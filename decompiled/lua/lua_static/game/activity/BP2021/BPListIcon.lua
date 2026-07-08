-- @Author: yanwei
-- @Date: 2021-12-23 18:03:06
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-12-23 18:03:06
-- bp活动列表Icon
local BPListIcon = class('BPListIcon', Drequire("game.UIComponent.CommonTouchScaleNode"))

function BPListIcon.create( iconSize, contentSize )
	local node = BPListIcon.new(iconSize)
    CCLoadSprite:call("loadDynamicResourceByName", "ActivityPage_face")
	if node:initView(iconSize, contentSize) then
		return node
	end
end

function BPListIcon:initView( iconSize, contentSize )
	iconSize = cc.size(100, 100)
	self.m_iconSize = iconSize
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self:registerScriptHandler(onNodeEvent)	

	self:setAnchorPoint(ccp(0.5, 0.5))
    self:setContentSize(iconSize)
    local imgPath = 'bplist_icon.png'
	CCLoadSprite:call("loadDynamicResourceByName", "BPList_face")
	local sf = CCLoadSprite:call("getSF",imgPath)
	if sf == nil then
		CCLoadSprite:call("doResourceByCommonIndex", 506, true)
		self.iconSpr = CCLoadSprite:call("createSprite","ativity_icon_beiyong.png")
	else
        self.iconSpr = CCLoadSprite:call("createSprite", imgPath)
	end	
	if self.iconSpr then
		CCCommonUtilsForLua:setSpriteMaxSize(self.iconSpr, iconSize.width, true)
		self.iconSpr:setPosition(cc.p(iconSize.width * 0.5, iconSize.height * 0.5))
		self:addChild(self.iconSpr)
	end

	return true
end

function BPListIcon:touchEvent( ... )
	--点击
	local activityId = self.m_fileData.activityId
	local view = Drequire('game.activity.BP2021.BPListView'):create()
	PopupViewController:addPopupInView(view)
end

function BPListIcon:onSceneChanged(sceneId)
	--切换场景
	
end

-- function LuckyPlatinumNodeIcon:updateEvent()
-- 	-- 每秒执行
-- 	-- self:checkVisible()
-- end

function BPListIcon:onRedPoint()
	-- 检查红点
    if not self.m_sprPoint then
		self.m_sprPoint = CCLoadSprite:call("createSprite", "unlock_tipPt.png")
		self.m_sprPoint:setPosition(cc.p(72, 72))
		self:addChild(self.m_sprPoint)
	end
	self.m_sprPoint:setVisible(false)
end

function BPListIcon:onEnter(  )
	
	-- self:onRedPoint()
end

function BPListIcon:onExit(  )
	
end

return BPListIcon