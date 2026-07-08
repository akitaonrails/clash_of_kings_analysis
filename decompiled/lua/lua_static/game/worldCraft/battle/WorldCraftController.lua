--世界争霸战场控制类
local WorldCraftController = class("WorldCraftController")

local s_WorldCraftInstance = nil

--每个区域9 * 9 
local s_AreaLength = 9
--总共7 * 7 个区域 
local s_AreaCount = 7

local CampType = 
{
    Red = 1,
    Blue = 2,
}

---------command begin---------
local EnterCmd = class("EnterCmd", LuaCommandBase)
function EnterCmd:create(funMode)
    local ret = EnterCmd.new()
    ret:initWithName("worldCraft.enter")
    if funMode then
        ret:putParam("funMode", CCBool:create(funMode))
    end
	return ret
end

function EnterCmd:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= "worldCraft.enter" then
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
        if tbl.errorCode == "45000794" then
            LuaController:flyHint("", "", getLang(tbl.errorCode, tbl.leftTime or "0"))
        else
            LuaController:flyHint("", "", getLang(tbl.errorCode))
        end
        return true
    end

    SceneController:call("setChangeSceneType", BattleChangeType.Craft)
    GameController:call("crossServerHandler", params, true)

    return true
end

local LeaveCmd = class("LeaveCmd", LuaCommandBase)
function LeaveCmd:create()
    local ret = LeaveCmd.new()
    ret:initWithName("worldCraft.leave")
	return ret
end

function LeaveCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then 
        if tbl == true then
    		GameController:call("removeWaitInterface")
    	end
        return tbl 
    end

    -- dump(tbl, "LeaveCmd handleReceive")
    GameController:call("removeWaitInterface")

    SceneController:call("setChangeSceneType", BattleChangeType.OwnServer)
    GameController:call("crossServerHandler", params, true)

    return true
end

local ScienceCmd = class("ScienceCmd", LuaCommandBase)
function ScienceCmd:create()
    local ret = ScienceCmd.new()
    ret:initWithName("worldCraft.science")
	return ret
end

function ScienceCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    -- dump(tbl, "ScienceCmd handleReceive")
    
    s_WorldCraftInstance:updateScore(tbl.score)

    if tbl.science and s_WorldCraftInstance then
        for _, data in ipairs(tbl.science) do
            s_WorldCraftInstance:updateSciData(data)
        end
    end

    CCSafeNotificationCenter:postNotification("msg.craft.science")

    return true
end

local UpgradeSciCmd = class("UpgradeSciCmd", LuaCommandBase)
function UpgradeSciCmd:create(science)
    local ret = UpgradeSciCmd.new()
    ret:initWithName("worldCraft.upgradeSci")
    ret:putParam("science", CCString:create(tostring(science)))
	return ret
end

function UpgradeSciCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    -- dump(tbl, "UpgradeSciCmd handleReceive")
    
    s_WorldCraftInstance:updateScore(tbl.score)

    if tbl.science and s_WorldCraftInstance then
        for _, data in ipairs(tbl.science) do
            s_WorldCraftInstance:updateSciData(data)
        end
    end

    CCSafeNotificationCenter:postNotification("msg.craft.science")
    return true
end

local BossDataCmd = class("BossDataCmd", LuaCommandBase)
function BossDataCmd:create(pointId)
    local ret = BossDataCmd.new()
    ret:initWithName("worldCraft.boss")
    ret:putParam("pointId", CCInteger:create(atoi(pointId)))
	return ret
end

function BossDataCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    -- dump(tbl, "BossDataCmd handleReceive")
    CCSafeNotificationCenter:postNotification("msg.craft.boss", params)
    return true
end 

local BossMemberCmd = class("BossMemberCmd", LuaCommandBase)
function BossMemberCmd:create(pointId)
    local ret = BossMemberCmd.new()
    ret:initWithName("worldCraft.bossMember")
    ret:putParam("pointId", CCInteger:create(atoi(pointId)))
	return ret
end

function BossMemberCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    -- dump(tbl, "BossMemberCmd handleReceive")
    CCSafeNotificationCenter:postNotification("msg.craft.bossMember", params)
    
    return true
end 

local DuelApplyCmd = class("DuelApplyCmd", LuaCommandBase)
function DuelApplyCmd:create(pointId, apply)
    local ret = DuelApplyCmd.new()
    ret:initWithName("worldCraft.duelApply")
    ret:putParam("pointId", CCInteger:create(atoi(pointId)))
    ret:putParam("apply", CCBool:create(apply))
    return ret
end

function DuelApplyCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    -- dump(tbl, "DuelApplyCmd handleReceive")
    CCSafeNotificationCenter:postNotification("msg.craft.duelApply", params)
    
    if tbl.apply == "1" then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("9201256"))
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("115647"))
    end

    return true
end 

local DuelSelectCmd = class("DuelSelectCmd", LuaCommandBase)
function DuelSelectCmd:create(pointId)
    local ret = DuelSelectCmd.new()
    ret:initWithName("worldCraft.duelSelect")
    ret:putParam("pointId", CCInteger:create(atoi(pointId)))
	return ret
end

function DuelSelectCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    -- dump(tbl, "DuelSelectCmd handleReceive")
    CCSafeNotificationCenter:postNotification("msg.craft.duelSelect", params)
    
    return true
