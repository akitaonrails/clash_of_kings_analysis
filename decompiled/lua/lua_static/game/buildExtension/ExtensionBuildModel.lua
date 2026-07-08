local ExtensionBuildModel = class("ExtensionBuildModel",cc.Node)
ExtensionBuildModelCCB = ExtensionBuildModelCCB or {}
ccb["ExtensionBuildModelCCB"] = ExtensionBuildModelCCB

function ExtensionBuildModel:create(info,parent)
    local node = ExtensionBuildModel.new()
    Drequire("game.buildExtension.ExtensionBuildModel_ui"):create(node)
    if node:initModel(info,parent) then
        return node
    end
end

function ExtensionBuildModel:initModel(_info,parent)
    if not _info then
        return false
    end
    dump(_info,"hxq _info is ")
    self.buildKey = _info.buildKey
    self.parent = parent
    local function TouchEvent(eventType,x,y)
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(TouchEvent)
    self.ui.m_touchLayer:setSwallowsTouches(true)
    self.m_info = _info
    self.type = tonumber(_info.type)
    local descTipNode = CommonItemDescNode:call("create", "", "", false)
    self.ui.m_propTipsNode:addChild(descTipNode)
    self.descTipNode = descTipNode
    self:setModelInfo()
    return true
end

function ExtensionBuildModel:setModelInfo()    
    for i=1,3 do
        if i ~= self.type then
            self.ui["m_model"..i]:setVisible(false)
        end
    end
    self.animationManager = ccb["ExtensionBuildModelCCB"]["mAnimationManager"]
    local position = self.m_info:getProperty("position")
    if position then
        local posTbl = string.split(position,",")
        self.ui["m_model"..self.type]:setPosition(ccp(posTbl[1],posTbl[2]))
    end
    local icon = self.m_info:getProperty("icon")..".png"
    if self.m_info:isRenovationState() then
        icon = self.m_info:getRenovationProp("icon")..".png"
    end
    local sf = CCLoadSprite:call("getSF",icon)
    if sf == nil then
        icon = "hammer1.png"
    end
    local sprIcon = CCLoadSprite:createSprite(icon)
    CCCommonUtilsForLua:setSpriteMaxSize(sprIcon, 90, true)
    self.ui["m_iconNode"..self.type]:removeAllChildren()
    self.ui["m_iconNode"..self.type]:addChild(sprIcon)  
    self.ui.m_propTipsNode:setVisible(false)
    local name = self.m_info:getProperty("name")
    --扩建
    local dialog = self.m_info:getProperty("Dialog")
    local value = self.m_info:getProperty("values")
    local level = self.m_info:getProperty("level")
    if level == "0" then
        value = "0"
    end
    if self.m_info:getProperty("values_type") == "1" then
        value = string.format( "%.2f%%",value)
    else
        value = string.format( "%d",value)
    end
    local txt1 = getLang("194000").."\t"..getLang(dialog).." +"..value
    self.descTipNode:call("setItemNameAndContent", getLang(name), txt1)
    --改造
    if self.m_info:isRenovationState() then
        dialog = self.m_info:getRenovationProp("Dialog")
        local eff = self.m_info:getRenovationProp("effect")               
        for _,num in pairs(eff or {}) do
            value = num
            break
        end
        if self.m_info:getRenovationProp("values_type") == "1" then
            value = string.format( "%.2f%%",value)
        else
            value = string.format( "%d",value)
        end
        local stage = tonumber(self.m_info:getRenovationProp("stage"))
        local txt2 = getLang("194001").."\t"..getLang(dialog).." +"..value
        local color = getRGBByQuality(math.min(stage,6))
        self.descTipNode:call('setExtraText', txt2)
        self.descTipNode:call('setExtraColor', color)
    else
        local txt2 = getLang("194001").."\t"..getLang("165135")
        self.descTipNode:call('setExtraText',txt2)
        self.descTipNode:call('setExtraColor', cc.c3b(222,20,20))
    end
    local pos_x = self.ui["m_model"..self.type]:getPositionX()
    local pos_y = self.ui["m_model"..self.type]:getPositionY()
    if self.type == 1 then
        self.ui.m_propTipsNode:setPosition(ccp(pos_x + 140,pos_y - 250))
    elseif self.type == 2 then
        self.ui.m_propTipsNode:setPosition(ccp(pos_x - 70,pos_y - 40))
    else
        self.ui.m_propTipsNode:setPosition(ccp(pos_x - 70,pos_y - 110))
    end
end

function ExtensionBuildModel:onEnter()
    if not self.stopAni then
        local aniName = "Ani_"
        self.animationManager:runAnimationsForSequenceNamed(aniName..self.type)
        self.stopAni = true
    end    
    registerScriptObserver(self,self.refreshPropInfo,"msg.ExtensionMainView.refreshView")    
    registerScriptObserver(self,self.setParticle,"msg.ExtensionPartNode.resetSelectState")
end

function ExtensionBuildModel:onExit()
    unregisterScriptObserver(self,"msg.ExtensionMainView.refreshView")
    unregisterScriptObserver(self,"msg.ExtensionPartNode.resetSelectState")
end

function ExtensionBuildModel:refreshPropInfo()
    local info = DataController.ExtensionDataController:getExtensionInfoByIdType(self.buildKey,tostring(self.type))
    self.m_info = info
    self:setModelInfo()
end

function ExtensionBuildModel:onTouchBegan(x,y)    
    if isTouchInside(self.ui["m_modelNode"..self.type],x,y) then
        self.parent:adjustModelOrder(self.type)
        self.ui.m_propTipsNode:setVisible(true)        
        return true
    end    
end

function ExtensionBuildModel:onTouchMoved(x,y)
end

function ExtensionBuildModel:onTouchEnded(x,y)
    self.ui.m_propTipsNode:setVisible(false)
end

function ExtensionBuildModel:setParticle(ref)
    if nil == ref then
        return
    end
    local type = tonumber(ref:getCString())
    self.ui["m_modelNode"..self.type]:removeAllChildren()
    if type == self.type then           
        local node = cc.Node:create()
        for i = 0, 2 do
            local particle = ParticleController:call("createParticle", "England_"..i)
            if particle then
                node:addChild(particle)
            end
        end    
        node:setPosition(ccp(50,50))
        node:setScale(1.3)
        self.ui["m_modelNode"..self.type]:addChild(node)
    end
end

return ExtensionBuildModel