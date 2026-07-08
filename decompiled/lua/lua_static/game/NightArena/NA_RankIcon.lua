--[[ 
    决战暗影岛:排行榜图标
    @author: Awen
 ]]
local superClass = require("game.CommonPopup.UiCompoentIcon")
local NA_RankIcon = class("NA_RankIcon",superClass)

function NA_RankIcon.create(iconSize, contentSize)
    local view = NA_RankIcon.new(iconSize)
    view:initView(iconSize, contentSize)
    return view
end

function NA_RankIcon:initView(iconSize, contentSize)
	self.m_iconSize = iconSize
	self:setContentSize(iconSize)
	self:setVisible(false)
	self:refreshUI()
	registerNodeEventHandler(self)
end

function NA_RankIcon:refreshUI()
	CCLoadSprite:call("doResourceByCommonIndex", 7, true)
	local halfWidth = self.m_iconSize.width * 0.5
	local halfHeight = self.m_iconSize.height * 0.5
	
	local bg = CCLoadSprite:createSprite("new_iconBg.png")
    bg:setPosition(halfWidth, halfHeight)
    bg:setScale(0.8)
    self:addChild(bg)

    local icon = CCLoadSprite:createSprite("alliance_paihang.png")
    icon:setPosition(ccp(halfWidth, halfHeight))
    self:addChild(icon)
	
	self:setVisible(true)
end

function NA_RankIcon:touchEvent()
	require("game.NightArena.NA_Controller").getInstance():openRankView()
end

return NA_RankIcon