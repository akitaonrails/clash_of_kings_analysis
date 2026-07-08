local ExtensionPartNode = class("ExtensionPartNode",cc.Layer)

local quality2Dialog = {
    "194005",--残破
    "194006",--简陋
    "194007",--普通
    "194008",--高级
    "194009",--精良
    "194010"--完美
}

function ExtensionPartNode:create(params)
    local node = ExtensionPartNode.new()
    Drequire("game.buildExtension.ExtensionPartNode_ui"):create(node)
    if node:initNode(params) then
        return node
    end
end

function ExtensionPartNode:initNode(params)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x,y)
        else
            self:onTouchEnded(x,y)
        end
    end
    self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:setSwallowsTouches(true)
    self.info = params

    local buildId = params.buildId
    self.type = params.type    
    self:updateInfo()    
    self.onSelect = false
    return true
end

function ExtensionPartNode:updateInfo()
    local isRenovation = self.info:isRenovationState()
    local stage = 1
    local name = getLang(self.info:getProperty("name"))
    local level = self.info:getProperty("level")
    local iconName = self.info:getProperty("icon")
    if isRenovation then
        stage = tonumber(self.info:getRenovationProp("stage"))
        name = getLang(self.info:getRenovationProp("name"))
        name = getLang(quality2Dialog[math.min( stage,6 )])..name        
        -- level = self.info:getRenovationProp("stage")
        iconName = self.info:getRenovationProp("icon")
    end
    local color = getRGBByQuality(math.min(stage,6))
    self.ui.m_name:setColor(color)
    self.ui.m_level:setColor(color)

    self.ui.m_name:setString(name)
    if not self.info:isMaxLevel() then
        level = tonumber(level) + 1
    end
    self.ui.m_level:setString(getLang("155052",level))
    local icon = iconName..".png"
    local sf = CCLoadSprite:call("getSF",icon)
    if sf == nil then
        icon = "hammer1.png"
    end
    local pic = CCLoadSprite:createSprite(icon)
    CCCommonUtilsForLua:setSpriteMaxSize(pic, 80, true)
    self.ui.m_iconNode:addChild(pic)
end

function ExtensionPartNode:onTouchBegan(x,y)
    self.touch = false    
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        self.touch = true
        return true
    end    
end

function ExtensionPartNode:onTouchMoved(x,y)
end

function ExtensionPartNode:onTouchEnded(x,y)
    if self.touch and isTouchInside(self.ui.m_touchLayer,x,y) and not self.onSelect then        
        CCSafeNotificationCenter:postNotification("msg.ExtensionMainView.refreshTypeInfo",CCString:create(self.type))        
    end
end

function ExtensionPartNode:onEnter()
    registerScriptObserver(self,self.resetSelectState,"msg.ExtensionPartNode.resetSelectState")
end

function ExtensionPartNode:onExit()
    unregisterScriptObserver(self,"msg.ExtensionPartNode.resetSelectState")
end

function ExtensionPartNode:resetSelectState(ref)
    if not ref then
        return
    end
    local type = ref:getCString()
    if type ~= self.type then
        self.onSelect = false
        self.ui.m_particleNode:removeAllChildren()
    else
        self.onSelect = true
        self.ui.m_particleNode:removeAllChildren()

        for i = 1, 4, 1 do
            local particle = ParticleController:call("createParticle","SkillIconGlowR_" .. i)
            self.ui.m_particleNode:addChild(particle)
        end
    end
end

return ExtensionPartNode