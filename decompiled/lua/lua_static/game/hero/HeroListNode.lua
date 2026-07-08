-- setup by lixiaoming

package.loaded["game.hero.HeroHeadPortrait"] = nil
-- package.loaded["game.hero.HeroManager"] = nil

local HeroHead = require("game.hero.HeroHeadPortrait")
local HeroManager = require("game.hero.HeroManager")


local HeroListNode = class("HeroListNode", function()
        return cc.Layer:create() 
    end
)

HeroListNode.__index = HeroListNode

function HeroListNode:create(listHeight,callBack,data)
	local heroList = HeroListNode.new()
	if heroList:initNode(listHeight,callBack,data) == false then
		return nil
	end
  	return heroList
end

function HeroListNode:initNode(listHeight,callBack,data)


    self.callBack=callBack

    local function heroPressCall(heroId)
        self:updateCurrentHero(heroId)
        if self.callBack then
            self.callBack(heroId)
        end
    end

    local dataList = data
    self.heroList = {}
	local winSize = cc.Director:getInstance():getIFWinSize()
	local scrollView = cc.ScrollView:create()

    local firstHeroId=0
    if scrollView ~= nil and dataList~=nil then
        scrollView:setViewSize(cc.size(winSize.width,listHeight))
        scrollView:setPosition(cc.p(0,0))
        scrollView:setScale(1.0)
        scrollView:ignoreAnchorPointForPosition(true)
        scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
        scrollView:setBounceable(true)
        local mainNode = cc.Node:create();
        local totalWidth=5
        for i,v in ipairs(dataList) do
            if firstHeroId==0 then
                firstHeroId=v.key
            end
            local hero = HeroHead:create(v.key,heroPressCall,v.data.buildUuid)
            mainNode:addChild(hero)
            hero:setScale(listHeight/hero:getContentSize().height)
            hero:setPosition(totalWidth,0)
            totalWidth=totalWidth+hero:getContentSize().width*hero:getScale()
            table.insert(self.heroList,hero)
        end
        local widthScale = 1.0
        if CCCommonUtilsForLua:isIosAndroidPad() then
            widthScale = 2.1
        end
        mainNode:setContentSize(cc.size(totalWidth*widthScale,listHeight))
        scrollView:addChild(mainNode);
        mainNode:setPosition(cc.p(0, 0))
        scrollView:setContentSize(mainNode:getContentSize())
        self:setContentSize(winSize.width,listHeight)
        self:addChild(scrollView);
    end

    if firstHeroId~=0 then
        self:updateCurrentHero(firstHeroId)
        if self.callBack then
            self.callBack(firstHeroId)
        end
    end


    

	return true
end


function HeroListNode:setGarrisonHeroFirst(buildUuid)
    if buildUuid=="" then
        return
    end
    for i,v in ipairs(self.heroList) do
        if v:getBuildUuid() == buildUuid then
            local posX,posY = v:getPosition()
            v:setPosition(self.heroList[1]:getPosition())
            self.heroList[1]:setPosition(posX,posY)
            self:updateCurrentHero(v.heroId)
            if self.callBack then
                self.callBack(v.heroId)
            end
            return
        end
    end
end



function HeroListNode:updateCurrentHero(heroId)
    for i,v in ipairs(self.heroList) do
        v:updateSelectState(v:getHeroId()==heroId)
    end
    
end

function HeroListNode:updateList()
    for i,v in ipairs(self.heroList) do
        v:updateHeroHead(v:getHeroId())
    end
end

return HeroListNode







