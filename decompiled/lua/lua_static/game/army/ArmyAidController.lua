--[[ 
    新手士兵援助控制类
    2019.8.5   Awen
 ]]

local ArmyAidController = class("ArmyAidController")
local _ArmyAidController = _ArmyAidController or nil

function ArmyAidController.getInstance()
    if not _ArmyAidController then 
        _ArmyAidController = ArmyAidController.new() 
    end
    return _ArmyAidController
end

-- 处理C++调用
function ArmyAidController:fireEventRef( key, dict )
	-- Dprint('ArmyAidController:fireEvenntRef key='..key)
	if key == "reqInfo" then
		self:reqInfo()
    elseif key == "reqData" then
        self:reqData()
    elseif key == "isAlarm" then
	    -- Dprint('ArmyAidController:fireEvenntRef key='..key, self.v_state)
        if self.v_state == 1 then
            dict:setObject(CCString:create("1"), "state")
            dict:setObject(CCString:create("icon_watchtower2.png"), "icon")
        end
	end
end

-- ------------------------
-- 请求信息
local ArmyAidInfoCmd = class("ArmyAidInfoCmd",LuaCommandBase)
function ArmyAidInfoCmd.create()
    local ret = ArmyAidInfoCmd.new()
    ret:initWithName("soldierHelp.info")
    ret:send()
end

function ArmyAidInfoCmd:handleReceive(dict)
    Dprint("ArmyAidInfoCmd:handle data+++")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("ArmyAidInfoCmd:handle error+++")
        return tbl
    end
    ArmyAidController.getInstance():ackInfo(tbl)
    return true
end

function ArmyAidController:reqInfo()
    Dprint('ArmyAidController:reqInfo')
    if CCCommonUtilsForLua:isFunOpenByKey("new_player_troops") then
        ArmyAidInfoCmd.create()
    end
end

function ArmyAidController:ackInfo( data )
    if data == nil then
        return
    end

    self.v_state = atoi(data.state)   --0：未开启  1：已开启  2：正在发兵
    if self.v_state == 2 then
        self:genMarch(data)
    end
end

-- ------------------------
-- 请求部队数据
local ArmyAidDataCmd = class("ArmyAidDataCmd",LuaCommandBase)
function ArmyAidDataCmd.create()
    Dprint('ArmyAidDataCmd.create')
    local ret = ArmyAidDataCmd.new()
    ret:initWithName("soldierHelp.request")
    ret:send()
end

function ArmyAidDataCmd:handleReceive(dict)
    Dprint("ArmyAidDataCmd:handle data+++")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("ArmyAidDataCmd:handle error+++")
        return tbl
    end
    ArmyAidController.getInstance():ackData(tbl)
    return true
end

function ArmyAidController:reqData()
    Dprint('ArmyAidController:reqData', self.v_state)
    if CCCommonUtilsForLua:isFunOpenByKey("new_player_troops") and self.v_state == 1 then
        ArmyAidDataCmd.create()
    end
end

function ArmyAidController:ackData( data )
    if data == nil then
        return
    end
    self.v_state = atoi(data.state)   --0：未开启  1：已开启  2：正在发兵
    self.guideId = data.guideId
    if self:genMarch(data) then
        -- 警报
        CCSafeNotificationCenter:postNotification("screenAlarm_hide")
        Drequire("game.UIComponent.ScreenAlarmView"):create({fadeTime = "1", fadeType = "green"})

        local scheduler = cc.Director:getInstance():getScheduler()
        if self.v_entryId then  
            scheduler:unscheduleScriptEntry(self.v_entryId)              
            self.v_entryId = nil
        end
        local function callBack()
            CCSafeNotificationCenter:postNotification("screenAlarm_hide")
            scheduler:unscheduleScriptEntry(self.v_entryId)
            self.v_entryId = nil
        end
        self.v_entryId = scheduler:scheduleScriptFunc(function() callBack() end, 30, false)
    end
end

