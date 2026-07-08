local RoleInfoAbilityInfoController = class("RoleInfoAbilityInfoController")
local _instance = nil
function RoleInfoAbilityInfoController.getInstance()
	if _instance == nil then
		_instance = RoleInfoAbilityInfoController.new()
	end
	return _instance
end

local ArmType = {
    ARMY = 0,
    FORT = 1,
    TREAT_ARMY = 2,
}

function RoleInfoAbilityInfoController:ctor()
    self.areaData = {}
    self.m_allData = {}
    self.timeGainData = {}
    self:lazyInitXmlData()
end

function RoleInfoAbilityInfoController:lazyInitXmlData()
	if not self.initXml then
		self:getLordDetailData()
		self.initXml = true
	end
end

function RoleInfoAbilityInfoController:getLordDetailData()
    if not table.isNilOrEmpty(self.areaData) then
        return self.areaData
    end

    local _xmlData = CCCommonUtilsForLua:getGroupByKey("lordDetails")
    self.areaData = {}
    local tmpData = {}
    for k,v in pairs(_xmlData or {}) do
        if not tmpData[v.area] then
            tmpData[v.area] = {}
        end
        table.insert(tmpData[v.area], v)
    end
    for k, v in pairs(tmpData) do
        table.sort(v, function (a, b)
            return atoi(a.type) < atoi(b.type)
        end)
        if not self.areaData[k] then
            self.areaData[k] = {}
        end

        for key, value in ipairs(v) do
            table.insert(self.areaData[k], value.id)
        end
    end
    return self.areaData
end

function RoleInfoAbilityInfoController:getAllDatas()
    return self.m_allData
end

function RoleInfoAbilityInfoController:getAllData(m_info)
    self.m_allData = {}
    self.timeGainData = {}

    local areaData = self:getLordDetailData()
    local uid = m_info:getProperty("uid")
    local isSelf = uid == utils.getSelfUid()
    local endNum, area = 2, 2
    if isSelf then 
        endNum, area = 28, 1
    end
    local generalAttMap = GeneralManager:call("getInstance"):getProperty("GeneralAttMap")
    for k=area, endNum do
        if areaData[tostring(k)] then
            local attVec = areaData[tostring(k)]
            for i=1, #attVec do
                local aInfo, tab = self:getCellData(isSelf, generalAttMap, attVec, i)
                if i == 1 then
                    self:createCellTitle(m_info, k, aInfo, tab)
                else
                    local effectStr = self:caculateEffect(m_info, aInfo)
                    
                    local cellData = {
                        cellType = 2,
                        btnType = 0,
                        dialogId = aInfo:getProperty("name"),
                        name = getLang(aInfo:getProperty("name")),
                        value = effectStr,
                        bgType = i%2, 
                    }
                    if (CCCommonUtilsForLua:isFunOpenByKey("load_detail_new_power") or not CCCommonUtilsForLua:isFunOpenByKey("powersummary_old")) and k == 1 then
                        --此时旧的战力数据不显示，排除掉
                    else
                        table.insert(self.m_allData[tab], cellData)
                        self:checkAddTimeGainData(cellData)
                    end
                end
            end
        end
    end

    self:getBattleData(uid, 1)
    if CCCommonUtilsForLua:isFunOpenByKey("powersummary_2025") and isSelf then
        local str = self:getPowerSummaryDisplay()
        if str ~= "" then
            self:sendCmdGetPowerByIds(str)
        end
    end
end

function RoleInfoAbilityInfoController:getCellData(isSelf, generalAttMap, attVec, index)
    local aInfo = generalAttMap[atoi(attVec[index])]
    local tab = aInfo:getProperty("tab")
    if tab < 1 or not isSelf then
        tab = 1
    end
    return aInfo, tab
end

function RoleInfoAbilityInfoController:createCellTitle(m_info, areaIndex, aInfo, tab, insert_front, isNewTile)
    local uid = m_info:getProperty("uid")
    local cellData = {
        cellType = 1,
        btnType = areaIndex,
        title = getLang(aInfo:getProperty("name")),
        uid = uid,
        isNewTile = isNewTile
    }
    if not self.m_allData[tab] then
        self.m_allData[tab] = {}
    end
    if insert_front then
        table.insert(self.m_allData[tab], 1, cellData)
    else
        table.insert(self.m_allData[tab], cellData)
    end