end 

local DuelSpecifyCmd = class("DuelSpecifyCmd", LuaCommandBase)
function DuelSpecifyCmd:create(pointId, uid, name)
    local ret = DuelSpecifyCmd.new()
    ret:initWithName("worldCraft.duelSpecify")
    ret:putParam("pointId", CCInteger:create(atoi(pointId)))
    ret:putParam("uid", CCString:create(uid))
    ret.userName = name
	return ret
end

function DuelSpecifyCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    -- dump(tbl, "DuelSpecifyCmd handleReceive")
    CCSafeNotificationCenter:postNotification("msg.craft.duelSpecify", params)
    CCCommonUtilsForLua:call("flyHint", "", "", getLang("45000238", self.userName))
    return true
end 

local DuelHistoryCmd = class("DuelHistoryCmd", LuaCommandBase)
function DuelHistoryCmd:create(pointId)
    local ret = DuelHistoryCmd.new()
    ret:initWithName("worldCraft.duelHistory")
    ret:putParam("pointId", CCInteger:create(atoi(pointId)))
	return ret
end

function DuelHistoryCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    -- dump(tbl, "DuelHistoryCmd handleReceive")
    CCSafeNotificationCenter:postNotification("msg.craft.duelHistory", params)
    
    return true
end 

local MiniMapCmd = class("MiniMapCmd", LuaCommandBase)
function MiniMapCmd:create()
    local ret = MiniMapCmd.new()
    ret:initWithName("worldCraft.miniMap")
	return ret
end

function MiniMapCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    -- dump(tbl, "MiniMapCmd handleReceive")
    CCSafeNotificationCenter:postNotification("msg.craft.miniMapData", params)
    
    return true
end  

local StatisticsCmd = class("StatisticsCmd", LuaCommandBase)
function StatisticsCmd:create()
    local ret = StatisticsCmd.new()
    ret:initWithName("worldCraft.statistics")
    return ret
end

function StatisticsCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end

    -- dump(tbl, "StatisticsCmd handleReceive")
    CCSafeNotificationCenter:postNotification("msg.craft.statistics", params)
    
    return true
end  

local MemberDataCmd = class("MemberDataCmd", LuaCommandBase)
function MemberDataCmd:create()
    local ret = MemberDataCmd.new()
    ret:initWithName("worldCraft.member")
    return ret
end

function MemberDataCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    -- dump(tbl, "MemberDataCmd handleReceive")
    CCSafeNotificationCenter:postNotification("msg.craft.member", params)
    
    return true
end  

local AppointSciManCmd = class("AppointSciManCmd", LuaCommandBase)
function AppointSciManCmd:create(uid)
    local ret = AppointSciManCmd.new()
    ret:initWithName("worldCraft.appoint")
    ret:putParam("uid", CCString:create(uid))
    return ret
end

function AppointSciManCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    -- dump(tbl, "AppointSciManCmd handleReceive")
    s_WorldCraftInstance:tryDestroySciManIcon()
    CCCommonUtilsForLua:call("flyHint", "", "", getLang("115644"))

    return true
end  
---------command finish---------

function WorldCraftController.getInstance()
    if s_WorldCraftInstance == nil then
        s_WorldCraftInstance = WorldCraftController.new()
    end

    return s_WorldCraftInstance
end

function WorldCraftController.sortByCamp(p1, p2)
    return p1.camp < p2.camp
end

function WorldCraftController:ctor()
    --阵营 1红方 2蓝方
    self.camp = -1
    --区域占领信息
    self.areas = {}
    --建筑(AddUnder)
    self.areaBuildMap = {} 
    --建筑配置
    self.pointId2build = {}
    --计时器ID
    self.scheduleId = -1
    --阵营积分
    self.score = 0
    --科技数据
    self.scienceDatas = {}
    --boss数据
    self.bossData = {}
    --迁城区域
    self.tpZone = ""
    --战场结束时间
    self.endTime = 0
    --基础数据
    self.baseData = {}
    --科技官Uid
    self.sciManUid = ""
    -- 占领王座的数据
    self.occupyData = {}

    if self:isInBattleServer() then 
        self:schedule() 
        self:initConfig()
    end

    registerScriptObserver(self, self.startTp, "msg.craft.startTp")
    registerScriptObserver(self, self.checkTp, "msg.craft.checkTp")
    registerScriptObserver(self, self.minimap, "msg.craft.minimap")
    registerScriptObserver(self, self.bossOpen, "msg.craft.boss")
    registerScriptObserver(self, self.showArea, "msg.craft.showArea")
    registerScriptObserver(self, self.gatherExp, "msg.craft.gatherExp")
    registerScriptObserver(self, self.checkGather, "msg.craft.checkGather")
    registerScriptObserver(self, self.showQueueTip, "msg.craft.queueTip")
    registerScriptObserver(self, self.addThrone, "msg.craft.throne")
    registerScriptObserver(self, self.showStatistics, "msg.craft.showStatistics")
end

function WorldCraftController:isInBattleServer()
    return GlobalData:call("shared"):getProperty("serverType") == ServerType.SERVER_WORLD_CRAFT
end

