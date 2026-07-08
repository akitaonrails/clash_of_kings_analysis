-- 世界杯S4控制类，包括协议和数据处理
local DragonWorldCupS4Controller = class("DragonWorldCupS4Controller")
local _DragonWorldCupS4Controller_ = _DragonWorldCupS4Controller_ or nil
local ccud = cc.UserDefault:getInstance()

local buildConfig = {
    [WorldCityType.world_cup_crystal] = {
        pic = "world_cup_crystal_build_image.png",
        extPos = ccp(0, 220),
        scale = 1.5,
        aniJson = "",
        aniAtlas = "",
        aniConfig = {
            ani = "",
            pos = ccp(0, 0),
            scale = 1.0
        }
    },
    [WorldCityType.world_cup_armory] = {
        pic = "world_cup_armory_build_image.png",
        extPos = ccp(-20, 280),
        scale = 1.5,
        aniJson = "",
        aniAtlas = "",
        aniConfig = {
            ani = "",
            pos = ccp(0, 0),
            scale = 1.0
        }
    },
    [WorldCityType.world_cup_training_field] = {
        pic = "world_cup_training_field_build_image.png",
        extPos = ccp(0, 180),
        scale = 1.5,
        aniJson = "",
        aniAtlas = "",
        aniConfig = {
            ani = "",
            pos = ccp(0, 0),
            scale = 1.0
        }
    },
    [WorldCityType.world_cup_supply_point] = {
        pic = "world_cup_supply_point_build_image.png",
        extPos = ccp(-45, 120),
        scale = 1.0,
        aniJson = "",
        aniAtlas = "",
        aniConfig = {
            ani = "",
            pos = ccp(0, 0),
            scale = 1.0
        }
    },
    [WorldCityType.world_cup_blessing_tower] = {
        pic = "world_cup_blessing_tower_build_image.png",
        extPos = ccp(0, 20),
        scale = 0.6,
        aniJson = "",
        aniAtlas = "",
        aniConfig = {
            ani = "",
            pos = ccp(0, 0),
            scale = 1.0
        }
    },
    [WorldCityType.world_cup_medical_tower] = {
        pic = "world_cup_medical_tower_build_image.png",
        extPos = ccp(0, 20),
        scale = 0.7,
        aniJson = "",
        aniAtlas = "",
        aniConfig = {
            ani = "",
            pos = ccp(0, 0),
            scale = 1.0
        }
    },
    [WorldCityType.world_cup_dragon_tower] = {
        pic = "world_cup_dragon_tower_build_image.png",
        extPos = ccp(-55, 95),
        scale = 1.0,
        aniJson = "",
        aniAtlas = "",
        aniConfig = {
            ani = "",
            pos = ccp(0, 0),
            scale = 1.0
        }
    },
    [WorldCityType.world_cup_transferPoint] = {
        pic = "world_cup_transferPoint_build_image.png",
        extPos = ccp(0, 35),
        scale = 0.5,
        aniJson = "",
        aniAtlas = "",
        aniConfig = {
            ani = "",
            pos = ccp(0, 0),
            scale = 1.0
        }
    },
}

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

function DragonWorldCupS4Controller.getInstance()
    if not _DragonWorldCupS4Controller_ then
        _DragonWorldCupS4Controller_ = DragonWorldCupS4Controller.new()
    end
    return _DragonWorldCupS4Controller_
end

function DragonWorldCupS4Controller:ctor()
    self.allPlayerNum = 64 -- 64强（或者8强）
    self:getPlayerConfigNum()
    self.areaInfo = {} -- 冠军场二级界面第一页数据
    self.m_dragonTowerConfig = {}
    self.obNormalItem = ""
    self.obSpecialItem = ""
    self:getObItemConfig()
end

function DragonWorldCupS4Controller:purge()
    self.areaInfo = nil
    self.m_dragonTowerConfig = nil
    self.battleFieldProfession = nil
end

function DragonWorldCupS4Controller:initConfig(dict)
    local tbl = dictToLuaTable(dict)
    if tbl.profession then
        self.battleFieldProfession = atoi(tbl.profession)
    end
end

function DragonWorldCupS4Controller:getSelfAllianceId()
    local allianceId = ""
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local allianceInfo = playerInfo:getProperty("allianceInfo")
    if allianceInfo ~= nil then 
        allianceId = allianceInfo:getProperty("uid")
    end
    return allianceId
end

function DragonWorldCupS4Controller:setAllianceFlag(icon, node, width)
    if icon == "" or icon == nil then
        icon = "Allance_flay"
    end

    icon = icon .. ".png"
    node:removeAllChildren()
    local flag = AllianceFlagPar:call("create", icon)
    flag = tolua.cast(flag, "cc.Node")
    flag:setScale(width/flag:getContentSize().width)
    node:addChild(flag) 
end

function DragonWorldCupS4Controller:requestChampionInfo(page)
    utils.requestServer('worldcup.areaTeams', nil, nil, function ( tbl )
        -- dump( tbl, 'worldcup.areaTeams,,,' , 10)
        if not table.isNilOrEmpty(tbl) then
            self.areaInfo = tbl
            self:getChampionViewByPage(page)
        else 
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
        end
    end )
end

function DragonWorldCupS4Controller:getChampionViewByPage(page)
    local viewTbl = {
        {file="game.dragonWorldCup.S4.Against.S4ChampionAreaView", params={areaInfo=self.areaInfo, page=1}},
        {file="game.dragonWorldCup.S4.Against.S4ChampionNextMatchView", params={page=2}}
    }
    local view = Drequire(viewTbl[page].file):create(viewTbl[page].params)
    PopupViewController:addPopupInView(view)
