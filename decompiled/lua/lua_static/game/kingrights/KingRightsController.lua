local KingRightsController = class("KingRightsController")
local _instance = nil
function KingRightsController.getInstance()
	if _instance == nil then
		_instance = KingRightsController.new()
	end
	return _instance
end

KingRightsUI = {
    {
        {"1001_1","1002_1","1003_1"},
        {"1011_1"}
    },
    {
        {"2001_1","2002_1","2003_1","2004_1"},
        {"3001_1"}
    },
    {"4001_1"},
    false
}

function KingRightsController:ctor()
    self.kingRightsData = {}
    self.KingRightsMap = nil
    self.KingRightRestrictMap = nil -- 限制技能使用的map
    self.officeConfig = nil
    self.officeConfigList = nil

    -- 国库
    self.m_Wood = 0 -- 木材
    self.m_Food = 0 -- 粮食
    self.m_Iron = 0 -- 铁
    self.m_Stone = 0 -- 秘银
    self.m_SilverCoin = 0 -- 银币
    self.m_TaxRecordsArr = {} -- 税务记录
end

function KingRightsController:purge()
	_instance = nil
end

function KingRightsController:openKingRightsView(vm)
    if isFunOpenByKey("new_kingrights") then
        if DynamicResourceController2:call("checkDynamicResource", "Kingrights_face") then
            CCLoadSprite:call("loadDynamicResourceByName", "Kingrights_face")
            local view = Drequire('game.kingrights.KingRightsView'):create()
            PopupViewController:addPopupInView(view)
        else
            LuaController:flyHint("", "",getLang("E100091"))  --E100091=领主大人，资源下载中，请稍后尝试操作。
        end
        return
    elseif LuaController:call("checkValidActivityFromConfig", "kingrights") then
        LuaController:call("showLuaViewByActivity", "kingrights")
    end
end

----------------------------req start------------------------------------
function KingRightsController:reqData()
    self:lazyInitXmlData()
   
    local params = nil
    if self:getKingRightsInCurrentServerId() ~= nil and isFunOpenByKey("fight_throne_ui") then
        local currentServerId = GlobalData:call("getPlayerInfo"):getProperty("currentServerId")
        params = {{"serverId",CCInteger:create(tostring(currentServerId))}}
	end
    utils.requestServer('skill.state.get', params, nil, function ( tbl, dict )
        self:parseData(tbl, true)
        CCSafeNotificationCenter:postNotification("MSG_SKILLSTATEGET_DATA")
    end)
end

