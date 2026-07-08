local Glory6SkillTransferSuccessView = class("Glory6SkillTransferSuccessView",
    function ()
        return PopupBaseView:create()
    end
    )
Glory6SkillTransferSuccessView.__index = Glory6SkillTransferSuccessView

function Glory6SkillTransferSuccessView:create(param)
     local view = Glory6SkillTransferSuccessView.new()
     Drequire("game.Glory6.Glory6SkillTransferSuccessView_ui"):create(view)
     if view:initView(param) then
        return view
     end
end

function Glory6SkillTransferSuccessView:initView(param)
    self.ui.m_nameLabel:setString(getLang("5600175"))
    self.ui.m_labelInfo1:setString(param.txt1)
    self.ui.m_labelInfo2:setString(getLang("101740"))
    self.ui.m_labelInfo3:setString(param.txt2)
    self.ui.m_labelBtn:setString(getLang("confirm"))


 -- 设置特效
    local particle1 = callItSelfCallFunc(LuaController, "createParticleForLua", 'particle/choukalizi3')
    if particle1 then
        self.ui.m_nodeParticle1:removeAllChildren()
        self.ui.m_nodeParticle1:addChild(particle1)
    end
    local particle2 = callItSelfCallFunc(LuaController, "createParticleForLua", 'particle/choukaxingxing1')
    if particle2 then
        self.ui.m_nodeParticle2:removeAllChildren()
        self.ui.m_nodeParticle2:addChild(particle2)
    end
    local particle3 = callItSelfCallFunc(LuaController, "createParticleForLua", 'particle/choukalizi2')
    if particle3 then
        self.ui.m_nodeParticle3:removeAllChildren()
        self.ui.m_nodeParticle3:addChild(particle3)
    end    
    local particle4 = callItSelfCallFunc(LuaController, "createParticleForLua", 'particle/choukalizi1')
    if particle4 then
        self.ui.m_nodeParticle4:removeAllChildren()
        self.ui.m_nodeParticle4:addChild(particle4)
    end
    local particle5 = callItSelfCallFunc(LuaController, "createParticleForLua", 'particle/choukayanwu2')
    if particle5 then
        self.ui.m_nodeParticle5:removeAllChildren()
        self.ui.m_nodeParticle5:addChild(particle5)
    end
    local particle6 = callItSelfCallFunc(LuaController, "createParticleForLua", 'particle/choukayanwu1')
    if particle6 then
        self.ui.m_nodeParticle6:removeAllChildren()
        self.ui.m_nodeParticle6:addChild(particle6)
    end
  
    return true
end

function Glory6SkillTransferSuccessView:refreshData()

end

function Glory6SkillTransferSuccessView:onClickSure()
    self:onClickClose()
    CCSafeNotificationCenter:postNotification("Glory6_transferView_close")
    CCSafeNotificationCenter:postNotification("Glory6_transfer_close")
end

function Glory6SkillTransferSuccessView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchLayer, x, y) then
        self:onClickSure()
    end
end

function Glory6SkillTransferSuccessView:onTouchEnded(x, y)
    
end

function Glory6SkillTransferSuccessView:onEnter()
    
end

function Glory6SkillTransferSuccessView:onExit()
    
end


function Glory6SkillTransferSuccessView:onClickClose()
    tolua.cast(self, "PopupBaseView")
    self:call("closeSelf")
end

return Glory6SkillTransferSuccessView