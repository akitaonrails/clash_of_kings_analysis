local UserRewardController = class("UserRewardController")

function UserRewardController:fireCommonEvent(newkey, data)
    if self:getFunOpen() == false then
        return
    end
    if newkey == "createDragonTreasureNode" then
        -- 如果v1开了 不显示地图上的龙宝箱
        -- 如果跨服,不请求龙数据
        -- 之前的逻辑是在地图上龙宝箱里请求龙数据
        if self:isFlagV1Open() then
            if not isCrossServerNow() then
                self:getDataInfo()
            end
            return false
        end
        local parent = tolua.cast(data,"cc.Node")
        if not parent then
            return false
        end
        local cell = Drequire("game.activity.UserReward.UserRewardBuildCell").new()
        parent:addChild(cell)
    elseif newkey == "getDataInit" then
        self:getDataInfo()
    elseif newkey == "showPayUserReward" then
        local view = Drequire("game.activity.UserReward.UserRewardView"):create()
        PopupViewController:addPopupView(view)
    end
end
-------------------------------------- 消息逻辑部分 ended --------------------------------------
-- 获取信息界面
local userpayrewardCmdGetInfo = class("userpayrewardCmdGetInfo", LuaCommandBase)
function userpayrewardCmdGetInfo.create(callBack)
    local ret = userpayrewardCmdGetInfo.new()
    ret:initWithName("userpayreward.info")
    ret._callBack = callBack
    -- dump(" userpayrewardCmdGetInfo.create() ~~~~~~~~~~")
    return ret
end

-- curDay  int  当前是周几
-- confArr  数组  单个对象格式：day  int(0-6)
--         rewardId int 奖励ID
--         rewards  数组奖励格式
-- acceptArr 数组 单个对象格式  day int(0-6)
--       flag 0或1  领取或者非领取
--       time long 领取时间 可忽略
-- isBuy boolean 是否购买
-- exchangeId string 礼包ID

-- "<var>" = {
--     "_cok_"      = "1159606246"
--     "acceptArr" = {
--         1 = {
--             "day"  = "0"
--             "flag" = "0"
--             "time" = "0"
--         }
--         2 = {
--             "day"  = "1"
--             "flag" = "0"
--             "time" = "0"
--         }
--         3 = {
--             "day"  = "2"
--             "flag" = "0"
--             "time" = "0"
--         }
--         4 = {
--             "day"  = "3"
--             "flag" = "0"
--             "time" = "0"
--         }
--         5 = {
--             "day"  = "4"
--             "flag" = "0"
--             "time" = "0"
--         }
--         6 = {
--             "day"  = "5"
--             "flag" = "0"
--             "time" = "0"
--         }
--         7 = {
--             "day"  = "6"
--             "flag" = "0"
--             "time" = "0"
--         }
--     }
--     "addingTime" = "1496127962"
--     "confArr" = {
--         1 = {
--             "day"      = "0"
--             "rewardId" = "239173"
--             "rewards" = *MAX NESTING*
--         }
--         2 = {
--             "day"      = "1"
--             "rewardId" = "239174"
--             "rewards" = *MAX NESTING*
--         }
--         3 = {
--             "day"      = "2"
--             "rewardId" = "239175"
--             "rewards" = *MAX NESTING*
--         }
--         4 = {
--             "day"      = "3"
--             "rewardId" = "239176"
--             "rewards" = *MAX NESTING*
--         }
--         5 = {
--             "day"      = "4"
--             "rewardId" = "239177"
--             "rewards" = *MAX NESTING*
--         }
--         6 = {
--             "day"      = "5"
--             "rewardId" = "239178"
--             "rewards" = *MAX NESTING*
--         }
--         7 = {
--             "day"      = "6"
--             "rewardId" = "239179"
--             "rewards" = *MAX NESTING*
--         }
--     }
--     "curDay"     = "2"
--     "exchangeId" = "760292"
--     "infoDic" = {
--     }
--     "isBuy"      = "1"
-- }


function userpayrewardCmdGetInfo:handleReceive(dict)
    
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    -- dump(tbl," userpayrewardCmdGetInfo.handleReceive() ~~~~~~~~~~")
    if self._callBack then
        self._callBack(tbl)
    end
    return true
end

