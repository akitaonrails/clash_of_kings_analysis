-- @Author:fenghaibin 
-- @Date: 2022-01-18
-- @Description: cok大富翁活动 信息管理类

local superClass = require("game.controller.KpiActMgr")
local RichmanMgr = class("RichmanMgr",superClass)

local _instance = nil
function RichmanMgr.getInstance()
    if _instance == nil then
        _instance = RichmanMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function RichmanMgr:ctor()
    superClass.ctor(self,"57664","Richman_face","monopoly_open")
end

function RichmanMgr:reset(  )
    self.m_openFlag = nil
    self.m_curData = nil
    self.rewardList = nil
    self.m_previewData = nil
    self.m_rwdlistData = nil
end

function RichmanMgr:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end

function RichmanMgr:reqData( )
    utils.requestServer("monopoly.data",nil,nil,function ( tbl )
        self.m_curData = tbl
        self:parseData()
        if self.rewardList then
            self:getEvent('refreshViewEvent'):emit(self.m_curData)
        else
            self:reqRewards()
        end
    end)
end

function RichmanMgr:reqTaskReward( taskId )
    utils.requestServer("monopoly.receive_task",
    {{"taskId", CCString:create(taskId)}},nil,function ( tbl )
        createTableFlyReward(tbl.rewards)
        self.m_curData.taskArr = tbl.taskArr
        self.m_curData.process = tbl.process
        self:getEvent('refreshViewEvent'):emit(self.m_curData)
    end)
end

function RichmanMgr:reqPlayDice( count )
    utils.requestServer("monopoly.playDice",
    {{"count", CCInteger:create(count)}},nil,function ( tbl )
        self.m_curData = tbl
        self:parseData()
        self:getEvent('onPlayDiceBack'):emit(tbl)
    end)
end

function RichmanMgr:parseData()
    if table.isNilOrEmpty(self.m_curData) then
        return 
    end

    table.sort(self.m_curData.latticeData, function(a,b)
        return atoi(a.latticeId) < atoi(b.latticeId)
    end)

    local allRewardList = self.m_allRewardList or {}
    if table.isNilOrEmpty(allRewardList) then
        local taskArr = self.m_curData.taskArr
        for k,v in ipairs(taskArr) do
            if not table.findVar(allRewardList, v.rewardId) then
                table.insert(allRewardList, v.rewardId)
            end
        end

        local listData = {}
        local latticeData = self.m_curData.latticeData
        for index,lattice in ipairs(latticeData) do
            local rewardIds = lattice.rewardIds
            local rewardTbl = string.split(rewardIds,';')
            for idx,rewardId in ipairs(rewardTbl) do
                if index ~= 1 then
                    listData[idx] = listData[idx] or {}
                    table.insert(listData[idx], rewardId)
                end
                if not table.findVar(allRewardList, rewardId) then
                    table.insert(allRewardList, rewardId)
                end
            end
        end
        self.m_rwdlistData = listData
    end
    self.m_allRewardList = allRewardList
end

function RichmanMgr:reqRewards()
    local rewardIdList = {}
    for k,v in ipairs(self.m_allRewardList) do
		local rwd = GlobalData:call("getCachedRewardData", v)
		local rwdData = arrayToLuaTable(rwd)
		if #rwdData ~= 0 then 
            local rewardList = self.rewardList or {}
        	table.insertWithSort(rewardList,{id=v,data=rwdData},function ( f,s )
        		return tonumber(f.id) < tonumber(s.id)
        	end)
            self.rewardList = rewardList
        elseif not self:getRewards(v) then
            table.insertUnique(rewardIdList,v)
        end
    end
    if not table.isNilOrEmpty(rewardIdList) then
        self:getRewardRequester():startReqIds(rewardIdList)
    end
end

function RichmanMgr:getRewardRequester()
    local rewardRequster = utils.getReqMultiRewardImplClass():new()
    rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
        self:onGetRewardDetailBack(data,fromType)
    end
    return rewardRequster
end

function RichmanMgr:onGetRewardDetailBack(data,fromType)
    if not table.isNilOrEmpty(data) then
        self.rewardList = self.rewardList or {}
        for _,v in pairs(data) do
            self.rewardList[v.id] = v
        end
    end
    self:getEvent('refreshViewEvent'):emit(self.m_curData)
