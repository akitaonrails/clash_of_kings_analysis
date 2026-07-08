local SoildersMarchSettingController = class("SoildersMarchSettingController")

----获取设置----
local formationGetDataCmd = class("formationGetDataCmd", LuaCommandBase)
function formationGetDataCmd:reqData()
    local cmd = formationGetDataCmd.new()
    cmd:initWithName("formation.getData")
	cmd:send()
end

function formationGetDataCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    dump(tbl, "formationGetDataCmd handleReceive")
    SoildersMarchSettingController.getInstance():parseData(tbl)
    return true
end 

----保存设置----
local formationSetDataCmd = class("formationSetDataCmd", LuaCommandBase)
function formationSetDataCmd:reqData(data, show_hint)
    local cmd = formationSetDataCmd.new()
    cmd.show_hint = show_hint
    cmd:initWithName("formation.setData")
    cmd:putParam("level", CCInteger:create(atoi(data.level)))
    cmd:putParam("percent", CCInteger:create(atoi(data.percent)))
    cmd:putParam("lvOrder", CCBool:create(data.lvOrder))
    cmd:putParam("typeOrder", CCBool:create(data.typeOrder))
    cmd:putParam("numOrder", CCBool:create(data.numOrder))
    cmd:send()
end

function formationSetDataCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    SoildersMarchSettingController.getInstance():parseData(tbl)
    if self.show_hint then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("115894"))
    end
    return true
end 

local _soildersMarchSettingInstance = nil
function SoildersMarchSettingController.getInstance()
    if not _soildersMarchSettingInstance then
        _soildersMarchSettingInstance = SoildersMarchSettingController.new()
    end

    return _soildersMarchSettingInstance
end

function SoildersMarchSettingController:ctor()
    self.level = 0
    self.percent = 1
    self.lvOrder = false --默认降序
    self.typeOrder = true --默认升序
    self.numOrder = false --默认降序
    registerScriptObserver(self, self.addSetNode, "msg_soilderSet_getData")
    registerScriptObserver(self, self.openSetView, "msg_soilderSet_open")
    registerScriptObserver(self, self.getArmyTypeInfoNode, "msg_armyTypeInfo_getNode")
    registerScriptObserver(self, self.refreshArmyTypeInfoNode, "msg_armyTypeInfo_refreshNode")
end

function SoildersMarchSettingController:reqData()
    formationGetDataCmd:reqData()
end

function SoildersMarchSettingController:save(data, show_hint)
    self:parseData(data)

    local setData = 
    {
        level = self.level,
        percent = self.percent,
        lvOrder = self.lvOrder,
        typeOrder = self.typeOrder,
        numOrder = self.numOrder,
    }
    formationSetDataCmd:reqData(setData, show_hint)
end

function SoildersMarchSettingController:parseData(data)
    if not data then return end

    if data.level ~= nil then
        self.level = atoi(data.level)
    end

    if data.percent ~= nil then
        self.percent = atoi(data.percent)
    end

    if data.lvOrder ~= nil then
        self.lvOrder = (data.lvOrder == "1" or data.lvOrder == true)
    end

    if data.typeOrder ~= nil then
        self.typeOrder = (data.typeOrder == "1" or data.typeOrder == true)
    end

    if data.numOrder ~= nil then
        self.numOrder = (data.numOrder == "1" or data.numOrder == true)
    end

    self:notifyMarchViewUpdate()
end

function SoildersMarchSettingController:addSetNode(receiver)
    if receiver then
        local settingNode = Drequire("game.setting.SoildersMarchSettingNode"):create()
        receiver:setObject(settingNode, "node")
        receiver:setObject(CCInteger:create(self.level), "lvSet")
        receiver:setObject(CCInteger:create(self.percent), "perSet")
        receiver:setObject(CCBool:create(self.lvOrder), "lvOrderSet")
        receiver:setObject(CCBool:create(self.typeOrder), "typeOrderSet")
        receiver:setObject(CCBool:create(self.numOrder), "numOrderSet")
    end
end

function SoildersMarchSettingController:getArmyTypeInfoNode(dict)
    if dict then
        local _node = Drequire("game.CommonPopup.MarchArmyTypeInfo"):create()
        dict:setObject(_node, "node")
    end
end

function SoildersMarchSettingController:refreshArmyTypeInfoNode(dict)
    if dict then
        local _node = dict:objectForKey("node")
        if _node and _node.refresh then
            _node:refresh()
        end
    end
end

function SoildersMarchSettingController:addSetNodeForLua(receiver, doNotScale,pathName,color)
    if receiver then
        local settingNode = Drequire("game.setting.SoildersMarchSettingNode"):create(doNotScale,pathName,color)
        receiver["node"]         = settingNode
        receiver["lvSet"]        = self.level
        receiver["perSet"]       = self.percent
        receiver["lvOrderSet"]   = self.lvOrder
        receiver["typeOrderSet"] = self.typeOrder
        receiver["numOrderSet"]  = self.numOrder
    end
end

function SoildersMarchSettingController:openSetView()
    local view = Drequire("game.setting.SoildersMarchSettingView"):create()
    PopupViewController:addPopupView(view)
end

function SoildersMarchSettingController:notifyMarchViewUpdate()
    local passer = CCDictionary:create()
    passer:setObject(CCInteger:create(self.level), "lvSet")
    passer:setObject(CCInteger:create(self.percent), "perSet")
    CCSafeNotificationCenter:postNotification("msg_soilderSet_update", passer)
    CCSafeNotificationCenter:postNotification("msg_soilderSet_nodeUpdate")
end

function SoildersMarchSettingController:notifyMarchViewUpdateByLv()
    local passer = CCDictionary:create()
    passer:setObject(CCBool:create(self.lvOrder), "lvOrderSet")
    CCSafeNotificationCenter:postNotification("msg_soilderSet_update", passer)
end

function SoildersMarchSettingController:notifyMarchViewUpdateByType()
    local passer = CCDictionary:create()
    passer:setObject(CCBool:create(self.typeOrder), "typeOrderSet")
    CCSafeNotificationCenter:postNotification("msg_soilderSet_update", passer)
end

function SoildersMarchSettingController:notifyMarchViewUpdateByNum()
    local passer = CCDictionary:create()
    passer:setObject(CCBool:create(self.numOrder), "numOrderSet")
    CCSafeNotificationCenter:postNotification("msg_soilderSet_update", passer)
end

function SoildersMarchSettingController:purge()
    unregisterScriptObserver(self, "msg_soilderSet_getData")
    unregisterScriptObserver(self, "msg_soilderSet_open")
    unregisterScriptObserver(self, "msg_armyTypeInfo_getNode")
    unregisterScriptObserver(self, "msg_armyTypeInfo_refreshNode")
    _soildersMarchSettingInstance = nil
end

function SoildersMarchSettingController:Army14OpenUnderConditions()
    local is14ArmyOpen = true
    local PveDataController = require("game.Training.PveDataController").getInstance()
    if PveDataController:isInEndlessView() then
        is14ArmyOpen = false
    end
    
    return is14ArmyOpen
end

return SoildersMarchSettingController