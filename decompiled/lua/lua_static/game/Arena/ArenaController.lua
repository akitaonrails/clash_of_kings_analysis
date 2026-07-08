require("game.command.ArenaCommand")

ArenaController = class("ArenaController")
function ArenaController:ctor(  )
    self.data = {}
    self.m_score = 0
    self.m_opponentScore = 0
    self.side = {}
    self.endTime = 0
    self.totalTime = 0
end

function ArenaController:dtor(  )
    
end

local _instance = nil 

function ArenaController.getInstance(  )
    if nil == _instance then
        _instance = ArenaController.new()
    end
    return _instance
end

function ArenaController.purge(  )
    if nil ~= _instance then
        _instance:dtor()
    end
    _instance = nil
end

function ArenaController:initData(params, dataConfig)
    if params == nil then
        return
    end
    local arenaPlayerArray = params:objectForKey("arenaPlayerArray")
    if arenaPlayerArray then
        local arr = arrayToLuaTable(arenaPlayerArray)
        if arr ~= nil then
            self.side = arr
            dump(self.side, "ArenaController:initData")
        end
    end

    if params:objectForKey("arenaEndTime") then
        self.endTime = tonumber(params:valueForKey("arenaEndTime"):getCString()) / 1000
    end

    if dataConfig ~= nil then
        local fightArena = dataConfig:objectForKey("fight_arena")
        if fightArena ~= nil then
            fightArena = dictToLuaTable(fightArena)
            if fightArena ~= nil then
                -- dump(fightArena, "ArenaController:initData dataConfig is ")
                self.totalTime = tonumber(fightArena["k1"]) * 60
            end
        end
    end

    self:scroePushHandler(params)
end

function ArenaController:openArenaView()
    local lua_path = "game.Arena.ArenaEnterView"
    package.loaded[lua_path] = nil
    require(lua_path)
    PopupViewController:addPopupView(ArenaEnterView:create())
    MyPrint("click fubin m_arenaNode")
end

function ArenaController:startArenaApply()
    if self.data["state"] == 0 then
        local cmd = ArenaApplyCommand:create()
        cmd:send()
    end
end

function ArenaController:endArenaApply(params)
    -- body
    MyPrint("end ArenaApplyCommand")
    local state = tonumber(params["state"]) or 0
    local rankScore = tonumber(params["rankScore"]) or 0
    local time = tonumber(params["time"]) or 0
    MyPrint("state: "..tostring(state).."  rankScore:  "..tostring(rankScore).."  time:  "..tostring(time))
    self.data["state"] = state
    self.data["rankScore"] = rankScore
    self.data["time"] = time
    CCSafeNotificationCenter:postNotification("msg_arena_enter")
end

function ArenaController:startArenaEnter()
    local cmd = ArenaEnterCommand:create()
    cmd:send()
    MyPrint("start ArenaEnterCommand")
end

function ArenaController:endArenaEnter(params)
    MyPrint("end ArenaEnterCommand")
    SceneController:call("setChangeSceneType", BattleChangeType.OtherServer)
    GameController:call("crossServerHandler", params, true)
end

function ArenaController:startArenaInfo()
    self.data["state"] = 0
    local cmd = ArenaInfoCommand:create()
    cmd:send()
    MyPrint("start ArenaInfoCommand")
end

function ArenaController:endArenaInfo(params)
    MyPrint("end ArenaInfoCommand")
    local state = tonumber(params["state"]) or 0
    local rankScore = tonumber(params["rankScore"]) or 0
    local time = tonumber(params["time"]) or 0
    MyPrint("state: "..tostring(state).."  rankScore:  "..tostring(rankScore).."  time:  "..tostring(time))
    self.data["state"] = state
    self.data["rankScore"] = rankScore
    self.data["time"] = time
    CCSafeNotificationCenter:postNotification("msg_arena_enter")
end

function ArenaController:startArenaLeave()
    local cmd = ArenaLeaveCommand:create()
    cmd:send()
    MyPrint("start ArenaLeaveCommand")
end

function ArenaController:endArenaLeave(params)
    MyPrint("end ArenaLeaveCommand")
    SceneController:call("setChangeSceneType", BattleChangeType.OwnServer)
    GameController:call("crossServerHandler", params, true)
end

function ArenaController:pushArenaData(params)
    MyPrint("push click fubin m_arenaNode")

    local state = tonumber(params:valueForKey("state"):getCString())
    local rankScore = tonumber(params:valueForKey("rankScore"):getCString())
    local time = tonumber(params:valueForKey("time"):getCString())
    MyPrint("state: "..tostring(state).."  rankScore:  "..tostring(rankScore).."  time:  "..tostring(time))
    self.data["state"] = state
    self.data["rankScore"] = rankScore
    self.data["time"] = time
    CCSafeNotificationCenter:postNotification("msg_arena_enter")
end

function ArenaController:getArenaState()
    return self.data["state"]
end

function ArenaController:getArenaTroopData()
    if self.data["army"] == nil then
        self.data["army"] = {}
    end
    return self.data["army"]
end

function ArenaController:getArenaTroop()
    local cmd = ArenaTroopCommand:create()
    cmd:send()
end

function ArenaController:endArenaTroop(params)
    -- body
    MyPrint("ArenaController:endArenaTroop")
    self.data["army"] = {}
    self.data["army"] = params["armyArray"]
    
    local troopMsg = ""
    if #self.data["army"] > 0 then
        MyPrint("ArenaController:endArenaTroop  1")
        local cnt = #self.data["army"]
        for i=1,cnt do
            local tmpArmy = self.data["army"][i]
            troopMsg = troopMsg..tostring(tmpArmy["armyId"])..";"..tostring(tmpArmy["count"])
            if i ~= cnt then
                troopMsg = troopMsg.."|"
            end
            MyPrint("army index "..tostring(i).." armyId: "..tostring(tmpArmy["armyId"]).." count: "..tostring(tmpArmy["count"]))
        end
    else 
        MyPrint("ArenaController:endArenaTroop  2")
    end

    TroopsController:call("getInstance"):call("setArenaTroopData", troopMsg)
    CCSafeNotificationCenter:postNotification("msg_arena_troop")
end

function ArenaController:scroePushHandler(params)
    if params == nil then
        return
    end

    if params:objectForKey("fightArenaScore0") == nil then
        return
    end

    if params:objectForKey("fightArenaScore1") == nil then
        return
    end

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local uid = playerInfo:getProperty("uid")
    local mySide = -1
    for i=1,#self.side do
        if self.side[i].uid == uid then
            mySide = tonumber(self.side[i].side)
            break
        end
    end

    local score0 = 0
    local score1 = 0
    if params:objectForKey("fightArenaScore0") then
        score0 = tonumber(params:valueForKey("fightArenaScore0"):getCString())
    end

    if params:objectForKey("fightArenaScore1") then
        score1 = tonumber(params:valueForKey("fightArenaScore1"):getCString())
    end    

    if mySide == 0 then
        self.m_score = score0
        self.m_opponentScore = score1
    elseif mySide == 1 then
        self.m_score = score1
        self.m_opponentScore = score0
    end
    MyPrint("ArenaController:scroePushHandler m_score is "..tostring(self.m_score))
    MyPrint("ArenaController:scroePushHandler m_opponentScore is "..tostring(self.m_opponentScore))
end
