-- @Author:fenghaibin 
-- @Date: 2022-09-13
-- @Description: 势力集结按钮 入口
local FactionMassWarIcon = class("FactionMassWarIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function FactionMassWarIcon.create(nodeSize, contentSize)
	local view = FactionMassWarIcon.new(nodeSize) --get Node
	if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
		return view
	end
end

function FactionMassWarIcon:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.NewWorld.FactionController").getInstance()
    end
    return self.m_mgrIns
end

function FactionMassWarIcon:initView(nodeSize, contentSize)  --view初始化函数
	self:setVisible(false)
    self:refreshUI(nodeSize)
    gNotifierCenter:listen(self:getMgrIns().m_refreshMassDataKey, self.checkVisible, self)
	gNotifierCenter:listen(self:getMgrIns().m_refreshMassIconShowKey, self.checkVisible, self)
	gNotifierCenter:listen(self:getMgrIns().m_refreshClashDataKey, self.checkNeedReqData, self)
	return true
end

function FactionMassWarIcon:refreshUI(nodeSize)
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
    -- bg
    local bg = CCLoadSprite:call("createScale9Sprite", "Common666_new_iconBg_BG.png")
	if bg then 
		self:addChild(bg)
		bg:setPosition(cc.p(nodeSize.width*0.5, nodeSize.width*0.5))
    end

    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    local imgPath = 'allianceWar.png'
	local sf = CCLoadSprite:call("getSF",imgPath)
	if sf == nil then
		CCLoadSprite:call("doResourceByCommonIndex", 506, true)
		self.iconSpr = CCLoadSprite:call("createSprite","ativity_icon_beiyong.png")
	else
        self.iconSpr = CCLoadSprite:call("createSprite", imgPath)
	end	
	if self.iconSpr then
		CCCommonUtilsForLua:setSpriteMaxSize(self.iconSpr, nodeSize.width, true)
		self.iconSpr:setPosition(cc.p(nodeSize.width * 0.5, nodeSize.height * 0.5))
		self:addChild(self.iconSpr)
	end

    self.t_name = cc.LabelTTF:create(getLang("671957"), "Helvetica", 16)
    self.t_name:setPosition(ccp(nodeSize.width * 0.5, -3))
    self.t_name:setAnchorPoint(ccp(0.5, 0) )
	self:addChild(self.t_name, 2)
    utils.attachBgToLabel(self.t_name)

    for i = 0, 2 do
		local resName = string.format("QueueGlow_%d", i)
		local particle = ParticleController:call("createParticle", resName)
		if particle then
			particle:setPosition(ccp(nodeSize.width * 0.5, nodeSize.height * 0.5)) 
			self:addChild(particle)
		end
	end

	self:setVisible(false)
end

function FactionMassWarIcon:onEnter( )
end

function FactionMassWarIcon:onExit( )
end

function FactionMassWarIcon:refreshData()
	local curFactionState = self:getMgrIns():getFactionState()
	if curFactionState == FACTION_STATE.FIGHTING_STATE then
		self:getMgrIns():reqSeverFactionMassInfo()
	end
end

function FactionMassWarIcon:onCleanup()
    gNotifierCenter:ignoreScope(self)
end

function FactionMassWarIcon:touchEvent()
	local param = {
		checkFaction = true,
	}
    self:getMgrIns():showMassView(param)
end

function FactionMassWarIcon:onSceneChanged(sceneId)
	--切换场景
	self:checkVisible()
end

function FactionMassWarIcon:checkVisible(  )
	local open = self:getMgrIns():isCanShowMassIcon()
	self:setVisible(open)
end

function FactionMassWarIcon:checkNeedReqData()
	if self.m_hadReqOnce then
		return
	end
	local massData = self:getMgrIns():getFactionMassInfoData()
	if table.isNilOrEmpty(massData) then
		self.m_hadReqOnce = true
		self:refreshData()
	end
end

return FactionMassWarIcon
