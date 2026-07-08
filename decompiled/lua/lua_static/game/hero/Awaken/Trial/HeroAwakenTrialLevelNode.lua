-- 英雄觉醒试炼难度node
local HeroAwakenTrialLevelNode = class("HeroAwakenTrialLevelNode", function()
    return cc.Layer:create()
end)

function HeroAwakenTrialLevelNode:ctor()
    utils.getExtendClass( "Template_ui" ):create(self, "HeroAwakenTrialLevelNode.ccbi", 0, nil, true,
    nil)
    self:initNode()
end

function HeroAwakenTrialLevelNode:refreshCell( info, idx )
    self.type = info.type
    self.idx = idx
    self.canTouch = info.canTouch
    self.canChoose = info.canChoose
    self.showBuff = info.showBuff
    self.ui.m_sprArm:setVisible(self.type == 2)
    self.ui.m_lblLevel:setVisible(self.type == 1)
    self.ui.m_sprBg2:setVisible(self.type == 2)
    self.ui.m_sprBg1:setVisible(self.type == 1)
    self.ui.m_sprYes:setVisible(info.isChoose == 1)
    if self.type == 1 then
        self:getSprByDifficulty(atoi(info.difficulty))
    else
        self.ui.m_sprArm:setSpriteFrame(utils.getSafeSpriteFrame(info.icon, ""))
    end
end

function HeroAwakenTrialLevelNode:getSprByDifficulty(difficulty)
    self.ui.m_nodeLv:setVisible(true)
    self.ui.m_nodeLv:removeAllChildren()
    local fn = function (num, scale, posX)
        local str = string.format("HAT_num_%d.png", num)
        local spr = utils.getSafeSprite(str)
        spr:setPositionX(posX)
        spr:setScale(scale)
        return spr 
    end

    if difficulty < 10 then
        local spr = fn(difficulty, 0.45, 0)
        self.ui.m_nodeLv:addChild(spr)
    elseif difficulty < 100 then
        local spr1 = fn(math.floor(difficulty/10), 0.45, -10)
        local spr2 = fn(math.floor(difficulty%10), 0.45, 10)
        self.ui.m_nodeLv:addChild(spr1)
        self.ui.m_nodeLv:addChild(spr2)
    end
end

function HeroAwakenTrialLevelNode:initNode()
    registerTouchHandler(self)
    self:setSwallowsTouches(false)
end

function HeroAwakenTrialLevelNode:onTouchBegan(x, y)
    self.m_isMove = false
    self.m_touchPos = ccp(x, y)
    if self.canTouch and touchInside(self.ui.m_sprBg1, x, y) then
        return true
    end
    return false
end

function HeroAwakenTrialLevelNode:onTouchMoved(x, y)
    if self.canTouch and isTouchInside(self.ui.m_sprBg1, x, y) then
		local dis = math.abs(self.m_touchPos.x - x)
		if dis > 10 then
    		self.m_isMove = true
    	end
    end
end

function HeroAwakenTrialLevelNode:onTouchEnded(x, y)
    if  self.canTouch 
    and isTouchInside(self.ui.m_sprBg1, x, y) 
    and not self.m_isMove then
        if self.canChoose then
            local str = self.type == 2 and "monster" or "difficulty"
            local dict = CCDictionary:create()
            dict:setObject(CCInteger:create(self.idx+1), "idx")
            dict:setObject(CCString:create(str), "type")
            if self.showBuff then -- buff界面的选择
                CCSafeNotificationCenter:postNotification("MsgHeroAwakenTrialBuffSelected", dict)
            else
                CCSafeNotificationCenter:postNotification("MsgHeroAwakenTrialViewSelected", dict)
            end
        else
            LuaController:flyHint("","",getLang("683580"))
        end
    end
end

return HeroAwakenTrialLevelNode