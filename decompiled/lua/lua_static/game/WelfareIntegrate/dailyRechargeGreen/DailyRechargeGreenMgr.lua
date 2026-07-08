-- @Author:fenghaibin 
-- @Date: 2020-03-27
-- @Description: 每日礼包组 信息管理类
local DailyRechargeMgr = class("DailyRechargeMgr")
local _DailyRechargeMgr = _DailyRechargeMgr or nil
local RechargeShowType = "275"
function DailyRechargeMgr.getInstance()
    if not _DailyRechargeMgr then 
        _DailyRechargeMgr = DailyRechargeMgr.new() 
    end
    return _DailyRechargeMgr
end

-- 每日好礼新页面是否开启
function DailyRechargeMgr:isOpen()
    if CCCommonUtilsForLua:isFunOpenByKey("everyday_exchange_group") then 
        if not self.isReqData then
            self:isResReady()
            self:reqData()
            self.isReqData = true
        end
        return true
    end
    return false
end

-- 请求打开界面数据
function DailyRechargeMgr:reqData()
    utils.requestServer( 'everydayexchangegroup.data', nil, nil, function(tbl)
		-- utils.dump( tbl, 'everydayexchangegroup.data,,,' )
        DailyRechargeMgr:ackData(tbl)
	end )
end

function DailyRechargeMgr:ackData(tbl)
    self.m_curData = tbl
    self:reqRewards()
    self:getInfoEvent():emit()
end

-- 获取免费奖励
function DailyRechargeMgr:reqFreeReward()
    utils.requestServer( 'everydayexchangegroup.reward', nil, nil, function ( tbl )
		-- utils.dump( tbl, 'everydayexchangegroup.reward,,,' )
        createTableFlyReward(tbl.rewardArray)
        if self.m_curData then
            self.m_curData.freeRewarded = "1"
        end
        self:getInfoEvent():emit()
        -- DailyRechargeMgr:reqData()
	end )
end

function DailyRechargeMgr:getInfoEvent(  )
	local infoEvent = self.m_infoEvent
	if not infoEvent then
	    infoEvent = utils.getEventClass(  ):create()
	    self.m_infoEvent = infoEvent
	end
	return infoEvent
end

function DailyRechargeMgr:reqRewards()
    local rewardIdList = {}
    if self.m_curData and self.m_curData.freeReward then
        if not self:getRewardsById(self.m_curData.freeReward) then
            table.insert(rewardIdList,self.m_curData.freeReward)
        end
    end
    if not table.isNilOrEmpty(rewardIdList) 
        and self:getRewardRequester() 
        and self:getRewardRequester().startReqIds then
        self:getRewardRequester():startReqIds(rewardIdList)
    end
end

function DailyRechargeMgr:getRewardRequester()
    local rewardRequster = utils.getReqMultiRewardImplClass():new()
    rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
        self:onGetRewardDetailBack(data,fromType)
    end
    return rewardRequster
end

function DailyRechargeMgr:onGetRewardDetailBack(data,fromType)
    -- utils.dump(data, "DailyRechargeMgr:onGetRewardDetailBack", 10)
    self.rewardList = data
end

function DailyRechargeMgr:getRewardsById( id )
    if self.rewardList then 
        return table.find(self.rewardList,function ( cur )
            return cur.id == id
        end)
    else 
        return nil
    end
end

function DailyRechargeMgr:getFreeReward()
    return self.m_curData and self:getRewardsById(self.m_curData.freeReward) or nil
end

function DailyRechargeMgr:processData( )
    if table.isNilOrEmpty(self.m_curData) then
        return
    end
    local exchangeList = {}
    local libaoList = {}
    if LiBaoController.getInstance():checkHasGoldItemByShowType(RechargeShowType) then
        libaoList = LiBaoController.getInstance():getCurLiBaoMapInLua(RechargeShowType)
        -- utils.dump(libaoList,"processData libaoList~~~~~")
    end
    local function isLiBaoExisted( id )
        if table.isNilOrEmpty(libaoList) then 
            return false 
        end
        return  table.find( libaoList, function( cur )
                    return cur.id == id
                end)
    end
    local titleDialogList={"9200220", "9200221", "9200222"}--{"350770","350771","350772"}
    local now_group = 1
    while now_group > 0 do
        local group_data = self:getExchangeArrayData(tostring(now_group))
        local ea_data = {}
        if table.isNilOrEmpty(group_data) then
            now_group = -1
        else
            table.sort(group_data, function(a,b)
                return tonumber(a.index) < tonumber(b.index)
            end)
            for _,v in pairs(group_data) do
                if v.nowBuyTimes == "0" then
                    local tmpCommon = isLiBaoExisted(v.exchangeId)
                    if tmpCommon and table.isNilOrEmpty(ea_data) then
                        tmpCommon._exchangeArrayData = v
                        ea_data = tmpCommon
                    end
                else
                    self.alreadyBuySomeone = true
                end
            end
            if table.isNilOrEmpty(ea_data) then
                ea_data.canBuy = false
                ea_data.titleDialog = titleDialogList[now_group]
            else
                ea_data.canBuy = true
            end
            table.insert(exchangeList, ea_data)
            now_group = now_group + 1
        end
    end
    -- utils.dump(exchangeList, "exchangeList after check+++")
    return exchangeList
end

function DailyRechargeMgr:getExchangeArrayData(group, index)
    if table.isNilOrEmpty(self.m_curData) then
        return nil
    end
    local exchangeArray = self.m_curData.exchangeArray
    if exchangeArray then
        if group and index then
            return table.find(exchangeArray, function(cur)
                return cur.group == group and cur.index == index
            end)
        elseif group then
            return table.findAll(exchangeArray, function(cur)
                return cur.group == group
            end)
        else
            return exchangeArray
        end
    end
end

function DailyRechargeMgr:getIsAlreadyBuySomeone( )
    return self.alreadyBuySomeone
end

function DailyRechargeMgr:getIsFreeRewarded( )
    return self.m_curData and self.m_curData.freeRewarded or "1"
end

function DailyRechargeMgr:isResReady( )
    return CCLoadSprite:call("loadDynamicResourceByName", string.format("DailyRechargeV2_face"))
end

function DailyRechargeMgr:refreshExchangeData()
    LiBaoController.getInstance():getExchangeDataRefersh(RechargeShowType) --刷新礼包
end

return DailyRechargeMgr