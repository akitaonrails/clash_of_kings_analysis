-- 巨龙s8控制类，包括协议和数据处理
local DragonBattleS8Controller = class("DragonBattleS8Controller")
local _DragonBattleS8Controller_ = _DragonBattleS8Controller_ or nil

local DragonBattleS8EnterCommand = class("DragonBattleS8EnterCommand", LuaCommandBase)
function DragonBattleS8EnterCommand:create(cmdStr, allianceId, isOb)
    local ret = DragonBattleS8EnterCommand.new()
    ret:initWithName(cmdStr)
    ret:putParam("allianceId", CCString:create(allianceId))
    ret:putParam("isOb", CCBool:create(isOb))
    ret.cmdStr = cmdStr
    return ret
end

function DragonBattleS8EnterCommand:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= self.cmdStr then
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    local tbl = dictToLuaTable(params)  
    GameController:call("removeWaitInterface")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
    end
    
    SceneController:call("setChangeSceneType", BattleChangeType.Dragon)
    GameController:call("crossServerHandler", params, true)
    return true
end

function DragonBattleS8Controller.getInstance()
    if not _DragonBattleS8Controller_ then
        _DragonBattleS8Controller_ = DragonBattleS8Controller.new()
    end
    return _DragonBattleS8Controller_
end

function DragonBattleS8Controller:ctor()
    self.allPlayerNum = 64 -- 64强（或者8强）
    self:getPlayerConfigNum()
    self.m_gloryRankConfig = {} -- 荣耀排行配置
    self.m_gloryRankData = {} -- 荣耀排行数据
    self.m_dragonPreRankData = {} -- 巨龙排行数据
    self.m_seededConfig = {} -- 种子战队
    self.champion = 0 -- 玩家本身是哪个组的，0-普通组，1-冠军组
    self.areaInfo = {} -- 冠军场二级界面第一页数据
    self.selfRankInfo = {}  -- 巨龙榜自己联盟排名数据
    self.s8Rank = 0 -- 淘汰赛排名，有排名表示被淘汰了
    self.groupNum = 8 -- 64强分8组（或者8强分4组）
    self.matchTimeArr = {} -- 每个组比赛开始时间
    self.m_dragonTowerConfig = {}
    self.obNormalItem = ""
    self.obSpecialItem = ""
    self:getObItemConfig()
    self:getGloryRankConfig()
    self:getGroupConfigNum()
    self:getMatchTimeArr()
end

function DragonBattleS8Controller:purge()
    self.m_gloryRankConfig = nil
    self.m_gloryRankData = nil
    self.m_dragonPreRankData = nil
    self.areaInfo = nil
    self.matchTimeArr = nil
    self.m_dragonTowerConfig = nil
    self.m_seededConfig = nil
end

