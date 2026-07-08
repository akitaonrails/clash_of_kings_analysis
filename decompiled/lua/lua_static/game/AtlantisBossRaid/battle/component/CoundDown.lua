

local CoundDown = class("CoundDown", cc.Node)

function CoundDown:create()
    CCLoadSprite:call("loadDynamicResourceByName", "kongluoboss_face")
	CCLoadSprite:call("loadDynamicResourceByName", "pveboss_common_face")
    local view = CoundDown.new()
    utils.getExtendClass("Template_ui" ):create(view,"PveBossCutDown.ccbi",0,nil,true,nil)
	if view:initNode() then return view end
end 


function CoundDown:initNode()
    
    self.ui.m_pNodeSpine:setVisible(true)
    self.ui.m_pLabelBegin:setString(getLang("682065"))
  
    return true 
end 
function CoundDown:play(callback)
    -- 3200003=战斗准备
-- 682065=战斗开始

    
    self.callback = callback
    self.curNum = 5
   
    -- t_name = cc.LabelTTF:create()
    -- t_name:setColor(fc)
    -- t_name:setFontSize(fs)
    -- t_name:setPosition(cc.p(-5 + iconSize.width/2,-iconSize.height/2 + 5))
    -- t_name:setAnchorPoint(cc.p(1,0))

    self.numSpr = cc.LabelTTF:create("", "Helvetica", 36)
    self.numSpr:setColor(ccc3(254,210,108))
    self.numSpr:setString(self.curNum)
    self.ui.m_pNodeSpine:addChild(self.numSpr)
    self.numSpr:setVisible(false)
    self:runAction(utils.getDelayAction(0.5, function ()
        self:playAnim(self.numSpr, self.animComplete)
    end))

end

function CoundDown:playLastText()
    
    self.ui.m_pLabelBegin:setScale(2)
    self.ui.m_pLabelBegin:setVisible(true)
    local cfc = cc.CallFunc:create(function()
        self.ui.m_pLabelBegin:setVisible(false)
        if self.callback then self.callback() end 
        self:removeFromParent()
    end)
    local scale1 = cc.ScaleTo:create(0.4,1)
    local delay = cc.DelayTime:create(0.4)
    local fade_out = cc.FadeOut:create(0.2)
    local sequence = cc.Sequence:create( scale1, delay, fade_out, cfc)
    self.ui.m_pLabelBegin:runAction( sequence )
end

function CoundDown:animComplete()
    self.curNum = self.curNum - 1 
    if self.curNum <= 0 then 
        self.numSpr:removeFromParent()
        --显示开始战斗文本
        self:playLastText()
    else
        self.numSpr:removeFromParent()

        self.numSpr = cc.LabelTTF:create("", "Helvetica", 36)
        self.numSpr:setColor(ccc3(254,210,108))
        self.numSpr:setString(self.curNum)
        self.ui.m_pNodeSpine:addChild(self.numSpr)
        --self.numSpr:setPosition(0,20)
        self:playAnim(self.numSpr, self.animComplete)
    end
end

function CoundDown:playAnim(numSpr, callfunc)
    self.numSpr:setScale(2)
    self.numSpr:setVisible(true)
    local move_to = cc.ScaleTo:create( 0.5,1)
    local delay = cc.DelayTime:create(0.3)
    local fade_out = cc.FadeOut:create(0.2)
    local cb = cc.CallFunc:create(function()
        self:animComplete()
    end)
    local sequence = cc.Sequence:create( move_to, delay, fade_out, cb)
    self.numSpr:stopAllActions()
    self.numSpr:runAction( sequence )
end

function CoundDown:createText()
    local txtLabel = cc.Label:createWithSystemFont(getLang("682065"), "Helvetica", 60, cc.size(0.0,0))
    txtLabel:setColor(cc.c3b(255, 0, 0))
    txtLabel:setPosition(0,0)
    txtLabel:setAnchorPoint(0.5, 0.5)
    txtLabel:setCascadeOpacityEnabled(true)
    self:addChild(txtLabel)
    return txtLabel
end

return CoundDown