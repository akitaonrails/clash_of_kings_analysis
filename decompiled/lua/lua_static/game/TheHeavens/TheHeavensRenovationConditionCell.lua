local TheHeavensRenovationConditionCell = class("TheHeavensRenovationConditionCell",
    function()
        return cc.Layer:create()
    end
)

TheHeavensRenovationConditionCell.__index = TheHeavensRenovationConditionCell

function TheHeavensRenovationConditionCell:create()
    local view = TheHeavensRenovationConditionCell.new()
	utils.getExtendClass( "Template_ui" ):create(view,"TheHeavensRenovationConditionCell.ccbi",0,nil,true, {"onClickJump"})
	if view:initView(params) then
		return view
	end
    return nil
end

function TheHeavensRenovationConditionCell:initView()
    self.thCtrl = require("game.TheHeavens.TheHeavensController").getInstance()
    return true
end

function TheHeavensRenovationConditionCell:refreshCell(data, idx)
    self.data = data
    local str = ""
    if data.deviceId then
        local deviceBase = self.thCtrl:getSkyDeviceCfgById(data.deviceId)
        local sf = CCLoadSprite:call("getSF", deviceBase.icon..".png")
        if sf then
            self.ui.m_icon:setSpriteFrame(sf)
        end
        self.ui.m_icon:setVisible(self.data.fromViewType ~= 2) 
        str = string.format("%sLv.%d",getLang(deviceBase.name), data.level) 
    elseif data.conditionStr then -- 探索等级
        str = string.format("%sLv.%d",getLang('52645213'), data.level) 
    end
    self.ui.m_lbDesc:setString(str)
    if self.data.fromViewType == 2 then
        self.ui.m_lbDesc:setPositionX(5)
    end
    local color = data.okState and cc.c3b(246,232,154) or cc.c3b(137,137,137)
    self.ui.m_lbDesc:setColor(color)
    self.ui.m_yesnoSpr1:setVisible(data.okState)
    self.ui.m_yesnoSpr0:setVisible(not data.okState)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_jumpBtn, getLang("103658")) 
    self.ui.m_jumpBtn:setVisible(not data.okState)
end

function TheHeavensRenovationConditionCell:onClickJump()
    if not self.data then return end
    if self.data.jump and self.data.jump  == "levelup" then
        CCSafeNotificationCenter:postNotification("MsgTheHeavensChooseGoLevelUp")
        return
    end
    if self.data.fromViewType == 2 then
        local deviceBase = self.thCtrl:getSkyDeviceCfgById(self.data.deviceId)
        local view = Drequire("game.TheHeavens.TheHeavensRenovationDetailView"):create(deviceBase)
        PopupViewController:addPopupView(view)
        return
    end
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(self.data.deviceId),"deviceId")
    CCSafeNotificationCenter:postNotification("TheHeavensRenovationDetail_refresh", dict)
end

return TheHeavensRenovationConditionCell
