-- @Author:fenghaibin 
-- @Date: 2020-01-06
-- @Description: 每日必买信息控制类

local MustBuyDailyMgr = class("MustBuyDailyMgr")
local _MustBuyDailyMgr = _MustBuyDailyMgr or nil

---------------------------------Command start------------------------------------
-- 获取界面数据
local GetMustBuyDailyInfoCmd = class("GetMustBuyDailyInfoCmd",LuaCommandBase)
function GetMustBuyDailyInfoCmd.create()
    -- cclog("send req cheapexchangechain.data")
    local ret = GetMustBuyDailyInfoCmd.new()
    ret:initWithName("everydaymustbuy.data")
    ret:send()
end

function GetMustBuyDailyInfoCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("GetMustBuyDailyInfoCmd:handle error+++")
        return tbl
    end
    -- utils.dump(tbl, "GetMustBuyDailyInfoCmd:handleReceive+++ ")
    MustBuyDailyMgr.getInstance():ackData(tbl)
    CCSafeNotificationCenter:postNotification("MustBuyDailyView_refresh")
    return true
end

-- 领取免费礼品 
local ReqProcessRwdCmd = class("ReqProcessRwdCmd",LuaCommandBase)
function ReqProcessRwdCmd.create(targetIndex)
    local ret = ReqProcessRwdCmd.new()
    ret:putParam("targetIndex", CCInteger:create(targetIndex))
    ret:initWithName("everydaymustbuy.processreward")
    ret:send()
end

function ReqProcessRwdCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("ReqProcessRwdCmd:handle error+++")
        return tbl
    end
    -- utils.dump(tbl, "ReqProcessRwdCmd:handleReceive+++ ")
    createTableFlyReward(tbl.rewardArray)
    MustBuyDailyMgr.getInstance():ackFreeGiftData(tbl)
    return true
end
-- ---------------------------------Command end------------------------------------

function MustBuyDailyMgr.getInstance()
    if not _MustBuyDailyMgr then 
        _MustBuyDailyMgr = MustBuyDailyMgr.new() 
    end
    return _MustBuyDailyMgr
end

-- 活动是否开启
function MustBuyDailyMgr:isOpen()
    if not isCrossServerNow() and CCCommonUtilsForLua:isFunOpenByKey("every_day_must_buy") and self:isResReady() then 
        local obj = ActivityController:call("getActObj", "57489")
        local nowtime = tonumber(getWorldTime())
        if obj then
            local sT = tonumber(obj:getProperty("startTime"))
            local eT = tonumber(obj:getProperty("endTime"))
            self.endTime = eT
            -- cclog("MustBuyDailyMgr:checkOpen will reqData %s,%s",sT,eT)
            if nowtime >= sT  and nowtime < eT then
                if not self.reqed then
                    self:reqData()
                end
                self.reqed = true
                return true
            end
        end
    end
    return false
end

-- 请求打开界面数据
function MustBuyDailyMgr:reqData()
    GetMustBuyDailyInfoCmd.create()
end

function MustBuyDailyMgr:ackData(tbl)
    self.m_data = tbl
    if not self.rewardList then 
        self:reqRewards()
    end
end

function MustBuyDailyMgr:reqRewards()
    local rewardIdList = {}
    local paraReward = string.splitNSep( self.m_data.processRewardStr, "|;" )
    for k,v in ipairs(paraReward) do
        table.insert(rewardIdList,v[2])
    end

    if rewardIdList and self:getRewardRequester() then
        self:getRewardRequester():startReqIds(rewardIdList)
    end
end

function MustBuyDailyMgr:getRewardRequester()
    local rewardRequster = self.m_rewardRequester
    if not rewardRequster then
        rewardRequster = utils.getReqMultiRewardImplClass():new()
        self.m_rewardRequester = rewardRequster

        rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
            self:onGetRewardDetailBack(data,fromType)
        end
    end
    return rewardRequster
end

function MustBuyDailyMgr:onGetRewardDetailBack(data,fromType)
    -- utils.dump(data, "MustBuyDailyMgr:onGetRewardDetailBack")
    self.rewardList = data
    self:getProgressData()