-- 生成队列
function ArmyAidController:genMarch(data)
    Dprint("ArmyAidController:genMarch", self.v_isGen)
    if nil == self.v_isGen then
        if self.v_state == 1 then
            -- 加引导
            if string.isNilOrEmpty(self.guideId) == false then
                PopupViewController:call("removeAllPopupView")
                self.guideId = nil
            end
        end
        local _stamp = GlobalData:call("getTimeStamp") + 1
        local _startTime = (tonumber(data.start_time) or 0) / 1000
        local _endTime = (tonumber(data.arrive_time) or 0) / 1000
        Dprint("ArmyAidController:genMarch", _stamp, _startTime, _endTime)
        if _startTime <= _stamp and _endTime > _stamp then
            self.v_isGen = true
            -- 创建队列
            local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
            local serverId = playerInfo:getProperty("selfServerId")
            local _uuid = "ArmyAidController:genMarch"
            local marchInfo = {
                ["uuid"] = _uuid,
                ["sp"] = tostring(WorldController:call("getIndexByPoint", ccp(600, 600))),
                ["dp"] = tostring(WorldController:call("getInstance"):call("getSelfCityIndex")),
                ["st"] = tostring(data.start_time),
                ["et"] = tostring(data.arrive_time),
                ["mType"] = tostring(MarchMethodType.MethodDeal),
                ["tType"] = tostring(WorldCityType.CityTile),
                ["oType"] = tostring(PlayerType.PlayerKing),
                ["sType"] = tostring(MarchStateType.StateMarch),
                ["o"] = getLang("182253"),--182253=王国部队
                ["color"] = tostring(177036036),
                ["ouid"] = playerInfo:getProperty("uid"),
            }

            local dict = luaToDict(marchInfo)
            local arr = CCArray:create()
            arr:addObject(dict)
            WorldController:call("initMarchInfo", arr, serverId)

            -- 创建敌人信息：armyId,count
            -- "troops" = "107009;10000|107109;10000|107209;10000|107309;10000"
            local _armyList = {}
            for i,v in ipairs(string.split(data.troops, "|") or {}) do
                local _army = string.split(v, ";")
                if _army and #_army >= 2 then
                    table.insert(_armyList, {
                        ["armyId"] = tostring(_army[1]),
                        ["count"] = tostring(_army[2]),
                    })
                end
            end
            local enemyInfo = {
                ["uuid"] = _uuid,
                ["uid"] = tostring(ThroneId),
                ["arrivalTime"] = tostring(data.arrive_time),
                ["createTime"] = tostring(data.start_time),
                ["name"] = getLang("182253"),--182253=王国部队
                ["xy"] = tostring(WorldController:call("getIndexByPoint", ccp(600, 600))),
                ["defXy"] = tostring(WorldController:call("getInstance"):call("getSelfCityIndex")),
                ["super"] = "0",
                ["defType"] = "1",
                ["type"] = "41",
                ["pic"] = "604405",
                ["serverId"] = tostring(serverId),
                ["soldiers"] = _armyList
            }
            local enemyDict = luaToDict(enemyInfo)
            EnemyInfoController:call("pushEnemyData", enemyDict)

            CCSafeNotificationCenter:postNotification("msg_watch_tower")
            return true
        end
    end
    return false
end

-- ------------------------
-- 推送数据
function ArmyAidController:pushData(data)
    self:ackData(data)
end

-- 完成时推送
function ArmyAidController:pushFinish(data)
    self.v_state = atoi(data.state)   --0：未开启  1：已开启  2：正在发兵

    local dict = CCDictionary:create()
    dict:setObject(CCString:create("1"), "type")
    dict:setObject(CCString:create(getLang("182253")), "title")    --182253=王国部队
    dict:setObject(CCString:create(getLang("182251")), "desc")    --182251=领主大人，王国的援军已经到达城堡
    CCSafeNotificationCenter:postNotification("UIComponent::showBattleReportTip", dict)

    if PopupViewController:call("getCurrentPopupView") then
        LuaController:flyHint("", "", getLang("182251"))
    end
    if isFunOpenByKey("new_player_troops2") then
        self.v_isGen = nil
        self.guideId = nil
    else
        if data.next_help_time then
            local scheduler = cc.Director:getInstance():getScheduler()
            if self.v_entryNextId then  
                scheduler:unscheduleScriptEntry(self.v_entryNextId)              
                self.v_entryNextId = nil
            end
            local function callBack()
                self.v_isGen = nil
                self:reqInfo()
                scheduler:unscheduleScriptEntry(self.v_entryNextId)
                self.v_entryNextId = nil
            end
            local _nextTime = tonumber(data.next_help_time) / 1000 - getTimeStamp() + 5
            Dprint('ArmyAidController:pushFinish', _nextTime)
            if _nextTime > 0 then
                self.v_entryNextId = scheduler:scheduleScriptFunc(function() callBack() end, _nextTime, false)
            end
        end
    end
end

-- 清理数据
function ArmyAidController:purge(  )
    self.v_state = 0
    self.v_isGen = nil
    self.guideId = nil
    local scheduler = cc.Director:getInstance():getScheduler()
    if self.v_entryId then  
        scheduler:unscheduleScriptEntry(self.v_entryId)              
        self.v_entryId = nil
    end
    if self.v_entryNextId then  
        scheduler:unscheduleScriptEntry(self.v_entryNextId)              
        self.v_entryNextId = nil
    end
end

return ArmyAidController