function WorldCraftController:initData(dict)
    if not dict then return end
    
    local params = dict:objectForKey("worldCraft")
    if params then
        local data = dictToLuaTable(params)
        -- dump(data, "worldCraft", 10)

        self.camp = atoi(data.camp)
        self.endTime = atoi(data.endTime) / 1000
        self.sciManUid = data.sciManUid

        for _, area in pairs(data.zones or {}) do
            self.areas[area.areaId] = {}
            self.areas[area.areaId].areaId = area.areaId
            self.areas[area.areaId].camp = atoi(area.camp)
            self.areas[area.areaId].born = (area.born == "1")
            self.areas[area.areaId].occupy = atoi(area.occupy)
            self.areas[area.areaId].buildIndex = atoi(area.buildIndex)
            self.areas[area.areaId].endTime = atoi(area.endTime) / 1000
            self.areas[area.areaId].now = atoi(area.now)
            self.areas[area.areaId].max = atoi(area.max)
        end

        self:overlapBaseData(data.data)
        self:updateBossData(data.boss)
        self:updateDuelData(data.duel)
        self:showArea()
        if atoi(data.wcbo) > 0 then
            self.occupyData = {
                wcbo = data.wcbo or "",
                wcbtt1 = data.wcbtt1 or "",
                wcbtt2 = data.wcbtt2 or "",
                wcbst = data.wcbst or ""
            }
        end
	end
end

--覆盖基础数据
function WorldCraftController:overlapBaseData(data)
    self.baseData = data
    CCSafeNotificationCenter:postNotification("msg.craft.data")
end

--基础数据
function WorldCraftController:updateBaseData(data)
    if data then
        for _, cData in ipairs(data) do
            for _, oData in ipairs(self.baseData) do
                if oData.camp == cData.camp then
                    oData.point = cData.point and cData.point or oData.point
                    oData.score = cData.score and cData.score or oData.score
                    oData.totalScore = cData.totalScore and cData.totalScore or oData.totalScore
                end
            end
        end

        CCSafeNotificationCenter:postNotification("msg.craft.data")
    end
end

function WorldCraftController:getDataIcon()
	return { iconName = "game.worldCraft.battle.UIDataIcon", iconType = 4 }
end

function WorldCraftController:tryCreateDataIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getDataIcon(), eventType = "create"})
end

function WorldCraftController:getMiniIcon()
	return { iconName = "game.worldCraft.battle.UIMiniIcon", iconType = 4 }
end

function WorldCraftController:tryCreateMiniIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getMiniIcon(), eventType = "create"})
end

function WorldCraftController:getOccupyTipsView()
	return { iconName = "game.worldCraft.battle.CraftThroneOccupyTipsView", iconType = 4 }
end

function WorldCraftController:tryCreateOccupyTipsView()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getOccupyTipsView(), eventType = "create"})
end

--自己是否是队长
function WorldCraftController:isCaptainMe()
    local mineUid = PlayerInfoController:getUid()
    local team = GlobalData:call("shared"):getProperty("team")
    local captainUid = team:getProperty("uid")
    return mineUid == captainUid
end

--是否是自己小队
function WorldCraftController:isTeamMine(teamUuid)
    local team = GlobalData:call("shared"):getProperty("team")
    local uuid = team:getProperty("uuid")
    return teamUuid == uuid
end

function WorldCraftController:synCraftArea(area)
    -- dump(area, "synCraftArea")

    if area and area.areaId and self.areas[area.areaId] then
        local beforeCamp = self.areas[area.areaId].camp
        local nowCamp = atoi(area.camp)

        self.areas[area.areaId].areaId = area.areaId
        self.areas[area.areaId].camp = nowCamp
        self.areas[area.areaId].occupy = atoi(area.occupy)
        self.areas[area.areaId].endTime = atoi(area.endTime) / 1000
        self.areas[area.areaId].now = atoi(area.now)
        self.areas[area.areaId].max = atoi(area.max)

        if nowCamp > 0 and beforeCamp ~= nowCamp then
            self:handleAreaChange(area.areaId)
        end

        if atoi(area.occupy) > 0 and nowCamp == self.camp and nowCamp ~= atoi(area.occupy) then
            self:showOccupyNotify(area.areaId)
        end
    end
end

function WorldCraftController:getAreaBuildIndex(areaId)
    return self.areas[tostring(areaId)] and self.areas[tostring(areaId)].buildIndex or 0
end

function WorldCraftController:getAreaIdByPt(pt)
    local ox = math.ceil((atoi(pt.x) + 1) / s_AreaLength)
    local oy = math.ceil((atoi(pt.y) + 1) / s_AreaLength)
    return (ox - 1) * s_AreaCount + oy
end

function WorldCraftController:update(dt)
    local now = GlobalData:call("getTimeStamp")
    for areaId, addUnder in pairs(self.areaBuildMap) do
        if self.areas[areaId] and self.areas[areaId].occupy > 0 then
            local remain = math.floor(self.areas[areaId].endTime - now)
            if remain > 0 then
                addUnder.timeFnt:call("setString", tostring(remain))

                local color = self:getCampColor(self.areas[areaId].occupy)
                addUnder.timeFnt:call("setColor", color)

                addUnder.timeBg:setVisible(true)
                addUnder.timeFnt:setVisible(true)
            else
                addUnder.timeBg:setVisible(false)
                addUnder.timeFnt:setVisible(false)
            end
        else
            addUnder.timeBg:setVisible(false)
            addUnder.timeFnt:setVisible(false)
        end

        if self.areas[areaId] and self.areas[areaId].camp == self.camp then
            if addUnder.gatherNode then
                addUnder.gatherNode:refreshNode(self.areas[areaId].now, self.areas[areaId].max)
                addUnder.gatherNode:setVisible(true)
            end
        else
            if addUnder.gatherNode then
                addUnder.gatherNode:setVisible(false)
            end
        end
    end

    if self.duel and now == self.duel.applyEndTime + 2 then
        self:showDuelSelectView()
    end