-- 领取奖励
local userpayrewardCmdAccept = class("userpayrewardCmdAccept", LuaCommandBase)
function userpayrewardCmdAccept.create(callBack)
    local ret = userpayrewardCmdAccept.new()
    ret:initWithName("userpayreward.accept")
    ret._callBack = callBack
    -- dump(" userpayrewardCmdAccept.create() ~~~~~~~~~~")
    return ret
end

-- day int(0-6:周日-周六)
-- reward 数组 同以前的格式
-- {
--    "_cok_"      = "1159606259"
--    "addingTime" = "1496128061"
--    "day"        = "2"
--    "infoDic" = {
--    }
--    "reward" = {
--        1 = {
--            "type"  = "7"
--            "value" = *MAX NESTING*
--        }
--        2 = {
--            "type"  = "7"
--            "value" = *MAX NESTING*
--        }
--        3 = {
--            "type"  = "7"
--            "value" = *MAX NESTING*
--        }
--        4 = {
--            "type"  = "7"
--            "value" = *MAX NESTING*
--        }
--        5 = {
--            "type"  = "7"
--            "value" = *MAX NESTING*
--        }
--    }
-- }

function userpayrewardCmdAccept:handleReceive(dict)
    
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    -- utils.dump(tbl," userpayrewardCmdAccept.handleReceive() ~~~~~~~~~~")
    if self._callBack then
        self._callBack(tbl)
    end

    return true
end


-- 协议V1
--[[
    通信协议：
打开界面
userpayreward.newinfo>{}
A(object) {
  isBuy 买过了没
  rewardDays 普通奖励领取的数据，0;3;5表示周日、周三、周五领过
  specialRewardDays 特殊奖励领取的数据，0;3;5表示周日、周三、周五领过
  process 进度条进度数
  processStr 进度条宝箱领取数据, 1;3;5 表示领过1、3、5号宝箱
}
B(object) {
  isBuy 买过了没
  rewardDays 普通奖励领取的数据，0;3;5表示周日、周三、周五领过
  specialRewardDays 特殊奖励领取的数据，0;3;5表示周日、周三、周五领过
  process 进度条进度数
  processStr 进度条宝箱领取数据, 1;3;5 表示领过1、3、5号宝箱
}
currDay(number) 0~6 周日~周六
configArr(array) { 每日领奖数据
  day 周几
  exchangeId 礼包id
  rewardId 奖励id
  rewards 奖励内容
  goods_flash 发光道具
}
processConfigArray(array) { 进度条数据
  exchangeId 礼包id
  index2Score key为宝箱索引 value为宝箱需要的积分
  index2Reward key为宝箱索引 value为宝箱奖励
}


领每日奖励（包括尊享奖励）
userpayreward.newaccept>{"exchangeId":"A", "specialReward":true}
exchangeId 要领哪个礼包的奖励
specialReward 要领尊享好礼？

服务器返回：
rewardArray 奖励信息
A(object) { 用来刷新界面
  isBuy 买过了没
  rewardDays 普通奖励领取的数据，0;3;5表示周日、周三、周五领过
  specialRewardDays 特殊奖励领取的数据，0;3;5表示周日、周三、周五领过
  process 进度条进度数
  processStr 进度条宝箱领取数据, 1;3;5 表示领过1、3、5号宝箱
}

领进度条奖励
userpayreward.acceptboxreward>{"exchangeId":"A", "boxIndex":1}
exchangeId 要领哪个礼包的奖励
boxIndex 要领哪个宝箱的奖励

服务器返回：
rewardArray 奖励信息
A(object) { 用来刷新界面
  isBuy 买过了没
  rewardDays 普通奖励领取的数据，0;3;5表示周日、周三、周五领过
  specialRewardDays 特殊奖励领取的数据，0;3;5表示周日、周三、周五领过
  process 进度条进度数
  processStr 进度条宝箱领取数据, 1;3;5 表示领过1、3、5号宝箱
}

]]
-- 获取进度宝箱奖励
local getBoxCmd = class("getBoxCmd", LuaCommandBase)
function getBoxCmd.create(eId,boxIndex)
    local ret = getBoxCmd.new()
    ret:initWithName("userpayreward.acceptboxreward")
    ret:putParam("exchangeId",CCString:create(eId))
    ret:putParam("boxIndex",CCInteger:create(boxIndex))
    -- cclog(" getBoxCmd.create() ~~~~~~~~~~ %s,%s",eId,boxIndex)
    return ret
