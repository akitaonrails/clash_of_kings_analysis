local ActivityRankListController = class("ActivityRankListController")


-- 领取奖励
local rankListInfoCmd = class("rankListInfoCmd", LuaCommandBase)
function rankListInfoCmd.create(cmdName, index, callBack)
    local ret = rankListInfoCmd.new()
    ret:initWithName(cmdName)
    ret._callBack = callBack
    ret._index = index
    dump(" rankListInfoCmd.create() ~~~~~~~~~~")
    return ret
end

function rankListInfoCmd:handleReceive(dict)
    dump(" rankListInfoCmd.handleReceive() ~~~~~~~~~~11  ")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    if self._callBack then
        self._callBack(self.name, self._index, tbl)
    end

    return true
end

function ActivityRankListController:ctor()
    self.postInfoKey = "activityRankListBtnNotify"
    self.postHideKey = "activityRankNameHideNotify"
end

    -- myHide:int
    -- myRank:int
    -- rankList:   
    --   array:单个对象：
    --   uid:String，
    --   name:String ，
    --   pic:String，
    --   picVer:int，
    --   val:long，
    --   hideKing:int


--  reward = {
--   {
--     min = "1",
--     max = "1",
--     reward = {...}
--   },
--   {
--     min = "2",
--     max = "5",
--     reward = {...}
--   },
--   {
--     min = "5",
--     max = "10",
--     reward = {...}
--   },
--   {
--     min = "11",
--     max = "100",
--     reward = {...}
--   },
-- }
function ActivityRankListController:getRankListData(cmdName)
    return self[cmdName]
end

-- 获取排行信息
function ActivityRankListController:getRankListInfoCmd(cmdName, btnIndex)
    local function callBack(key, index, data)
        -- dump(data, "callBack ["..key.."] is:")
        self[key] = data
        local indexKey = CCInteger:create(index)
        CCSafeNotificationCenter:call("postNotification", self.postInfoKey, indexKey)
    end

    local cmd = rankListInfoCmd.create(cmdName, btnIndex, callBack)
    cmd:send()
end
-- 切换名称显隐
function ActivityRankListController:hideRankNameCmd(cmdName, btnIndex, dataName)
    local function callBack(key, index, data)       
        -- dump(data, "ActivityRankListController:hideRankNameCmd data is: ")

        local indexKey = CCInteger:create(index)
        self[dataName].myHide = data.myHide
        CCSafeNotificationCenter:call("postNotification", self.postHideKey, indexKey)
    end

    local cmd = rankListInfoCmd.create(cmdName, btnIndex, callBack)
    cmd:send()
end

return ActivityRankListController