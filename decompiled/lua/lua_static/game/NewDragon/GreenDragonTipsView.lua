-- local GreenDragonTipsView = class("GreenDragonTipsView", function()
--         return cc.Layer:create()
--     end
-- )
local GreenDragonTipsView = class("GreenDragonTipsView", function() return PopupBaseView:call("create") end)
GreenDragonTipsView.__index = GreenDragonTipsView

local Drequire = Drequire
local oldLevel = 1
local oldExp = 1

------------------------------------------ GreenDragonTipsView Start --------------------------------------------

function GreenDragonTipsView:create(params)
    CCLoadSprite:call("loadDynamicResourceByName", "General_100")

	local view = GreenDragonTipsView.new()
    Drequire("game.NewDragon.GreenDragonTipsView_ui"):create(view)
	if view:initView(params) == false then
		return nil
	end
  	return view
end

function GreenDragonTipsView:initView(params)
     
    self.ui.m_iconNode:removeAllChildren()

    local spr = CCLoadSprite:call("createSprite", "guide_dragon.png")
    spr:setAnchorPoint(ccp(0, 0))
    spr:setPosition(ccp(0, 120))
    self.ui.m_iconNode:addChild(spr)

    self.ui.m_contentText:setString(getLang("52802769"))
    return true
end

function GreenDragonTipsView:onClickBtn()
    PopupViewController:call("forceClearAll", true)
    CCCommonUtilsForLua.jumpToTarget(9, 9990500)
end 
function GreenDragonTipsView:onEnter()
  
end

function GreenDragonTipsView:onExit()
 
end

function GreenDragonTipsView:onTouchBegan(x, y)
    return true
end

function GreenDragonTipsView:onTouchMoved(x, y)

end

function GreenDragonTipsView:onTouchEnded(x, y)

end



return GreenDragonTipsView