end

function DragonWorldCupS4Controller:setTabPoint(node, page)
    local basePosX = 50
	local firstPosX = - (3 - 1)/2 * basePosX
	for i=1, 2 do 
		local pointSpr1 = CCLoadSprite:createSprite("DBSE_cp_07.png")
		local pointSpr2 = CCLoadSprite:createSprite("DBSE_cp_06.png")
		pointSpr1:setPosition(cc.p(firstPosX + (i-1)*basePosX, 0))
		pointSpr2:setPosition(cc.p(firstPosX + (i-1)*basePosX, 0))
		node:addChild(pointSpr2)
        node:addChild(pointSpr1)
        pointSpr1:setVisible(page == i)
	end
end

function DragonWorldCupS4Controller:getPageByMove(nowPage, isNext)
    local page = 1
    if isNext then
        page = nowPage + 1 > 2 and 1 or nowPage + 1
    else
        page = nowPage - 1 < 1 and 2 or nowPage - 1
    end
    return page
end

function DragonWorldCupS4Controller:createUIIcon()
    local normalServer = not isCrossServerNow()
    local funOpen = CCCommonUtilsForLua:isFunOpenByKey("worldcup_S4")
    local resOk = DynamicResourceController2:call("checkDynamicResource", "DragonBattleSeasonEight_face")
    if normalServer and funOpen and resOk then
        self:tryCreateIcon()
    end
end

function DragonWorldCupS4Controller:showRuleView()
    CCLoadSprite:call("loadDynamicResourceByName", "worldCup_rule_face")
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    local hasShow = ccud:getBoolForKey(string.format("%s_showS4Rule", PlayerInfoController:getUid()), false)
	if serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL 
    and not hasShow then
        ccud:setBoolForKey(string.format("%s_showS4Rule", PlayerInfoController:getUid()), true)
		local view = Drequire("game.dragonWorldCup.S4.Against.S4RuleView").new()
        PopupViewController:addPopupView(view)
	end
end

function DragonWorldCupS4Controller:getIconConfig()
	return { iconName = "game.dragonWorldCup.S4.DragonWorldCupS4UIEnterIcon", iconType = 6, order = 2 }
end

function DragonWorldCupS4Controller:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function DragonWorldCupS4Controller:getDragonTowerConfig()
    self.m_dragonTowerConfig = {}
    local xmlData =  CCCommonUtilsForLua:getGroupByKey("wag_build_c")
    
    if xmlData then
        for k,v in pairs(xmlData) do
            if atoi(v.type) == WorldCityType.world_cup_dragon_tower then
                local locationArr = string.split(v.location, ";")
                local pos = ccp(atoi(locationArr[1]), atoi(locationArr[2]))
                local index = WorldController:call("getIndexByPoint", pos)
                self.m_dragonTowerConfig[index] = atoi(v.direction)
            end
        end
    end 
end

function DragonWorldCupS4Controller:operationAuthority()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local allianceInfo = playerInfo:getProperty("allianceInfo")
    local rank = allianceInfo:getProperty("rank")
    local authority = rank >= 5
    return authority
end

function DragonWorldCupS4Controller:getAllianceInfo(aname, sid, auid, extTbl)
    local callback = function (data)
        self:showAllianceInfo(data, aname, extTbl)
    end
    local cmd = Drequire("game.RechargeLegend.AllianceRechargeGetAllianceInfoCmd").new(sid, auid, callback)
    cmd:send()
end

function DragonWorldCupS4Controller:showAllianceInfo(data, aname, extTbl) 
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

function DragonWorldCupS4Controller:enterDragonBattle(allianceId, isOb, obItem)
    require("game.dragonWorldCup.DragonWorldCupManager").enterDragonBattle(allianceId, isOb)
end

function DragonWorldCupS4Controller:getBuildNameByType(type)
    local buildName = ""
    local xmlData = CCCommonUtilsForLua:getGroupByKey("wag_build")
    if xmlData then
        for k,v in pairs(xmlData) do
            if atoi(v.type) == type then
                buildName = v.name
            end
        end
    end 
    return buildName
end

function DragonWorldCupS4Controller:getBlessingTowerBuffDes(pointIndex)
    local des = ""
    local xmlData = CCCommonUtilsForLua:getGroupByKey("wag_build_c")

    if xmlData then
        for k,v in pairs(xmlData) do
            if atoi(v.type) == WorldCityType.world_cup_blessing_tower then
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

function DragonWorldCupS4Controller:getGroupStrByIndex(index)
    local tblGroup = {"A", "B", "C", "D", "E", "F", "G", "H"}
    return tblGroup[atoi(index)] or ""
end

function DragonWorldCupS4Controller:getObItemConfig()
    self.obNormalItem = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "worldcup_S4", "k9") or "211428"
    self.obSpecialItem = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "worldcup_S4", "k10") or "211186"
end

function DragonWorldCupS4Controller:getPlayerConfigNum()
    local num = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "worldcup_S4", "k8")) or 8
    self.allPlayerNum = num * 8
end

function DragonWorldCupS4Controller:flyBuffChangeHint(dict)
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

function DragonWorldCupS4Controller:openRoundRewardView()
    local view = Drequire("game.dragonBattle.DragonBattleRewardView"):create({index=3})
	if view then
		PopupViewController:addPopupInView(view)
	end
end

function DragonWorldCupS4Controller:getBuildConfig()
    return buildConfig
end

return DragonWorldCupS4Controller
