-- 附属国列表
local FactionCtrIns = require("game.NewWorld.FactionController").getInstance()
local FactionKingdomBelongView = class("FactionKingdomBelongView",
    function()
        return PopupBaseView:create()
    end
)
FactionKingdomBelongView.__index = FactionKingdomBelongView

function FactionKingdomBelongView:create(param)
    local view = FactionKingdomBelongView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"FactionKingdomBelongView.ccbi", 0, nil,true,
    { "onClickCloseBtn", "onClickConfirm" })
    if view:initView(param) then
        return view
    end
end

function FactionKingdomBelongView:initTableViewByOwner()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    TableViewSmoker:createView(self.ui, "m_infoList", 
    "game.NewWorld.kingdomInfo.FactionKingdomBelongCell", 
    1, 5, "FactionKingdomDeclareSelectCell")
end

function FactionKingdomBelongView:initView(param)
    registerTouchHandler(self)
    self:initTableViewByOwner()
    -- 52248083=王国ID
    -- 52248084=王国势力值
    self.ui.m_kingdomLbl:setString(getLang("52248083"))
    self.ui.m_signLbl:setString(getLang("52248028"))
    self.ui.m_scoreLbl:setString(getLang("52248084"))

    local infoData = param
    local leaderKingdom = infoData.kingdomInfo.leaderKingdom
    local serverId = string.isNilOrEmpty(leaderKingdom) and PlayerInfoController:getSelfServerId() or leaderKingdom
    self.ui.m_titleName:setString(getLang("52248030", serverId))
    self:refreshView(infoData)
    return true
end

function FactionKingdomBelongView:onEnter()
end

function FactionKingdomBelongView:onExit()
end

function FactionKingdomBelongView:onCleanup()
end

function FactionKingdomBelongView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_bgNode, x, y) then
        self.touchType = 1
    end
    return true
end

function FactionKingdomBelongView:onTouchMoved(x, y)

end

function FactionKingdomBelongView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_bgNode, x, y)==false then
        PopupViewController:call("removeLastPopupView")
    end
end

function FactionKingdomBelongView:onClickCloseBtn()
    PopupViewController:call("removeLastPopupView")
end

function FactionKingdomBelongView:refreshView(data)
    self.ui:setTableViewDataSource("m_infoList", data.kingdomInfo.belongKingdom)
end

return FactionKingdomBelongView