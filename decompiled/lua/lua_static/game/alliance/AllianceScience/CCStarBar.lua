local CCStarBar = class("CCStarBar", function()
    return cc.Node:create()
end)

function CCStarBar:ctor()
    self.m_curStar = 0
    self.m_pro = 0
    self.m_starVec = {}
    self.m_nodeVec = {}
end

function CCStarBar:createStarBar(sumStar)
    local pRet = CCStarBar.new()
    if pRet:init(sumStar) then
        return pRet
    end
end

function CCStarBar:init(sumStar)
    local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
			self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

    self.m_sumStar = sumStar

    local tmpX = 0

    for i = 1, self.m_sumStar do
        local starBG = CCLoadSprite:createSprite("icon_al_xing2.png")
        starBG:setAnchorPoint(cc.p(0.5, 0.5))
        starBG:setPosition(cc.p(tmpX + starBG:getContentSize().width / 2, starBG:getContentSize().height / 2))
        self:addChild(starBG)
        
        local star = CCLoadSprite:createSprite("icon_al_xing.png")
        star:setAnchorPoint(cc.p(0, 0))
        local cnode = cc.Node:create()
        cnode:setAnchorPoint(cc.p(0, 0))
        cnode:addChild(star)
        cnode:setPosition(cc.p(tmpX, 0))
        self:addChild(cnode)
        
        table.insert(self.m_starVec, star)
        table.insert(self.m_nodeVec, cnode)
        cnode:setVisible(false)
        
        local partNode = cc.Node:create()
        cnode:addChild(partNode)
        partNode:setTag(99)
        
        tmpX = tmpX + 60
    end

    return true
end

function CCStarBar:onEnter()

end

function CCStarBar:onExit()
    self:stopAllActions()
end

function CCStarBar:setProgress(star, pro, islevelUp)
    self.m_blevel = islevelUp
    if star <= 0 then
        return
    end

    if star == 1 and pro == 0 then
        for _, node in ipairs(self.m_nodeVec) do
            node:setVisible(false)
        end
        return
    end

    -- 1. 初始化star原始状态
    if self.m_curStar == 0 then
        self.m_pro = pro
        self.m_curStar = star
        self:setInitAnim()
    elseif self.m_curStar ~= star then  -- 2. 当前star升级（1、全满星2、未满星）
        self.m_pro = pro
        self.m_curStar = star
        self:setOneStarUpAnim()
    elseif self.m_curStar == self.m_sumStar then
        if self.m_pro ~= pro and islevelUp then
            self.m_pro = pro
            self.m_curStar = star
            self:setOneStarUpAnim()
        end
    end
end

function CCStarBar:setInitAnim()
    for i = 1, self.m_sumStar do
        local partNode = self.m_nodeVec[i]:getChildByTag(99)
        partNode:removeAllChildren()
        self.m_starVec[i]:stopAllActions()
        self.m_starVec[i]:setOpacity(255)
        
        if i < self.m_curStar then
            self.m_nodeVec[i]:setVisible(true)
        else
            self.m_nodeVec[i]:setVisible(false)
        end
        
        if self.m_blevel then
            self.m_nodeVec[i]:setVisible(true)
            local praticle1 = ParticleController:call("createParticle", "UIGlowLoop_1")
            local praticle2 = ParticleController:call("createParticle", "UIGlowLoop_2")
            
            if praticle1 then
                partNode:addChild(praticle1)
                praticle1:setPosition(25, 25)
            end
            
            if praticle2 then
                partNode:addChild(praticle2)
                praticle2:setPosition(25, 25)
            end
        elseif i == self.m_curStar then
            self.m_nodeVec[i]:setVisible(true)
            local praticle1 = ParticleController:call("createParticle", "UIGlowLoop_1")
            local praticle2 = ParticleController:call("createParticle", "UIGlowLoop_2")
            
            if partNode then
                partNode:addChild(praticle1)
                praticle1:setPosition(25, 25)
            end
            
            if praticle2 then
                partNode:addChild(praticle2)
                praticle2:setPosition(25, 25)
            end
            
            local rotateto1 = cc.FadeOut:create(1)
            local rotateto2 = cc.FadeIn:create(1)
            local rotateAction = cc.Sequence:create(rotateto1, rotateto2, nil)
            local rotateForever = cc.RepeatForever:create(rotateAction)
            self.m_starVec[i]:runAction(rotateForever)
        end
    end
end

function CCStarBar:setOneStarUpAnim()
    local i = 2
    if self.m_blevel then
        i = 1
    end
    
    local index = self.m_curStar - i
    
    local luaIndex = index + 1
    
    if index >= #self.m_starVec or index < 0 or index >= #self.m_nodeVec then
        return
    end
    
    local preStar = self.m_starVec[luaIndex]
    local partNode = self.m_nodeVec[luaIndex]:getChildByTag(99)
    partNode:removeAllChildren()
    
    local praticle1 = ParticleController:call("createParticle", "UIGlow_1")
    if praticle1 then
        partNode:addChild(praticle1)
        praticle1:setPosition(25, 25)
    end
    
    local praticle2 = ParticleController:call("createParticle","UIGlow_2")
    if praticle2 then
        partNode:addChild(praticle2)
        praticle2:setPosition(25, 25)
    end
    
    local scaleAction = cc.ScaleTo:create(0.2, 1.2)
    local scaleActionReverse = cc.ScaleTo:create(0.2, 1.0)
    
    local function callback()
        self:setOneStarUpAnimFinish()
    end
    
    local action = cc.Sequence:create(scaleAction, scaleActionReverse, cc.CallFunc:create(callback))
    preStar:runAction(action)
end

function CCStarBar:setOneStarUpAnimFinish()
    self:setInitAnim();
end

return CCStarBar