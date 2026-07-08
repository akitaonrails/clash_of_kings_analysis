-- @Author: yanwei
-- @Date: 2021-06-01 16:30:32
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-06-01 16:30:32
-- 确认弹框
local NCTradeDialog = class('NCTradeDialog', PopupBaseView)

function NCTradeDialog:create(params)
    local view = NCTradeDialog.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NCTradeDialog.ccbi",1,nil,true,
        {'onClickOK', 'onClickCancel', 'onClickClose'})
    if view:initView(params) then
        return view
    end
end

function NCTradeDialog:initView(params)
    self:registerTouchFuncs()
    self.m_params = params
    self.m_okcallback = nil
    self.m_cancelcallback = nil
    local title = params.title or getLang('52226956')--52226956=提示
    self.ui.m_lblTitle:setString(title)
    local content = params.content or ''
    self.ui.m_lblContent:setString(content)
    local btns = params.btns or {}
    local btnsUI = {self.ui.m_btnOK, self.ui.m_btnCancel}
    local btnsDialog = {getLang('101274'), getLang('108532')}
    if #btns == 1 then
        self.ui.m_btnOK:setPositionX(0)
    end
    for i,v in pairs(btnsUI) do
        local data = btns[i]
        if data then
            v:setVisible(true)
            v.callback = data.callback
            local dialog = v.title or btnsDialog[i]
            CCCommonUtilsForLua:setButtonTitle(v, dialog)
        else
            v:setVisible(false)
        end
    end

    return true
end

function NCTradeDialog:showGoldView()
    -- 展示奖励
    
end

function NCTradeDialog:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_sprBG, x, y) then
        self.touchType = 1
    end
    return true
end

function NCTradeDialog:onTouchMoved(x, y)

end

function NCTradeDialog:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_sprBG, x, y)==false then
        self:onClickClose()
    end
end

function NCTradeDialog:onClickOK()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local callback = self.ui.m_btnOK.callback
    if callback then
        callback()
    end
    self:call('closeSelf')
end

function NCTradeDialog:onClickCancel()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local callback = self.ui.m_btnCancel.callback
    if callback then
        callback()
    end
    self:call('closeSelf')
end

function NCTradeDialog:onClickClose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call('closeSelf')
end

return NCTradeDialog