end

function getBoxCmd:handleReceive(dict)
    -- dump(" getBoxCmd.handleReceive() ~~~~~~~~~~")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    -- dump(tbl," getBoxCmd:handleReceive ~~~~~~~~~~")

    _G.UserRewardController:pushBoxData(tbl)
    createTableFlyReward(tbl.rewardArray)

    return true
end

-- 获取信息界面V1
local userpayrewardCmdGetInfoV1 = class("userpayrewardCmdGetInfoV1", LuaCommandBase)
function userpayrewardCmdGetInfoV1.create(callBack)
    local ret = userpayrewardCmdGetInfoV1.new()
    ret:initWithName("userpayreward.newinfo")
    ret._callBack = callBack
    -- dump(" userpayrewardCmdGetInfoV1.create() ~~~~~~~~~~")
    return ret
end

function userpayrewardCmdGetInfoV1:handleReceive(dict)
    
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    if not tbl.configArray then
        return true
    end

    -- utils.dump(tbl," userpayrewardCmdGetInfoV1.handleReceive() ~~~~~~~~~~abc")
    _G.UserRewardController:reOrderData(tbl)
    tbl.confArr = tbl.configArray
    _G.UserRewardController:buildAccept(tbl)

    -- _G.UserRewardController.m_actOpen = tbl.specialActivityOpen == "1"
    self:buildBuyFlag(tbl)
    tbl.curDay = tbl.currDay
    if self._callBack then
        self._callBack(tbl)
    end
    return true
end

--[[
    specialRewardDays 尊享

    活动开了且 付过费 使用 specialRewardDays,rewardDays 可以领两份奖励
    活动开了且 没有付过费 使用 rewardDays 只能领普通奖励

    活动没开 付过费 使用 rewardDays 只能领普通奖励
    活动没开 没有付过费 使用 rewardDays 不能领普通奖励
]]

function UserRewardController:reOrderData( tbl )
    local ld = self:getLocalData()
    local switchOrder = ld.dragon_cfg
    if not string.isNilOrEmpty(switchOrder) then

        local switchOrderArr = string.split(switchOrder,";")
        if #switchOrderArr > 1 then
            local tm = {}
            tm[ld.black_id] = 1000
            tm[ld.blue_id] = 2000
            table.sort(tbl.configArray,function ( first,second )
                return tm[first.exchangeId] + tonumber(first.day) < tm[second.exchangeId] + tonumber(second.day)
            end)
        end
    end
end

function UserRewardController:_buildAccept( tbl,eId )
    local exchangeId1 = eId

    local eInfo1 = tbl[exchangeId1]
    assert(eInfo1,string.format( "no %s in userpayreward.newinfo",exchangeId1))

    local acceptArr1 = self:getEmptyAccept()
    self:attachFlag(acceptArr1,"flag",eInfo1.rewardDays)
    self:attachFlag(acceptArr1,"flag1",eInfo1.specialRewardDays)
    -- tbl.acceptArr = acceptArr1
    return acceptArr1
end

function UserRewardController:buildAccept( tbl )
    local exchangeId1 = self:getBlackDragonId()
    tbl.acceptArr = self:_buildAccept(tbl,exchangeId1)

    local exchangeId2 = self:getBlueDragonId()
    if table.find(tbl.configArray,function ( cur )
        return cur.exchangeId == exchangeId2
    end) then
        tbl.acceptArr1 = self:_buildAccept(tbl,exchangeId2)
    end
end

function UserRewardController:attachFlag( acceptArr,flagKey,flagReward )
    if not string.isNilOrEmpty(flagReward) then
        local splitArr = string.split(flagReward,";")
        for _,v in ipairs(splitArr) do
            local aa = table.find(acceptArr,function ( cur )
                return cur.day == v
            end)
            aa[flagKey] = "1"
        end
    end
end

function UserRewardController:getEmptyAccept(  )
    local res = {}
    for i=1,7 do
        table.insert(res,{
            day = tostring(i-1),
            flag = "0",
            flag1 = "0"
        })
    end
    return res
end