end

function WorldCraftController:schedule()
    local function update(dt) self:update(dt) end 
    self.scheduleId = cc.Director:getInstance():getScheduler():scheduleScriptFunc(update, 1, false)
end

function WorldCraftController:unschedule()
    if self.scheduleId ~= -1 then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.scheduleId)
    end
end

function WorldCraftController:initConfig()
    local xmlData = CCCommonUtilsForLua:getGroupByKey("wcb_building")

    for _, build in pairs(xmlData or {}) do
        self.pointId2build[build.pointId] = build
    end
end

function WorldCraftController:getBuildConfig(pointId)
    return pointId and self.pointId2build[tostring(pointId)] or self.pointId2build
end

function WorldCraftController:getCampColor(camp)
    if atoi(camp) == CampType.Red then
        return cc.c3b(255, 74, 97)
    else
        return cc.c3b(36, 122, 247)
    end
end

function WorldCraftController:getBornRes(camp)
    if atoi(camp) == CampType.Red then
        return "craft_red_born.png"
    else
        return "craft_blue_born.png"
    end
end

function WorldCraftController:getAreaRes(camp)
    if atoi(camp) == CampType.Red then
        return "craft_red_area.png"
    elseif atoi(camp) == CampType.Blue then
        return "craft_blue_area.png"
    else
        return "craft_idle_area.png"
    end
end

function WorldCraftController:getAreaMiniRes(camp)
    if atoi(camp) == CampType.Red then
        return "craft_icon_9.png"
    elseif atoi(camp) == CampType.Blue then
        return "craft_icon_8.png"
    else
        return "craft_icon_7.png"
    end
end

function WorldCraftController:getCampBg(camp)
    if atoi(camp) == CampType.Red then
        return "craft_pic11.png"
    else
        return "craft_pic12.png"
    end
end

function WorldCraftController:getCampFlag(camp)
    if atoi(camp) == CampType.Red then
        return "craft_pic08.png"
    else
        return "craft_pic07.png"
    end
end

function WorldCraftController:getBuffIcon(camp)
    if atoi(camp) == CampType.Red then
        return "craft_red_buff.png"
    else
        return "craft_blue_buff.png"
    end
end 

function WorldCraftController:addAreaBuild(areaId, addUnder)
    self.areaBuildMap[areaId] = addUnder
end

function WorldCraftController:delAreaBuild(areaId)
    self.areaBuildMap[areaId] = nil
end

local centerArea = 25

function WorldCraftController:showArea()
    if not self:isInBattleServer() then return end

    local _world = WorldMapView:call("instance")
    if _world then
        local safeNode = _world:call("getNeutralSafeNode")
        if safeNode then
            safeNode:removeAllChildren()

            for _, v in pairs(self.areas) do
                if v.camp > 0 then
                    local areaSp = cc.Sprite:create("white_block.png")
                    areaSp:setTag(atoi(v.areaId))
                    areaSp:setScale(8.8)
                    areaSp:setOpacity(158)
                    
                    local color = self:getCampColor(v.camp)
                    areaSp:setColor(color)
                    
                    local point = WorldController:call("getPointByIndex", atoi(v.buildIndex))
                    
                    if atoi(v.areaId) == centerArea then
                        point = ccp(point.x + 1, point.y + 1)
                    end
                    
                    local pos = WorldController:call("getViewPointByTilePoint", point)
                    areaSp:setPosition(pos.x, pos.y + _tile_height)

                    CCCommonUtilsForLua:call("setSpriteIncomplete", areaSp, 0)
                    safeNode:addChild(areaSp)

                    -- local fadeout2 = cc.FadeOut:create(2)
                    -- local fadeTo = cc.FadeTo:create(2, 68)
                    -- local seq = cc.Sequence:create(fadeout2, fadeTo)
                    -- areaSp:stopAllActions()
                    -- areaSp:runAction(cc.RepeatForever:create(seq))
                end
            end
        end
    end
end

function WorldCraftController:handleAreaChange(areaId)
    local _world = WorldMapView:call("instance")
    if _world then
        local safeNode = _world:call("getNeutralSafeNode")
        if safeNode then
            local area = self.areas[areaId]
            local areaSp = safeNode:getChildByTag(atoi(areaId))

            if not areaSp then
                areaSp = cc.Sprite:create("white_block.png")
                areaSp:setTag(atoi(area.areaId))
                areaSp:setScale(8.8)
                areaSp:setOpacity(158)
                
                local point = WorldController:call("getPointByIndex", atoi(area.buildIndex))
                
                if atoi(area.areaId) == centerArea then
                    point = ccp(point.x + 1, point.y + 1)
                end

                local pos = WorldController:call("getViewPointByTilePoint", point)
                areaSp:setPosition(pos.x, pos.y + _tile_height)

                CCCommonUtilsForLua:call("setSpriteIncomplete", areaSp, 0)
                safeNode:addChild(areaSp)
            end

            local color = self:getCampColor(area.camp)
            areaSp:setColor(color)
        end
    end
