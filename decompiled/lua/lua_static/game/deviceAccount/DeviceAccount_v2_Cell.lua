-------------------------------------------- DeviceAccount_v2_Cell Start --------------------------------------------
local DeviceAccount_v2_Cell = class("DeviceAccount_v2_Cell", function()
    return cc.Layer:create()
end)
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

function DeviceAccount_v2_Cell:create(idx)
    local ret = DeviceAccount_v2_Cell.new()
    Drequire("game.deviceAccount.DeviceAccount_v2_Cell_ui"):create(ret)

    -- ret.ui.m_nameTag:setString(getLang("105297"))
    ret.ui.m_levelTag:setString(getLang("108634")..":")
    ret.ui.m_serverTag:setString(getLang("105300")..":")
    CCCommonUtilsForLua:setButtonTitle(ret.ui.m_changeBtn, getLang("105282"))
    return ret
end

function DeviceAccount_v2_Cell:refreshCell(info , idx)
	-- dump(info, "DeviceAccount_v2_Cell refreshCell ")
    self.m_info = info
    local id = resetGreenServerId(info.id,isGreen)    
    self.ui.m_nameTxt:setString(info.gameUserName)
    self.ui.m_levelTxt:setString(info.gameUserLevel)
    self.ui.m_serverTxt:setString(id)

    local uuid = GlobalDataCtr.getUuid()
    if info.gameUid == uuid then
        self.ui.m_changeBtn:setEnabled(false)
    else
        self.ui.m_changeBtn:setEnabled(true)
    end
end

function DeviceAccount_v2_Cell:onEnter()
end

function DeviceAccount_v2_Cell:onExit()
end

function DeviceAccount_v2_Cell:onChangeBtnClick()
    self.ui.m_changeBtn:setEnabled(false)
    local data = luaToDict(self.m_info)
    CCCommonUtilsForLua:call("changeDeviceUser", data)
end
-------------------------------------------- DeviceAccount_v2_Cell End --------------------------------------------

return DeviceAccount_v2_Cell