function userpayrewardCmdGetInfoV1:buildBuyFlag( tbl )
    local exchangeId1 = _G.UserRewardController:getBlackDragonId()
    local eInfo1 = tbl[exchangeId1]
    assert(eInfo1,string.format( "no %s in userpayreward.newinfo",exchangeId1))
    tbl.isBuy = tostring(eInfo1.isBuy)


    local exchangeId2 = _G.UserRewardController:getBlueDragonId()

    if table.find(tbl.configArray,function ( cur )
        return cur.exchangeId == exchangeId2
    end) then
        local eInfo2 = tbl[exchangeId2]
        assert(eInfo2,string.format( "no %s in userpayreward.newinfo",exchangeId2))
        tbl.isBuy1 = tostring(eInfo2.isBuy)

        if tbl.isBuy1 == '0' then
            _G.UserRewardController:tryMakeLibaoEndTimeLonger()
        end
    end
end


--[[
    领每日奖励（包括尊享奖励）
userpayreward.newaccept>{"exchangeId":"A", "specialReward":true}
exchangeId 要领哪个礼包的奖励
specialReward 要领尊享好礼？

服务器返回：
rewardArray 奖励信息
A(object) { 用来刷新界面
  isBuy 买过了没
  rewardDays 普通奖励领取的数据，0;3;5表示周日、周三、周五领过
  specialRewardDays 特殊奖励领取的数据，0;3;5表示周日、周三、周五领过
  process 进度条进度数
  processStr 进度条宝箱领取数据, 1;3;5 表示领过1、3、5号宝箱
}
]]
local userpayrewardCmdAcceptV1 = class("userpayrewardCmdAcceptV1", LuaCommandBase)
function userpayrewardCmdAcceptV1.create(callBack,eId,isSpecil)
    local ret = userpayrewardCmdAcceptV1.new()
    ret:initWithName("userpayreward.newaccept")
    ret:putParam("exchangeId",CCString:create(eId))
    ret:putParam("specialReward",CCBool:create(not not isSpecil))
    ret._callBack = callBack
    -- cclog(" userpayrewardCmdAcceptV1.create() ~~~~~~~~~~ %s,%s",eId,isSpecil)
    return ret
end

function userpayrewardCmdAcceptV1:handleReceive(dict)
    
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    local lastInfoData = _G.UserRewardController.m_data
    local lastCurrDay = lastInfoData.curDay
    tbl.curDay = lastCurrDay
    tbl.day = lastCurrDay
    _G.UserRewardController:pushBoxData(tbl)

    local tv,tk = _G.UserRewardController:findBoxData(tbl)
    local t_acceptArr = _G.UserRewardController:_buildAccept(tbl,tk)
    local acceptKey = tk == _G.UserRewardController.m_exchangeId1 and "acceptArr1" or "acceptArr"
    lastInfoData[acceptKey] = t_acceptArr

    -- dump(tbl," userpayrewardCmdAcceptV1.handleReceive() ~~~~~~~~~~")
    if self._callBack then
        self._callBack(tbl)
    end

    return true
end

-------------------------------------- 消息逻辑部分 ended --------------------------------------
function UserRewardController:getFunOpen()
    if not UiCompoentControoller.checkHasInitData() then
        -- cclog("getFunOpen %s",CCCommonUtilsForLua:isFunOpenByKey("pay_user_reward"))
        return CCCommonUtilsForLua:isFunOpenByKey("pay_user_reward")
    else
        if self.m_funOpenKey == nil then
            self.m_funOpenKey = CCCommonUtilsForLua:isFunOpenByKey("pay_user_reward")
        end
        -- cclog("getFunOpen %s",self.m_funOpenKey)
        return self.m_funOpenKey
    end
end

function UserRewardController:findBoxData( tbl )
    local tv,tk = table.find(tbl,function ( cur )
        return not not cur.processStr
    end)
    return tv,tk
end

function UserRewardController:pushBoxData( tbl )
    local tv,tk = self:findBoxData(tbl)
    if tv then
        self.m_data[tk] = tv
    end

    self.m_blackBoxTip = nil
    self.m_blueBoxTip = nil

    self.m_boxGetEvent:emit(tbl)
end

