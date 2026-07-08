-- @Author:fenghaibin 
-- @Date: 2020-04-15
-- @Description: 命运之子信息控制类

local DestinyChildMgr = class("DestinyChildMgr")
local _DestinyChildMgr = _DestinyChildMgr or nil
local DestinyChildShowType = "277"

function DestinyChildMgr.getInstance()
    if not _DestinyChildMgr then 
        _DestinyChildMgr = DestinyChildMgr.new() 
    end
    return _DestinyChildMgr
end

-- 活动是否开启
function DestinyChildMgr:isOpen()
    if not isCrossServerNow() and CCCommonUtilsForLua:isFunOpenByKey("destiny_child") then 
        local obj = ActivityController:call("getActObj", "57535")
        local nowtime = getWorldTime()
        if obj then
            local sT = tonumber(obj:getProperty("startTime"))
            local eT = tonumber(obj:getProperty("endTime"))
            self.startTime = sT
            self.endTime = eT
            -- cclog("DestinyChildMgr:checkOpen will reqData %s,%s",sT,eT)
            if nowtime >= sT and nowtime < eT and self:isResReady() then
                self:reqData()
                return true
            end
        end
    end
    return false
end

-- 请求打开界面数据
function DestinyChildMgr:reqData()
	utils.requestServer( 'destinychild.data', nil, nil, function ( tbl )
		-- utils.dump( tbl, 'destinychild.data,,,' )
        self.m_curData = tbl
        self:reqRewards()
        self:getInfoEvent():emit(tbl)
    end )
end

-- 开启记录
function DestinyChildMgr:reqHistoryRecord()
	utils.requestServer( 'destinychild.historyrecord', nil, nil, function ( tbl )
		-- utils.dump( tbl, 'destinychild.historyrecord,,,' )
        self:getRecordInfoEvent():emit(tbl)
	end )
end

-- 占卜
function DestinyChildMgr:reqDivination()
	utils.requestServer( 'destinychild.divination', nil, nil, function ( tbl )
		-- utils.dump( tbl, 'destinychild.divination,,,' )
        if self.m_curData and tbl then
            self.m_curData.canBuy = tbl.canBuy
            self.m_curData.canDivination = tbl.canDivination
            self.m_curData.onlyCode = tbl.onlyCode
            self.m_curData.orderId = tbl.orderId
        end
        self:getInfoEvent():emit(self.m_curData)
	end )
end

function DestinyChildMgr:getInfoEvent(  )
	local infoEvent = self.m_infoEvent
	if not infoEvent then
	    infoEvent = utils.getEventClass(  ):create()
	    self.m_infoEvent = infoEvent
	end
	return infoEvent
end
function DestinyChildMgr:getRecordInfoEvent( )
    local recordInfoEvent = self.recordInfoEvent
	if not infoEvent then
	    infoEvent = utils.getEventClass(  ):create()
	    self.recordInfoEvent = infoEvent
	end
	return infoEvent
end

function DestinyChildMgr:parseSpeaker(cur)
    if not cur 
        or table.isNilOrEmpty( cur.para ) 
        or cur.activityId ~= "57535" then
		return ''
	end
	return getLang(cur.dialog, unpack(cur.para))
end

function DestinyChildMgr:getExchangeItemData( )
    local libaoList = LiBaoController.getInstance():getExchangeListByShowType(DestinyChildShowType)
    return not table.isNilOrEmpty(libaoList) and libaoList[1] or nil
end

function DestinyChildMgr:getCurState()
    return self.m_curData and self.m_curData.state or "2"
end

function DestinyChildMgr:getActEndTime()
    if self.m_curData and self.m_curData.endTime then
        local endTime = tonumber(self.m_curData.endTime) / 1000
        return endTime
    end
end

function DestinyChildMgr:getActShowTime()
    if self.m_curData and self.m_curData.showTime then
        local showTime = tonumber(self.m_curData.showTime) / 1000
        return showTime
    end
end

function DestinyChildMgr:reqRewards()
    local rewardIdList = {}
    local idRwd = self.m_curData and self.m_curData.lotteryReward
    if not string.isNilOrEmpty( idRwd ) then
        if not self:getRewards( idRwd ) then
            table.insert(rewardIdList,idRwd)
        end
    end
    -- utils.dump(rewardIdList,"DestinyChildMgr:reqRewards~~~")
    if not table.isNilOrEmpty(rewardIdList) 
        and self:getRewardRequester() 
        and self:getRewardRequester().startReqIds then
        self:getRewardRequester():startReqIds(rewardIdList)
    end
end

function DestinyChildMgr:getRewardRequester()
    local rewardRequster = utils.getReqMultiRewardImplClass():new()
    rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
        self:onGetRewardDetailBack(data,fromType)
    end
    return rewardRequster
end

function DestinyChildMgr:onGetRewardDetailBack(data,fromType)
    -- utils.dump(data, "DestinyChildMgr:onGetRewardDetailBack")
    self.rewardList = data
end

function DestinyChildMgr:getRewards( rwdId )
    if self.rewardList then 
        return table.find(self.rewardList, function(cur)
            return cur.id == rwdId
        end)
    else 
        return nil
    end
end

function DestinyChildMgr:getLocalMarkKey()
    local uid = utils.getSelfUid()
    return uid and "DestinyChildMarkKey"..uid or "DestinyChildMarkKey"
end

function DestinyChildMgr:canSeeNotice( )
    local flag_normal = CCCommonUtilsForLua:isFunOpenByKey("destiny_child_notice")
    if flag_normal then
        local flag_gm = CCCommonUtilsForLua:isFunOpenByKey("destiny_child_only_gm")
        return not flag_gm or GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gmFlag") == 1
    end
    return false
end

function DestinyChildMgr:isResReady()
    return CCLoadSprite:call("loadDynamicResourceByName", string.format("DestinyChild_face"))
    -- return true
end

function DestinyChildMgr:getRedDotCount()
    local lastMarkTime = cc.UserDefault:getInstance():getIntegerForKey(self:getLocalMarkKey(), 0)
    local timestamp = GlobalDataCtr.getTimeStamp()
    if lastMarkTime == 0 or timestamp > lastMarkTime then 
        return 1
    else
        return 0
    end
end

return DestinyChildMgr