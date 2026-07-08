-- setup by lixiaoming
-- package.loaded["game.hero.HeroManager"] = nil
local HeroManager = require("game.hero.HeroManager")

local touchPoint={}

local HeroPrisonHeadPortrait = class("HeroPrisonHeadPortrait", function()
        return cc.Layer:create() 
    end
)

HeroPrisonHeadPortrait.__index = HeroPrisonHeadPortrait


function HeroPrisonHeadPortrait:create(heroKey,callBack)
	local hero = HeroPrisonHeadPortrait.new()
	if hero:initNode(heroKey,callBack) == false then
		return nil
	end
  	return hero
end

function HeroPrisonHeadPortrait:initNode(heroKey,callBack)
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

	self.heroKey = heroKey
	self.callBack = callBack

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
    self:updateHeroPrisonHead(self.heroKey)
	return true

end

function HeroPrisonHeadPortrait:getHeroKey()
	return self.heroKey
end

function HeroPrisonHeadPortrait:updateHeroPrisonHead(heroKey)
	self.heroKey=heroKey
	local heroList = HeroManager:getPrisonerInfo()
	local heroInfo = heroList[heroKey]

	if self.heroKey == "" or heroInfo == nil then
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
		self.m_lockNode:setVisible(false)
		self.m_capturedNode:setVisible(true)
		self.m_deadNode:setVisible(false)

		local heroId = heroInfo.generalId
		local HeroPrisonHeadPic = HeroManager.getHeroHeadPicName(heroId, nil, true)
	    local spr = CCLoadSprite:createSprite(HeroPrisonHeadPic)
	    self.m_heroHeadNode:removeAllChildren()
	    self.m_heroHeadNode:addChild(spr)
    	spr:setAnchorPoint(0,0)
    	spr:setScale(self.m_heroHeadNode:getContentSize().width/spr:getContentSize().width)

	    heroState = "164885" --被掠夺
    	self.m_lableHeroName:setColor(cc.c3b(161, 161, 161))
	    self.m_lableHeroName:setString(getLang(heroState))
    end
end

function HeroPrisonHeadPortrait:onTouchBegan(x, y)
	touchPoint.x=x
	touchPoint.y=y
	if touchInside(self, x, y) then
		return true
	end
	return true
end

function HeroPrisonHeadPortrait:onTouchMoved(x, y)
end

function HeroPrisonHeadPortrait:onTouchEnded(x, y)

	if math.abs(touchPoint.x-x)>10 or math.abs(touchPoint.y-y)>10 then
		return
	end
	if touchInside(self, x, y) then
		if self.callBack then
			self.callBack(self.heroKey)
		end
	end
end

function HeroPrisonHeadPortrait:updateSelectState(selected)
	if selected then
		self.m_selectEffect:removeAllChildren()
		self.m_selectEffect:setVisible(true)
		for i=0,2 do
    	local par = callItSelfCallFunc(LuaController, "createParticleForLua", "particle/HeroSelect_"..i)
           if nil ~= par then
               self.m_selectEffect:addChild(par)
            end
	    end
	    self.m_blackLayer:setVisible(selected)
	    return
	end
	self.m_selectEffect:removeAllChildren()
	self.m_selectEffect:setVisible(false)
	self.m_blackLayer:setVisible(false)
end

return HeroPrisonHeadPortrait