function UserRewardController:ctor()
    self.m_data = {}
    self.getDataInfoKey = "userpayreward.info.key"
    self.getRewardInfoKey = "userpayreward.accept.keys"
    self.m_boxGetEvent = utils.getEventClass():new()
    self:reset()
    self:getLocalData()

    self.m_exchangeId = self:getBlackDragonId()
    self.m_exchangeId1 = self:getBlueDragonId()
    guiCommonGlobal.controllerAutoPurge(self)
end

function UserRewardController:getBoxEvent(  )
    return self.m_boxGetEvent
end

function UserRewardController:mulRewardBy( r,mul )
    local res = {}
    for k,v in ipairs(r) do
        res[k] = {}
        res[k].type = v.type
        res[k].value = {}
        res[k].value.id = v.value.id 
        res[k].value.num = v.value.num * mul 
    end
    return res
end

function UserRewardController:append( t1,t2 )


    local t = {}
    for i = #t2,1,-1 do
        local f = clone(t2[i])
        f.rewards = self:mulRewardBy(t2[i].rewards,10)
        table.insert(t,f)
    end

    for _,v in ipairs(t) do
        table.insert(t1,v)
    end
end

function UserRewardController:getDataInfo()
    -- cclog(" UserRewardController:getDataInfo() %s",debug.traceback())
    local function callBack(data)
        self.m_data = data

        if self.m_data.processConfigArray then
            local speid = self:getBlueDragonId()
            for _,v in ipairs(self.m_data.processConfigArray) do
                v.boxReward = string.splitNSep(v.index2Reward,"|;")
                v.boxScore = string.splitNSep(v.index2Score,"|;")
                v.isSpecil = v.exchangeId == speid
            end
        end
        -- utils.dump(self.m_data,"self.m_data.confArr")
        self.m_isBuy = data.isBuy == '1'
        self.m_isBuy1 = data.isBuy1 == '1'
        CCSafeNotificationCenter:call("postNotification", self.getDataInfoKey)
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)

        local ctlr = WelfareIntegrateMainController.getCtrlerByKey("integrateDragonGift")
        if ctlr and ctlr.postRedCount then 
            ctlr:postRedCount()
        end
    end


    local cmd = self:isFlagV1Open() and userpayrewardCmdGetInfoV1.create(callBack) or userpayrewardCmdGetInfo.create(callBack)
    cmd:send()
end

function UserRewardController:getReward(eId,isSpecil)
    local isBlue = eId == self.m_exchangeId1
    local acceptKey = isBlue and "acceptArr1" or "acceptArr"
    local flagKey = isSpecil and "flag1" or "flag"

    local function callBack(data)
        if not self:isFlagV1Open() then
            for key, accept in ipairs(self.m_data.acceptArr) do
                if accept.day == data.day then
                    accept.flag = "1"
                end
            end
        end
        if isBlue then
            self:updateLastBlueRwdSt()
        end
        self.m_data.curDay = data.day
        createTableFlyReward(data.reward or data.rewardArray)
        CCSafeNotificationCenter:call("postNotification", self.getRewardInfoKey)
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)

        local ctlr = WelfareIntegrateMainController.getCtrlerByKey("integrateDragonGift")
        if ctlr and ctlr.postRedCount then 
            ctlr:postRedCount()
        end
    end

    -- local eId = isSpecil and self.m_exchangeId1 or self.m_exchangeId
    local cmd = self:isFlagV1Open() and userpayrewardCmdAcceptV1.create(callBack,eId,isSpecil) or
    userpayrewardCmdAccept.create(callBack)
    cmd:send()
end

function UserRewardController:getDayRewardStKey(  )
    return "dailr_blue"
end

function UserRewardController:updateLastBlueRwdSt(  )
    local t_st = tostring(utils.timeNow(  ))
    utils.accessLocal( self:getDayRewardStKey(), t_st )
end

function UserRewardController:getWholeDayByLeftTime( lt )
    local one_day_sec = 86400
    local whole_day = math.ceil(lt / one_day_sec)
    local timeNow = utils.timeNow(  )
    repeat
        local last_get = utils.accessLocal( self:getDayRewardStKey(), t_st, '' )
        -- 从未领取过奖励
        if string.isNilOrEmpty( last_get ) then
            break
        end

        local last_st = tonumber(last_get)
        -- 上次领取 但已经跨天
        if utils.trimTimeStampToZero(last_st) ~= utils.trimTimeStampToZero(timeNow) then
            break
        end

        -- 上次已领取 但还没跨天 得到的服务器剩余天数减1
        return tostring(math.max(0,whole_day - 1))

    until true

    return tostring(whole_day)
