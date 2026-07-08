--[[********************************************************************************************
 ***                                   COK - 可视化剧情系统                                    ***
 ***********************************************************************************************
 *                                                                                             *
 *                                             GM图标                                           *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local superClass = require("game.CommonPopup.UiCompoentIcon")
local ScriptGuideGMIcon = class("ScriptGuideGMIcon",superClass)

--[[********************************************************************************************
 * create -- 创建                                                                               *
 *                                                                                             *
 *=============================================================================================]]
function ScriptGuideGMIcon.create(iconSize, contentSize)
    local view = ScriptGuideGMIcon.new(iconSize)
    if view:initView(iconSize, contentSize) then
        return view
    end
end

--[[********************************************************************************************
 * initView -- 初始化视图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function ScriptGuideGMIcon:initView(iconSize, contentSize)
	self.m_iconSize = iconSize
	self:setContentSize(iconSize)
	self:setVisible(false)
	self:refreshUI()
	registerNodeEventHandler(self)
	return true
end

--[[********************************************************************************************
 * refreshUI -- 刷新视图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function ScriptGuideGMIcon:refreshUI()
    local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	bg:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    self:addChild(bg)

	for i = 0, 2 do
		local resName = string.format("QueueGlow_%d", i)
		local particle = ParticleController:call("createParticle", resName)
		if particle then
			particle:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5)) 
			self:addChild(particle)
		end
	end
	
	local nameStr = "引导脚本GM"
	local labelName = cc.Label:createWithSystemFont(nameStr, "Helvetica", 16, cc.size(0.0,0))
    labelName:setAnchorPoint(cc.p(0.5, 0))
	labelName:setPosition(ccp(self.m_iconSize.width * 0.5,  -10))
	self:addChild(labelName)
	utils.attachBgToLabel(labelName)
	self:setVisible(true)

	LuaScriptGuideController:getInstance():addUI("testIcon", self)
	LuaScriptGuideController:getInstance():addUI("testGMIcon", self)
end

--[[********************************************************************************************
 * onSceneChanged -- 场景切换时调用                                                              *
 *                                                                                             *
 *=============================================================================================]]
function ScriptGuideGMIcon:onSceneChanged(sceneId)
	self:setVisible(true)
end

--[[********************************************************************************************
 * touchEvent -- 点击触发事件                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function ScriptGuideGMIcon:touchEvent()
	local view = Drequire("game.VisualStorySystem.ScriptGuideGMView"):create()
	PopupViewController:addPopupView(view)
	--SkyBattlefieldController
end

return ScriptGuideGMIcon