--[[********************************************************************************************
 ***                                        COK - 回归服                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                    回归服 回归礼物入口                                         *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local BackServerGiftIcon = class("BackServerGiftIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

 --[[********************************************************************************************
 * create -- 创建                                                                               *
 *                                                                                             *
 *=============================================================================================]]
function BackServerGiftIcon.create(nodeSize, contentSize)
    CCLoadSprite:call("loadDynamicResourceByName", "Backserver_face")
	local view = BackServerGiftIcon.new(nodeSize)
        if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
            return view
        end
	return false
end

 --[[********************************************************************************************
 * initView -- 初始化视图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function BackServerGiftIcon:initView(iconSize, contentSize)  --view初始化函数
    CCLoadSprite:call("doResourceByCommonIndex", 2, true)
	self:setContentSize(iconSize)  

	local spr = CCLoadSprite:call("createSprite", "Common666_new_iconBg_BG.png")
    spr:setAnchorPoint(cc.p(0.5, 0.5))
    spr:setPosition(cc.p(iconSize.width / 2, iconSize.height /2))
	self:addChild(spr)

	local sprBg = CCLoadSprite:call("createSprite", "backServerGiftIcon.png")
    CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, 100, true)
    sprBg:setAnchorPoint(cc.p(0.5, 0.5))
    sprBg:setPosition(cc.p(iconSize.width / 2, iconSize.height /2))
	self:addChild(sprBg)

    local timeNode = cc.Node:create()
	self:addChild(timeNode)
	timeNode:setPosition(cc.p(iconSize.width*0.5, 0))
	local bg = CCLoadSprite:call("createScale9Sprite", "technology_11.png")
	bg:setContentSize(cc.size(136, 24))
	timeNode:addChild(bg)
	local label = cc.Label:createWithSystemFont(getLang("364009"), "Helvetica", 16, cc.size(0.0,0)) --364009=回归礼物icon标题
	timeNode:addChild(label)

	return true
end

 --[[********************************************************************************************
 * touchEvent -- 点击触发                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function BackServerGiftIcon:touchEvent()
	local view = Drequire("game.activity.backserver.gift.BackServerGiftView"):create()
	PopupViewController:addPopupView(view)
end

return BackServerGiftIcon