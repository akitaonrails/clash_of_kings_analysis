local ActivityMapleStoryConfig = require("game.activity.MapleStory.ActivityMapleStoryConfig").getInstance()
local ActivityMapleStoryTreasureNode = class("ActivityMapleStoryTreasureNode",
	function()
		return CCLayer:create()
	end
)

ActivityMapleStoryTreasureNode.__index = ActivityMapleStoryTreasureNode

function ActivityMapleStoryTreasureNode:create(treasureInfo, type)
	local view = ActivityMapleStoryTreasureNode.new()
	self.actCtl = require("game.activity.MapleStory.ActivityMapleStoryCtl").getInstance()
	if view:initView(treasureInfo, type) then
		return view
	end
end

function ActivityMapleStoryTreasureNode:onEnter()
end

function ActivityMapleStoryTreasureNode:onExit()
	
end

function ActivityMapleStoryTreasureNode:initView(data, type)
	registerTouchHandler(self)
    self:setSwallowsTouches(false)

	if self.sprUpgrade == nil then
		local spr = CCLoadSprite:createSprite("mxd_upLevel_jiantou_green.png")
		self:addChild(spr, 1)
		self.sprUpgrade = spr
	end
	self.sprUpgrade:setScale(1.0)
	self.sprUpgrade:setAnchorPoint(cc.p(0, 0))
	local pos = cc.p(tonumber(data.w)*ActivityMapleStoryBoardUnitSize.WIDTH-35, 5)
	self.sprUpgrade:setPosition(pos)
	self.sprUpgrade:setVisible(false)
	local action = cc.RepeatForever:create(cc.Sequence:create(cc.MoveTo:create(0.5, ccp(pos.x, 15)), cc.MoveTo:create(0.5, ccp(pos.x, 5))))
	self.sprUpgrade:runAction(action)
	
	self:refreshView(data, type)
	return true
end

function ActivityMapleStoryTreasureNode:showFlash()
	if self.spr then
		self.spr:setOpacity(255)
		self.spr:runAction(cc.Sequence:create(cc.FadeTo:create(0.5, 100), cc.FadeTo:create(0.5, 255), cc.CallFunc:create(function ()
			self.spr:setOpacity(255)
		end)))
	end
end

function ActivityMapleStoryTreasureNode:refreshView(data, type)
	self.data = data
	self.type = type

	self:setContentSize(cc.size(tonumber(self.data.w)*ActivityMapleStoryBoardUnitSize.WIDTH, tonumber(self.data.h)*ActivityMapleStoryBoardUnitSize.HEIGTH))
	self:setAnchorPoint(cc.p(0, 0))

	self:removeChildByTag(101)

	if self.spr == nil then
		local spr = CCLoadSprite:createSprite(string.format("%s.png",self.data.icon))
		self:addChild(spr, 0)
		self.spr = spr
	else
		self.spr:setSpriteFrame(CCLoadSprite:call("loadResource", string.format("%s.png",self.data.icon)))
	end
	self.spr:setScale(1.0)
	self.spr:setAnchorPoint(cc.p(0, 0))
	self.spr:setPosition(cc.p(0, 0))

	if self.data.show_type == ActivityMapleStoryTreasureType.TREASURE_BOOK then
		self.sprUpgrade:setVisible(false)
		if self.data.flag == ActivityMapleStoryBookStatus.BOOK_STATUS_NOT_ACTIVATE then --可以激活
			CCCommonUtilsForLua:setSpriteGray(self.spr, true)
			self:showLightAni()
		elseif self.data.flag == ActivityMapleStoryBookStatus.BOOK_STATUS_NOT_OWN then --未拥有，置灰
			CCCommonUtilsForLua:setSpriteGray(self.spr, true)
		else
			CCCommonUtilsForLua:setSpriteGray(self.spr, false)
		end
	else
		local nextLv = tonumber(self.data.level)+1
		local nextId = ActivityMapleStoryConfig:getTreasureConfigByLv(self.data.base_id, nextLv)
		self.sprUpgrade:setVisible(tonumber(self.data.curValue) >= tonumber(self.data.treasure_exp) and nextId ~= nil and nextId ~= "")
	end
end

function ActivityMapleStoryTreasureNode:showLightAni()
	local aniNode = cc.Node:create()
	aniNode:setAnchorPoint(cc.p(0, 0))
	aniNode:setContentSize(self:getContentSize())
	aniNode:ignoreAnchorPointForPosition(false)
	aniNode:setPosition(cc.p(0, 0))
	aniNode:setTag(101)
	self:addChild(aniNode, 1)

	local w = tonumber(self.data.w);
	local h = tonumber(self.data.h);
	local rotation = false
	if w > h then --特效都是竖着的，若有横着的，旋转
		w,h=h,w
		rotation = true
	end

	local fileName = string.format("ActivityMapleStory_box_light_%d_%d", w, h)
	local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local _spineJson = _rootPath .. string.format("skinparticle/%s.json",fileName)
    local _spineAtlas = _rootPath .. string.format("sk_%s.atlas",fileName)
    if cc.FileUtils:getInstance():isFileExist(_spineAtlas) and cc.FileUtils:getInstance():isFileExist(_spineJson) then
		local ani = utils.createSpine(fileName, "animation")
		if ani ~= nil then
			ani:setAnchorPoint(cc.p(0.5, 0.5))
			ani:setPosition(cc.p(aniNode:getContentSize().width/2, aniNode:getContentSize().height/2))
			aniNode:addChild(ani)
			if rotation then
				ani:setRotation(-90)
			end
		end
	end
end

function ActivityMapleStoryTreasureNode:onTouchBegan(x, y)
	if self.actCtl.isInAuto or self.actCtl.exploreState ~= ActivityMapleStoryExploreState.EXPLORE_STATE_NOT then
		return false
	end
	
	--local condition1 = self:getParent():getParent():isVisible()
	local condition2 = isTouchInside(self, x, y)
	local condition3 = self.data.parent ~= nil and isTouchInside(self.data.parent, x, y)
	if  condition2 and condition3 then
		self.m_touchPoint = ccp(x, y)
		return true
	end
	return false;
end

function ActivityMapleStoryTreasureNode:onTouchEnded(x, y)
	if ccpDistance(self.m_touchPoint, ccp(x, y)) < 10 then
		if self.data.show_type == ActivityMapleStoryTreasureType.TREASURE_BOOK then
			if self.data.flag == ActivityMapleStoryBookStatus.BOOK_STATUS_NOT_ACTIVATE then --可以激活
				self.actCtl:sendCmdActivateBook(self.data.mapId, self.data.id)
			elseif self.data.flag == ActivityMapleStoryBookStatus.BOOK_STATUS_NOT_OWN or self.data.flag == ActivityMapleStoryBookStatus.BOOK_STATUS_ACTIVATED then --未拥有或已激活
				local view = Drequire("game.activity.MapleStory.ActivityMapleStoryUpgradeDlg"):create()
				view:setInfoView(self.data)
				PopupViewController:addPopupView(view)
			end
		else
			local view = Drequire("game.activity.MapleStory.ActivityMapleStoryUpgradeDlg"):create()
			view:setUpgrateView(self.data)
			PopupViewController:addPopupView(view)
		end
	end
end

return ActivityMapleStoryTreasureNode