end

local EXPEDITION_ADD_HOSPITALNUM = 916      -- 王国远征期间增加上限绝对值，不参与乘法计算，只加数值
local MONTH_CARD_TREAT_ADD_NUM_EFFECT = 917 --月卡增加医院伤兵上限作用号
local SA_HOSPITAL_CONTAINER_ADD = 5492 --神秘海域-海域内个人医院容量增加定值
function RoleInfoAbilityInfoController:caculateEffect(m_info, aInfo)
    self._biMap = FunBuildController:call("getInstance"):getProperty("curBuildsInfo")
    
    local effect = aInfo:getProperty("effect")
    local aid = aInfo:getProperty("aid")
    local show = aInfo:getProperty("show")
    local buff = aInfo:getProperty("buff")
    local value = m_info:call("getAttributeByKey", effect)
    local saveStr = ""

    if value == -1 then
        value = 0 
        local effectVec = string.split(effect, "|")
        local isFromVec = {}
        local isFromServer = CCCommonUtilsForLua:call("getPropById", tostring(aid), "isFromServer")
        if  isFromServer ~= "" then
            isFromVec = string.split(isFromServer, "|")
        end
        local isHaveEffect56 = false
        for j=1, #effectVec do
            local vecTmp = string.split(effectVec[j], ";")
            effectVec[j] = vecTmp[1]
            local tempEffect = atoi(effectVec[j])
            if tempEffect == 56 and not isHaveEffect56 then
                isHaveEffect56 = true
            end
            local t_value = CCCommonUtilsForLua:call("getEffectValueByNum", atoi(effectVec[j]))
            if CCCommonUtilsForLua:call("getPropById", tostring(aid), "defaultShow") == "1" then
                t_value = CCCommonUtilsForLua:call("getIgnoreSpeEffectValueByNum", atoi(effectVec[j]))
            end

            if #isFromVec == #effectVec and atoi(isFromVec[j]) == 1 then
                t_value = getNeutralLandEffect(atoi(effectVec[j]))
            end
            
            if atoi(effectVec[j]) == 417 then -- 士兵防御力减少百分比
                value = value - t_value
            else
                value = value + t_value
            end
        end

        if effect == "73|57" then -- 伤兵容量
            -- 小与最大可治疗数
            local total = ArmyController:call("getInstance"):call("getMaxNumByType", ArmType.TREAT_ARMY)
                
            local st = ActivityController:call("getInstance"):call("isInNewThroneBattle")
            local serverType = GlobalData:call("shared"):getProperty("serverType")
            if serverType == ServerType.SERVER_BATTLE_FIELD 
            or serverType == ServerType.SERVER_DRAGON_BATTLE 
            or serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL 
            or st then
                if st then
                    WorldController:call("getInstance"):setProperty("dragonPlayoffHospitalAddition", ActivityController:call("getHealEff"))
                end

                local dragonAdd = WorldController:call("getInstance"):getProperty("dragonPlayoffHospitalAddition")
                local worldcupAdd = WorldController:call("getInstance"):getProperty("worldcupHospitalAdditionNum")
                if dragonAdd > 0 or worldcupAdd > 0 then
                    if serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL then
                        total = total + worldcupAdd
                    else
                        total = total * dragonAdd / 100;
                    end
                    total = total + ArmyController:call('getInstance'):call("getHospitalLimit")
                    if st then
                        --王国远征期间增加上限绝对值，不参与乘法计算，只加数值
                        total = total + CCCommonUtilsForLua:call("getEffectValueByNum", EXPEDITION_ADD_HOSPITALNUM) 
                    end
                end
            else
                total = total + ArmyController:call('getInstance'):call("getHospitalLimit")
            end

            --月卡增加医院伤兵上限作用号
            total = total + CCCommonUtilsForLua:call("getEffectValueByNum", MONTH_CARD_TREAT_ADD_NUM_EFFECT) 
            total = total + CCCommonUtilsForLua:call("getEffectValueByNum", SA_HOSPITAL_CONTAINER_ADD)
            value = total
        end

        --针对行军上限，出征士兵数量
        if isHaveEffect56 then
            value = TroopsController:call("getInstance"):call("getMaxSoilder", -1)
        end

        --针对行军部队总数
        if aid == 46370 then
            value = value + 1
        end

        --针对训练士兵数量
        if aid == 46422 then
            local sum = ArmyController:call("getInstance"):call("getMaxNumByType", ArmType.ARMY)
            value = value+10+sum
        end

        --城防值
        if effect == "125" then
            for k, v in pairs(self._biMap or {}) do
                local type = v:getProperty("type")
                if type == FUN_BUILD_WALL then
                    value = value +  v:getProperty('para2')
                end
            end
        end

        --陷阱上限
        if effect=="88" then
            value = ArmyController:call("getInstance"):call("getMaxNumByType", ArmType.FORT)
        end

        -- 训练士兵速度
        if effect=="66" then
            for k, v in pairs(self._biMap or {}) do
                local type = v:getProperty("type")
                if type == FUN_BUILD_BARRACK then
                    local resInfo = v:getProperty("information")
                    local lineItems = string.split(resInfo, "|")
                    local level = v:getProperty("level")
                    local starNum = v:getProperty("starNum")
                    local hasSpeed = false
                    if level == 30 and starNum >=1 then
                        local speedMap = FunBuildController:call("getInstance"):getProperty("StarBarrackSpeed")
                        if speedMap[starNum] then
                            value = value + speedMap[starNum]
                            hasSpeed = true
                        end
                    end

                    if not hasSpeed then
                        local lvLine = lineItems[level];
                        local items = string.split(lvLine, ";")
                        if #items==4 then
                            local lvItem = items[3]
                            local item = string.split(lvItem, ";")
                            if #item==2 then
                                value=value + atoi(item[2])
                            end
                        end
                    end
                end
            end
        end
    end

    --向上取整
    local finalValue = atoi(string.format("%d", value))
    if math.abs(finalValue-value)<0.001 then
        finalValue = value
    else
        finalValue = math.ceil(value)
    end
    local valStr=CC_CMDITOA(finalValue);
    if show==0 then
        valStr = string.format("%.f", finalValue) .. "%"
    end
    if finalValue>=0 then
        if buff==1 then
            valStr="-" .. valStr;
        elseif buff==2 then
            valStr="+" ..valStr;
        end
    end

    return valStr
