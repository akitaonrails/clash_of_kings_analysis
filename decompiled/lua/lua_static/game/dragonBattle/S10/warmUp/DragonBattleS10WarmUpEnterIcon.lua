-- 巨龙S10预热活动入口
local DragonBattleS10WarmUpEnterIcon = class("DragonBattleS10WarmUpEnterIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

local ccWhite = cc.c3b(155,150,146)
local ccOrange = cc.c3b(255,150,0)
local ccGreen = cc.c3b(93,207,0)

function DragonBattleS10WarmUpEnterIcon.create(nodeSize, contentSize)
    CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS10_face")
    CCLoadSprite:call("loadDynamicResourceByName", "julongyure_face")
    local view = DragonBattleS10WarmUpEnterIcon.new(nodeSize) --get Node
    if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
        return view
    end

    return false
end

function DragonBattleS10WarmUpEnterIcon:initView(nodeSize, contentSize)  --view初始化函数
    self.dbs10Ctrl = require("game.dragonBattle.S10.DragonBattleS10Controller").getInstance()

    self:setContentSize(nodeSize)
    local halfWidth = nodeSize.width * 0.5
	local halfHeight = nodeSize.height * 0.5
    -- 背景
    local bg = CCLoadSprite:createSprite("new_iconBg.png")
    bg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
    bg:setScale(0.9)
    bg:setZOrder(-1000)

    --头像
    self.m_icon = getSafeSprite("julongyure_rukou.png", "dragonBattleBtn.png")
    self.m_icon:setPosition(nodeSize.width*0.5, nodeSize.height*0.5+3)
    self.m_icon:setScale(0.9)
    self:addChild(self.m_icon)
    self.m_icon:setZOrder(-999)

    --文字背景
    self.m_labelBg = CCLoadSprite:createSprite("frame_02png.png")
    self.m_labelBg:setAnchorPoint(cc.p(0.5, 0.5))
    self.m_labelBg:setScale(0.5)
    self.m_labelBg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 - 40)
    self.m_labelBg:setVisible(false)
    self:addChild(self.m_labelBg)

    --文字
    self.m_label = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0,0))
    self.m_label:setColor(ccWhite)
    self.m_label:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 - 40)

    for i = 0, 2 do
		local resName = string.format("QueueGlow_%d", i)
		local particle = ParticleController:call("createParticle", resName)
		if particle then
			particle:setPosition(ccp(halfWidth, halfHeight)) 
			self:addChild(particle)
		end
	end

    -- 红点
    local redpointNum = atoi(ActivityController:call("getInstance"):getProperty("dragonBattle_sign_redpoint"))
    self.sprRedPoint = CCLoadSprite:createSprite("unlock_tipPt.png")
    if redpointNum > 0 
    and self.dbs10Ctrl.isGetWarmUpReward == false 
    and self.sprRedPoint then
        self.sprRedPoint:setPosition(nodeSize.width-10, nodeSize.height-10)
        self:addChild(self.sprRedPoint)
    end

    self:addChild(bg)
    self:addChild(self.m_label)

    self.sceneId = SceneController:call("getCurrentSceneId")
    self:updateView()

    return true
end

function DragonBattleS10WarmUpEnterIcon:onEnter()
    gNotifierCenter:listen("MsgDragonBattleS10GetWarmUpReward", self.updateRedPot, self)
end

function DragonBattleS10WarmUpEnterIcon:onExit()
    gNotifierCenter:ignoreScope(self)
end

function DragonBattleS10WarmUpEnterIcon:onSceneChanged(sceneId)
    self.sceneId = sceneId
    self:updateView()
end

function DragonBattleS10WarmUpEnterIcon:updateView()
    self:setVisible(true)
end

function DragonBattleS10WarmUpEnterIcon:updateRedPot()
    if self.sprRedPoint then
        self.sprRedPoint:setVisible(not self.dbs10Ctrl.isGetWarmUpReward)
    end
end

function DragonBattleS10WarmUpEnterIcon:touchEvent()
    local view = Drequire("game.dragonBattle.S10.warmUp.DragonBattleS10WarmUpView"):create()
    if view then
		PopupViewController:addPopupView(view)
	end
end

return DragonBattleS10WarmUpEnterIcon
