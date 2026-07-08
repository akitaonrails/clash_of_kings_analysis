-------------------------------------------- 中立地带全局函数 --------------------------------------------
function getNeutralLandEffect(effectId)
    local effectTable = NeutralLandManager.m_effect
    local ret = 0
    if effectTable == nil then
        return ret
    end

    if table_is_empty(effectTable) then
        return ret
    end
    
    if effectTable ~= nil then
        for i=1,#effectTable do
            if effectTable[i].id ~= nil and tonumber(effectTable[i].id) == tonumber(effectId) then
                ret = tonumber(effectTable[i].value)
                MyPrint("getNeutralLandEffect ret is "..tostring(ret))
                break
            end
        end
    end
    return ret
end
-------------------------------------------- 中立地带全局函数 --------------------------------------------
NeutralLandState = { -- 奇迹状态
    NeutralLandInit = 0, -- 初始
    NeutralLandPreFight = 1, -- 刷新争夺
    NeutralLandFight = 2, -- 争夺
    NeutralLandPreCarry = 3, -- 刷新采集
    NeutralLandCarry = 4 -- 采集
}

NeutralLandManager = NeutralLandManager or {}
local KingdomMiracleManager = require("game.KingdomMiracle.KingdomMiracleManager")
-------------------------------------------- 离开中立地带协议 --------------------------------------------
local NEUTRALLAND_LEAVE_COMMAND = "neutral.leave"
local NeutralLandLeaveCommand = class("NeutralLandLeaveCommand", LuaCommandBase)

function NeutralLandLeaveCommand.create()
    local ret = NeutralLandLeaveCommand.new()
    ret:initWithName(NEUTRALLAND_LEAVE_COMMAND)
    return ret
end

function NeutralLandLeaveCommand:handleReceive(dict)
    MyPrint("NeutralLandLeaveCommand handleReceive")
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= NEUTRALLAND_LEAVE_COMMAND then
        MyPrint("NeutralLandLeaveCommand cmdname is nil")
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        MyPrint("NeutralLandLeaveCommand params is nil")
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    MyPrint("params", params)
    local tbl = dictToLuaTable(params)   
    dump(tbl,"NeutralLandLeaveCommand tbl")
    GameController:call("removeWaitInterface")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
    end
    SceneController:call("setChangeSceneType", BattleChangeType.OwnServer)
    GameController:call("crossServerHandler", params, true)
    return true
end
-------------------------------------------- 离开中立地带协议 --------------------------------------------
-------------------------------------------- 进入中立地带协议 --------------------------------------------
local NEUTRALLAND_ENTER_COMMAND = "neutral.enter"
local NeutralLandEnterCommand = class("NeutralLandEnterCommand", LuaCommandBase)

function NeutralLandEnterCommand.create(serverId)
    local ret = NeutralLandEnterCommand.new()
    ret:putParam("neutralServerId", CCInteger:create(serverId))
    ret:initWithName(NEUTRALLAND_ENTER_COMMAND)
    ret.serverId = serverId
    return ret
end

function NeutralLandEnterCommand:handleReceive(dict)
	MyPrint("NeutralLandEnterCommand handleReceive")
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= NEUTRALLAND_ENTER_COMMAND then
    	MyPrint("NeutralLandEnterCommand cmdname is nil")
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        MyPrint("NeutralLandEnterCommand params is nil")
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    MyPrint("params", params)
    local tbl = dictToLuaTable(params)   
    dump(tbl,"NeutralLandEnterCommand tbl")
    GameController:call("removeWaitInterface")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        if tbl.errorCode == "165213" or tbl.errorCode == "165181" then --消耗采集卡
            local view = Drequire("game.NeutralLand.NeutralLandCostCollectCardView").create(self.serverId)
            PopupViewController:addPopupView(view)	
        else
            LuaController:flyHint("", "", getLang(tbl.errorCode))
        end
        return true
    end
    SceneController:call("setChangeSceneType", BattleChangeType.Vein)
    GameController:call("crossServerHandler", params, true)
    return true