function DragonBattleS8Controller:getGloryRankConfig()
    self.m_gloryRankConfig = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("wa_ranks8")
    if xmlData then
        for k,v in pairs(xmlData) do
            v.hasGotData = false
            local oneData = v
            table.insert( self.m_gloryRankConfig, #self.m_gloryRankConfig + 1, oneData )
        end
    end
    table.sort( self.m_gloryRankConfig, function(a, b) return atoi(a.min_A) < atoi(b.min_A) end )
end

function DragonBattleS8Controller:resetGloryRankConfig()
    for k,v in ipairs(self.m_gloryRankConfig) do
        v.hasGotData = false
    end
    self.m_gloryRankData = {}
end

function DragonBattleS8Controller:getGloryRankParam(id)
    local param, hasGotData = "", false
    for k, v in ipairs(self.m_gloryRankConfig) do
        if v.id == id then
            hasGotData = v.hasGotData
            param = string.format( "%d|%d", atoi(v.min_A)-1, atoi(v.max_A) - atoi(v.min_A)+ 1)
        end
    end
    return param, hasGotData
end

function DragonBattleS8Controller:setGloryRankData(tbl, id)
    for k, v in ipairs(self.m_gloryRankConfig) do
        if v.id == id then
            v.hasGotData = true
        end
    end
    if tbl.rank then
        for k, v in ipairs(tbl.rank) do
            self.m_gloryRankData[v.allianceId] = v
        end
    end
end

function DragonBattleS8Controller:getGloryRankDataById(id, isShow)
    local gloryRankCombineData = {}
    for k, v in ipairs(self.m_gloryRankConfig) do
        v.showType = 0 -- 荣耀榜文本cell
        v.hasShow = false
        table.insert( gloryRankCombineData, #gloryRankCombineData + 1, v )
        if isShow and v.id == id then
            v.hasShow = isShow
            for _, vv in pairs(self.m_gloryRankData) do
                if atoi(v.min_A) <= atoi(vv.rankNum) 
                and atoi(v.max_A) >= atoi(vv.rankNum) then
                    vv.showType = 1 -- 荣耀榜信息cell
                    vv.id = v.id
                    table.insert( gloryRankCombineData, #gloryRankCombineData + 1, vv)
                end
            end
        end
    end
    table.sort(gloryRankCombineData, function(a, b) 
        if a.id == b.id then
            return atoi(a.rankNum) < atoi(b.rankNum) 
        else
            return atoi(a.id) < atoi(b.id) 
        end
    end )
    return gloryRankCombineData
end

function DragonBattleS8Controller:getSelfGloryRankData()
    local uid = self:getSelfAllianceId()
    local gloryRankData = nil
    if uid == "" then
        return gloryRankData
    end
    if self.m_gloryRankData[uid] then
        gloryRankData = self.m_gloryRankData[uid]
    end
    return gloryRankData
end

function DragonBattleS8Controller:getSelfAllianceId()
    local allianceId = ""
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local allianceInfo = playerInfo:getProperty("allianceInfo")
    if allianceInfo ~= nil then 
        allianceId = allianceInfo:getProperty("uid")
    end
    return allianceId
end

function DragonBattleS8Controller:getGloryDataByRank(rank)
    local data = nil
    for k, v in pairs (self.m_gloryRankConfig) do
        if atoi(v.min_A) <= rank and atoi(v.max_A) > rank then
            data = v
        end
    end
    return data
end

function DragonBattleS8Controller:setDragonPreRankData(tbl)
    if tbl.rank then
        for k, v in ipairs (tbl.rank) do
            v.showType = 2 -- 巨龙榜信息 cell
            self.m_dragonPreRankData[v.uid] = v
        end
    end
    if tbl.seededConfig then
        local temp = string.split(tbl.seededConfig, "|") or {}
        for index, value in ipairs(temp) do
            if not string.isNilOrEmpty(value) then
                local seededTbl = string.split(value,";")
                self.m_seededConfig[index] = seededTbl
            end
        end
    end
end

function DragonBattleS8Controller:getDragonRankTabData(type, view)
    local tabData = {}
    for k, v in pairs (self.m_dragonPreRankData or {}) do
        v.view = view
        if type == 0 then -- 巨龙榜总榜
            table.insert( tabData, #tabData + 1, v)
        elseif type == 1 then -- 巨龙榜前64名
            if atoi(v.rank) <= self.allPlayerNum then
                table.insert( tabData, #tabData + 1, v)
            end
        else -- 巨龙榜64名之后
            if atoi(v.rank) > self.allPlayerNum then
                table.insert( tabData, #tabData + 1, v)
            end
        end
    end
    table.sort( tabData, function(a, b) return atoi(a.rank) < atoi(b.rank) end )
    return tabData
end

function DragonBattleS8Controller:resetDragonRankData()
    self.m_dragonPreRankData = {}
end

function DragonBattleS8Controller:setSelfRankData(tbl)
    if tbl.selfrank then
        self.selfRankInfo = tbl.selfrank
    end
end

function DragonBattleS8Controller:getSeedTypeByRank(allianceId)
    if table.isNilOrEmpty(self.m_seededConfig) then
        return nil
    end
    local dragonBattleState = ActivityController.getInstance():getProperty("dragonBattleState")
    if dragonBattleState == DragonBattleState.rank_apply then
        return nil
    end

    for key, arr in pairs(self.m_seededConfig) do
        local findItem = table.find(arr, function(cur)
            return cur == allianceId
        end)
        if findItem then
            return key
        end
    end
    return nil
end

function DragonBattleS8Controller:setAllianceFlag(icon, node, width, callBackParams)
    if icon == "" or icon == nil then
        icon = "Allance_flay"
    end

    icon = icon .. ".png"
    node:removeAllChildren()
    local flag = AllianceFlagPar:call("create", icon)
    flag = tolua.cast(flag, "cc.Node")
    local scaleNum = width/flag:getContentSize().width
    flag:setScale(scaleNum)
    node:addChild(flag) 

    if callBackParams then
        --创建button
		local touchBtn = cc.ControlButton:create()
        local size = flag:getContentSize()
		touchBtn:setPreferredSize(cc.size(size.width * scaleNum, size.height * scaleNum))
		node:addChild(touchBtn)
		touchBtn:setTag(callBackParams.index)
		touchBtn:addHandleOfControlEvent(function(pSender, event) callBackParams.cbfun(pSender, event) end, CCControlEventTouchUpInside)
    end
end

function DragonBattleS8Controller:requestChampionInfo(page, cType, rank, showChampionLb)
    self.s8Rank = rank
    local params = nil
    if atoi(cType) > 0 then
        params = {{"type",CCInteger:create(cType)}}
    end
    utils.requestServer('dragonBattle8.championInfo', params, nil, function ( tbl )
        -- dump( tbl, 'dragonBattle8.championInfo,,,' , 10)
        
        self.champion = atoi(tbl.champion)
        if not table.isNilOrEmpty(tbl.groupInfo) then
            tbl.groupInfo.championTip = showChampionLb or false
            local view = Drequire("game.dragonBattle.S11.DragonBattleS11ChampionView"):create(tbl)
            PopupViewController:addPopupInView(view)
        elseif not table.isNilOrEmpty(tbl.areaInfo) then
            self.areaInfo = tbl.areaInfo
            self:getChampionViewByPage(page, atoi(tbl.areaInfo.state))
        else 
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
        end
    end )
end

function DragonBattleS8Controller:getChampionViewByPage(page, state)
    local viewTbl = {
        -- {file="game.dragonBattle.S8.DragonBattleS8ChampionAreaView", params={areaInfo=self.areaInfo, page=1, state=state}}, --S8冠军场淘汰赛32强
        {file="game.dragonBattle.S11.DragonBattleS11ChampionAreaView", params={areaInfo=self.areaInfo, page=1, state=state}},
        {file="game.dragonBattle.S8.DragonBattleS8ChampionWinLoseGroupView", params={page=2, state=state}},
        {file="game.dragonBattle.S8.DragonBattleS8ChampionNextMatchView", params={page=3, state=state}},
        {file="game.dragonBattle.S11.DragonBattleS11DrawView", params={areaInfo=self.areaInfo, page=4, state=state}},
    }
    local view = Drequire(viewTbl[page].file):create(viewTbl[page].params)
    if page == 1 or page == 4 then
        PopupViewController:addPopupView(view)
    else
        PopupViewController:addPopupInView(view)
    end
end

function DragonBattleS8Controller:setTabPoint(node, page)
    local basePosX = 50
	local firstPosX = - (3 - 1)/2 * basePosX
	for i=1, 3 do 
		local pointSpr1 = CCLoadSprite:createSprite("DBSE_cp_07.png")
		local pointSpr2 = CCLoadSprite:createSprite("DBSE_cp_06.png")
		pointSpr1:setPosition(cc.p(firstPosX + (i-1)*basePosX, 0))
		pointSpr2:setPosition(cc.p(firstPosX + (i-1)*basePosX, 0))
		node:addChild(pointSpr2)
        node:addChild(pointSpr1)
        pointSpr1:setVisible(page == i)
	end
end

function DragonBattleS8Controller:getPageByMove(nowPage, isNext)
    local page = 1
    if isNext then
        page = nowPage + 1 > 3 and 1 or nowPage + 1
    else
        page = nowPage - 1 < 1 and 3 or nowPage - 1
    end
    return page
end

function DragonBattleS8Controller:getRankRefreshTime()
    local k1 = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_S8", "k1")) or 0
    return k1
end

function DragonBattleS8Controller:getPlayerConfigNum()
    self.allPlayerNum = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_S8", "k2")) or 64
end

function DragonBattleS8Controller:getGroupConfigNum()
    self.groupNum = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_S8", "k3")) or 8
end

function DragonBattleS8Controller:createUIIcon()
    local normalServer = not isCrossServerNow()
    local funOpen = CCCommonUtilsForLua:isFunOpenByKey("dragon_S8")
    local resOk = DynamicResourceController2:call("checkDynamicResource", "DragonBattleSeasonEight_face")
    if normalServer and funOpen and resOk and FunOpenController:isShow("ui_dragons8") then
        self:tryCreateIcon()
    end
end

function DragonBattleS8Controller:getIconConfig()
	return { iconName = "game.dragonBattle.S8.DragonBattleUIEnterIcon", iconType = 6, order = 2 }
end

function DragonBattleS8Controller:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function DragonBattleS8Controller:getDragonTowerConfig()
    self.m_dragonTowerConfig = {}
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    local xmlData = nil
    local showType = WorldCityType.DragonTower 
    if serverType == ServerType.SERVER_DRAGON_BATTLE then
        xmlData = CCCommonUtilsForLua:getGroupByKey("wa_build_c")
    else
        showType = WorldCityType.world_cup_dragon_tower 
        xmlData = CCCommonUtilsForLua:getGroupByKey("wag_build_c")
    end
    
    if xmlData then
        for k,v in pairs(xmlData) do
            if atoi(v.type) == showType then
                local locationArr = string.split(v.location, ";")
                local pos = ccp(atoi(locationArr[1]), atoi(locationArr[2]))
                local index = WorldController:call("getIndexByPoint", pos)
                self.m_dragonTowerConfig[index] = atoi(v.direction)
            end
        end
    end 
end

function DragonBattleS8Controller:operationAuthority(minRank)
    if not minRank then minRank = 5 end
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local allianceInfo = playerInfo:getProperty("allianceInfo")
    local rank = allianceInfo:getProperty("rank")
    local authority = rank >= minRank
    return authority
end

function DragonBattleS8Controller:getAllianceInfo(aname, sid, auid, extTbl)
    local callback = function (data)
        self:showAllianceInfo(data, aname, extTbl)
    end
    local cmd = Drequire("game.RechargeLegend.AllianceRechargeGetAllianceInfoCmd").new(sid, auid, callback)
    cmd:send()
end

function DragonBattleS8Controller:showAllianceInfo(data, aname, extTbl) 
    local dicAllianceTable = data
    local dicAlliance = luaToDict(dicAllianceTable)
    local alliance = AllianceInfo:call("create")
    alliance:call("updateAllianceInfo", dicAlliance)
    if alliance:getProperty("name") == aname  then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("CheckAllianceInfoView"), "name")
        dict:setObject(alliance, "AllianceInfo") 
        LuaController:call("openPopViewInLua", dict)

        if not table.isNilOrEmpty(extTbl) then
            local extDict = CCDictionary:create()
            extDict:setObject(CCString:create(extTbl.winNum), "winNum")
            extDict:setObject(CCString:create(extTbl.rankNum), "rankNum")
            extDict:setObject(CCString:create(extTbl.group), "group")
            extDict:setObject(CCString:create(extTbl.itemNum), "itemNum")
            postNotification("MsgDragonBattleS8AllianceInfo", extDict)
        end
    end
end

function DragonBattleS8Controller:getGroupStrByIndex(index)
    local tblGroup = {"A", "B", "C", "D", "E", "F", "G", "H"}
    return tblGroup[atoi(index)] or ""
end

function DragonBattleS8Controller:getMatchTimeArr()
    local k8 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_S8", "k8")
    self.matchTimeArr = string.split(k8, ";")
end

function DragonBattleS8Controller:getMatchTimeStr(group)
    local timeStr = ""
    if self.matchTimeArr[atoi(group)] then
        local time = atoi(self.matchTimeArr[atoi(group)])
        timeStr = string.format( "%d:00-%d:00",time*2, (time+1)*2)
    end
    return timeStr
end

function DragonBattleS8Controller:enterDragonBattle(allianceId, isOb, obItem)
    if allianceId then
        self:sendCmdEnterBattle(allianceId, isOb, obItem)
    else
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        local selfAllianceId = playerInfo:call("getAllianceId")
        if selfAllianceId then
            self:sendCmdEnterBattle(selfAllianceId, isOb)
        else
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("133032"))
        end
    end
end

function DragonBattleS8Controller:sendCmdEnterBattle(allianceId, isOb, obItem)
    if DynamicResourceController2:call("checkDynamicResource", "dragon_map") and DynamicResourceController2:call("checkDynamicResource", "dragonGlobal") then 
        local cmdStr = isOb and 'dragonBattle8.obChampion' or 'dragon.battle.enter'

        local function enterBattle(  )
            local cmd = DragonBattleS8EnterCommand:create(cmdStr, allianceId, isOb)
            cmd:send()
            GameController:call("showWaitInterface")
        end

        if isOb then
            local info = ToolController:call("getToolInfoByIdForLua", atoi(obItem))
            if info:call("getCNT") <= 0 then
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100165"))
                return
            end
            local str = _lang_2("140366", info:call("getName"), tostring(info:call("getCNT")))
            YesNoDialogExp(nil, str, enterBattle, {ccbi="DragonBattleS11YesNoDialog.ccbi",oneBtnOK = true})
         else
            enterBattle()
        end
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("140218"), 3, 0, true)
    end
end

function DragonBattleS8Controller:getBuildNameByType(type)
    local buildName = ""
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    local xmlData = nil
    if serverType == ServerType.SERVER_DRAGON_BATTLE then
        xmlData = CCCommonUtilsForLua:getGroupByKey("wa_build")
    else
        xmlData = CCCommonUtilsForLua:getGroupByKey("wag_build")
    end
    
    for k,v in pairs(xmlData or {}) do
        if atoi(v.type) == type then
            buildName = v.name
            break
        end
    end

    return buildName
end

function DragonBattleS8Controller:getBlessingTowerBuffDes(pointIndex)
    local des = ""
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    local xmlData = nil
    if serverType == ServerType.SERVER_DRAGON_BATTLE then
        xmlData = CCCommonUtilsForLua:getGroupByKey("wa_build_c")
    else
        xmlData = CCCommonUtilsForLua:getGroupByKey("wag_build_c")
    end
    
    if xmlData then
        for k,v in pairs(xmlData) do
            if atoi(v.type) == WorldCityType.BessingTower then
                local locationArr = string.split(v.location, ";")
                local pos = ccp(atoi(locationArr[1]), atoi(locationArr[2]))
                local index = WorldController:call("getIndexByPoint", pos)
                if pointIndex == index then
                    local effect = v.effect or ""
                    local effectVec = string.split(effect, "|")
                    for _, vv in ipairs(effectVec) do
                        local tbl = string.split(vv, ";")
                        if sizen(tbl) >=3 then
                            des = des .. "\n" .. getLang(tbl[1], tbl[2])
                        end  
                    end
                end
            end
        end
    end 
    return des
end

function DragonBattleS8Controller:getObItemConfig()
    self.obNormalItem = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_S8", "k9") or "211428"
    self.obSpecialItem = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_S8", "k10") or "211186"
end

function DragonBattleS8Controller:flyBuffChangeHint(dict)
    local tbl = dictToLuaTable(dict)
    if not table.isNilOrEmpty(tbl) then
        local pointId = atoi(tbl.pointId)
        local point = WorldController:call("getPointByIndex", pointId)
        local ownerName = tbl.ownerName or ""
        local type = atoi(tbl.type) -- 1、被人打了 2、自己开关 3、占领成功
        local switch = atoi(tbl.switch)
        local str1 = ""
        if type == 1 then
            str1 = getLang("10200565", ownerName, string.format( "(%d,%d)", point.x, point.y ))
        elseif type == 2 then
            local str2 = switch == 1 and "10200566" or "10200567"
            str1 = getLang(str2, ownerName, string.format( "(%d,%d)", point.x, point.y ))
        elseif type == 3 then
            str1 = getLang("10200568", ownerName, string.format( "(%d,%d)", point.x, point.y ))
        end
        CCCommonUtilsForLua:call("flyHint", "", "", str1, 3, 2, false, 0.8)
    end
end

function DragonBattleS8Controller:openRewardView(tabIdx)
    -- local view = Drequire("game.dragonBattle.S8.DragonBattleS8RoundRewardView"):create()
	-- PopupViewController:addPopupInView(view)
    if not tabIdx then tabIdx = 1 end
    local view = Drequire("game.dragonBattle.DragonBattleRewardView"):create({index=tabIdx})
	if view then
		PopupViewController:addPopupInView(view)
	end
end

function DragonBattleS8Controller:openRoundRewardView()
    self:openRewardView(3)
end

function DragonBattleS8Controller:gotoDragonBPView()
    local params = {}
    params.firstViewKey = "integrateDragonBP"
    local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create(params)
    PopupViewController:addPopupInView(view)
end

function DragonBattleS8Controller:getS8RewardNumConfig()
    local k14 = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_S8", "k14")) or 1
    local k15 = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_S8", "k15")) or 1
    local k16 = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_S8", "k16")) or 35
    return k14, k15, k16
end

function DragonBattleS8Controller:getS8BeginTime()
    local k17 = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_S8", "k17"))
    return k17
end

function DragonBattleS8Controller:getS8WinAndLoseReward()
    local k18 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_S8", "k18")
    return k18
end

function DragonBattleS8Controller:getBattleReward(resultType)
    local rwStr = self:getS8WinAndLoseReward()
    local tbl = string.split(rwStr, ";")
    local function doRefresh(rwdData)
        postNotification("MsgDragonBattleGetReward", rwdData)
    end
    XEvtTimer:getRewardById(tbl[resultType], function(rwdData)
        doRefresh(rwdData)
    end)
    
end

function DragonBattleS8Controller:getS8EnterMinDays()
    local k20 = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_S8", "k20"))
    return k20
end

function DragonBattleS8Controller:checkEnterMinDays() 
	local minDays = self:getS8EnterMinDays()
    local now = GlobalData:call("getTimeStamp")
    local gap = now - GlobalData:call("shared"):getProperty("serverOpenTimeForUser")
    gap = gap / 86400 
    if gap >= minDays then
        return true,minDays
    end

    return false,minDays
end

function DragonBattleS8Controller:checkIsSelfAlliance(tbl, selfAllianceId)
	for k, v in ipairs(tbl.team or {}) do
		if selfAllianceId == v.allianceId then
			return true
		end
	end
	return false
end

return DragonBattleS8Controller