end

function MustBuyDailyMgr:getRewards( index )
    if self.rewardList then 
        return self.rewardList[index]
    else 
        return nil
    end
end

function MustBuyDailyMgr:getProgressData()
    self.canGetProgressRwd = false
    local paraReward = string.splitNSep( self.m_data.processRewardStr, "|;" )
    local paraGoodsId = string.splitNSep( self.m_data.processGoodsIdStr, "|;" )
    local paraTargetNum = string.splitNSep( self.m_data.processTargetNumStr, "|;" )
    local paraProcess = string.splitNSep( self.m_data.processStr, ";" )
    local nowProgress, maxProcess = self.m_data.process, paraTargetNum[#paraTargetNum][2]
    self.processData = {}
    for k, v in ipairs(paraTargetNum) do
        local one = {
            fetchId = v[1],
            reward = paraReward[k][2],
            target = v[2],
            curPro = nowProgress, 
            maxPro = maxProcess,
            cornerStyle = true,
            cornerItem = paraGoodsId[k][2],
        }
        -- 0：未达成    1：已领取   2：已达成，未领取
        if table.findVar( paraProcess, v[1] ) then
            one.state = "1"
        elseif nowProgress >= v[2] then
            one.state = "2"
            self.canGetProgressRwd = true
        elseif nowProgress < v[2] then
            one.state = "0"
        end
        
        table.insert(self.processData, one)
    end

    if self.processData and #(self.processData) > 0 then
        table.sort(self.processData, function (a,b)
            return tonumber(a.target) < tonumber(b.target) 
        end)
        local len = #(self.processData)
        for i = 1, len do
            self.processData[i].getRewardFunc = function ( )
                return self:reqProcessRwd(self.processData[i].fetchId)
            end 
            if i == 1 then
                self.processData[1].bottom = "0"
            else
                self.processData[i].bottom = self.processData[i - 1].target
            end
        end
    end
    return self.processData
end

function MustBuyDailyMgr:reqProcessRwd( targetIndex )
    ReqProcessRwdCmd.create(targetIndex)
end

function MustBuyDailyMgr:ackFreeGiftData(tbl)
    self.reqData()
end

function MustBuyDailyMgr:isResReady()
    return CCLoadSprite:call("loadDynamicResourceByName", string.format("MustBuyDaily_face"))
    -- return true
end

function MustBuyDailyMgr:getCurData()
    return self.m_data
end

function MustBuyDailyMgr:initLocalData()
    self.localDatas = CCCommonUtilsForLua:getGroupByKey("every_day_must_buy")
end

function MustBuyDailyMgr:isCanBuyDay(idx)
    local canBuyDay = tonumber(self.m_data.nowDay) + 1
    return canBuyDay == idx and true or false
end

function MustBuyDailyMgr:getShowTips()
    if self.canGetProgressRwd then
        return 1
    end

    local lastEndTime = cc.UserDefault:getInstance():getIntegerForKey("integrateMustBuyDailyEndTime", 0)
    local nowtime = getWorldTime()
    if self.endTime and self.endTime > nowtime and lastEndTime < nowtime then
        return 1
    end

    if self.m_data and self.m_data.nowDay ~= "0" then
        for _,value in ipairs(self.m_data.exchangeArray) do
            if not table.isNilOrEmpty( value[self.m_data.nowDay] ) then
                -- utils.dump( value[self.m_data.nowDay], "getShowTips~~~~~~~~~~~~~" )
                for k,v in ipairs(value[self.m_data.nowDay]) do
                    if v.alreadyBuyTimes ~= "0" then
                        return 0
                    end
                end

                local lastMarkTime = cc.UserDefault:getInstance():getIntegerForKey("IntegrateMustBuyDailyClickedMarkTime", 0)
                local timestamp = GlobalDataCtr.getTimeStamp()
                if lastMarkTime == 0 or timestamp > lastMarkTime then 
                    return 1
                end
            end
        end
    end

    return 0
end

return MustBuyDailyMgr