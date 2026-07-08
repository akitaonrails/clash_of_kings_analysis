local KillBoxPolishCell = class("KillBoxPolishCell",
    function()
        return cc.Layer:create()
    end
)
KillBoxPolishCell.__index = KillBoxPolishCell

function KillBoxPolishCell:create()
    local ret = KillBoxPolishCell.new()
    Drequire("game.WelfareIntegrate.KillBox.KillBoxPolishCell_ui"):create(ret)
    return ret
end

function KillBoxPolishCell:refreshCell(view, index, isCurrent, isOpen, isAdd, isGet)
    self.m_view = view
    self.m_index = index
    self.ui.m_sp:setScale(0.5)
    self.ui.m_btnClick:setScale(0.5)
    -- self.ui.m_btnClick:setVisible(false)
    if isAdd then
        self.ui.m_sp:setSpriteFrame(CCLoadSprite:call("loadResource", "KillBox_zhounianshadibaoxiang07.png"))
        if not isGet then
            self.m_isNotGet = true
            self.ui.m_sp:setSpriteFrame(CCLoadSprite:call("loadResource", "KillBox_zhounianshadibaoxiang06.png"))
        else
            self.m_isNotGet = false
        end
    else
        self.ui.m_sp:setSpriteFrame(CCLoadSprite:call("loadResource", "KillBox_zhounianshadibaoxiang05.png"))
    end
    if isOpen then
        self.ui.m_sp:setSpriteFrame(CCLoadSprite:call("loadResource", "KillBox_zhounianshadibaoxiang06.png"))
    end
    if isCurrent and not self.m_isNotGet then
        self.m_isCurrent = true
        self.ui.m_sp:setSpriteFrame(CCLoadSprite:call("loadResource", "KillBox_zhounianshadibaoxiang04.png"))
        self.ui.m_sp:setScale(0.7)
        self.ui.m_btnClick:setScale(0.7)
        -- self.ui.m_btnClick:setVisible(true)
    end
end

function KillBoxPolishCell:setOpen()
    if self.m_ani then
        if self.m_callback then
            self.m_callback()
        end
        self.m_ani:removeFromParent()
        self.m_ani = nil
    end
    function func()
        self.ui.m_sp:setSpriteFrame(CCLoadSprite:call("loadResource", "KillBox_zhounianshadibaoxiang06.png"))
        self.ui.m_sp:setScale(0.5)
        self.ui.m_btnClick:setScale(0.5)
        -- self.ui.m_btnClick:setVisible(false)
    end
    if self.m_isCurrent then
        self.m_isCurrent = false
        local ani = self.m_view:createAnimation("sk_shadibaoxiang_ball.atlas", "shadibaoxiang_ball.json")
        self.ui.m_sp:getParent():addChild(ani)
        local x, y = self.ui.m_sp:getPosition()
        ani:setPosition(cc.p(x, y))
        ani:setAnimation(0, "ani3_disappear", false) 
        self.ui.m_sp:setVisible(false)
        ani:registerSpineEventHandler(
            function(event) 
                self.ui.m_sp:setVisible(true)
                func()
                ani:removeFromParent()
            end, spEventType.SP_ANIMATION_COMPLETE) 
        return
    end
    func()
end

function KillBoxPolishCell:setCurrent()
    if self.m_isNotGet then
        return
    end
    self.m_isCurrent = true
    -- self.ui.m_sp:setSpriteFrame(CCLoadSprite:call("loadResource", "KillBox_zhounianshadibaoxiang04.png"))
    local ani = self.m_view:createAnimation("sk_shadibaoxiang_ball.atlas", "shadibaoxiang_ball.json")
    self.ui.m_sp:getParent():addChild(ani)
    local x, y = self.ui.m_sp:getPosition()
    ani:setPosition(cc.p(x, y))
    ani:setAnimation(0, "ani2_appear", false) 
    self.m_ani = ani
    self.m_callback = function ()
        self.ui.m_sp:setSpriteFrame(CCLoadSprite:call("loadResource", "KillBox_zhounianshadibaoxiang04.png"))
        self.ui.m_sp:setScale(0.7)
        self.ui.m_btnClick:setScale(0.7)
        -- self.ui.m_btnClick:setVisible(true)
    end
    ani:registerSpineEventHandler(
        function(event) 
            self.m_callback()
            self.m_callback = nil
            self.m_ani = nil
            ani:removeFromParent()
        end, spEventType.SP_ANIMATION_COMPLETE) 
end

function KillBoxPolishCell:onBtnClick()
    self.m_view:onBtnClick(self.m_index, self.m_isNotGet) 
end

function KillBoxPolishCell:removeAni()
    if self.m_ani then
        self.m_ani:removeFromParent()
        self.m_ani = nil
        self.m_callback = nil
    end
end

return KillBoxPolishCell