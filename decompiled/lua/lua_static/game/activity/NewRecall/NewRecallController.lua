local NewRecallController = class("NewRecallController")

function NewRecallController:fireCommonEvent(newkey, data)
    if self:getFunOpen() == false 
        or self:checkTimeRight() == false
        then
        return
    end

    if newkey == "createNewRecallView" then
        if self.m_data.userType == "1" then
            local lua_path = "game.activity.NewRecall.NewRecallActivityView"
            local view = Drequire(lua_path):create()
            PopupViewController:addPopupView(view)
        else
            local lua_path = "game.activity.NewRecall.NewRecallUnActivityView"
            local view = Drequire(lua_path):create()
            PopupViewController:addPopupView(view)
        end
    elseif newkey == "checkRecallOpen" then
        data:setObject(CCBool:create(true), "result")
    end
end

function NewRecallController:initData(dict)
    local params = dict:objectForKey("newRecallInfo")
    if params then
        self.m_data = dictToLuaTable(params)
        dump(self.m_data, "NewRecallController initData 11111111111")
        self.m_data.endTime = tonumber(self.m_data.endTime)/1000
        self.m_funOpenKey = nil
        -- self.m_data.startTime = tonumber(self.m_data.startTime)/1000
        self.m_taskData = nil
    end
end

-- -------------------------------------- 消息逻辑部分 Start --------------------------------------
-- -- 获取信息界面
local NewRecallCmdGetInfo = class("NewRecallCmdGetInfo", LuaCommandBase)
function NewRecallCmdGetInfo.create(callBack)
    local ret = NewRecallCmdGetInfo.new()
    ret:initWithName("newrecall.info")
    ret._callBack = callBack
    dump(" NewRecallCmdGetInfo.create() ~~~~~~~~~~")
    return ret
end

function NewRecallCmdGetInfo:handleReceive(dict)
    dump(" NewRecallCmdGetInfo.handleReceive() ~~~~~~~~~~")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    if self._callBack then
        self._callBack(tbl)
    end
    return true
end

-- 输入激活码
local NewRecallCmdAcitivityCode = class("NewRecallCmdAcitivityCode", LuaCommandBase)
function NewRecallCmdAcitivityCode.create(code, callBack)
    local ret = NewRecallCmdAcitivityCode.new()
    ret:initWithName("newrecall.input.code")
    ret:putParam("code", CCString:create(code))
    ret._callBack = callBack
    dump(" NewRecallCmdAcitivityCode.create() ~~~~~~~~~~")
    return ret
end

function NewRecallCmdAcitivityCode:handleReceive(dict)
    dump(" NewRecallCmdAcitivityCode.handleReceive() ~~~~~~~~~~")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    if self._callBack then
        self._callBack(tbl)
    end

    return true
end

-- -- 每日登陆领取奖励
local NewRecallCmdDailyTask = class("NewRecallCmdDailyTask", LuaCommandBase)
function NewRecallCmdDailyTask.create(callBack)
    local ret = NewRecallCmdDailyTask.new()
    ret:initWithName("newrecall.get.tasks")
    ret._callBack = callBack
    dump(" NewRecallCmdDailyTask.create() ~~~~~~~~~~")
    return ret
end

function NewRecallCmdDailyTask:handleReceive(dict)
    dump(" NewRecallCmdDailyTask.handleReceive() ~~~~~~~~~~")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    if self._callBack then
        self._callBack(tbl)
    end

    return true
end

-- -- 每日登陆领取奖励
local NewRecallCmdDailyReward = class("NewRecallCmdDailyReward", LuaCommandBase)
function NewRecallCmdDailyReward.create(callBack)
    local ret = NewRecallCmdDailyReward.new()
    ret:initWithName("newrecall.login.reward")
    ret._callBack = callBack
    dump(" NewRecallCmdDailyReward.create() ~~~~~~~~~~")
    return ret
end

function NewRecallCmdDailyReward:handleReceive(dict)
    dump(" NewRecallCmdDailyReward.handleReceive() ~~~~~~~~~~")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    if self._callBack then
        self._callBack(tbl)
    end

    return true
end

-- -------------------------------------- 消息逻辑部分 ended --------------------------------------

function NewRecallController:getFunOpen()
    if not UiCompoentControoller.checkHasInitData() then
        return CCCommonUtilsForLua:isFunOpenByKey("new_recall_invite")
    else
        if self.m_funOpenKey == nil then
            self.m_funOpenKey = CCCommonUtilsForLua:isFunOpenByKey("new_recall_invite")
        end
        return self.m_funOpenKey
    end
end

function NewRecallController:checkTimeRight()
    if not self.m_data or not self.m_data.userType then
        return false
    end
    local curTime = getWorldTime()
    dump("curTime "..tostring(curTime).." and endTime is: "..tostring(self.m_data.endTime))
    if curTime > self.m_data.endTime then
        return false
    end

    return true
end

function NewRecallController:getLeftTime()
    if not self.m_data or not self.m_data.userType then
        return ""
    end

    local curTime = getWorldTime()
    if curTime > self.m_data.endTime then
        return ""
    end
    return format_time(self.m_data.endTime - curTime)
