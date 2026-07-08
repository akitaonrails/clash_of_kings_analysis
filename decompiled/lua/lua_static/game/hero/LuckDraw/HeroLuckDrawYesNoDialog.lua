local HeroLuckDrawYesNoDialog = class("HeroLuckDrawYesNoDialog", function()
    return cc.Layer:create()
end
)
HeroLuckDrawYesNoDialog.__index = HeroLuckDrawYesNoDialog

------------------------------------------ HeroLuckDrawYesNoDialog Start --------------------------------------------
function HeroLuckDrawYesNoDialog:create(callback)
    dump("HeroLuckDrawYesNoDialog:create")
    local view = HeroLuckDrawYesNoDialog.new()
    Drequire("game.hero.LuckDraw.HeroLuckDrawYesNoDialog_ui"):create(view, 0)
    if view:initView() == false then
		return nil
    end
    self.callback = callback
    return view
end

function HeroLuckDrawYesNoDialog:initView()
    registerTouchHandler(self)
    self:setTouchEnabled(true)

    self.ui.txt_content:setString(getLang("52052105"))--当前为招募之神结算期，使用招募卡不会获得招募之神积分！是否确认继续使用招募卡？
    -- self.ui.txt_content:setString("当前为招募之神结算期，使用招募卡不会获得招募之神积分！是否确认继续使用招募卡？")--当前为招募之神结算期，使用招募卡不会获得招募之神积分！是否确认继续使用招募卡？

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOk, getLang("152168")) -- 确认
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnNo, getLang("168035")) -- 取消

    local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE_FOREVIEW)
    layer:addChild(self)
    setLowViewScale(self)
    
    return true
end

function HeroLuckDrawYesNoDialog:onEnter()
    dump("HeroLuckDrawYesNoDialog:onEnter")
end

function HeroLuckDrawYesNoDialog:onExit()
    dump("HeroLuckDrawYesNoDialog:onExit")
end

function HeroLuckDrawYesNoDialog:onTouchBegan(x, y)
    if not touchInside(self.ui.m_sprBG, x, y) then
        self:keyPressedBtnNo()
    end
    return true
end

function HeroLuckDrawYesNoDialog:onTouchMoved(x, y)
end

function HeroLuckDrawYesNoDialog:onTouchEnded(x, y)
end

function HeroLuckDrawYesNoDialog:keyPressedBtnOk()
    self:removeFromParent()
    self.callback()
end


function HeroLuckDrawYesNoDialog:keyPressedBtnNo()
    self:removeFromParent()
end

return HeroLuckDrawYesNoDialog