end
-------------------------------------------- 进入中立地带协议 --------------------------------------------

------------------------------------------ 查看中立地带哨塔协议 -------------------------------------------
local NEUTRALLAND_TOWER_DETAIL_COMMAND = "neutral.kingdom.tower.info"
local NeutralLandTowerDetailCommand = class("NeutralLandTowerDetailCommand", LuaCommandBase)

function NeutralLandTowerDetailCommand.create(worldId, towerUuid)
    local ret = NeutralLandTowerDetailCommand.new()
    ret:putParam("worldid", CCInteger:create(worldId))
    ret:putParam("uuid", CCString:create(towerUuid))
    ret:initWithName(NEUTRALLAND_TOWER_DETAIL_COMMAND)
    return ret
end

function NeutralLandTowerDetailCommand:handleReceive(dict)
    MyPrint("NeutralLandTowerDetailCommand handleReceive")
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= NEUTRALLAND_TOWER_DETAIL_COMMAND then
        MyPrint("NeutralLandTowerDetailCommand cmdname is nil")
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        MyPrint("NeutralLandTowerDetailCommand params is nil")
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    MyPrint("params", params)
    local tbl = dictToLuaTable(params)   
    dump(tbl,"NeutralLandTowerDetailCommand tbl")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
    end

    CCSafeNotificationCenter:call("postNotification", "neutraltower_get_data", params)
    return true
end
------------------------------------------ 查看中立地带哨塔协议 -------------------------------------------

---------------------------设置争夺时间 Start ---------------------------
ActivityNeutralKingdomSetFightTimeCmd = class("ActivityNeutralKingdomSetFightTimeCmd", LuaCommandBase)
function ActivityNeutralKingdomSetFightTimeCmd.create(stage)
    local ret = ActivityNeutralKingdomSetFightTimeCmd.new()
    ret:initWithName("neutral.choose.openstage")
    ret:putParam("stage", CCInteger:create(stage))
    return ret
end

function ActivityNeutralKingdomSetFightTimeCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    -- Dprint("ActivityNeutralKingdomSetFightTimeCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end

    -- 提示成功
    CCCommonUtilsForLua:call("flyHint", "", "", _lang("9201280"))

    local cmd = ActivityNeutralKingdomCmd:create()
    cmd:send()
    
    return true
end
--------------------------- 信息 End ---------------------------

function NeutralLandManager.initData(params, dataConfig)
    --MyPrint("NeutralLandManager.initData", params)
    
    if NeutralLandManager.m_curLoad == nil then
        NeutralLandManager.m_curLoad = 0
    end
    if NeutralLandManager.m_addLoad == nil then
        NeutralLandManager.m_addLoad = 0
    end
    if NeutralLandManager.m_effect == nil then
        NeutralLandManager.m_effect = {}
    end
    if NeutralLandManager.m_state == nil then
        NeutralLandManager.m_state = NeutralLandState.NeutralLandInit
    end
    if NeutralLandManager.m_miracleDef == nil then
        NeutralLandManager.m_miracleDef = 0
    end
    if NeutralLandManager.m_miracleState == nil then
        NeutralLandManager.m_miracleState = KingdomMiracleState.Protecting
    end
    if NeutralLandManager.m_miracleMaxDef == nil then
        NeutralLandManager.m_miracleMaxDef = 0
    end
    if NeutralLandManager.m_miracleSpeed == nil then
        NeutralLandManager.m_miracleSpeed = 0
    end
    if NeutralLandManager.m_miracleStartTime == nil then
        NeutralLandManager.m_miracleStartTime = 0
    end
    if NeutralLandManager.m_miracleUpdateTime == nil then
        NeutralLandManager.m_miracleUpdateTime = 0
    end
    if NeutralLandManager.m_neutralEnterCD == nil then
        NeutralLandManager.m_neutralEnterCD = 0 -- 进入中立地带的CD时间 秒为单位
    end
    NeutralLandManager.refreshData(params, dataConfig)
end

function NeutralLandManager.refreshData(params, dataConfig)
	--MyPrint("NeutralLandManager.refreshData", params)
	if params == nil then
        return
    end

    local neutralload = params:objectForKey("neutralload")
    if neutralload ~= nil then
        NeutralLandManager.m_curLoad = tonumber(params:valueForKey("neutralload"):getCString())
        --MyPrint("NeutralLandManager.refreshData m_curLoad is ",NeutralLandManager.m_curLoad)
    end

    local addload = params:objectForKey("addiload") 
    if addload ~= nil then
    	NeutralLandManager.m_addLoad = tonumber(params:valueForKey("addiload"):getCString())
        --MyPrint("NeutralLandManager.refreshData m_addLoad is ",NeutralLandManager.m_addLoad)
    end

    local neutralstate = params:objectForKey("neutralstate")
    if neutralstate ~= nil then
        NeutralLandManager.m_state = tonumber(params:valueForKey("neutralstate"):getCString())
        --MyPrint("NeutralLandManager.refreshData neutralstate is ",NeutralLandManager.m_state)
    end

    local effecttbl = params:objectForKey("neutralbufflist")
    if effecttbl ~= nil then
        effecttbl = tolua.cast(effecttbl, "CCArray")
        if effecttbl ~= nil then
            effecttbl = arrayToLuaTable(effecttbl)
            if effecttbl ~= nil and type(effecttbl) == "table" then
                NeutralLandManager.m_effect = clone(effecttbl)
                dump(NeutralLandManager.m_effect, "NeutralLandManager.refreshData m_effect is")
            end
        end
    end

    local miraclemaxdef = params:objectForKey("miraclemaxdef")
    if miraclemaxdef ~= nil then
        NeutralLandManager.m_miracleMaxDef = tonumber(params:valueForKey("miraclemaxdef"):getCString())
        --MyPrint("NeutralLandManager.refreshData miraclemaxdef is ",NeutralLandManager.m_miracleMaxDef)
    end

    local miraclecurdef = params:objectForKey("miraclecurdef")
    if miraclecurdef ~= nil then
        NeutralLandManager.m_miracleDef = tonumber(params:valueForKey("miraclecurdef"):getCString())
        --MyPrint("NeutralLandManager.refreshData miraclecurdef is ",NeutralLandManager.m_miracleDef)
    end

    local miraclestate = params:objectForKey("miraclestate")
    if miraclestate ~= nil then
        NeutralLandManager.m_miracleState = tonumber(params:valueForKey("miraclestate"):getCString())
        --MyPrint("NeutralLandManager.refreshData miraclestate is ",NeutralLandManager.m_miracleState)
    end

    local miraclespeed = params:objectForKey("miraclespeed")
    if miraclespeed ~= nil then
        NeutralLandManager.m_miracleSpeed = tonumber(params:valueForKey("miraclespeed"):getCString())
        --MyPrint("NeutralLandManager.refreshData miraclespeed is ",NeutralLandManager.m_miracleSpeed)
    end

    local starttime = params:objectForKey("miraclestarttime")
    if starttime ~= nil then
        NeutralLandManager.m_miracleStartTime = tonumber(params:valueForKey("miraclestarttime"):getCString()) / 1000
        --MyPrint("NeutralLandManager.refreshData starttime is ",NeutralLandManager.m_miracleStartTime)
    end 

    local updatetime = params:objectForKey("miracleupdatetime")
    if updatetime ~= nil then
        NeutralLandManager.m_miracleUpdateTime = tonumber(params:valueForKey("miracleupdatetime"):getCString()) / 1000
        --MyPrint("NeutralLandManager.refreshData updatetime is ",NeutralLandManager.m_miracleUpdateTime)
    end 

    if dataConfig ~= nil then
        local neutral_CD_time = dataConfig:objectForKey("neutral_CD_time")
        if neutral_CD_time ~= nil then
            NeutralLandManager.m_neutralEnterCD = tonumber(dataConfig:valueForKey("neutral_CD_time"):getCString())
            --MyPrint("NeutralLandManager.refreshData neutralEnterCD is ",NeutralLandManager.m_neutralEnterCD)
        end
    end
end

function NeutralLandManager.refreshMiracleData(params)
    local maxdef = params:objectForKey("maxdef")
    if maxdef ~= nil then
        NeutralLandManager.m_miracleMaxDef = tonumber(params:valueForKey("maxdef"):getCString())
        MyPrint("NeutralLandManager.refreshData maxdef is ",NeutralLandManager.m_miracleMaxDef)
    end

    local curdef = params:objectForKey("curdef")
    if curdef ~= nil then
        NeutralLandManager.m_miracleDef = tonumber(params:valueForKey("curdef"):getCString())
        MyPrint("NeutralLandManager.refreshData curdef is ",NeutralLandManager.m_miracleDef)
    end

    local state = params:objectForKey("state")
    if state ~= nil then
        NeutralLandManager.m_miracleState = tonumber(params:valueForKey("state"):getCString())
        MyPrint("NeutralLandManager.refreshData state is ",NeutralLandManager.m_miracleState)
    end

    local speed = params:objectForKey("speed")
    if speed ~= nil then
        NeutralLandManager.m_miracleSpeed = tonumber(params:valueForKey("speed"):getCString())
        MyPrint("NeutralLandManager.refreshData speed is ",NeutralLandManager.m_miracleSpeed)
    end 

    local starttime = params:objectForKey("starttime")
    if starttime ~= nil then
        NeutralLandManager.m_miracleStartTime = tonumber(params:valueForKey("starttime"):getCString()) / 1000
        MyPrint("NeutralLandManager.refreshData starttime is ",NeutralLandManager.m_miracleStartTime)
    end 

    local updatetime = params:objectForKey("updatetime")
    if updatetime ~= nil then
        NeutralLandManager.m_miracleUpdateTime = tonumber(params:valueForKey("updatetime"):getCString()) / 1000
        MyPrint("NeutralLandManager.refreshData updatetime is ",NeutralLandManager.m_miracleUpdateTime)
    end 
end

function NeutralLandManager.leaveNeutralLand()
    local NeutralLandLeaveCommand = NeutralLandLeaveCommand.create()
    NeutralLandLeaveCommand:send()
    GameController:call("showWaitInterface")
end

function NeutralLandManager.enterNeutralLand(serverId)
    if GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId") ~= -1 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("115869"))
        return
    else
        local NeutralLandEnterCommand = NeutralLandEnterCommand.create(serverId)
        NeutralLandEnterCommand:send()
        GameController:call("showWaitInterface")
    end
end

function NeutralLandManager.getTowerDetail(worldId, towerUuid)
    local NeutralLandTowerDetailCommand = NeutralLandTowerDetailCommand.create(worldId, towerUuid)
    NeutralLandTowerDetailCommand:send()
end

function NeutralLandManager.purge()
	NeutralLandManager.m_curLoad = nil
	NeutralLandManager.m_addLoad = nil
    NeutralLandManager.m_effect = nil
end

function NeutralLandManager.initConfigData(dict)
    
    NeutralLandManager.neutralSaveStatus = ""
    NeutralLandManager.soldierMinusTimeStr = ""
    NeutralLandManager.soldierMinusTimeMax = 0
    NeutralLandManager.MAP_ROW = 0
    local params = dict:objectForKey("kingdom_neutralServer_random")
    if params then
        local data = dictToLuaTable(params)
        if data.k7 then 
            NeutralLandManager.neutralSaveStatus = data.k7 -- 哪些等级的地块为安全区的配置
        end
        if data.k8 then 
            NeutralLandManager.soldierMinusTimeStr = data.k8 -- 采集时间减少配置
        end
        if data.k9 then 
            NeutralLandManager.soldierMinusTimeMax = tonumber(data.k9) -- 时间最大减少量
        end
    end
    params = dict:objectForKey("kingdom_neutralServer")
    if params then 
        local data = dictToLuaTable(params)
        if data.k3 then 
            NeutralLandManager.resKey = tonumber(data.k3) -- 地块等级范围配置
        end
        if data.k4 then 
            NeutralLandManager.MAP_ROW = tonumber(data.k4) -- 矿脉服地图大小（边长）
        end
    end
    params = dict:objectForKey("kingdom_neutralServer_score") 
    if params then 
        local data = dictToLuaTable(params)
        if data.k11 then 
            NeutralLandManager.scoreBonus = data.k11 -- 积分加成
        end
    end
    MyPrint("NeutralLandManager.initConfigData", NeutralLandManager.neutralSaveStatus, NeutralLandManager.soldierMinusTimeStr, NeutralLandManager.soldierMinusTimeMax, NeutralLandManager.resKey, NeutralLandManager.scoreBonus, NeutralLandManager.MAP_ROW)
end

function NeutralLandManager.getPointLevel(wp) -- 获得某一地块所属矿脉等级
     --max（A/K3-|a-A|/K3，B/K3-|b-B|/K3）
    local A = (NeutralLandManager.MAP_ROW -1) /2
    local B = (NeutralLandManager.MAP_ROW -1) /2
    local x = (math.ceil(A/(NeutralLandManager.resKey) - math.abs((wp.x-A)/(NeutralLandManager.resKey))))
    local y = (math.ceil(B/(NeutralLandManager.resKey) - math.abs((wp.y-B)/(NeutralLandManager.resKey))))
    local level = math.min(x, y)
    if level<=1 then
        level = 1-- 最小1级
    end
    return level
end

function NeutralLandManager.checkIsInSaveZone(point) -- 确定某一点是否在安全区内
    local pointLevel = NeutralLandManager.getPointLevel(point)
    local neutralSaveStatusVec = string.split(NeutralLandManager.neutralSaveStatus, ";")
    local isInSaveZone = false
    for i=1, #neutralSaveStatusVec do
        if tonumber(neutralSaveStatusVec[i]) == pointLevel then 
            isInSaveZone = true 
            break
        end
    end
    MyPrint("checkIsInSaveZone", point.x, point.y, NeutralLandManager.getPointLevel(point), isInSaveZone)
    return isInSaveZone
end

function NeutralLandManager.addSafeArea()
    if NeutralLandManager.m_state ~= NeutralLandState.NeutralLandCarry then return end
    if CCCommonUtilsForLua:isFunOpenByKey("neutral_safe_area") == false then return end

    local _world = WorldMapView:call("instance")
    if _world then
        local safeNode = _world:call("getNeutralSafeNode")
        if safeNode then
            local center = math.floor((NeutralLandManager.MAP_ROW - 1) / 2)
            local clipH = NeutralLandManager.MAP_ROW - (NeutralLandManager.resKey + 1) * 2
            local pos = WorldController:call("getViewPointByTilePoint", ccp(center, center))
            local stencilSp = cc.Sprite:create("white_block.png")
            stencilSp:setPosition(pos.x, pos.y)
            stencilSp:setScale(NeutralLandManager.MAP_ROW)
            stencilSp:SetClipVisible(1)
            stencilSp:setAnchorPoint(ccp(0.5, 0.5))
            stencilSp:setColor(cc.c3b(69, 134, 182))
            safeNode:addChild(stencilSp)
            CCCommonUtilsForLua:call("setSpriteIncomplete", stencilSp, clipH / NeutralLandManager.MAP_ROW)

            local fadeout2 = cc.FadeOut:create(1)
            local fadeTo = cc.FadeTo:create(1, 100)
            local seq = cc.Sequence:create(fadeout2, fadeTo)
            stencilSp:stopAllActions()
            stencilSp:runAction(cc.RepeatForever:create(seq))

            local bottom = 19
            local top = 131
            local count = 0

            local bound = NeutralLandManager.MAP_ROW - 1
            local inner1 = NeutralLandManager.resKey + 1
            local inner2 = NeutralLandManager.MAP_ROW - NeutralLandManager.resKey - 2

            --外圈
            local tbl1 = {
                {
                    src = {0, 0},
                    dst = {0, bound},
                    s_m = {0, _tile_height / 2},
                    d_m = {-_tile_width / 2, 0},
                },
                {
                    src = {0, bound},
                    dst = {bound, bound},
                    s_m = {-_tile_width / 2, 0},
                    d_m = {0, -_tile_height / 2},
                },
                {
                    src = {bound, bound},
                    dst = {bound, 0},
                    s_m = {0, -_tile_height / 2},
                    d_m = {_tile_width / 2, 0},
                },
                {
                    src = {bound, 0},
                    dst = {0, 0},
                    s_m = {_tile_width / 2, 0},
                    d_m = {0, _tile_height / 2},
                },
            }
            --内圈
            local tbl2 = {
                {
                    src = {inner1, inner1},
                    dst = {inner1, inner2},
                    s_m = {0, _tile_height / 2},
                    d_m = {-_tile_width / 2, 0},
                },
                {
                    src = {inner1, inner2},
                    dst = {inner2, inner2},
                    s_m = {-_tile_width / 2, 0},
                    d_m = {0, -_tile_height / 2},
                },
                {
                    src = {inner2, inner2},
                    dst = {inner2, inner1},
                    s_m = {0, -_tile_height / 2},
                    d_m = {_tile_width / 2, 0},
                },
                {
                    src = {inner2, inner1},
                    dst = {inner1, inner1},
                    s_m = {_tile_width / 2, 0},
                    d_m = {0, _tile_height / 2},
                },
            }

            local ANGLE_CONST = 180 / math.pi
            local function getAngleByPos(p1,p2)
                local x = p2.x - p1.x
                local y = p2.y - p1.y
                return 360 - math.atan2(y, x) * ANGLE_CONST
            end

            CCLoadSprite:call("doResourceByCommonIndex", 509, true)
            local function createLine(source)
                for _, data in ipairs(source) do
                    local src = WorldController:call("getViewPointByTilePoint", ccp(data.src[1], data.src[2]))
                    local dst = WorldController:call("getViewPointByTilePoint", ccp(data.dst[1], data.dst[2]))
                    src = ccp(src.x + data.s_m[1], src.y + data.s_m[2])
                    dst = ccp(dst.x + data.d_m[1], dst.y + data.d_m[2])
                    local rotation = getAngleByPos(src, dst)
                    local dis = ccpDistance(src, dst)

                    local lineNode2 = cc.Node:create()
                    lineNode2:setAnchorPoint(ccp(0, 0.5))
                    lineNode2:ignoreAnchorPointForPosition(false)
                    lineNode2:setRotation(rotation)
                    lineNode2:setPosition(src.x, src.y)
                    lineNode2:setContentSize(cc.size(dis, 0))
                    safeNode:addChild(lineNode2)

                    local line2 = CCLoadSprite:createSprite("Ani_line.png")
                    line2:setAnchorPoint(ccp(0, 0.5))
                    line2:setScaleX(dis / 204 + 0.01)
                    line2:SetClipVisible(1)
                    lineNode2:addChild(line2)
                end
            end

            createLine(tbl1)
            createLine(tbl2)
        end
    end
end

function NeutralLandManager.requestSetFightTime(stage)
    local cmd = ActivityNeutralKingdomSetFightTimeCmd.create(stage)
    cmd:send()
end

function NeutralLandManager.getOpenTimeStrByStage(stage)
    local timeStr = ""
    if stage and stage > -1 then
        local k12 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "kingdom_neutralServer_time", "k12")
        local k13 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "kingdom_neutralServer_time", "k13")
        if stage == 0 then
            timeStr = k12
        else
            timeStr = k13
        end
    end
    return timeStr
end

return NeutralLandManager