function KingRightsController:parseData(tbl, isInit)
    if isInit then
        self.kingRightsData = tbl
    end
    if tbl.kss then
        local temp = {}
        for index, value in ipairs(tbl.kss) do
            temp[value.sid] = value
        end
        self.kingRightsData.kssn = temp
    end
    if tbl.khis then
        self.kingRightsData.khis = clone(tbl.khis)
    end
    if tbl.uss then
        local temp = {}
        for index, value in ipairs(tbl.uss) do
            temp[value.sid] = value
        end
        self.kingRightsData.ussn = temp
    end
    if tbl.curSid == nil then
        self.kingRightsData.curSid = ""
    end
    if tbl.pm then
        self.kingRightsData.pm = tbl.pm
        GlobalData:call("getPlayerInfo"):setProperty("yinBi", atoi(tbl.pm))
    end
    if tbl.conVal then
        self.kingRightsData.conVal = tbl.conVal
        GlobalData:call("getPlayerInfo"):setProperty("yinBiGongXian", atoi(tbl.conVal))
    end

    -- upd
    if tbl.msg then
        self.kingRightsData.kmsg = tbl.msg
    end
    if tbl.skillId then
        local tmpSkillInfo = getKingRightsSkillCfgById(tbl.skillId)
        if tmpSkillInfo and atoi(tmpSkillInfo.effectType) == 17 then -- 丰收，刷世界地图
            local dic1 = CCDictionary:create()
            dic1:setObject(CCString:create(tostring("2.0.14")), "1")
            if CCCommonUtilsForLua:comFunc("checkVersion", dic1):getValue() == true then
                LuaController:comFunc("refreshWorldMap", 0)
            end
        end
    end
    if tbl.gold then
        GlobalData:call("getPlayerInfo"):setProperty("gold", atoi(tbl.gold))
		CCSafeNotificationCenter:call("postNotification", "city_resources_update")
    end
    if tbl.op then
        if atoi(tbl.op) == 1 then
            if tbl.steal then
                LuaController:flyHint("", "", getLang("146022",tostring(tbl.steal)))
            end
        elseif atoi(tbl.op) == 2 then -- 偷窃失败且被抓
             LuaController:flyHint("", "", getLang("146340"))
        else
            LuaController:flyHint("", "", getLang("146023"))
        end
    end
    if tbl.event then
        if not self.kingRightsData.khis then
            self.kingRightsData.khis = {}
        end
        self.kingRightsData.khis[#self.kingRightsData.khis+1] = tbl.event
    end
    if tbl.replaceSkillId and self.kingRightsData.kssn and self.kingRightsData.kssn[tbl.replaceSkillId] then
        self.kingRightsData.kssn[tbl.replaceSkillId] = nil
    end
end

function KingRightsController:getKingRightsData()
    return self.kingRightsData
end

function KingRightsController:reqKingRightsHis()
    local params = nil
    if self:getKingRightsInCurrentServerId() ~= nil and isFunOpenByKey("fight_throne_ui") then
        local currentServerId = GlobalData:call("getPlayerInfo"):getProperty("currentServerId")
        params = {{"serverId",CCInteger:create(tostring(currentServerId))}}
	end
    utils.requestServer('skill.events', params, nil, function ( tbl )
        self:parseData(tbl)
        CCSafeNotificationCenter:postNotification("MSG_SKILLEVENTS_DATA")
    end)
end

function KingRightsController:getKingRightsHisData()
    local list = self.kingRightsData.khis
    return list
end

function KingRightsController:reqSetMsg(msg)
    local params = {{"msg",CCString:create(msg)}}
    utils.requestServer('king.msg.set', params, nil, function ( tbl )
        self:parseData(tbl)
        CCSafeNotificationCenter:postNotification("MSG_KINGRIGHTSMSGSET_DATA")
    end)
end

-- 兑换物资购买
function KingRightsController:reqSkillShopBuy(exchangeId,num,callback)
    local params = {{"id",CCString:create(exchangeId)},{"num",CCInteger:create(num)}}
    utils.requestServer('kingdomShop.buy', params, nil, function ( tbl, dict )
        self:parseData(tbl)
        if callback then
            callback(tbl,dict)
        end
    end)
end

function KingRightsController:reqSkillPersonalUse(skillid,dIdx,pValue)
    local params = {{"skillId",CCString:create(tostring(skillid))}}
    if dIdx > 0 then
        table.insert(params, {"di",CCString:create(tostring(dIdx))})
    end
    if string.len(pValue) > 0 then
        table.insert(params, {"value",CCString:create(tostring(pValue))})
    end
    utils.requestServer('skill.personal.use', params, nil, function ( tbl )
        self:parseData(tbl)
        CCSafeNotificationCenter:postNotification("MSG_SKILLPERSONALUSE_BACK")
    end)
end

function KingRightsController:reqSkillKingUse(skillid,dIdx,pValue)
    local params = {{"skillId",CCString:create(tostring(skillid))}}
    if dIdx > 0 then
        table.insert(params, {"di",CCString:create(tostring(dIdx))})
    end
    if string.len(pValue) > 0 then
        table.insert(params, {"value",CCString:create(tostring(pValue))})
    end
    utils.requestServer('skill.king.use', params, nil, function ( tbl )
        self:parseData(tbl)

        local dic1 = CCDictionary:create()
        dic1:setObject(CCString:create(tostring("kingrights.data.sended")), "1")
        CCSafeNotificationCenter:comFunc("postNotification", dic1)
        CCSafeNotificationCenter:postNotification("MSG_SKILLKINGUSE_BACK")
    end)
end

function KingRightsController:reqSendUseSkill(skillid,dIdx,pValue)
    local localData = self:getKingRightsSkillCfgById(skillid)
    local kssnTbl = self.kingRightsData and self.kingRightsData.kssn or nil
    local serverData = kssnTbl and kssnTbl[skillid] or nil
    if localData == nil then
        return false
    end
    if localData["needEdition"] ~= nil then
        local chechV = tostring(localData["needEdition"])
        if CCCommonUtilsForLua:call("checkVersion", chechV) == false then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("145035"))
            return false
        end
    end
    local function checkInServerData(checkid)
        if kssnTbl ~= nil and kssnTbl[checkid] ~= nil then
            local eTime = atoi(kssnTbl[checkid]["et"])
            if eTime > 0 then
                eTime = eTime / 1000
                local nTime = tonumber(GlobalData:comFunc("getTimeStamp", 0):getCString())
                if eTime > nTime then
                    return true
                end
            end
        end
        return false
    end

    local kingRightRestrictMap = self:getKingRightRestrictMap()
    local restrictskillinfo = kingRightRestrictMap[tonumber(skillid)]
    if restrictskillinfo == nil then
        restrictskillinfo = kingRightRestrictMap[tonumber(localData["skillCategory"])]
    end
    if restrictskillinfo ~= nil then
        local restrictskill = restrictskillinfo[1]
        for i,v in ipairs(restrictskill) do
            if checkInServerData(v) == true then
                CCCommonUtilsForLua:call("flyHint", "", "", getLang(restrictskillinfo[2]))
                return false
            end
        end
    end
    local check,skCate,cost,have = self:checkKingrightsPrivilige(localData,serverData,dIdx)
    if have >= cost then
        if check == 1 then
            if skCate == 1 then
                self:reqSkillPersonalUse(skillid,dIdx,pValue)
            else
            	if KingRightCMDStatus["kskill"] == false then
                    KingRightCMDStatus["kskill"] = true
                    self:reqSkillKingUse(skillid,dIdx,pValue)
                else
                    CCSafeNotificationCenter:postNotification("kingrights.data.sending")
               	end
            end
        end
    else
        if skCate == 1 then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("146001"))
        else
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("146322"))
        end
        return false
    end
    return true
