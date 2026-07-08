-- setup by lixiaoming
-- package.loaded["game.hero.HeroManager"] = nil
local HeroManager = require("game.hero.HeroManager")

local touchPoint={}

local HeroHeadPortrait = class("HeroHeadPortrait", function()
        return cc.Layer:create() 
    end
)

HeroHeadPortrait.__index = HeroHeadPortrait


function HeroHeadPortrait:create(heroId,callBack,buildUuid)
	local hero = HeroHeadPortrait.new()
	if hero:initNode(heroId,callBack,buildUuid) == false then
		return nil
	end
  	return hero
end

function HeroHeadPortrait:initNode(heroId,callBack,buildUuid)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 310, true)
    CCLoadSprite:call("loadDynamicResourceByName", "newHero")

	local  proxy = cc.CCBProxy:create()
	local ccbiURL = "ccbi/HeroHeadPortrait.ccbi"
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		return false
	end
	self:addChild(nodeccb)
	self:setContentSize(nodeccb:getContentSize())
	self.baseNode=nodeccb

	self.heroId = heroId
	self.callBack = callBack
	self.buildUuid = buildUuid

	function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:registerScriptTouchHandler(onTouch)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    self:updateHeroHead(self.heroId)

    for i=0,2 do
    	local par = callItSelfCallFunc(LuaController, "createParticleForLua", "particle/HeroSelect_"..i)
           if nil ~= par then
               self.m_selectEffect:addChild(par)
               par:setContentSize(cc.size(99999, 99999))
            end
    end
	return true

end

function HeroHeadPortrait:updateHeroHead(heroId)
	self.heroId=heroId
	local heroList = HeroManager:getHeroInfo()
	local heroInfo = heroList[heroId]

	if heroId == "" or heroInfo == nil then
		self.m_marchNode:setVisible(false)
		self.m_garrisonNode:setVisible(false)
		self.m_lockNode:setVisible(false)
		self.m_capturedNode:setVisible(false)
		self.m_deadNode:setVisible(false)
		self.m_heroHeadNode:removeAllChildren()
		self.m_lableHeroName:setString("")
	elseif heroInfo~= nil then
		self.m_marchNode:setVisible(false)
		self.m_garrisonNode:setVisible(false)
		self.m_lockNode:setVisible(heroInfo.obtain==false)
		self.m_capturedNode:setVisible(false)
		self.m_deadNode:setVisible(false)
		if heroInfo.obtain then
			self.m_marchNode:setVisible(heroInfo.state==HeroState.March)
			self.m_garrisonNode:setVisible(heroInfo.state==HeroState.Garrison)
			self.m_capturedNode:setVisible(heroInfo.state==HeroState.Captured)
			self.m_deadNode:setVisible(heroInfo.state==HeroState.Dead)
		end

		local spr = HeroManager.createHeroHead(heroId)
	    self.m_heroHeadNode:removeAllChildren()
	    self.m_heroHeadNode:addChild(spr)
	    CCCommonUtilsForLua:call("setSpriteGray", spr, heroInfo.state==HeroState.Dead)
	    spr:setPosition(cc.p(self.m_heroHeadNode:getContentSize().width*0.5, -2))
    	-- spr:setAnchorPoint(0,0)
    	-- spr:setScale(self.m_heroHeadNode:getContentSize().width/spr:getContentSize().width)

	    local heroState = "164881" --空闲
	    self.m_lableHeroName:setColor(cc.c3b(53, 195, 46))
	    if heroInfo.state == HeroState.March then
	    	heroState = "164883" --出征
	    	self.m_lableHeroName:setColor(cc.c3b(234, 211, 148))
	    elseif heroInfo.state == HeroState.Garrison then
	    	heroState = "164882" --驻守
	    	self.m_lableHeroName:setColor(cc.c3b(234, 211, 148))
	    elseif heroInfo.state == HeroState.Captured then
	    	heroState = "164885" --被掠夺
	    	self.m_lableHeroName:setColor(cc.c3b(161, 161, 161))
	    elseif heroInfo.state == HeroState.Dead then
	    	heroState = "164884" --死亡
	    	self.m_lableHeroName:setColor(cc.c3b(161, 161, 161))
	    end

	    if heroInfo.obtain == false then
	    	heroState = "164886" -- 未获得
	    	self.m_lableHeroName:setColor(cc.c3b(161, 161, 161))
	    end
	    self.m_lableHeroName:setString(getLang(heroState))
    end
end

function HeroHeadPortrait:getHeroId()
	return self.heroId
end

function HeroHeadPortrait:onTouchBegan(x, y)
	touchPoint.x=x
	touchPoint.y=y
	if touchInside(self, x, y) then
		return true
	end
	return true
end

function HeroHeadPortrait:onTouchMoved(x, y)
end

function HeroHeadPortrait:onTouchEnded(x, y)

	if math.abs(touchPoint.x-x)>10 or math.abs(touchPoint.y-y)>10 then
		return
	end
	if touchInside(self, x, y) then
		if self.callBack then
			self.callBack(self.heroId)
		end
	end
end

function HeroHeadPortrait:updateSelectState(selected)
	self.m_selectEffect:setVisible(selected)
	self.m_blackLayer:setVisible(selected)
end


function HeroHeadPortrait:getBuildUuid()
	return self.buildUuid
end

return HeroHeadPortrait







