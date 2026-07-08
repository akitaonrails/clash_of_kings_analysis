-- 联盟建筑控制类，包含服务器协议与数据逻辑
local AllianceTerritoryController = class("AllianceTerritoryController")
local _AllianceTerritoryController_ = _AllianceTerritoryController_ or nil

---------------------- 1.建筑放置协议 --------------------------------
local TerritoryBuildingCreateCommand = class("TerritoryBuildingCreateCommand", LuaCommandBase)
function TerritoryBuildingCreateCommand:create(uid, idx)
    local ret = TerritoryBuildingCreateCommand.new()
    ret:initWithName("territory.building.create")
    ret:putParam("uid", CCString:create(uid))
    ret:putParam("point", CCInteger:create(idx))
    return ret
end

function TerritoryBuildingCreateCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end

    return true
end
----------------------------------------------------------------

---------------------- 2.建筑拆除协议 --------------------------------
local TerritoryBuildingCancelCommand = class("TerritoryBuildingCancelCommand", LuaCommandBase)
function TerritoryBuildingCancelCommand:create(uid, idx)
    local ret = TerritoryBuildingCancelCommand.new()
    ret:initWithName("territory.building.cancel")
    ret:putParam("uid", CCString:create(uid))
    ret:putParam("point", CCInteger:create(idx))
    return ret
end

function TerritoryBuildingCancelCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end

    CCSafeNotificationCenter:postNotification("MsgTerritoryBuildingCancelCommand", params)

    return true
end
----------------------------------------------------------------

---------------------- 3.捐兵界面详情协议 --------------------------------
local TerritoryShelterDetailCommand = class("TerritoryShelterDetailCommand", LuaCommandBase)
function TerritoryShelterDetailCommand:create(type)
    local ret = TerritoryShelterDetailCommand.new()
    ret:initWithName("get.territory.detail")
    ret:putParam("type", CCInteger:create(type))
    return ret
end

function TerritoryShelterDetailCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end

    CCSafeNotificationCenter:postNotification("MsgTerritoryShelterDetailCommand", params)

    return true
end
----------------------------------------------------------------

---------------------- 4.雕像召回协议 --------------------------------
local TerritoryStatueCallBackCommand = class("TerritoryStatueCallBackCommand", LuaCommandBase)
function TerritoryStatueCallBackCommand:create(type)
    local ret = TerritoryStatueCallBackCommand.new()
    ret:initWithName("territoryStatue.callBack")
    return ret
end

function TerritoryStatueCallBackCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end

    AllianceTerritoryController.getInstance():updateArmyInfo(params)
    CCSafeNotificationCenter:postNotification("MsgTerritoryStatueCallBackCommand", params)

    return true
end
----------------------------------------------------------------

---------------------- 5.雕像参拜协议 --------------------------------
local TerritoryStatueVisitCommand = class("TerritoryStatueVisitCommand", LuaCommandBase)
function TerritoryStatueVisitCommand:create(type)
    local ret = TerritoryStatueVisitCommand.new()
    ret:initWithName("territoryStatue.visit")
    return ret
end

function TerritoryStatueVisitCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end

    CCSafeNotificationCenter:postNotification("MsgTerritoryStatueVisitCommand", params)

    return true
end
----------------------------------------------------------------

---------------------- 6.庇护所捐兵协议 --------------------------------
local TerritoryShelterDonateSoldierCommand = class("TerritoryShelterDonateSoldierCommand", LuaCommandBase)
function TerritoryShelterDonateSoldierCommand:create(army)
    local ret = TerritoryShelterDonateSoldierCommand.new()
    ret:initWithName("shelter.donate")
    ret:putParam("soldier", army);
    return ret
end

function TerritoryShelterDonateSoldierCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end

    createTableFlyReward(tbl.reward)
    CCSafeNotificationCenter:postNotification("MsgTerritoryShelterDonateSoldierCommand", params)

    return true
end
----------------------------------------------------------------

-----------------------------------------------------------------
function AllianceTerritoryController.getInstance()
    if not _AllianceTerritoryController_ then
        _AllianceTerritoryController_ = AllianceTerritoryController.new()
    end
    return _AllianceTerritoryController_
end

function AllianceTerritoryController:ctor()
    self.allStatueProfitTxt = ""
    self.statueProfitData = {}
    self:initFunKey()
