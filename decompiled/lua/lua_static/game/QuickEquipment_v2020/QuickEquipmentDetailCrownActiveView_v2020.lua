--[[
    QuickEquipmentDetailCrownActiveView_v2020
    一键换装 - 神器激活
]]

local QuickEquipmentController_v2020 = require("game.QuickEquipment_v2020.QuickEquipmentController_v2020")

local QuickEquipmentDetailCrownActiveView_v2020 = class("QuickEquipmentDetailCrownActiveView_v2020", PopupBaseView)

function QuickEquipmentDetailCrownActiveView_v2020:create(params)
    local view = QuickEquipmentDetailCrownActiveView_v2020.new()
    Drequire("game.crown.CrownActiveAckView_ui"):create(view)
    if view:initView(params) then
        return view
    end
    return nil
end

function QuickEquipmentDetailCrownActiveView_v2020:initView(params)
    self.params = params
    self.crownManager = require("game.crown.CrownManager")
    local settingCrown = QuickEquipmentController_v2020.getInstance():getSettingCrownId()
    local contentTip,list = self.crownManager.getActiveCrownTipInfoV2020(params.crownId, settingCrown, params.dominionIndex)  
    self.ui.m_labelTip:setString(contentTip) 
    self.ui:setTableViewDataSource("m_listTableView", list)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    return true
end

function QuickEquipmentDetailCrownActiveView_v2020:onClickOK()
    self.crownManager.tblUpNodes = nil
    self.params.callback(self.params.crownId)
    self:onCloseButtonClick()
    LuaController:flyHint("", "", getLang("5600266")) 
end

function QuickEquipmentDetailCrownActiveView_v2020:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

function QuickEquipmentDetailCrownActiveView_v2020:onEnter()
    
end

function QuickEquipmentDetailCrownActiveView_v2020:onExit()
   
end

function QuickEquipmentDetailCrownActiveView_v2020:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function QuickEquipmentDetailCrownActiveView_v2020:onTouchMoved(x, y)
    self.touchedInView = false
end

function QuickEquipmentDetailCrownActiveView_v2020:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_touchNode, x, y) then 
        self:onCloseButtonClick()
    end
end

return QuickEquipmentDetailCrownActiveView_v2020