end

-- 王国资源信息
function KingRightsController:reqKingdomResInfo()
    local params = nil
    if self:getKingRightsInCurrentServerId() ~= nil and isFunOpenByKey("fight_throne_ui") then
        local currentServerId = GlobalData:call("getPlayerInfo"):getProperty("currentServerId")
        params = {{"serverId",CCInteger:create(tostring(currentServerId))}}
	end
    utils.requestServer('exchequer.show', params, nil, function ( tbl )
        self:endKingdomeResInfo(tbl)
        CCSafeNotificationCenter:postNotification("kingdom.res.msg.updata")
    end)
end

function KingRightsController:endKingdomeResInfo(tbl)
    if tbl.wood then 
        self.m_Wood = atoi(tbl.wood)
    end
    if tbl.food then 
        self.m_Food = atoi(tbl.food)
    end
    if tbl.iron then 
        self.m_Iron = atoi(tbl.iron)
    end
    if tbl.stone then 
        self.m_Stone = atoi(tbl.stone)
    end
    if tbl.silver then 
        self.m_SilverCoin = atoi(tbl.silver)
    end
end

-- 税务记录
function KingRightsController:reqTaxRecords()
    local curNum = #self.m_TaxRecordsArr
    local params = {{"currentCount",CCInteger:create(curNum)}}
    if self:getKingRightsInCurrentServerId() ~= nil and isFunOpenByKey("fight_throne_ui") then
        local currentServerId = GlobalData:call("getPlayerInfo"):getProperty("currentServerId")
        table.insert(params, {"serverId",CCInteger:create(tostring(currentServerId))})
	end
    utils.requestServer('tax.record.show', params, nil, function ( tbl )
        if (tbl.infoDic and tbl.infoDic.currentCount == #self.m_TaxRecordsArr) and tbl.taxRecordList then
            table.append(self.m_TaxRecordsArr, tbl.taxRecordList)
        end
        CCSafeNotificationCenter:postNotification("kingdom.tax.msg.updata")
    end)
end

----------------------------cfg start------------------------------------
function KingRightsController:lazyInitXmlData()
	if not self.initXml then
		self:getKingRightsSkillCfg()
        self:initKingRightUIMap()
		self.initXml = true
	end
end

function KingRightsController:getKingRightsSkillCfg()
    if not self.KingRightsMap then  
        local xmlData = CCCommonUtilsForLua:getGroupByKey('kingdomskill')
        self.KingRightsMap = xmlData or {}
    end
    return self.KingRightsMap
end

function KingRightsController:getKingRightsSkillCfgById(skillid)
    local xmlData = self:getKingRightsSkillCfg()
    local cfg = xmlData[skillid]
    return cfg
end

function KingRightsController:getKingRightRestrictMap()
    local xmlData = self:getKingRightsSkillCfg()
    local KingRightRestrictMap={}
    for key, value in pairs(xmlData) do
        if value["effectType"] ~= nil then
            local restrictid = 0
            local restrictotherinfo = nil
            local effT = tonumber(value["effectType"])
            if effT == 8 then  -- 技能干扰，定义技能ID
                if value["effectValue"] ~= nil then
                    local effValArr = string.split(tostring(value["effectValue"]),";")
                    if #(effValArr) >= 3 then 
                        restrictid = tonumber(effValArr[1])
                        restrictotherinfo = tostring(effValArr[3])
                    end
                end
            elseif effT == 9 then  -- 技能干扰，定义所有远征类型的技能
                restrictid = 4
                restrictotherinfo = "146346"
            end

            if restrictid > 0 then
                if restrictotherinfo ~= nil then
                    local restrictval = KingRightRestrictMap[restrictid]
                    if restrictval == nil then
                        restrictval = {{tostring(key)},restrictotherinfo}
                    else
                        restrictval[1][#(restrictval[1])] = tostring(key)
                    end
                    KingRightRestrictMap[restrictid] = restrictval
                end
            end
        end
    end
    self.KingRightRestrictMap = KingRightRestrictMap
    return self.KingRightRestrictMap
end

function KingRightsController:getOfficeConfigAndList()
    local xmlData = CCCommonUtilsForLua:getGroupByKey("office")
     if table.isNilOrEmpty(self.officeConfig) then
        self.officeConfig = xmlData
        self.officeConfigList = {}
        for k,v in pairs(xmlData) do
            table.insert(self.officeConfigList, v)
        end
        table.sort(self.officeConfigList, function(a, b)
            return atoi(a.id) < atoi(b.id)
        end)
    end
    local cfg = self.officeConfig or {}
    local list = self.officeConfigList or {}
    return cfg, list
end

function KingRightsController:initKingRightUIMap()
    if KingRightsUI[4] == true then
        return false
    end
    local datacfg = self:getServerConfigData()
    if datacfg == nil then
        return false
    end
    local function genData(idx1,idx2,fstr)
        if idx2 == 0 then
            if string.find(fstr,";") ~= nil then
                KingRightsUI[idx1] = string.split(fstr, ";")
            else
                KingRightsUI[idx1] = {fstr}
            end
        else
            if string.find(fstr,";") ~= nil then
                KingRightsUI[idx1][idx2] = string.split(fstr, ";")
            else
                KingRightsUI[idx1][idx2] = {fstr}
            end
        end
    end
    if datacfg["k1"] then
        genData(1,1,datacfg["k1"])
    end
    if datacfg["k2"] then
        genData(1,2,datacfg["k2"])
    end
    if datacfg["k3"] then
        genData(2,1,datacfg["k3"])
    end
    if datacfg["k4"] then
        genData(2,2,datacfg["k4"])
    end
    if datacfg["k5"] then
        genData(3,0,datacfg["k5"])
    end
    KingRightsUI[4] = true
    return true
end

function KingRightsController:getKingRightsUI()
    return KingRightsUI
end

function KingRightsController:getServerConfigData()
    local ref = LuaController:call("getConfigData", "kingdomskill")
    local t = dictToLuaTable(ref)
    return t
end

function KingRightsController:getKingRightsHistory(idx)
    local khis = self.kingRightsData.khis or {}
    local hisObj = khis[idx]
    if not hisObj then return "" end
    local dialogid = hisObj.diaId
    if hisObj["params"] ~= nil then
        local paras = hisObj.params or {}
        local parascnt = #paras
        if parascnt == 1 then
            local str = ""
            if dialogid == "146367" then
                local offName1 = CCCommonUtilsForLua:call("getPropById",tostring(paras[1]), "name")
                str = getLang(dialogid,offName1,"")
            else
                str = getLang(tostring(dialogid),tostring(paras[1]))
            end
            return str
        elseif parascnt == 2 then
            local str = getLang(tostring(dialogid),tostring(paras[1]),tostring(paras[2]))
            return str
        elseif parascnt == 3 then
            if dialogid == "146019" then
                local offName1 = CCCommonUtilsForLua:call("getPropById",tostring(paras[1]), "name")
                local offName1Str = getLang(offName1)
                local str = getLang(tostring(dialogid), offName1Str, tostring(paras[2]),tostring(paras[3]))
                return str
            elseif dialogid == "146366" then
                local pOffName1 = CCCommonUtilsForLua:call("getPropById",tostring(paras[1]), "name")
                local pLangOffname1Str = getLang(pOffName1)
                local pOffPos = WorldController:call("getPointByIndex", tonumber(paras[3]))
                local posStr = tostring(" ( " .. pOffPos.x .. "," .. pOffPos.y .. " ) ")
                local str = getLang(tostring(dialogid), pLangOffname1Str, tostring(paras[2]), posStr)
                return str
            end
            local str = getLang(tostring(dialogid),tostring(paras[1]),tostring(paras[2]),tostring(paras[3]))
            return str
        end    
    else
        return getLang(dialogid)
    end
end

function KingRightsController:getKingRightsInCurrentServerId()
    local selfServerId = GlobalData:call("getPlayerInfo"):getProperty("selfServerId")
    local currentServerId = GlobalData:call("getPlayerInfo"):getProperty("currentServerId")
    if currentServerId == selfServerId then
        return nil
    end
    return currentServerId
end

function KingRightsController:getKingRightsCanOpIncrossServer()
    if self:getKingRightsInCurrentServerId() ~= nil then
        local officer = GlobalData:call("getPlayerInfo"):getProperty("officer")
        if officer ~= "216000" then
            return false
        end
    end
    return true
end

function KingRightsController:getKingRightsSkillTip(skillid,bLong)
    local localData = self:getKingRightsSkillCfgById(skillid)
    if not localData then
        return "",""
    end
    local sName =  tostring(localData["name"])
    local sTip = ""
    if bLong == true then
    	sTip = tostring(localData["tip"])
    else
    	sTip = tostring(localData["shotTip"])
    end
    local effectType = tonumber(localData["effectType"])
    local effectValue = tostring(localData["effectValue"])
    if effectType == 1 then
        local fidx = string.find(effectValue,";",1)
        if fidx ~= nil then
            sTip = getLang(sTip,string.sub(effectValue,fidx+1))
        else
            sTip = getLang(sTip,effectValue)
        end
    elseif effectType == 2 then
        sTip = getLang(sTip,effectValue,tostring(localData["value"]))
    elseif effectType == 3 then
        local fIndex = string.find(effectValue,";",1)
        if fIndex ~= nil then
            sTip = getLang(sTip,tostring(localData["sucRatio"]),string.sub(effectValue,1,fIndex-1))
        else
            sTip = getLang(sTip,tostring(localData["sucRatio"]),effectValue)
        end
    elseif effectType == 4 then
        local cnt = 1
        local kssnTbl = self.kingRightsData.kssn
        if kssnTbl ~= nil and kssnTbl[skillid] ~= nil then
            cnt = tonumber(kssnTbl[skillid]["tut"]) + 1
        end
        local effList = string.split(tostring(localData["effectValue"]),";")
        local costList = string.split(tostring(localData["costMaterial"]),";")
        local maxL = math.min(table.getn(effList),table.getn(costList))
        maxL = math.min(maxL,cnt)
        sTip = getLang(sTip,tostring(costList[maxL]),tostring(effList[maxL]))
    elseif effectType == 25  then --风调雨顺
        local effectValueTbl = string.split(effectValue , ";")
        if effectValueTbl and #effectValueTbl >= 2 then
            sTip = getLang("146396" , tostring(effectValueTbl[1]) , tostring(effectValueTbl[2]))
        end
    else
        sTip = getLang(tostring(sTip))
    end
    return sName,sTip
end

function KingRightsController:checkKingrightsPrivilige(localData,serverData,dIdx)
    local skCate = 0
    local skRight = ""
    local cost = 0
    local costStr = ""
    local ntrStr = ""
    if localData ~= nil then
        if localData["skillCategory"] ~= nil then
            skCate = tonumber(localData["skillCategory"])
        end
        if localData["privilige"] ~= nil then
            skRight = tostring(localData["privilige"])
        end
        if localData["costMaterial"] ~= nil then
            costStr = tostring(localData["costMaterial"])
        end
        if localData["needToRelease"] ~= nil then
            ntrStr = tostring(localData["needToRelease"])
        end
    end
    if string.find(ntrStr,";") ~= nil then
        local ntrArr = string.split(ntrStr,";")
        local ntrArrLen = #(ntrArr)
        if ntrArrLen > 0 then
            if dIdx > 0 then
                if dIdx <= ntrArrLen then
                    costStr = ntrArr[dIdx]
                else
                    costStr = ntrArr[ntrArrLen]
                end
            else
                costStr = "0"
            end
        end
    else
        if tonumber(ntrStr) > 0 then
            if dIdx > 0 then
                costStr = ntrStr
            else
                costStr = "0"
            end
        end
    end
    if string.find(costStr,";") ~= nil then
        local costList = string.split(costStr,";")
        local tut = 1
        if serverData ~= nil then
            if serverData["tut"] ~= nil then
                tut = tonumber(serverData["tut"])
            end
            tut = tut + 1
        end
        tut = math.min(tut,table.getn(costList))
        costStr = costList[tut]
    end
    local have = 0
    if skCate == 1 then
        if self.kingRightsData.pm ~= nil then
            have = tonumber(self.kingRightsData.pm)
        end
    else
        if self.kingRightsData.km ~= nil then
            have = tonumber(self.kingRightsData.km)
        end
    end

    cost = tonumber(costStr)

    if serverData ~= nil then
        local tmpSid = tostring(localData["id"])
        if tmpSid == "1501011" and serverData["tut"] ~= nil then
            local stealNum = tonumber(serverData["tut"])
            local datacfg = self:getServerConfigData()
            if datacfg["k8"] ~= nil and datacfg["k9"] ~= nil then
                local k8 = tonumber(datacfg["k8"])
                local k9 = tonumber(datacfg["k9"])
                cost = cost + k8*stealNum
                if cost > k9 then
                    cost = k9
                end
            end
        end
    end
    -- click error code  0 - undefine  1 - can click  2 - not the king 3 - wrong privilige
    local officer = GlobalData:comFunc("getPlayerInfo", 0):getProperty("officer")
    if skRight == "0" then
        return 1,skCate,cost,have
    else
        if string.find(skRight,";") ~= nil then
            local rightArr = string.split(skRight,";")
            for i,v in ipairs(rightArr) do
                if tostring(v) == officer then
                    return 1,skCate,cost,have
                end
            end
            return 3,skCate,cost,have
        else
            if skRight == officer then
                return 1,skCate,cost,have
            end
            return 2,skCate,cost,have
        end
    end
    return 0,skCate,cost,have
end

function KingRightsController:getKingRightsSkillAndState(skillinfo)
    local fIdx = string.find(skillinfo,"_")
    local skillid,state
    if fIdx ~= nil then
        skillid = string.sub(skillinfo, 1, fIdx-1)
        if string.sub(skillinfo, fIdx+1) == "0" then
            state = false
        else
            state = true
        end
    else
        skillid = skillinfo
        state = true
    end

    local skillData = self:getKingRightsSkillCfgById(skillid)
    if skillData then
        self.KingRightsMap[skillid]["canUse"] = state
    end
    return skillid,state
end

function KingRightsController:getKingrightsNeedToRelease(localData,serverData)
    local needValue = 0
    local hasValue = 0
    local donateTable = {}
    if localData ~= nil then
        if localData["costMaterial"] ~= nil then
            needValue = tonumber(localData["costMaterial"])
        end
        if localData["needToRelease"] ~= nil then
            local ntrStr = tostring(localData["needToRelease"])
            if string.find(ntrStr,";") ~= nil then
                donateTable = string.split(ntrStr,";")
            elseif tonumber(ntrStr) > 0  then
                donateTable[1] = ntrStr
            end
        end
    end
    local isValidate = false
    if serverData ~= nil then
        if serverData["hdm"] ~= nil then
            hasValue = tonumber(serverData["hdm"])
        end
        if serverData["et"] ~= nil then
            if tonumber(serverData["et"]) > 0 then
                local ettime = tonumber(serverData["et"]) / 1000
                local nT = getTimeStamp()
                if (ettime - nT) > 0 then
                    isValidate = true
                end
            end
        end
    end
    return needValue,hasValue,donateTable,isValidate
end

return KingRightsController