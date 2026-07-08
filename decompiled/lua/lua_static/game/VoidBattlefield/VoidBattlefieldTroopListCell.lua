local VoidBattlefieldTroopListCell = class("VoidBattlefieldTroopListCell", function()
    return cc.Layer:create()
end)

VoidBattlefieldTroopListCell.__index = VoidBattlefieldTroopListCell
function VoidBattlefieldTroopListCell:create(idx)
    local ret = VoidBattlefieldTroopListCell.new()
    require("game.VoidBattlefield.VoidBattlefieldTroopListCell_ui"):create(ret)
    return ret
end

function VoidBattlefieldTroopListCell:refreshCell(info , idx)
    self.m_info = info
    self.serverId = info.serverId
    self.m_kingdomId = info.kingdomId
    self.attactId = info.attactId
    self.m_uuid = info.uuid
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTroopDetail, getLang("4514023"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTroopCallBack, getLang("4514122"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTroopAttack, getLang("4514124"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTroopAggregation, getLang("115154"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTroopAttack2, getLang("4514022"))
    local status = ""
    if getTimeStamp() < tonumber(info.arriveTime)/1000 then
        status = "/" .. getLang("4514032")
        self.ui.m_btnTroopCallBack:setEnabled(false)
        self.ui.m_btnTroopAttack:setEnabled(false)
    else
        self.ui.m_btnTroopCallBack:setEnabled(true)
        self.ui.m_btnTroopAttack:setEnabled(true)
    end
    self.ui.m_lblTips1:setString(getLang("4514082") .. ":" .. info.kingdomName .. status)
    self.ui.m_lblTips2:setString(getLang("4514019") .. ":" .. info.armyNum)
    self.ui.m_lblTips3:setString(getLang("4514033") .. ":" .. info.score)
    local head = CCCommonUtilsForLua:call("makeUserHeadIcon",info.ownerUid, "g044", "", 0, 55)
    self.ui.m_iconNode1:addChild(head)

    if info.viewType == VoidBattlefieldTroopListType.inOwnerCountry then 
        self.ui.m_btnTroopCallBack:setVisible(true)
        self.ui.m_btnTroopAttack:setVisible(false)
    elseif info.viewType == VoidBattlefieldTroopListType.inOtherCountryAtt then
        self.ui.m_btnTroopCallBack:setVisible(false)
        self.ui.m_btnTroopAttack:setVisible(true)
    else 
        self.ui.m_btnTroopCallBack:setVisible(true)
        self.ui.m_btnTroopAttack:setVisible(false)
    end

end

function VoidBattlefieldTroopListCell:onEnterFrame()

end

function VoidBattlefieldTroopListCell:onEnter()
    
end

function VoidBattlefieldTroopListCell:onExit()
    
end

function VoidBattlefieldTroopListCell:onClickTroopDetail()
	local view = Drequire("game.VoidBattlefield.VoidBattlefieldTroopArmyView"):create(self.m_info)
    PopupViewController:call("addPopupView", view)
end

function VoidBattlefieldTroopListCell:onClickTroopCallBack()
	local VoidBattlefieldArmyBackCmd = Drequire("game.command.VoidBattlefieldArmyBackCmd")
	local cmd = VoidBattlefieldArmyBackCmd.create(self.m_kingdomId, self.m_uuid)
    cmd:send()
end

function VoidBattlefieldTroopListCell:onClickTroopAttack()
    local VoidBattlefieldWarAttackCmd = Drequire("game.command.VoidBattlefieldWarAttackCmd")
	local cmd = VoidBattlefieldWarAttackCmd.create(self.serverId,tonumber(self.attactId),self.m_uuid)
    cmd:send()
    
    PopupViewController:call("removeAllPopupView")
end

function VoidBattlefieldTroopListCell:onClickTroopAggregation()
	--功能尚未开放
    LuaController:flyHint("", "", getLang("114078")) 
end

function VoidBattlefieldTroopListCell:onClickTroopAttack2()
	--功能尚未开放
    LuaController:flyHint("", "", getLang("114078")) 
end

return VoidBattlefieldTroopListCell