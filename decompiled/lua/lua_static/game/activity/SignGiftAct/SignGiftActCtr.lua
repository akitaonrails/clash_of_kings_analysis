--7日签到好礼界面
local superClass = require("game.controller.KpiActMgr")
local SignGiftActCtr = class("SignGiftActCtr",superClass)

local _instance = nil
function SignGiftActCtr.getInstance()
    if _instance == nil then
        _instance = SignGiftActCtr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function SignGiftActCtr:reset(  )
    superClass.reset(self)
end
function SignGiftActCtr:ctor()
    superClass.ctor(self,"57674"," 57674_face","new_server_seven_login_open")
end

-- 请求打开界面数据
function SignGiftActCtr:reqData()
    utils.requestServer('new_server_seven_login.data', {}, nil, function ( tbl )
         self:parseData(tbl)
    end )
end
function SignGiftActCtr:parseData(tbl)
   -- dump(tbl,"SignGiftActCtr:parseData------",10)
    if  tbl.dataObjs then
        self.daysData = {}
        local list = {}
        for k,v in pairs(tbl.dataObjs) do
            --day第几天，freeRewardId免费奖励字段，payRewardId付费奖励
            --freeReceive免费领奖状态：1已领取，0未领取 payReceive付费奖励领奖状态 ：1已领取，0未领取
            --exchangeId礼包id state 礼包状态 1已购买0未购买 
            self.daysData[tonumber(k)] = v
            local rewards = GlobalData:call("getCachedRewardData", v.freeRewardId)
            if not rewards then
               table.insert(list,v.freeRewardId)
            end
            local giftrewards = GlobalData:call("getCachedRewardData", v.payRewardId)
            if not giftrewards then
               table.insert(list,v.payRewardId)
            end
        end
        if #list > 0 then
            GlobalData:call("shared"):call("requestMultiRewardData", list)
         end
        self:sortDays()
    end
    self:postRedCount()
    CCSafeNotificationCenter:postNotification("SignGiftAct_refresh")
end
function SignGiftActCtr:sortDays()
    self.days = {}
    local curDay = self:getCurDay()
    local len =  #self.daysData
    for i=curDay,len do
        table.insert(self.days,i)
    end
    
    for i=1,curDay do
        if i < curDay then
            table.insert(self.days,i)
        end
    end
end
function SignGiftActCtr:getCurDay()
    local now = getWorldTime()
    local day = math.ceil( (now - self.startTime)/(24*3600) )
    return day
end
----type1.免费奖励 2.收费奖励
function SignGiftActCtr:reqReward(type,day)
    utils.requestServer('new_server_seven_login.receive', {{"type",CCString:create(type)},{"receiveId",CCString:create(day)}}, nil, function ( tbl )
         if not table.isNilOrEmpty(tbl.rewards) then
            createTableFlyReward(tbl.rewards)
         end
         day = tonumber(day)
         if self.daysData[day] then
            local receive = type == "1" and "freeReceive" or "payReceive"
            self.daysData[day][receive] = "1"
         end
         self:postRedCount()
         CCSafeNotificationCenter:postNotification("SignGiftAct_refresh")
    end )
end
--------------------------------------------------------
--活动是否开启
function SignGiftActCtr:isOpen()
    if isCrossServerNow() then return false end
    if  not CCCommonUtilsForLua:isFunOpenByKey("new_server_seven_login_open") then return false end
    local obj = ActivityController:call("getActObj", self.m_actId)
    if obj then
        local sT = tonumber(obj:getProperty("startTime"))
        local eT = tonumber(obj:getProperty("endTime"))
        self.startTime = sT
        self.endTime = eT
        local nowtime = getWorldTime()
        if nowtime >= sT  and nowtime < eT then
           return true
        end
    end
    return false
end

function SignGiftActCtr:showPopView(  )
    if self:isOpen() then
        local view =Drequire("game.activity.SignGiftAct.SignGiftActView"):create()
        PopupViewController:addPopupInView(view)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
    end
end

--小红点计算
function SignGiftActCtr:getRedDotCount(  )
    if not self:isOpen() then
        return 0
    end
    if not self.daysData and not self.isRequest then
        self.isRequest = true
        self:reqData()
    end
    local count = 0
    if not table.isNilOrEmpty(self.daysData) then
        local curDay = self:getCurDay()
        for i,v in ipairs(self.daysData) do
            local day = tonumber(v.day)
            if (curDay == day and v.freeReceive == "0") or (curDay >= day and v.payReceive == "0" and v.state == "1") then
                count = count + 1
            end
        end
    end
    return count
end


function SignGiftActCtr:postRedCount()
    local ctlType = self:getActControlType()
    local count = self:getRedDotCount()
    if count > 0 then
        require("game.RedDotMgr.KpiActRedDotMgr").getInstance(ctlType):addDot(self.m_actId,true)
    else
        require("game.RedDotMgr.KpiActRedDotMgr").getInstance(ctlType):removeDot(self.m_actId)
    end
end

return SignGiftActCtr