end

function WorldCraftController:showOccupyNotify(areaId)
    local selfPoint = WorldController:call("getInstance"):getProperty("selfPoint")
    local selfArea = self:getAreaIdByPt(selfPoint)

    if atoi(areaId) == selfArea then
        --45000878=你所在的地格正在被占领，倒计时结束后你的城堡会被强制转移回出生点
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("45000878"))
    end
end

function WorldCraftController:startTp()
    self.tpZone = ""
end

function WorldCraftController:checkTp(pObj)
    local pt = dictToLuaTable(pObj)
    local canTp = false

    if pt.x and pt.y then
        local areaId = self:getAreaIdByPt(pt)
        --城堡不能放在多个区域上
        if self.tpZone == "" then self.tpZone = areaId end
 
        if self.tpZone == areaId and self.areas[tostring(areaId)] then 
            canTp = (self.areas[tostring(areaId)].camp == self.camp)
        end
    end

    pObj:setObject(CCString:create(tostring(canTp)), "canTp")
end

function WorldCraftController:minimap()
    local view = Drequire("game.worldCraft.battle.WorldCraftMiniMapView"):create()
    if view then
        PopupViewController:addPopupInView(view)
    end
end

function WorldCraftController:bossOpen(params)
    local data = dictToLuaTable(params)
    if data.index then
        local view = Drequire("game.worldCraft.boss.MainView"):create(atoi(data.index))
        if view then
            PopupViewController:addPopupInView(view)
        end
    end
end

function WorldCraftController:gatherExp()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("45000388"))
    PopupViewController:addPopupView(view)
end

function WorldCraftController:checkGather(pObj)
    local tbl = dictToLuaTable(pObj)
    local canGather = false
    local overload = false
    local forbidden = false

    local pt = WorldController:call("getPointByIndex", atoi(tbl.cityIndex))
    if pt.x and pt.y then
        local areaId = self:getAreaIdByPt(pt)
        local area = self.areas[tostring(areaId)]
        if area and not area.born and area.camp == self.camp then
            canGather = true
            overload = (area.now >= area.max)
        end

        if area and area.camp ~= self.camp then
            forbidden = true
        end
        --出生地不让迁城
        if area and area.born then
            forbidden = true
        end
    end

    pObj:setObject(CCString:create(tostring(canGather)), "canGather")
    pObj:setObject(CCString:create(tostring(forbidden)), "forbidden")
    pObj:setObject(CCString:create(tostring(overload)), "overload")
end

function WorldCraftController:showQueueTip(pObj)
    local params = {}

    if self:isCaptainMe() then
        local btns =
        {
            {
                title = "681504",
                image = "BTN_lvanniu.png",
                size = cc.size(210, 56),
                cb = function()
                    local view = Drequire("game.worldCraft.science.ScienceMainView"):create()
                    PopupViewController:addPopupInView(view)
                end
            }
        }
        params.btns = btns
    end

    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("45000755"), params)
    PopupViewController:addPopupView(view)
end

function WorldCraftController:enterBattle(funMode)
    GameController:call("showWaitInterface")

    local cmd = EnterCmd:create(funMode)
    cmd:send()
end

function WorldCraftController:leaveBattle()
    GameController:call("showWaitInterface")

    local cmd = LeaveCmd:create()
    cmd:send()
end

function WorldCraftController:getLeaveIcon()
	return { iconName = "game.worldCraft.battle.LeaveBattleIcon", iconType = 5, order = 8 }
end

function WorldCraftController:tryCreateLeaveIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getLeaveIcon(), eventType = "create"})
end

function WorldCraftController:addThrone(pObj)
    if pObj and pObj:objectForKey("parentNode") then
        local batchNode = pObj:objectForKey("parentNode")
        local index = pObj:objectForKey("index"):getValue()
        local throneNode = Drequire("game.worldCraft.battle.ThroneNode").new(index)
        throneNode:setTag(666)
        batchNode:addChild(throneNode)
    end
end

function WorldCraftController:createUIIcon()
    if self:isInBattleServer() then
        self:tryCreateDataIcon()
        self:tryCreateOccupyTipsView()
        self:tryCreateSciIcon()
        self:tryCreateSciManIcon()
        
        self:checkBossIcon()
        self:checkDuelIcon()
        self:checkRulePage()

        self:tryCreateMiniIcon()
    end
end

function WorldCraftController:showStatistics()
    local view = Drequire("game.worldCraft.battle.StatisticsView"):create()
    PopupViewController:addPopupInView(view)
end

function WorldCraftController:checkRulePage()
    local mark = cc.UserDefault:getInstance():getBoolForKey("world_craft_rule_show", true)
    if mark then
        require("game.worldCraft.match.MatchController").getInstance():showRule()
        cc.UserDefault:getInstance():setBoolForKey("world_craft_rule_show", false)
        cc.UserDefault:getInstance():flush()
    end
end

----科技----
function WorldCraftController:reqScienceData()
    local cmd = ScienceCmd:create()
    cmd:send()
