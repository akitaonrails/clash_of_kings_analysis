-- @Author:fenghaibin 
-- @Date: 2022-07-13
-- @Description: 王座重建活动 入口
local ThroneRebuildIcon = class("ThroneRebuildIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function ThroneRebuildIcon.create(nodeSize, contentSize)
	local view = ThroneRebuildIcon.new(nodeSize) --get Node
	if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
		return view
	end
end

function ThroneRebuildIcon:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.ThroneRebuild.ThroneRebuildMgr").getInstance()
    end
    return self.m_mgrIns
end

function ThroneRebuildIcon:initView(nodeSize, contentSize)  --view初始化函数
	self:setVisible(false)
    self:refreshUI(nodeSize)
	return true
end

function ThroneRebuildIcon:refreshUI(nodeSize)
    nodeSize = nodeSize or cc.size(100, 100)
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self:registerScriptHandler(onNodeEvent)	
	self:setAnchorPoint(ccp(0.5, 0.5))
    self:setContentSize(nodeSize)

    local center_p = cc.p(nodeSize.width * 0.5, nodeSize.height * 0.5 - 15)
    -- bg
    local bg = CCLoadSprite:call("createScale9Sprite", "Common666_new_iconBg_BG.png")
	if bg then 
		self:addChild(bg)
		bg:setPosition(center_p)
    end

    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    local imgPath = 'icon_ThroneRebuild.png'
	local sf = CCLoadSprite:call("getSF",imgPath)
	if sf == nil then
		CCLoadSprite:call("doResourceByCommonIndex", 506, true)
		self.iconSpr = CCLoadSprite:call("createSprite","ativity_icon_beiyong.png")
	else
        self.iconSpr = CCLoadSprite:call("createSprite", imgPath)
	end	
	if self.iconSpr then
		CCCommonUtilsForLua:setSpriteMaxSize(self.iconSpr, nodeSize.width, true)
		self.iconSpr:setPosition(center_p)
		self:addChild(self.iconSpr)
	end

    self.t_name = cc.LabelTTF:create(getLang("52247521"), "Helvetica", 16)
    self.t_name:setPosition(ccp(nodeSize.width * 0.5, -15))
    self.t_name:setAnchorPoint(ccp(0.5, 0) )
	self:addChild(self.t_name, 2)
    utils.attachBgToLabel(self.t_name)

    for i = 0, 2 do
		local resName = string.format("QueueGlow_%d", i)
		local particle = ParticleController:call("createParticle", resName)
		if particle then
			particle:setPosition(center_p) 
			self:addChild(particle)
		end
	end

	self:checkVisible()
end

function ThroneRebuildIcon:onEnter( )
end

function ThroneRebuildIcon:onExit( )
end

function ThroneRebuildIcon:touchEvent()
    self:getMgrIns():showView()
end

function ThroneRebuildIcon:onSceneChanged(sceneId)
	--切换场景
	self:checkVisible()
end

function ThroneRebuildIcon:checkVisible(  )
	local open = self:getMgrIns():isDonateStart()
	self:setVisible(open)
end

return ThroneRebuildIcon