end

-- battleData
function RoleInfoAbilityInfoController:getBattleData(_uid, battleType)
    local tmpData = {}
    local behaviorIds = CCCommonUtilsForLua:call("getParamByGroupAndKey", "battle_data_behavior_group", "battleType", tostring(battleType), "behaviorIds")
    Dprint("behaviorIds=", behaviorIds)
    if not string.isNilOrEmpty(behaviorIds) then
        local tbl = string.split(behaviorIds, ";")
        if not table.isNilOrEmpty(tbl) then
            local title = CCCommonUtilsForLua:call("getParamByGroupAndKey", "battle_data_behavior", "behaviorId", tostring(tbl[1]), "title")
            local cellData = {
                cellType = 1,
                btnType = 0,
                title = getLang(title or ""),
                uid = _uid,
            }
            table.insert(tmpData, cellData)
            for k, v in ipairs(tbl) do
                local name = CCCommonUtilsForLua:call("getParamByGroupAndKey", "battle_data_behavior", "behaviorId", tostring(v), "name")
                local cellData = {
                    behaviorId = v,
                    cellType = 2,
                    btnType = 0,
                    dialogId = name or "",
                    name = getLang(name or ""),
                    value = 0,
                    bgType = k%2, 
                }
                table.insert(tmpData, cellData)
            end

            -- local cellData3 = {
            --     cellType = 3,
            --     btnType = 0,
            --     battleType = battleType,
            --     bgType = (#tbl+1)%2, 
            -- }
            -- table.insert(tmpData, cellData3)
        end
        
        self:sendCmdGetData(battleType, tmpData)
    end
end

function RoleInfoAbilityInfoController:sendCmdGetPowerByIds(ids)
    local  rp= {
		{"summaryIds", CCString:create(ids)},
	}
    utils.requestServer('powerNew.getPowerByIds', rp, nil, function ( tbl )
        -- dump( tbl, 'powerNew.getPowerByIds,,,')
        if not tbl or not tbl.powerArray or #tbl.powerArray <= 0 then
            return
        end

        local array = CCCommonUtilsForLua:getGroupByKey("power_summary_display")
        local display_data = {}
        for index, value in pairs(array) do
            table.insert(display_data, value)
        end
        table.sort(display_data, function (a, b)
            return tonumber(a.order) < tonumber(b.order)
        end)
        local tempData = {}
        for index, value in ipairs(display_data) do
            local name = ""
            local display_key = string.split(value.dialog, "|")
            if #display_key > 1 then
                local texts = string.split(display_key[2], ";")
                name = _lang_2(display_key[1], _lang(texts[1]), _lang(texts[2]))
            else
                name = _lang(display_key[1])
            end
            local effect_value = "0"
            for index2, value2 in ipairs(tbl.powerArray) do
                if value2.summaryId == value.system_id then
                    effect_value = value2.power
                    break
                end
            end
            local cellData = {
                cellType = 2,
                btnType = 0,
                dialogId = value.dialog,
                name = name,
                value = CC_CMDITOA(atoi(effect_value)),
                bgType = (index+1)%2, 
                show_type = value.show_type
            }

            if value.show_type ~= "0" then
                table.insert(tempData, cellData)
            end
        end
        local insert_index = 2
        for index, value in ipairs(self.m_allData[1]) do
            if value.cellType == 1 and index ~= 1 then
                insert_index = index
                break
            end
        end
        local index = 1
        for i=#tempData,1,-1 do
            tempData[i].btnType = index%2
            table.insert(self.m_allData[1], insert_index, tempData[i])
            self:checkAddTimeGainData(tempData[i])
            index = index + 1
        end

        -- local generalAttMap = GeneralManager:call("getInstance"):getProperty("GeneralAttMap")
        -- local attVec = self.areaData[tostring(1)]
        -- local aInfo, tab = self:getCellData(generalAttMap, attVec, 1)
        -- self:createCellTitle(1, aInfo, tab, true, true)

        CCSafeNotificationCenter:postNotification("RoleInfoAbilityInfo.refreshAllData")
    end )
end

function RoleInfoAbilityInfoController:sendCmdGetData(battleType, tmpData, callback)
    local  rp= {
		{"battleType",CCInteger:create(atoi(battleType))},
	}
    utils.requestServer('bdh.getData', rp, nil, function ( tbl )
        -- dump( tbl, 'bdh.getData,,,')
        if tbl.infoDic and atoi(tbl.infoDic.battleType) == battleType then
            if not self.m_allData[1] then
                self.m_allData[1] = {}
            end
            for k, v in ipairs(tmpData) do
                for key, value in ipairs(tbl.behaviors or {}) do
                    if v.behaviorId and v.behaviorId == value.behaviorId then
                        v.value = self:getEffectStr(value)
                    end
                end
                table.insert(self.m_allData[1], v)
                self:checkAddTimeGainData(v)
            end

            CCSafeNotificationCenter:postNotification("RoleInfoAbilityInfo.refreshAllData")
        end
    end )
end

function RoleInfoAbilityInfoController:getEffectStr(v)
    local finalValue = atoi(v.num)
    local valStr=CC_CMDITOA(finalValue);
    if v.show==0 then
        valStr = string.format("%.f", finalValue) .. "%"
    end
    if finalValue>=0 then
        if v.buff==1 then
            valStr="-" .. valStr;
        else
            valStr="+" ..valStr;
        end
    end
    return valStr
end

function RoleInfoAbilityInfoController:getPowerSummaryDisplay()
    local array = CCCommonUtilsForLua:getGroupByKey("power_summary_display")
    local index = 0
    local str = ""
    for key, value in pairs(array) do
        if index > 0 then
            str = str..";"..value.system_id
        else
            str = str..value.system_id
        end
        index = index + 1
    end
    return str
end

function RoleInfoAbilityInfoController:checkAddTimeGainData(v)
    if v.cellType ~= 2 then
        return
    end
    if not self.timeGainData[2] then
        self.timeGainData[2] = {}
    end
    -- 1升级2训练3研究4治疗
    if v.dialogId == "113829" then
        self.timeGainData[1] = v
    end
    if v.dialogId == "113806" then
        self.timeGainData[2][0] = v
    end
    if atoi(v.dialogId) >= 190144 and atoi(v.dialogId) <= 190147 then
        if not self.timeGainData[2][7] then
            self.timeGainData[2][7] = {}
        end
        table.insert(self.timeGainData[2][7], v)
    end
    if atoi(v.dialogId) >= 190148 and atoi(v.dialogId) <= 190151 then
       if not self.timeGainData[2][8] then
            self.timeGainData[2][8] = {}
        end
        table.insert(self.timeGainData[2][8], v)
    end
    if atoi(v.dialogId) >= 190152 and atoi(v.dialogId) <= 190155 then
        if not self.timeGainData[2][9] then
            self.timeGainData[2][9] = {}
        end
        table.insert(self.timeGainData[2][9], v)
    end
    if atoi(v.dialogId) >= 190156 and atoi(v.dialogId) <= 190159 then
       if not self.timeGainData[2][10] then
            self.timeGainData[2][10] = {}
        end
        table.insert(self.timeGainData[2][10], v)
    end
    if v.dialogId == "113830" then
        self.timeGainData[3] = v
    end
    if v.dialogId == "113834" then
        self.timeGainData[4] = v
    end
    if v.dialogId == "113822" then
        self.timeGainData[5] = v
    end
end

function RoleInfoAbilityInfoController:getTimeGainPerByType(groupNum, armyId)
    local per = 0
    local perStrTail = ""
    local _type = atoi(groupNum)
    if not self.timeGainData[_type] then
        return per
    end
    if _type == 1 or _type == 3 or _type == 4 or _type == 5 then
        per = self.timeGainData[_type].value
    elseif _type == 2 then
        local level  = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "arms", armyId, "level")) 
        local arm = CCCommonUtilsForLua:call("getPropByIdGroup", "arms", armyId, "arm")
        local armType = tonumber(arm)
        per = self.timeGainData[_type][0].value
        local _levelNum = level
        if level <= 7 then
            _levelNum = 7
        end
        local arr = self.timeGainData[_type][_levelNum]
        if arr then
            local _armBigType = self:getBigArmyType(armType)
            local _idx = _armBigType
            if _levelNum == 7 then
                if _armBigType == 2 then
                    _idx = 3
                end
                if _armBigType == 3 then
                    _idx = 2
                end
            end

            local function getValue(val)  
                local q = string.find(val, "%%")
                local parValue = 0
                local strTail = ""
                if q == string.len(val) then
                    local strValue = string.sub(val, 1,string.len(val)-1)
                    parValue = tonumber(strValue)
                    strTail = "%"
                else
                    parValue = tonumber(val)
                end
                return parValue, strTail
            end
            local num, strTail = getValue(per)
            local valueNum2 = arr[_idx] and arr[_idx].value or 0
            per = num + getValue(valueNum2)
            perStrTail = strTail
        end
    end
    return per,perStrTail
end

function RoleInfoAbilityInfoController:getBigArmyType(armType)
    local _armType = armType
    if armType == ArmEnumType.ARM_BU or armType == ArmEnumType.ARM_QIANG then
        _armType = 1
    elseif armType == ArmEnumType.ARM_RIDE or armType == ArmEnumType.ARM_RIDE_SHE then
        _armType = 2
    elseif armType == ArmEnumType.ARM_GONG or armType == ArmEnumType.ARM_NU then
        _armType = 3
    elseif armType == ArmEnumType.ARM_TOU_SHI_BING or armType == ArmEnumType.ARM_CHE then
        _armType = 4
    end
    return _armType
end

return RoleInfoAbilityInfoController