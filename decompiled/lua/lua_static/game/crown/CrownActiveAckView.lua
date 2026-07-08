
local CrownActiveAckView = class("CrownActiveAckView",
    function()
        return PopupBaseView:create()
    end
)
CrownActiveAckView.__index = CrownActiveAckView

function CrownActiveAckView:create(params)
    local view = CrownActiveAckView.new()
    Drequire("game.crown.CrownActiveAckView_ui"):create(view)
    if view:initView(params) then
        return view
    end
    return ret
end

function CrownActiveAckView:initView(params)
    self.params = params
    self.crownManager = require("game.crown.CrownManager")
    local contentTip,list = self.crownManager.getActiveCrownTipInfo(params.crownId, params.dominionIndex)  
    self.ui.m_labelTip:setString(contentTip) 
    self.ui:setTableViewDataSource("m_listTableView", list)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    return true
end

function CrownActiveAckView:onClickOK()
    self.crownManager.tblUpNodes = nil
    self.crownManager.equipCrown(tonumber(self.params.crownId))
    self:onCloseButtonClick()
    LuaController:flyHint("", "", getLang("5600266")) 
end

function CrownActiveAckView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

function CrownActiveAckView:onEnter()
    
end

function CrownActiveAckView:onExit()
   
end

function CrownActiveAckView:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function CrownActiveAckView:onTouchMoved(x, y)
    self.touchedInView = false
end

function CrownActiveAckView:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_touchNode, x, y) then 
        self:onCloseButtonClick()
    end
end

return CrownActiveAckView