end

function UserRewardController:canGetReward()
    local result = false
    if self.m_data 
        and self.m_data.isBuy == "1" 
        then
        local acceptArr = self.m_data.acceptArr
        for key, info in pairs(acceptArr) do
            if info.day == self.m_data.curDay then
                if info.flag == "0" then
                    result = true
                end
                break
            end
        end
    end
    return result
end

function UserRewardController:reset(  )
    self.m_data = {}
    self.m_uid = utils.getSelfUid()
end

function UserRewardController:purge( )
    self:reset()
end

function UserRewardController:isBlueDragonOpen(  )

    local flag = not not (self.m_data and self.m_data[self:getBlueDragonId()])
    if not flag then
        -- cclog("UserRewardController return false")
        return false
    end

    local pro_info = self.m_data and table.find(self.m_data.processConfigArray,function ( cur )
        return cur.exchangeId == self:getBlueDragonId()
    end)

    local mainCityLv = tonumber(FunBuildController:call("getMainCityLv"))
    mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")

    return pro_info and (not pro_info.levelLimit or (tonumber(pro_info.levelLimit) and tonumber(pro_info.levelLimit) <= mainCityLv))
end

function UserRewardController:getBlueDragonId(  )
    -- return "764116"
    if not self:isFlagV1Open() then
        return
    end
    return self:getLocalData().blue_id
end

function UserRewardController:getBlackDragonId(  )
    if not self:isFlagV1Open() then
        return self.m_data and self.m_data.exchangeId or "760359"
    end
    return self:getLocalData().black_id
end

function UserRewardController:getLocalData(  )
    -- cclog("UserRewardController:getLocalData %s",self:isFlagV1Open())
    if not self:isFlagV1Open() then
        return
    end
    local ld = self.m_localData
    if not ld then
        ld = CCCommonUtilsForLua:getGroupByKey("dragon_gift")
        assert(not table.isNilOrEmpty(ld),"no dragon_gift in client xml")
        local keys = table.keys(ld)
        ld = ld[keys[1]]
        self.m_localData = ld
    end
    return ld
end

function UserRewardController:isBlueInTab1(  )
    if self.m_hadCheckBlueTab then
        -- cclog("isBlueInTab1 %s",self.m_hadCheckBlueTab)
        return self.m_hadCheckBlueTab
    end

    local switchOrder = self:getLocalData().dragon_cfg
    if not string.isNilOrEmpty(switchOrder) then

        local switchOrderArr = string.split(switchOrder,";")
        if #switchOrderArr > 1 then
            local f_id = switchOrderArr[1]
            self.m_hadCheckBlueTab = self:getLocalData().blue_id == f_id
            -- cclog("isBlueInTab1 %s",self.m_hadCheckBlueTab)
            return self.m_hadCheckBlueTab
        end
    end

    return false
end


function UserRewardController:isClaimGiftNoPurchaseOpen( isBlue )

    return self:isActOpen(isBlue)
end

function UserRewardController:isOpenBox( isBlue )
    if not isBlue then
        return false
    end
    if self.m_boxFlag then
        return self.m_boxFlag
    end

    self.m_boxFlag = CCCommonUtilsForLua:isFunOpenByKey("dragon_gift_process")
    if self.m_boxFlag then
        if not self.m_exchangeId1 then
            return false
        end

        local pd = self:getProgressData(self.m_exchangeId1)
        if table.isNilOrEmpty( pd ) then
            return false
        end
        
        return self.m_boxFlag
    end
end

function UserRewardController:isFlagV1Open(  )
    return true
end

function UserRewardController:getProgressData(eId)

    local nowProgressInfo = self.m_data[eId]
    local totalProgressInfo = table.find(self.m_data.processConfigArray,function ( cur )
        return cur.exchangeId == eId
    end)
    totalProgressInfo.processBoxStr = nowProgressInfo.processStr

    return utils.parseBoxProgressData(totalProgressInfo,nowProgressInfo.process,
        function ( boxInfo )
            getBoxCmd.create(eId,boxInfo._boxIndex__):send()
        end,"index2Score","index2Reward","processBoxStr","index2Goods")