end

function AllianceTerritoryController:purge()
    self.allStatueProfitTxt = nil
    self.statueProfitData = nil
end

-- 放置联盟建筑
function AllianceTerritoryController:createTerritoryBuilding(uid, index)
    local reqCmd = TerritoryBuildingCreateCommand:create(uid, index)
    reqCmd:send()
end

-- 拆除联盟建筑
function AllianceTerritoryController:cancelTerritoryBuilding(uid, index)
    local reqCmd = TerritoryBuildingCancelCommand:create(uid, index)
    reqCmd:send()
end

-- 庇护所捐兵详情界面
function AllianceTerritoryController:getShelterDetailInfo(type)
    local reqCmd = TerritoryShelterDetailCommand:create(type)
    reqCmd:send()
end

-- 庇护所捐兵
function AllianceTerritoryController:requestShelterDonateSoldier(army)
    local reqCmd = TerritoryShelterDonateSoldierCommand:create(army)
    reqCmd:send()
end

function AllianceTerritoryController:requestStatueCallBack()
    local reqCmd = TerritoryStatueCallBackCommand:create()
    reqCmd:send()
end


function AllianceTerritoryController:requestStatueVisit()
    local reqCmd = TerritoryStatueVisitCommand:create()
    reqCmd:send()
end

function AllianceTerritoryController:pushStatueReceiveDead(tbl)
    if tbl.uid and tbl.uid == utils.getSelfUid() then
        local params = {type="StatueReceiveDead",data=tbl}
        local view = Drequire("game.allianceTerritory.Statue.TerrioryStatuePushTipsView"):create(params)
        PopupViewController:call("addPopupView", view)
    end
end

function AllianceTerritoryController:initFunKey()
    self.funOn = {}
    local k1 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "alliance_territory_fun", "k1")
    local arr = string.split(k1, "|") 
    if table.isNilOrEmpty(arr) then
        return 
    end
    for k, v in pairs(arr) do
        local tbl = string.split(v, ";")
        if not table.isNilOrEmpty(tbl) then
            self.funOn[atoi(tbl[1])] = {}
            self.funOn[atoi(tbl[1])]["collect"] = atoi(tbl[2])
            self.funOn[atoi(tbl[1])]["remove"] = atoi(tbl[3])
        end
    end
end

function AllianceTerritoryController:getFunStatusByName(key,funName)
    return self.funOn[key] and self.funOn[key][funName] or false
end

function AllianceTerritoryController:getDonatePointBySoldierId(soldierId, donateConfig)
    local point = 1
    local lv = atoi(CCCommonUtilsForLua:getPropByIdGroup("arms", soldierId, "level"))
    for k, v in pairs(donateConfig) do
        if atoi(v.armyLv) == lv then
            point = atoi(v.donateValue)
            break
        end
    end
    return point
end

function AllianceTerritoryController:getDonateRewardTblByLevel(minLv, maxLv, donateConfig)
    local rewardTbl = {}
    for k, v in pairs(donateConfig) do
        local resource = ""
        local reward = ""
        local temTbl = {}
        if atoi(v.armyLv) >= minLv and atoi(v.armyLv) <= maxLv then
            resource = v.resource
            reward = v.reward
            temTbl = self:parseRewardStr(temTbl, resource, 1, 0)
            temTbl = self:parseRewardStr(temTbl, reward, 7, 0)
        end
        rewardTbl = self:mergeRewardTbl(rewardTbl, temTbl)
    end 
    
    return rewardTbl
end

function AllianceTerritoryController:getDonateRewardTbl(soldierId, value, donateConfig)
    local lv = atoi(CCCommonUtilsForLua:getPropByIdGroup("arms", soldierId, "level"))
    local arms_remould = atoi(CCCommonUtilsForLua:getPropByIdGroup("arms", soldierId, "arms_remould"))
    local resource = ""
    local reward = ""
    for k, v in pairs(donateConfig) do
        if atoi(v.armyLv) == lv and atoi(v.armament) == arms_remould then
            resource = v.resource
            reward = v.reward
            break
        end
    end 
    local rewardTbl = {}
    rewardTbl = self:parseRewardStr(rewardTbl, resource, 1, value)
    rewardTbl = self:parseRewardStr(rewardTbl, reward, 7, value)
    
    return rewardTbl
