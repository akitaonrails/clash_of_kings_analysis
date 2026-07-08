--[[********************************************************************************************
 ***                                        COK - 领土战                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                         领土战 竞猜入口                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local TerritorialWarGambleIcon = class("TerritorialWarGambleIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function TerritorialWarGambleIcon.create(nodeSize, contentSize)
	if CCCommonUtilsForLua:isFunOpenByKey("territorial_war_gamble") then
        local view = TerritorialWarGambleIcon.new(nodeSize)
        if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
            return view
        end
    end
    
	return false
end

function TerritorialWarGambleIcon:initView(nodeSize, contentSize)  --view初始化函数
    CCLoadSprite:call("doResourceByCommonIndex", 2, true)
	self:setContentSize(nodeSize)  

	local spr = CCLoadSprite:call("createSprite", "Common666_new_iconBg_BG.png")
    spr:setAnchorPoint(cc.p(0.5, 0.5))
    spr:setPosition(cc.p(nodeSize.width / 2, nodeSize.height /2))
	self:addChild(spr)

	local sprBg = CCLoadSprite:call("createSprite", "territorialWarGambleIcon.png")
    CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, 100, true)
    sprBg:setAnchorPoint(cc.p(0.5, 0.5))
    sprBg:setPosition(cc.p(nodeSize.width / 2, nodeSize.height /2))
	self:addChild(sprBg)
	return true
end

function TerritorialWarGambleIcon:onEnter( )

end

function TerritorialWarGambleIcon:onExit( )

end

function TerritorialWarGambleIcon:touchEvent()
	local view = Drequire("game.CommonPopup.QuizBet.view.QuizBetMainView"):create()
	PopupViewController:addPopupInView(view)
end

return TerritorialWarGambleIcon