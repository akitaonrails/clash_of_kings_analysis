--[[********************************************************************************************
 ***                                        COK - 回归服                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                        回归招募 入口                                          *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local BackServerRecruitIcon = class("BackServerRecruitIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))


 --[[********************************************************************************************
 * create -- 创建                                                                               *
 *                                                                                             *
 *=============================================================================================]]
 function BackServerRecruitIcon.create(iconSize, contentSize)
    CCLoadSprite:call("loadDynamicResourceByName", "Backserver_face")

    local view = BackServerRecruitIcon.new(iconSize)
	if view:initView(iconSize, contentSize) then
		return view
	end
end

 --[[********************************************************************************************
 * initView -- 初始化视图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
 function BackServerRecruitIcon:initView(iconSize, contentSize)
    self.ctl = require("game.activity.backserver.recruit.BackServerRecruitController").getInstance()

	self:setContentSize(iconSize)
    CCLoadSprite:call("doResourceByCommonIndex", 2, true)
    local spr = CCLoadSprite:call("createSprite", "Common666_new_iconBg_BG.png")
    spr:setAnchorPoint(cc.p(0.5, 0.5))
    spr:setPosition(cc.p(iconSize.width / 2, iconSize.height /2))
	self:addChild(spr)

	local sprBg = CCLoadSprite:call("createSprite", "BackServerRecruitIcon.png")
    CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, 80, true)
    sprBg:setAnchorPoint(cc.p(0.5, 0.5))
    sprBg:setPosition(cc.p(iconSize.width / 2, iconSize.height /2))
	self:addChild(sprBg)

	local name = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.ctl.actId, "name")
    local timeNode = cc.Node:create()
	self:addChild(timeNode)
	timeNode:setPosition(cc.p(iconSize.width*0.5, 0))
	local bg = CCLoadSprite:call("createScale9Sprite", "technology_11.png")
	bg:setContentSize(cc.size(136, 24))
	timeNode:addChild(bg)
	-- local label = cc.Label:createWithSystemFont(getLang(name), "Helvetica", 18, cc.size(0.0,0))
	-- label:setAnchorPoint(cc.p(0.5, 0.5))
	-- label:setContentSize(cc.size(136, 24))
	-- self.timeLabel = label
	-- timeNode:addChild(label)

	local labelName = cc.Marquee:createEasy(getLang(name), {x=0, y=0, width=iconSize.width, height=25}, 18, 8)
    labelName:setPosition(ccp(0,0))
    labelName:setAnchorPoint(ccp(0.5, 0.5))
    self.timeLabel = labelName
	timeNode:addChild(labelName)
	
    return true
end

 --[[********************************************************************************************
 * touchEvent -- 点击触发                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function BackServerRecruitIcon:touchEvent()
	self.ctl:openView()
end

 --[[********************************************************************************************
 * onSceneChanged -- 场景切换                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function BackServerRecruitIcon:onSceneChanged(sceneId)
	self:setVisible(sceneId ~= SCENE_ID_WORLD)
end

return BackServerRecruitIcon