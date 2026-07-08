local activityController = class("activityController_57113")
local _instance = nil
-------------------------------------- 消息逻辑部分 start --------------------------------------
-- 协议：groupbuys.info
-- 数据格式：{
--   "rewardArr": [{                //奖励数组  各档位对应奖励ID
--     "reward": "248836",
--     "level": 1
--   },
--   {
--     "reward": "248837",
--     "level": 20
--   },
--   {
--     "reward": "248838",
--     "level": 50
--   },
--   {
--     "reward": "248839",
--     "level": 100
--   },
--   {
--     "reward": "248840",
--     "level": 200
--   },
--   {
--     "reward": "248841",
--     "level": 500
--   }],
--   "userPoint": 0,   //玩家自己购买几份
--   "totalBuy": 0,   //联盟共购买几份
--   "buyArr": [{            //联盟购买历史数组  
--     "name": "1111",
--     "uid": "111",
--     "point":10,
--     "time":11111111L
--   },
--   {
--     "name": "2222",
--     "uid": "222",
--     "point":10,
--     "time":22222L
--   }],
--   "exchangeArr": [{            //礼包对应份数关系
--     "exchangeId": "759047",
--     "exchangePoint": 1
--   },
--   {
--     "exchangeId": "759048",
--     "exchangePoint": 5
--   }],
--   "buyMax": 10,   //最大购买份数
--   "canBuy": true  //是否可购买   具体哪个礼包置灰 哪个高亮 自己算一下~~~
-- }
local groupbuysCmdGetInfo = class("groupbuysCmdGetInfo", LuaCommandBase)
function groupbuysCmdGetInfo.create()
    local ret = groupbuysCmdGetInfo.new()
    ret:initWithName("groupbuys.info")
    return ret
end

function groupbuysCmdGetInfo:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    tbl.sTime = tonumber(tbl.sTime)/1000
    tbl.eTime = tonumber(tbl.eTime)/1000
    tbl.cTime = tonumber(tbl.cTime)/1000
    tbl.totalBuy = tonumber(tbl.totalBuy)
    tbl.userPoint = tonumber(tbl.userPoint)
    tbl.buyMax = tonumber(tbl.buyMax)

    if tbl.canBuy == "1" then
        tbl.canBuy = true
    else
        tbl.canBuy = false
    end
    for i, reward in pairs(tbl.rewardArr) do
        reward.level = tonumber(reward.level)
    end

    for i, buyData in pairs(tbl.buyArr) do
        buyData.time = tonumber(buyData.time)
    end

    table.sort( tbl.buyArr, function (a, b)
        return a.time > b.time
    end)

    _instance:getInfoCallBack(tbl)
    return true
end
-------------------------------------- 消息逻辑部分 ended --------------------------------------
function activityController.getInstance()
    if _instance == nil then
        _instance = activityController.new()
    end
    return _instance
end
function activityController:ctor(id)
   
end

function activityController:purge(id)
    self.activityInfo = nil
end

function activityController:initBaseInfo()
    local cmd = groupbuysCmdGetInfo.create()
    cmd:send()
end
-- 取界面逻辑初始数据
function activityController:getActivityInfo()
    if not self.activityInfo then
        self:initBaseInfo()
        return {}
    else
        return self.activityInfo
    end
end

-- 回调通知为activityGetInfo_ + 活动id
function activityController:getInfoCallBack(tbl)
    self.activityInfo = tbl

    CCSafeNotificationCenter:call("postNotification", "activityGetInfo_57133")
end

return activityController