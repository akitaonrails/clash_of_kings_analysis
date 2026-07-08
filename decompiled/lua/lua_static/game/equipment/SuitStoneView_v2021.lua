--[[
    SuitStoneView_v2021
    黑曜石界面
]]
local SuitStoneView_v2021 = class("SuitStoneView_v2021", PopupBaseView)

function SuitStoneView_v2021:create(itemId)
    local ret = SuitStoneView_v2021.new()
    Drequire("game.equipment.SuitStoneView_v2021_ui"):create(ret, 1)
    if ret:initView(itemId) == false then
        return nil
    end
    return ret
end

function SuitStoneView_v2021:initView(itemId)
    require("game.equipment.SuitStoneView")
    local height = self.ui.node_stone:getContentSize().height
    local view = SuitStoneView.create(height)
    if nil ~= view then
        self.ui.node_stone:addChild(view)
        if itemId then
            view:onGetMsgSuitStoneCellCellTouched(CCInteger:create(itemId))
        end
    end
    self.ui.m_titleLabel:setString(getLang("190217"))
    return true
end

function SuitStoneView_v2021:onEnter()
    UIComponent:call("showPopupView", 1)
end

function SuitStoneView_v2021:onExit()
    self:setTouchEnabled(false)
end

function SuitStoneView_v2021:onHelpBtnClick()
    local faqId = GlobalDataCtr.checkIsGreenServer() and "45341" or "45282"
    LuaController:call("showFAQ",faqId)
end

return SuitStoneView_v2021