end

function NewRecallController:ctor()
    self.getDataInfoKey = "NewRecall.info.key"
    self.getRewardInfoKey = "NewRecall.accept.keys"
    self.addCodeInfoKey = "NewRecall.add.code"
    -- self.m_data = {
    --     ["endTime"]   = 1497549600,
    --     ["startTime"] = "1497376800000",
    --     ["userType"]  = "0",
    -- }

    -- self.m_Infodata = {
    --      ["code"]           = "78POCPCK2HK2",
    --      ["curDay"]         = "1",
    --      ["infoDic"] = {
    --      },
    --      ["loginRewardArr"] = {
    --         [1] = {
    --             ["reward"] = {
    --               [1] = {
    --                   ["type"]  = "0",
    --                   ["value"] = "2000",
    --               },
    --               [2] = {
    --                   ["type"]  = "3",
    --                   ["value"] = "2000",
    --               },
    --             },
    --             ["rewardId"] = "230100",
    --         },
    --         [2] = {
    --             ["reward"] = {
    --               [1] = {
    --                   ["type"]  = "0",
    --                   ["value"] = "2000",
    --               },
    --               [2] = {
    --                   ["type"]  = "3",
    --                   ["value"] = "2000",
    --               },
    --             },
    --             ["rewardId"] = "230100",
    --         },
    --         [3] = {
    --             ["reward"] = {
    --               [1] = {
    --                   ["type"]  = "0",
    --                   ["value"] = "2000",
    --               },
    --               [2] = {
    --                   ["type"]  = "3",
    --                   ["value"] = "2000",
    --               },
    --             },
    --             ["rewardId"] = "230100",
    --         },
    --         [4] = {
    --             ["reward"] = {
    --               [1] = {
    --                   ["type"]  = "0",
    --                   ["value"] = "2000",
    --               },
    --               [2] = {
    --                   ["type"]  = "3",
    --                   ["value"] = "2000",
    --               },
    --             },
    --             ["rewardId"] = "230100",
    --         },
    --         [5] = {
    --             ["reward"] = {
    --               [1] = {
    --                   ["type"]  = "0",
    --                   ["value"] = "2000",
    --               },
    --               [2] = {
    --                   ["type"]  = "3",
    --                   ["value"] = "2000",
    --               },
    --               [3] = {
    --                   ["type"]  = "0",
    --                   ["value"] = "2000",
    --               },
    --               [4] = {
    --                   ["type"]  = "3",
    --                   ["value"] = "2000",
    --               },
    --               [5] = {
    --                   ["type"]  = "0",
    --                   ["value"] = "2000",
    --               },
    --               [6] = {
    --                   ["type"]  = "3",
    --                   ["value"] = "2000",
    --               },
    --             },
    --             ["rewardId"] = "230100",
    --         }
    --     },
    --     ["todayGet"]       = "0",
    --  }

    -- self.m_taskData = {
    --     [1] = {
    --         ["state"]  = "0",
    --         ["taskId"] = "9021701",
    --     },
    --     [2] = {
    --         ["state"]  = "0",
    --         ["taskId"] = "9021702",
    --     },
    --     [3] = {
    --         ["state"]  = "0",
    --         ["taskId"] = "9021703",
    --     },
    --     [4] = {
    --         ["state"]  = "0",
    --         ["taskId"] = "9021704",
    --     },
    -- }

end

function NewRecallController:getDataInfo()
    local function callBack(data)
        -- dump(data, "NewRecallController:getDataInfo")
        self.m_Infodata = data
        CCSafeNotificationCenter:call("postNotification", self.getDataInfoKey)
    end
    local cmd = NewRecallCmdGetInfo.create(callBack)
    cmd:send()
    -- callBack(self.m_Infodata)
end

function NewRecallController:getInfo()
    return self.m_Infodata
end

function NewRecallController:getDailyReward()
    local function callBack(data)
        -- dump(data, "NewRecallController:getDailyReward data is: ")
        self.m_Infodata.todayGet = "1"
        CCSafeNotificationCenter:call("postNotification", self.getRewardInfoKey)
    end
    local cmd = NewRecallCmdDailyReward.create(callBack)
    cmd:send()
end

function NewRecallController:isUnActivity()
    if self.m_data and self.m_data.userType == "0" then
        return true
    end

    return false
end

function NewRecallController:getDailyTask()
    local function callBack(data)
        self.m_taskData = data
        -- dump(data, "NewRecallController:getDailyTask data is: ")
    end
    local cmd = NewRecallCmdDailyTask.create(callBack)
    cmd:send()
end

function NewRecallController:getTaskInfo()
    return self.m_taskData
end

function NewRecallController:addActivityCode(code)
    local function callBack(data)
        dump(data, "addActivityCode data is:")
        local tbl = self.m_Infodata.inviteArr
        tbl[#tbl + 1] = data
        -- self.m_taskData = data
        CCSafeNotificationCenter:call("postNotification", self.addCodeInfoKey)
    end
    local cmd = NewRecallCmdAcitivityCode.create(code, callBack)
    cmd:send()
end
return NewRecallController