end

function WorldCraftController:upgradeSci(science)
    local cmd = UpgradeSciCmd:create(science)
    cmd:send()
end

function WorldCraftController:lazyInitSciData()
    if table_is_empty(self.scienceDatas) then
        local xmlData = CCCommonUtilsForLua:getGroupByKey("wcb_science")
        -- dump(xmlData, "xmlData")
        for scienceId, data in pairs(xmlData) do
            local slot = splitString(data.position, ";")
            data.posX = atoi(slot[2])
            data.posY = atoi(slot[1])
            data.param = splitString(data.param, "|")

            self.scienceDatas[scienceId] = data
        end
    end
end

function WorldCraftController:getSciDataById(scienceId)
    return self.scienceDatas[scienceId] or {}
end

function WorldCraftController:getSciDataByTab(tab)
    local sciData = {}
    
    for _, data in pairs(self.scienceDatas) do
        if atoi(data.tab) == tab then
            table.insert(sciData, data)
        end
    end

    return sciData
end

function WorldCraftController:isSciLock(scienceId)
    local sData = self:getSciDataById(scienceId)

    if not table_is_empty(sData) then
        if sData.before == "" then return false end

        local bData = self:getSciDataById(sData.before)
        return atoi(bData.level) < 1
    end

    return true
end

function WorldCraftController:updateScore(score)
    self.score = atoi(score)
end

function WorldCraftController:updateSciData(data)
    if self.scienceDatas[data.scienceId] then
        self.scienceDatas[data.scienceId].point = atoi(data.point)
        self.scienceDatas[data.scienceId].level = atoi(data.level)
    end
end

function WorldCraftController:getSciIcon()
	return { iconName = "game.worldCraft.science.UIScienceIcon", iconType = 5, order = 2 }
end

function WorldCraftController:tryCreateSciIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getSciIcon(), eventType = "create"})
end

function WorldCraftController:tryDestroySciIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getSciIcon(), eventType = "destroy"})
end

function WorldCraftController:showScienceToast(data)
    self:lazyInitSciData()

    local sciData = self:getSciDataById(data.scienceId)
    if sciData then
        --45000815={0}研究完成，获得效果：{1}
        local toast = getLang("45000815", getLang(sciData.name), getLang(sciData.description))
        CCCommonUtilsForLua:call("flyHint", "", "", toast)
    end
end


--自己是否是科技官
function WorldCraftController:isSciManMe()
    return PlayerInfoController:getUid() == self.sciManUid
end

--是否选了科技官
function WorldCraftController:isSciManExist()
    return self.sciManUid ~= ""
end

function WorldCraftController:reqMemberData()
    local cmd = MemberDataCmd:create()
    cmd:send()
end

function WorldCraftController:appointSciMan(uid)
    local cmd = AppointSciManCmd:create(uid)
    cmd:send()
end

--被任命科技官
function WorldCraftController:beAppointed()
    self.sciManUid = PlayerInfoController:getUid()
    --45000820=你已被任命为助手，可以对阵营科技进行升级
    CCCommonUtilsForLua:call("flyHint", "", "", getLang("45000820"))
end

function WorldCraftController:getSciManIcon()
	return { iconName = "game.worldCraft.science.UISciManIcon", iconType = 5, order = 2 }
end

function WorldCraftController:tryCreateSciManIcon()
    local curTime = getWorldTime()
    local protectTime = ActivityController:call("getInstance"):getProperty("ckfProtectTime")
    
    local con1 = curTime < protectTime
    local con2 = not self:isSciManExist()
    local con3 = self:isCaptainMe()
    if con1 and con2 and con3 then
        UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getSciManIcon(), eventType = "create"})
    end
end

function WorldCraftController:tryDestroySciManIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getSciManIcon(), eventType = "destroy"})
end

----科技----

----神兽----
function WorldCraftController:reqBossData(pointId)
    local cmd = BossDataCmd:create(pointId)
    cmd:send()
end

function WorldCraftController:reqBossMember(pointId)
    local cmd = BossMemberCmd:create(pointId)
    cmd:send()
end

function WorldCraftController:updateBossData(data, check)
    for _, bInfo in ipairs(data or {}) do
        bInfo.escapeTime = atoi(bInfo.escapeTime) / 1000
        self.bossData[bInfo.id] = bInfo
    end

    if check then self:checkBossIcon() end
end

function WorldCraftController:checkBossIcon()
    local now = GlobalData:call("getTimeStamp")

    -- dump(self.bossData, "self.bossData")
    for bossId, bInfo in ipairs4ScatteredT(self.bossData) do
        if now < bInfo.escapeTime then
            self:tryCreateBossIcon(bossId, bInfo.pointId)
        else
            self:tryDestroyBossIcon(bossId)
        end
    end
end

function WorldCraftController:getBossIcon(bossId, pointId)
	return { iconName = "game.worldCraft.boss.UIBossIcon", iconType = 5, order = 3, data = {["bossId"] = bossId, ["pointId"] = pointId} }
end

function WorldCraftController:getEscapeTime(bossId)
    return self.bossData[bossId] and atoi(self.bossData[bossId].escapeTime) or 0
end

function WorldCraftController:tryCreateBossIcon(bossId, pointId)
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getBossIcon(bossId, pointId), eventType = "create"})

