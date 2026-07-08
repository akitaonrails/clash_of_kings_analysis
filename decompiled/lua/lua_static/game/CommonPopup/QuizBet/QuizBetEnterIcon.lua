-- 竞猜入口
local QuizBetEnterIcon = class("QuizBetEnterIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

local ccWhite = cc.c3b(155,150,146)
local ccOrange = cc.c3b(255,150,0)
local ccGreen = cc.c3b(93,207,0)

-- local qbCtrl = require("game.CommonPopup.QuizBet.QuizBetController").getInstance()

function QuizBetEnterIcon.create(nodeSize, contentSize)
    CCLoadSprite:call("loadDynamicResourceByName", "QuizBet_face")
    local view = QuizBetEnterIcon.new(nodeSize) --get Node
    if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
        return view
    end

    return false
end

function QuizBetEnterIcon:initView(nodeSize, contentSize)  --view初始化函数
    self:setContentSize(nodeSize)
    local halfWidth = nodeSize.width * 0.5
	local halfHeight = nodeSize.height * 0.5
    -- 背景
    local bg = CCLoadSprite:createSprite("new_iconBg.png")
    bg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
    bg:setScale(0.9)
    bg:setZOrder(-1000)

    --头像
    self.m_icon = getSafeSprite("julongjingcai00.png", "dragonBattleBtn.png")
    self.m_icon:setPosition(nodeSize.width*0.5, nodeSize.height*0.5+3)
    self.m_icon:setScale(0.8)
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

    self:addChild(bg)
    self:addChild(self.m_label)

    -- self:setVisible(false)
    self.m_maxCount = 20
    self.m_nowCount = 20
    self.sceneId = SceneController:call("getCurrentSceneId")
    self:updateView()

    return true
end

function QuizBetEnterIcon:onEnter()

end

function QuizBetEnterIcon:onExit()

end

function QuizBetEnterIcon:onSceneChanged(sceneId)
    self.sceneId = sceneId
    self:updateView()
end

function QuizBetEnterIcon:updateView()
    self:setVisible(true)
end

function QuizBetEnterIcon:touchEvent()
    local view = Drequire("game.CommonPopup.QuizBet.view.QuizBetMainView"):create()
	if view then
		PopupViewController:addPopupInView(view)
	end
end

return QuizBetEnterIcon