end

function UserRewardController:getIntegrateCell(  )
    return self:isFlagV1Open() and {"game.WelfareIntegrate.dragonGift.integrateDragonGiftCell1","integrateDragonGiftCell1"} or
    {"game.WelfareIntegrate.dragonGift.integrateDragonGiftCell","integrateDragonGiftCell"}

    -- return false and {"game.WelfareIntegrate.dragonGift.integrateDragonGiftCell1","integrateDragonGiftCell1"} or
    -- {"game.WelfareIntegrate.dragonGift.integrateDragonGiftCell","integrateDragonGiftCell"}
end

function UserRewardController:accessLocal( key,value,default )
    default = default or ''
    key = key .. self.m_uid
    if value then
        CCUserDefault:sharedUserDefault():setStringForKey(key, value)
        CCUserDefault:sharedUserDefault():flush()
    else
        return CCUserDefault:sharedUserDefault():getStringForKey(key, default)
    end
end

function UserRewardController:hasFirstShowFlag(  )
    if self:isFlagV1Open() and self:isBlueDragonOpen() then
        return not self.m_isBuy and not self.m_isBuy1 and self:accessLocal("DragonGiftFS",nil,'0') == '1'
    end
end

function UserRewardController:unSetFirstShowFlag(  )
    if self:isFlagV1Open() and self:isBlueDragonOpen() then
        self:accessLocal("DragonGiftFS",'1')
    end
end

function UserRewardController:getNowDragonGiftsVersion(  )
    return self:getLocalData().ver or '0'
end

function UserRewardController:hasNewFlag(  )
    if self:isFlagV1Open() then
        local nowVersion = self:getNowDragonGiftsVersion()
        return tonumber(self:accessLocal("DrgaonGiftVersion",nil,'0')) < tonumber(nowVersion)
    end

end

function UserRewardController:unSetNewFlag(  )
    if self:isFlagV1Open() then
        local nowVersion = self:getNowDragonGiftsVersion()
        self:accessLocal("DrgaonGiftVersion",nowVersion)
    end
end

function UserRewardController:isActOpen( isBlue )
    if not self:isFlagV1Open() then
        return false
    end
    local actKey = isBlue and "blueAct" or "blackAct"
    if self[actKey] then
        return self[actKey]
    end

    local eId = isBlue and self.m_exchangeId1 or self.m_exchangeId
    local flag = eId and self.m_data and self.m_data[eId] and self.m_data[eId].specialActivityOpen
    flag = tonumber(flag or "0")
    flag = flag and utils.numberToBool(flag)
    self[actKey] = flag

    return flag
    -- return isBlue and self.m_actOpen or self.m_actOpen
end

function UserRewardController:getHadGetDays( eId )
    local t = self.m_data and self.m_data[eId]
    if t then
        return t and tonumber(t.process or '0') or 0
        -- local str = t.rewardDays
        -- if not string.isNilOrEmpty(str) then
        --     return #string.split(str,";")
        -- end
    end
    return 0
end

function UserRewardController:getExchangeIds(  )
    return {self.m_exchangeId,self:isBlueDragonOpen() and self.m_exchangeId1 or nil}
end

function UserRewardController:_getBoxTipCount( isBlue )
    if not self:isOpenBox(isBlue) then
        return 0
    end

    local tKey = isBlue and 'm_blueBoxTip' or 'm_blackBoxTip'
    
    local boxTip = self[tKey]
    if not boxTip then
        local eId = isBlue and self:getBlueDragonId() or self:getBlackDragonId()
        local pro_data = self:getProgressData(eId)
        boxTip = 0
        if not table.isNilOrEmpty( pro_data ) then
            boxTip = table.countKey(pro_data,function ( cur )
                return cur.state == '2'
            end)
        end
        
        self[tKey] = boxTip
    end

    return boxTip
end