end

function WorldCraftController:tryDestroyBossIcon(bossId)
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getBossIcon(bossId), eventType = "destroy"})
end

function WorldCraftController:getBossEffect(bossId, effectPos)
    --后台从0开始的
    effectPos = atoi(effectPos) + 1

    if not self.bossEffect then
        self.bossEffect = {}

        local xmlData = CCCommonUtilsForLua:getGroupByKey("wcb_element")
        for id, data in pairs(xmlData) do
            local effectPos2Effect = {}

            local dSolts = splitString(data.buffName, "|")
            local vSolts = splitString(data.value, "|")

            for pos, dialog in ipairs(dSolts) do
                effectPos2Effect[tostring(pos)] = getLang(dialog, vSolts[pos] or "")
            end

            self.bossEffect[data.fieldmonsterid] = effectPos2Effect
        end
    end

    if self.bossEffect[tostring(bossId)] then
        return self.bossEffect[tostring(bossId)][tostring(effectPos)]
    end

    return ""
end

----神兽----

----决斗塔----
function WorldCraftController:duelApply(pointId, apply)
    local cmd = DuelApplyCmd:create(pointId, apply)
    cmd:send()
end

function WorldCraftController:reqDuelSelect(pointId)
    local cmd = DuelSelectCmd:create(pointId)
    cmd:send()
end

function WorldCraftController:duelSpecify(pointId, uid, name)
    local cmd = DuelSpecifyCmd:create(pointId, uid, name)
    cmd:send()
end

function WorldCraftController:reqDuelHistory(pointId)
    local cmd = DuelHistoryCmd:create(pointId)
    cmd:send()
end

function WorldCraftController:showDuelApplyTip()
    local now = GlobalData:call("getTimeStamp")
    local remain = self.duel.applyEndTime - now

    local function confirmFunc() 
        PopupViewController:call("removeAllPopupView")

        if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
            local point = WorldController:call("getPointByIndex", atoi(self.duel.pointId))
            WorldMapView:call("instance"):call("gotoTilePoint", point)
        else
            SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, atoi(self.duel.pointId))
        end
    end

    local func = cc.CallFunc:create(confirmFunc)
    local dialog = YesNoDialog:call("showTimeWithDes", getLang("45000215"), getLang("108659"), remain)
    dialog:call("setYesCallback", func)
    dialog:call("setYesText", getLang("108525"))

end

function WorldCraftController:showDuelSelectView()
    if self:isCaptainMe() then
        local view = Drequire("game.worldCraft.duel.SelectView"):create(self.duel.pointId, self.duel)
        if view then
            PopupViewController:addPopupView(view)
        end 
    end
end

function WorldCraftController:showDuelToast(data)
    local pointId = self.duel.pointId
    local build = self.pointId2build[pointId]
    local buildName = build.name and getLang(build.name) or ""
    
    local function confirmFunc() 
        PopupViewController:call("removeAllPopupView")

        if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
            local point = WorldController:call("getPointByIndex", atoi(self.duel.pointId))
            WorldMapView:call("instance"):call("gotoTilePoint", point)
        else
            SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, atoi(self.duel.pointId))
        end
    end

    local now = GlobalData:call("getTimeStamp")
    local remain = self.duel.endTime - now

    local func = cc.CallFunc:create(confirmFunc)
    local dialog = YesNoDialog:call("showTimeWithDes", getLang("45000237", buildName), getLang("108659"), remain)
    dialog:call("setYesCallback", func)
    dialog:call("setYesText", getLang("108525"))
    -- self:updateDuelData(data.duel, true)
end

function WorldCraftController:showDuelResult(data)
    self:tryDestroyDuelIcon()

    local tipLayer = SceneController:call("getCurrentLayerByLevel", LEVEL_TIP)
    if tipLayer and data then
        local result = Drequire("game.worldCraft.duel.DuelResult"):create(data)
        if result then
            tipLayer:addChild(result)
        end
    end
end

function WorldCraftController:getDuelEffect(pointId, data)
    local build = self.pointId2build[tostring(pointId)]
    if not build then return {} end

    local effectSolts = splitString(build.effectParam, "|")
    table.sort(data, self.sortByCamp)

    local effect = {}

    for _, solt in ipairs(data) do
        local paramStr = ""
        local effectCnt = table.getn(effectSolts)
        
        for cnt, param in ipairs(effectSolts) do
            if atoi(cnt) == atoi(solt.cnt) then
                paramStr = string.join("", paramStr, "<c 84e9aaff>", param, "<c ffffffff>")
            else
                paramStr = string.join("", paramStr, param)
            end
            
            if cnt < effectCnt then
                paramStr = string.join("", paramStr, "/")
            end
        end

        local effectStr = string.join("", "<s 18>", getLang(build.effectDialog, paramStr)) 
        table.insert(effect, effectStr)
    end

    return effect
end

function WorldCraftController:getAddDuelEffect(pointId, cnt)
    local build = self.pointId2build[tostring(pointId)]
    if not build then return "" end

    local effectSolts = splitString(build.effectParam, "|")

    local before = cnt - 1
    local beforeStr = effectSolts[before] or ""
    local nowStr = effectSolts[cnt]
    local paramStr = string.join("", beforeStr, " -> ", nowStr)
    return getLang(build.effectDialog, paramStr)