end

function RichmanMgr:getRewards( rwdId )
    if self.rewardList then 
        return self.rewardList[rwdId]
    else 
        return nil
    end
end

function RichmanMgr:getCurDataMem( dataStr )
    return self.m_curData and self.m_curData[dataStr] or nil
end

function RichmanMgr:showView(  )
    if not self:isOpen() then
		return
	end
    if isCrossServerNow() then
        LuaController:flyHint("", "", getLang("610002"))   --610002=跨服时，不可使用本功能
        return
    end
    if self:isResReady(  ) then
        local view = Drequire("game.activity.Richman.RichmanView"):create()
        PopupViewController:addPopupInView(view)
    else
        self:getResNoticer():showNotice()
    end
end

function RichmanMgr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self:getActId())
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

function RichmanMgr:getProgressData()
    if not self.m_curData then
        return
    end
    assert(self.m_curData.index2Score)
    assert(self.m_curData.index2Reward)
    return utils.parseBoxProgressData(self.m_curData,self.m_curData.process,function ( boxInfo )
        utils.requestServer("monopoly.receive",
        {{"receive",CCInteger:create(boxInfo._boxIndex__)}},nil,function ( tbl )
            self.m_curData.processBoxStr = tbl.processBoxStr
            createTableFlyReward(tbl.rewards)
            self:getEvent('refreshViewEvent'):emit(self.m_curData)
        end)
    end)
end

function RichmanMgr:checkCanFreePlay()
    if not self.m_curData then
        return false
    end
    return atoi(self.m_curData.freeCount) ~= 0
end

function RichmanMgr:getTaskDataById( taskId )
    if table.isNilOrEmpty(self.m_curData) then
        return
    end
    local taskArr = self.m_curData.taskArr
    local taskData = table.find(taskArr, function(cur)
        return cur.taskId == taskId
    end)
    return taskData
end

function RichmanMgr:handlePushedMsg( )
end

function RichmanMgr:getTaskCanGetRwdCount()
    if table.isNilOrEmpty(self.m_curData) then
        return 0
    end
    local count = 0
    local taskArr = self.m_curData.taskArr
    for _,task in ipairs(taskArr) do
        if task.status == '0' and atoi(task.cur) >= atoi(task.target) then
            count = count + 1
        end
    end
    return count
end

function RichmanMgr:checkTaskCanGetRwdById( taskId )
    if table.isNilOrEmpty(self.m_curData) then
        return 0
    end
    local task = self:getTaskDataById(taskId)
    if task.status == '0' and atoi(task.cur) >= atoi(task.target) then
        return 1
    end
    return 0
end

function RichmanMgr:checkShowFAQ()
    local saveKey = self:getSaveKey()
    local nextCanShowTime = cc.UserDefault:getInstance():getIntegerForKey(saveKey, 0)
    local curTime = getWorldTime()
    return curTime > nextCanShowTime
end

function RichmanMgr:getSaveKey()
    local saveKey = GlobalDataCtr.getUuid().."Richman_FAQ"
    return saveKey
end

function RichmanMgr:getPreviewData()
    if table.isNilOrEmpty(self.m_curData) 
    or table.isNilOrEmpty(self.rewardList)
    or table.isNilOrEmpty(self.m_rwdlistData)  then
        return
    end
    self.m_previewData = self.m_previewData or {}
    if table.isNilOrEmpty(self.m_previewData) then
        local listData = self.m_rwdlistData
        local previewData = {}
        for _,info in ripairs(listData) do
            local itemTbl = {}
            for _,rewardId in ipairs(info) do
                local rwdData = self:getRewards(rewardId)
                -- for k,v in ipairs(rwdData.data) do
                if not table.isNilOrEmpty(rwdData.data[1]) then
                    local v = rwdData.data[1]
                    local inf = table.find(itemTbl, function(cur)
                        return cur.itemId == v.value.id and cur.num == tonumber(v.value.num)
                    end)
                    if not inf then
                        local itemData = {
                            type = 0,
                            itemId = v.value.id,
                            num = tonumber(v.value.num)
                        }
                        table.insert(itemTbl, itemData)
                    end
                end
                -- end
            end
            table.insert(previewData, itemTbl)
        end
        self.m_previewData = previewData
    end
    return self.m_previewData
end

return RichmanMgr