end

function AllianceTerritoryController:parseRewardStr(rwdTbl, rwdStr, type, value)
    local rd_arr = string.split(rwdStr, "|")
    if not table.isNilOrEmpty(rd_arr) then
        for k=1, #rd_arr do
            local oneData = {}
            local tem_arr = string.split(rd_arr[k], ";")
            oneData.type = type
            oneData.lv = 0
            oneData.curLv = 1  
            oneData.bigNum = true  
            oneData.value = {}
            oneData.value.id = tem_arr[1]
            oneData.value.num = tonumber(tem_arr[2]) * tonumber(value)
            table.insert(rwdTbl, #rwdTbl+1, oneData)
        end
    end
    return rwdTbl
end

function AllianceTerritoryController:mergeRewardTbl(rdTbl1, rdTbl2)
    local rwdTbl = {}
    local finTbl = {}
    for i=1, #rdTbl1 do
        local oneData = rdTbl1[i]
        rwdTbl["rd" .. oneData.value.id] = oneData
    end

    for i=1, #rdTbl2 do
        local oneData = rdTbl2[i]
        if rwdTbl["rd" .. oneData.value.id] == nil then
            rwdTbl["rd" .. oneData.value.id] = oneData
        else
            rwdTbl["rd" .. oneData.value.id].value.num = rwdTbl["rd" .. oneData.value.id].value.num + oneData.value.num
        end
    end
    for k, v in pairs(rwdTbl) do
        table.insert(finTbl, #finTbl+1, v)
    end
    return finTbl
end

function AllianceTerritoryController:getShelterDonateBuffDes(id, lv)
    local des = CCCommonUtilsForLua:getPropByIdGroup("ab_support_lv_attribute", id, "des")
    local effectValue = CCCommonUtilsForLua:getPropByIdGroup("ab_support_lv_attribute", id, "effectValue")
    return getLang(des, lv, effectValue)
end

function AllianceTerritoryController:getStatuePoint()
     return AllianceManager:call("getInstance"):call("getAllianceStatuePoint")
end

function AllianceTerritoryController:updateArmyInfo(params)
    local tbl = dictToLuaTable(params)
    if not table.isNilOrEmpty(tbl.backArmy) then
        local armyInfo = {}
        for k, v in pairs(tbl.backArmy) do
            local army = {}
            army.id = k
            army.free = v
            table.insert(armyInfo, #armyInfo+1, army)
        end
        local armyCtl = ArmyController:call('getInstance')
        armyCtl:call('addArmyFreeNumByArray', luaToArray(armyInfo))
    end 
end

function AllianceTerritoryController:getStatueProfitAllData()
    self.statueProfitData = {}
    self.allStatueProfitTxt = ""
    local xmlData = CCCommonUtilsForLua:getGroupByKey("ab_idol_lv")
    if xmlData then
        for k,v in pairs(xmlData) do
            local oneData = v
            table.insert( self.statueProfitData, #self.statueProfitData + 1, oneData )
        end
    end
    table.sort( self.statueProfitData, function(a, b) return tonumber(a.idol_lv) < tonumber(b.idol_lv) end )

    for k=1, #self.statueProfitData do
        local oneData = self.statueProfitData[k]
        local desNow, desNext, valueNow, valueNext = oneData.des, oneData.next_des, oneData.num, oneData.next_num
        local txtNow = getLang(desNow, valueNow)
        local txtNext = getLang(desNext, valueNext)
        oneData.txtNow = txtNow
        oneData.txtNext = txtNext
        local txtNowExt = string.format("%s:%s", getLang("107005", oneData.idol_lv),txtNow)
        self.allStatueProfitTxt = string.format("%s\n%s", self.allStatueProfitTxt, txtNowExt)
    end
end

function AllianceTerritoryController:getStatueProfitTxtByLv(lv)
    local txtNow, txtNext = "", ""
    for k=1, #self.statueProfitData do
        local oneData = self.statueProfitData[k]
        if atoi(lv) == atoi(oneData.idol_lv) then
            txtNow, txtNext = oneData.txtNow, oneData.txtNext
        end
    end
    return txtNow, txtNext
end

return AllianceTerritoryController