end

function WorldCraftController:updateDuelData(duel, showTip)
    if duel and duel.pointId then
        self.duel = {}

        self.duel.pointId = duel.pointId
        self.duel.startTime = math.floor(atoi(duel.st) / 1000)
        self.duel.applyEndTime = math.floor(atoi(duel.t2) / 1000)
        self.duel.selectEndTime = math.floor(atoi(duel.t3) / 1000)
        self.duel.endTime = math.floor(atoi(duel.et) / 1000)
        self.duel.forbidden = duel.forbidden
        self.duel.win = duel.win

        if showTip and self:checkCanApply() then
            self:showDuelApplyTip()
        end

        self:checkDuelIcon()
    end
end

function WorldCraftController:checkCanApply()
    local mineUid = PlayerInfoController:getUid()
    for _, uid in ipairs(self.duel.forbidden) do
        if mineUid == uid then
            return false
        end
    end

    return true
end

function WorldCraftController:checkDuelIcon()
    local now = GlobalData:call("getTimeStamp")

    if self.duel and now < self.duel.endTime then 
        self:tryCreateDuelIcon(self.duel.pointId) 
    end
end

function WorldCraftController:getDuelIcon(pointId)
	return { iconName = "game.worldCraft.duel.UIDuelIcon", iconType = 5, order = 4, data = {["pointId"] = pointId} }
end

function WorldCraftController:tryCreateDuelIcon(pointId)
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getDuelIcon(pointId), eventType = "create"})

end

function WorldCraftController:tryDestroyDuelIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getDuelIcon(), eventType = "destroy"})
end

----决斗塔----

----小地图----
function WorldCraftController:reqMiniMap()
    local cmd = MiniMapCmd:create()
    cmd:send()
end

----小地图----

function WorldCraftController:reqStatistics()
    local cmd = StatisticsCmd:create()
    cmd:send()
end

function WorldCraftController:getStatisticsIcon()
	return { iconName = "game.worldCraft.battle.UIStatisticsIcon", iconType = 5, order = 6 }
end

function WorldCraftController:tryCreateStatisticsIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getStatisticsIcon(), eventType = "create"})
end

function WorldCraftController:showWinLose(data)
    CCSafeNotificationCenter:postNotification("msg.craft.winlose")

	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local jsonFile = string.join("", rootPath, "lianmengjiesuan.json")
	local atlasFile = string.join("", rootPath, "sk_lianmengjiesuan.atlas")
    
    if cc.FileUtils:getInstance():isFileExist(jsonFile) == false
        or cc.FileUtils:getInstance():isFileExist(atlasFile) == false then
        return
    end

    local win = (data.win == "1")

    local animationName = "deffat"
	local battle_result_par_name1 = "deffat_lizi1.plist"
	local battle_result_par_name2 = "deffat_lizi2.plist"
	local scale1 = 1
	local scale2 = 1.5

	if win then -- 赢了
		animationName = "victory" 
		battle_result_par_name1 = "victory_lizi1.plist"
		battle_result_par_name2 = "victory_lizi2.plist"
		scale1 = 0.7
		scale2 = 1
    end
    
    local node = cc.Node:create()

	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local battle_result_par_1 = ParticleController:call("createParticleForLua", rootPath .. "skinparticle/" .. battle_result_par_name1)
	local battle_result_par_2 = ParticleController:call("createParticleForLua", rootPath .. "skinparticle/" .. battle_result_par_name2)
	battle_result_par_1:setPosition(0, 0)
	battle_result_par_1:setScale(scale1)
	battle_result_par_2:setPosition(0, 0)
	battle_result_par_2:setScale(scale2)
    node:addChild(battle_result_par_2)
    node:addChild(battle_result_par_1)

    local winSize = cc.Director:getInstance():getIFWinSize()
    node:setPosition(winSize.width / 2, winSize.height / 2)

    local animationObj = IFSkeletonAnimation:call("create", jsonFile, atlasFile)
    if animationObj then
        animationObj:setToSetupPose()
        animationObj:setAnimation(0, animationName, false)
        animationObj:setPosition(0, 0)

        local function callback(event) node:removeFromParent() end
        animationObj:registerSpineEventHandler(callback, spEventType.SP_ANIMATION_COMPLETE)
        
        node:addChild(animationObj)
    end

    local tipLayer = SceneController:call("getCurrentLayerByLevel", LEVEL_TIP)
    if tipLayer then tipLayer:addChild(node) end

    return animationObj, node
end

function WorldCraftController:purge()
    self:unschedule()
    
    unregisterScriptObserver(self, "msg.craft.startTp")
    unregisterScriptObserver(self, "msg.craft.checkTp")
    unregisterScriptObserver(self, "msg.craft.minimap")
    unregisterScriptObserver(self, "msg.craft.boss")
    unregisterScriptObserver(self, "msg.craft.showArea")
    unregisterScriptObserver(self, "msg.craft.gatherExp")
    unregisterScriptObserver(self, "msg.craft.checkGather")
    unregisterScriptObserver(self, "msg.craft.queueTip")
    unregisterScriptObserver(self, "msg.craft.throne")
    unregisterScriptObserver(self, "msg.craft.showStatistics")

    s_WorldCraftInstance = nil
end

return WorldCraftController