function UserRewardController:_getTipCount( isBlue,curDay )
    if isBlue and not self:isBlueDragonOpen() then
        return 0
    end

    if not self.m_data then
        return 0
    end

    curDay = curDay or self.m_data.curDay

    local tipCount = 0
    local buyKey = isBlue and "isBuy1" or "isBuy"
    local buyFlag = self.m_data[buyKey] == "1"
    local actOpenFlag = self:isActOpen(isBlue)

    local acceptKey = isBlue and "acceptArr1" or "acceptArr"
    local tarr = self.m_data[acceptKey]
    if not tarr then
        return tipCount
    end

    if actOpenFlag then
        for k,v in ipairs(tarr) do
            if v.day == curDay then --今天可领
                local c1 = v.flag == "0" and 1 or 0
                local c2 = buyFlag and v.flag1 == "0" and 1 or 0

                tipCount = tipCount + c1 + c2
                break
            end
        end
    else
        for k,v in ipairs(tarr) do
            if v.day == curDay then --今天可领
                local c1 = buyFlag and v.flag == "0" and 1 or 0
                tipCount = tipCount + c1
                break
            end
        end
    end

    return tipCount
end

function UserRewardController:getTipCount( curDay )
    local c1 = self:_getTipCount(false,curDay)
    local c2 = self:_getTipCount(true,curDay)
    return c1 + c2
end

function UserRewardController:getActEndTime( isBlue )
    local isActOpen = self:isActOpen(isBlue)
    if isActOpen then
        local endTime = self.m_data and self.m_data.endTime
        if not string.isNilOrEmpty(endTime) and tonumber(endTime) then
            -- 红龙,黑龙活动共用一个时间 ,服务器如比约定
            return tonumber(endTime) / 1000
        end
    end
    return nil
end

function UserRewardController:ownDragon( isBlue )
    local buyFlag = isBlue and "isBuy1" or "isBuy"
    local dragonId = isBlue and self:getBlueDragonId() or self:getBlackDragonId()
    local isOwn = self.m_data and self.m_data[buyFlag] == '1'
    local ownTime = self.m_data and self.m_data[dragonId] and self.m_data[dragonId].overTime or '-2'
    return isOwn,tonumber(ownTime)
end

function UserRewardController:getDragonAvatar( isBlue )
    local dragonId = isBlue and self:getBlueDragonId() or self:getBlackDragonId()
    local tInfo = self.m_data and self.m_data.processConfigArray and table.find(self.m_data.processConfigArray,function ( cur )
        return cur.exchangeId == dragonId
    end)
    return tInfo and not string.isNilOrEmpty(tInfo.skinId) and tInfo.skinId or CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragonGift_avatar", "k7") or ""
end

function UserRewardController:tryMakeLibaoEndTimeLonger(  )
    local blueDragonId = self:getBlueDragonId()
    if blueDragonId then
        local itemInfo = LiBaoController.getInstance():getGoldExchangeItemById(blueDragonId)
        if not table.isNilOrEmpty(itemInfo) then
            local endTime = itemInfo['end']
            if getWorldTime() > endTime then
                local startTime = itemInfo['start']
                itemInfo['start'] = tostring(GlobalData:call("shared"):call("renewTime", tonumber(startTime)))
                itemInfo['end'] = tostring(GlobalData:call("shared"):call("renewTime", (endTime + 30 * 86400) * 1000))
                local dict = luaToDict(itemInfo)
                LiBaoController:call("updateGoldExchangeItem",dict)
            end
        end
    end
end

-- 是否可续费 只要当前时间小于此时间戳，且conItemId为空就允许续费
function UserRewardController:canReNew( exchangeId )
    local t_data = self.m_data

    local isBlue = exchangeId == self.m_exchangeId1
    local buyKey = isBlue and "isBuy1" or "isBuy"
    local buyFlag = t_data[buyKey] == "1"

    if not buyFlag then
        return false
    end

    local c_data = t_data and t_data[exchangeId]
    if not table.isNilOrEmpty( c_data ) then
        local conTime = c_data.conTime and tonumber(c_data.conTime)
        local conItemId = c_data.conItemId
        if conTime and conItemId then
            return conTime / 1000 < utils.timeNow(  ) and string.isNilOrEmpty( conItemId )
        end
    end
end

-- 是否在续费时期
function UserRewardController:isInRenewState( exchangeId )
    local t_data = self.m_data
    local c_data = t_data and t_data[exchangeId]
    if not table.isNilOrEmpty( c_data ) then
        local conItemId = c_data.conItemId
        return not string.isNilOrEmpty( conItemId )
    end

    return false
end

return UserRewardController