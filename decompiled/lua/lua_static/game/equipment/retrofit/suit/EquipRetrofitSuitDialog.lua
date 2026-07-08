-- 套装改造 二次确认面板

local EquipRetrofitSuitDialog = class("EquipRetrofitSuitDialog", PopupBaseView)

function EquipRetrofitSuitDialog:create(srcInfo, targetInfo, message, callback)
    local view = EquipRetrofitSuitDialog.new()
    Drequire("game.equipment.retrofit.suit.EquipRetrofitSuitDialog_ui"):create(view, 0)
    if view:initView(srcInfo, targetInfo, message, callback) then
        return view
    end
end

function EquipRetrofitSuitDialog:initView(srcInfo, targetInfo, message, callback)
    self.ui.m_title:setString( getLang(52045629) ) --获得套装
    self.ui.m_title2:setString( getLang(52045630) ) --返还部件

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_changeBtn, getLang('105260')) --确定
    self.callback = callback
    
    self.ui.m_msg:setString(message)
    self.ui.m_srcTitle:setString(getLang(srcInfo.suit_name))
    self.ui.m_targetTitle:setString(getLang(targetInfo.suit_name))

    local icon = CCLoadSprite:loadResource(string.format("%s.png", srcInfo.icon))
    self.ui.m_srcSpr:setSpriteFrame(icon)

    local targetIcon = CCLoadSprite:loadResource(string.format("%s.png", targetInfo.icon))
    self.ui.m_targetSpr:setSpriteFrame(targetIcon)

    local function onTouch(eventType, x, y)  
        self:call('closeSelf')
    end
    self.ui.m_touchLayer:registerScriptTouchHandler(onTouch)
    self.ui.m_touchLayer:setTouchEnabled(true)
    return true
end

function EquipRetrofitSuitDialog:onChangeClick()
    if self.callback ~= nil then
        self.callback()
    end
    self:call('closeSelf')
end


return EquipRetrofitSuitDialog