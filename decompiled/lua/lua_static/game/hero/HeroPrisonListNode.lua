package.loaded["game.hero.HeroPrisonHeadPortrait"] = nil
-- package.loaded["game.hero.HeroManager"] = nil

local HeroHead = require("game.hero.HeroPrisonHeadPortrait")
local HeroManager = require("game.hero.HeroManager")


local HeroPrisonListNode = class("HeroPrisonListNode", function()
        return cc.Layer:create() 
    end
)

HeroPrisonListNode.__index = HeroPrisonListNode

function HeroPrisonListNode:create(listHeight,callBack,data,curSelectKey)
	local heroList = HeroPrisonListNode.new()
	if heroList:initNode(listHeight,callBack,data,curSelectKey) == false then
		return nil
	end
  	return heroList
end

function HeroPrisonListNode:initNode(listHeight,callBack,data,curSelectKey)
    self.callBack=callBack
    self.curSelectKey = curSelectKey

    local function heroPressCall(heroKey)
        self:updateCurrentHero(heroKey)
        if self.callBack then
            self.callBack(heroKey)
        end
    end

    local dataList = data
    self.heroList = {}
	local winSize = cc.Director:getInstance():getIFWinSize()
	local scrollView = cc.ScrollView:create()

    local firstHeroKey=""
    local exist = 0
    local heroHeadWidth = 1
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
            if firstHeroKey=="" then
                firstHeroKey=v
            end
            if self.curSelectKey == v then
                exist = i
            end
            local hero = HeroHead:create(v,heroPressCall)
            mainNode:addChild(hero)
            hero:setScale(listHeight/hero:getContentSize().height)
            hero:setPosition(totalWidth,0)
            heroHeadWidth = hero:getContentSize().width*hero:getScale()
            totalWidth=totalWidth + heroHeadWidth
            table.insert(self.heroList,hero)
        end
        mainNode:setContentSize(cc.size(totalWidth,listHeight))
        scrollView:addChild(mainNode);
        mainNode:setPosition(cc.p(0, 0))
        scrollView:setContentSize(mainNode:getContentSize())
        self:setContentSize(winSize.width,listHeight)
        self:addChild(scrollView);
    end

    if self.curSelectKey ~= "" and exist > 0 then
        self:updateCurrentHero(self.curSelectKey)
        if self.callBack then
            self.callBack(self.curSelectKey)
        end
        scrollView:setContentOffset(cc.p((exist - 1) * heroHeadWidth, 0))
    else
        self:updateCurrentHero(firstHeroKey)
        if self.callBack then
            self.callBack(firstHeroKey)
        end
    end    

	return true
end

function HeroPrisonListNode:updateCurrentHero(heroKey)
    for i,v in ipairs(self.heroList) do
        v:updateSelectState(v:getHeroKey()==heroKey and heroKey ~= "")
    end
end

function HeroPrisonListNode:updateList()
    MyPrint("HeroPrisonListNode:updateList")
    for i,v in ipairs(self.heroList) do
        v:updateHeroHead(v:getHeroKey())
    end
end

return HeroPrisonListNode