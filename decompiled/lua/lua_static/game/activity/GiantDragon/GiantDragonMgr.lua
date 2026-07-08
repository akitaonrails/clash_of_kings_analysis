-- @Author:fenghaibin 
-- @Date: 2021-11-18
-- @Description: 巨龙活跃活动 信息管理类

local superClass = require("game.controller.KpiActMgr")
local GiantDragonMgr = class("GiantDragonMgr",superClass)

local CHAT_COUNTRY = 0
local CHAT_ALLIANCE = 2
local CHAT_CUSTOM = 4
local _instance = nil
function GiantDragonMgr.getInstance()
    if _instance == nil then
        _instance = GiantDragonMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function GiantDragonMgr:ctor()
    superClass.ctor(self,"57650","GiantDragon_face","dragon_s9_task")
end

function GiantDragonMgr:reset(  )
    superClass.reset(self)
    self.m_shareData = nil
end

function GiantDragonMgr:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end

-- * @t|data|首页
function GiantDragonMgr:reqData( )
    utils.requestServer("dragon_s9_task.data",nil,nil,function ( tbl )
        self.m_curData = tbl
        self:parseData()
        if self.rewardList then
            self:getEvent('refreshViewEvent'):emit(self.m_curData)
        else
            self:reqRewards()
        end
        postNotification("MsgUpdateEventCenterBubble")
        self:checkForceShowView( )
    end)
end

-- * @t|markEnvelop|标记邀请函
-- * @p|type|int|1.读普通邀请函  2.读黄金邀请函 3.拒绝任务  4.接任务
function GiantDragonMgr:reqMarkEnvelop( type )
    utils.requestServer("dragon_s9_task.markEnvelop",
    {{"type", CCInteger:create(type)}},nil,function ( tbl )
        self.m_curData = tbl
        self:parseData()
        self:getEvent('onMarkBack'):emit(self.m_curData)
    end)
end

-- * @t|startLine|协作任务的开启
-- * @p|groupIndex|int|组序号
function GiantDragonMgr:reqStartLine( groupIndex )
    utils.requestServer("dragon_s9_task.startLine",
    {{"groupIndex", CCInteger:create(groupIndex)}},nil,function ( tbl )
        self.m_curData.taskArray = tbl.taskArray
        self.m_curData.lineData = tbl
        self:parseData()
        local params = {
            groupData = self:getGroupDataByIndex(groupIndex)
        }
        local view = Drequire("game.activity.GiantDragon.GiantDragonCooperation"):create(params)
        PopupViewController:addPopupView(view)
        self:getEvent('refreshViewEvent'):emit(self.m_curData)
    end)
end

-- * @t|lineData|查看任务链条详情
function GiantDragonMgr:reqLineData( lineUUId, refreshData )
    utils.requestServer("dragon_s9_task.lineData",
    {{"lineUUId", CCString:create(lineUUId)}},nil,function ( tbl )
        if refreshData then
            self.m_curData.lineData = tbl
        end
        self:getEvent('refreshCooperation'):emit(tbl)
    end)
end

-- * @t|shareLine|分享
-- * @p|lineUUId|string|任务链uuid
-- * @p|nodeIndex|int|被邀请的节点序号
function GiantDragonMgr:reqShareLine( lineUUId, nodeIndex )
    utils.requestServer("dragon_s9_task.shareLine",
    {{"lineUUId", CCString:create(lineUUId)},
    {"nodeIndex", CCInteger:create(nodeIndex)}},nil,function ( tbl )
        self.m_shareData = tbl
        self:getEvent('onShareDataBack'):emit(tbl)
    end)
end

-- * @t|acceptLine|加入任务线
-- * @p|lineUUId|string|任务链uuid
-- * @p|nodeIndex|int|被邀请的节点序号
-- * @p|server|int|主服务器id
-- * @p|validTime|string|邀请的有效期时间戳
function GiantDragonMgr:reqAcceptLine( lineUUId, nodeIndex, server, validTime )
    utils.requestServer("dragon_s9_task.acceptLine",
    {{"lineUUId", CCString:create(lineUUId)},
    {"nodeIndex", CCInteger:create(nodeIndex)},
    {"server", CCInteger:create(server)},
    {"validTime", CCString:create(validTime)},},nil,function ( tbl )
        self:getEvent('onAcceptLineBack'):emit(tbl)
    end,false,function ( tbl )
        self:getEvent('onAcceptLineBack'):emit(tbl)
    end)
end

-- * @t|restartLine|重新开启任务线-如果第一个玩家未完成任务,是否花费XXX金币重新开启任务
function GiantDragonMgr:reqRestartLine( )
    utils.requestServer("dragon_s9_task.restartLine",nil,nil,function ( tbl )
        self.m_curData.lineData = tbl
        self:getEvent('refreshCooperation'):emit(tbl)
    end)
end

-- * @t|repairLine|任务链上的玩家未按时完成任务，把节点置空，可重新邀请队友 
-- * @p|lineUUId|string|任务链uuid
-- * @p|toUid|string|目标节点玩家的uid
function GiantDragonMgr:reqRepairLine( lineUUId, toUid )
    utils.requestServer("dragon_s9_task.repairLine",
    {{"lineUUId", CCString:create(lineUUId)},
    {"toUid", CCString:create(toUid)}},nil,function ( tbl )
        self.m_curData.lineData = tbl
        self:getEvent('refreshCooperation'):emit(tbl)
    end)
end

-- * @t|changeInviter|玩家未及时邀请队友，更换邀请人
-- * @p|lineUUId|string|任务链uuid
-- * @p|nodeIndex|int|节点序号
function GiantDragonMgr:reqChangeInviter( lineUUId, nodeIndex )
    utils.requestServer("dragon_s9_task.changeInviter",
    {{"lineUUId", CCString:create(lineUUId)},
    {"nodeIndex", CCInteger:create(nodeIndex)}},nil,function ( tbl )
        self.m_curData.lineData = tbl
        local params = {
            lineUUId = lineUUId, 
            nodeIndex = nodeIndex,
            lineData = tbl,
        }
        local view = Drequire("game.activity.GiantDragon.GiantDragonShare"):create(params)
        PopupViewController:addPopupView(view)
        self:getEvent('refreshCooperation'):emit(tbl)
    end)
end

-- * @t|reward|领奖
-- * @p|type|int|类型 1.单项组任务奖励  2.全部组任务奖励  3.协作任务奖励(发起者奖励,参与者奖励)
-- * @p|groupIndex|int|可选|组序号 type==1 || type==3时需要
function GiantDragonMgr:reqGetReward( type, groupIndex )
    local pushParams = {{"type", CCInteger:create(type)}}
    if type ~= 2 then
        pushParams = {{"type", CCInteger:create(type)},{"groupIndex", CCInteger:create(groupIndex)}}
    end
    utils.requestServer("dragon_s9_task.reward", pushParams, nil, function( tbl )
        createTableFlyReward(tbl.rewardArray)
        self:reqData()
    end)
end

function GiantDragonMgr:parseData()
    if table.isNilOrEmpty(self.m_curData) then
        return 
    end
    local allRewardList = self.m_allRewardList or {}
    if table.isNilOrEmpty(allRewardList) then
        if not table.findVar(allRewardList, self.m_curData.allgroupReward) then
            table.insert(allRewardList, self.m_curData.allgroupReward)
        end
        local rewardList = self.m_curData.rewardList
        for k,v in ipairs(rewardList) do
            if not table.findVar(allRewardList, v.groupRewardId) then
                table.insert(allRewardList, v.groupRewardId)
            end
            if not table.findVar(allRewardList, v.createRewardId) then
                table.insert(allRewardList, v.createRewardId)
            end
            if not table.findVar(allRewardList, v.assistorRewardId) then
                table.insert(allRewardList, v.assistorRewardId)
            end
        end
    end
    self.m_allRewardList = allRewardList

    local taskArray = self.m_curData.taskArray
    if not table.isNilOrEmpty(taskArray) then
        local xmlData = luaXmlController:getGroupByKey("group_task_task_info")
        for _,task in ipairs(self.m_curData.taskArray) do
            local xmlTmp = xmlData[task.taskId]
            task.name = xmlTmp.name
            task.task_go = xmlTmp.task_go
            task.task_go_type = xmlTmp.task_go_type
            task.task_type = xmlTmp.task_type
        end
    end
end

function GiantDragonMgr:reqRewards()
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

function GiantDragonMgr:getRewardRequester()
    local rewardRequster = utils.getReqMultiRewardImplClass():new()
    rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
        self:onGetRewardDetailBack(data,fromType)
    end
    return rewardRequster
end

function GiantDragonMgr:onGetRewardDetailBack(data,fromType)
    if not table.isNilOrEmpty(data) then
        if table.isNilOrEmpty(self.rewardList) then
            self.rewardList = data
        else
            for _,v in pairs(data) do
                table.insert(self.rewardList, v)
            end
        end
    end
    self:getEvent('refreshViewEvent'):emit(self.m_curData)
end

function GiantDragonMgr:getRewards( rwdId )
    if self.rewardList then 
        return table.find(self.rewardList, function(cur)
            return cur.id == rwdId
        end)
    else 
        return nil
    end
end

function GiantDragonMgr:getCurDataMem( dataStr )
    return self.m_curData and self.m_curData[dataStr] or nil
end

function GiantDragonMgr:resetLineData()
    self.m_curData.lineData = nil
end

function GiantDragonMgr:showView( fromPos )
    if not self:checkOpen() then
        LuaController:flyHint("", "", getLang("681296"))--681296=本次活动已结束
        return
    end
    if isCrossServerNow() then
        LuaController:flyHint("", "", getLang("52247030"))
        return
    end
    if not table.isNilOrEmpty(self.m_curData) and self.m_curData.acceptStatus == '2' then
        local view = Drequire("game.activity.GiantDragon.GiantDragonTaskView"):create(self.m_curData)
        PopupViewController:addPopupInView(view)
    else
        local view = Drequire("game.activity.GiantDragon.GiantDragonView"):create(fromPos)
        PopupViewController:addPopupView(view)
    end
end

function GiantDragonMgr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self:getActId())
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

function GiantDragonMgr:isCanOpenView()
    if table.isNilOrEmpty(self.m_curData) then
        return false
    end
    local curTime = getTimeStamp()
    local openTime = atoi(self.m_curData.openTime) / 1000
    return curTime > openTime
    -- return true
end

function GiantDragonMgr:checkOpen()
    return self:isOpen() and ActivityController.getInstance():isActivityOpenWithTime(self:getActId())
    -- return true
end

function GiantDragonMgr:getIconConfig()
    return {iconName = "game.activity.GiantDragon.GiantDragonIcon", iconType = 1, order = 1.41}
end

function GiantDragonMgr:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function GiantDragonMgr:tryShowIcon( isShow )
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(),eventType = "visibility",
    visible=isShow}) 
end

function GiantDragonMgr:tryDestroyIcon(  )
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(),eventType = "destroy"}) 
end

--发送邀请的聊天消息
function GiantDragonMgr:sendMessageToChat(type, id, title_txt_id, task_txt_id)
    if self:checkCloseShareByFunKey() then
        return
    end
    if table.isNilOrEmpty(self.m_shareData) then
        return
    end
    local param = {
        key = "GiantDragonActCooperationShare",
        senderUid = PlayerInfoController:getUid(),

        inviteUid = self.m_shareData.inviteUid,
        lineUUId = self.m_shareData.lineUUId,
        nodeIndex = self.m_shareData.nodeIndex,
        server = self.m_shareData.server,
        validTime = self.m_shareData.validTime,
        channelType = type,
    }

    --回调参数
    local json = require("CommonLib.dkjson")
    local paramStr = json.encode(param)
    local tData = {
        channelType = type,
        channelId = tostring(id),
        content = type == 2 and title_txt_id or task_txt_id,
        post = type == 2 and 39 or 41,
        extra = 
        {
            sourceType = 1,
            isShowHorn = 0,
            isSelfCanClick = 0,
            recordClickStatu = 0,
            titleInfo = 
            {
                contentType = 2,
                content = title_txt_id,
            },
            contentInfo = 
            {
                contentType = 2,
                textColor = "#b5602d",
                clickedTextColor = "#000000",
                clickInfo =
                {
                    jumpType = 1,
                    param = paramStr,
                }                             
            },
        }
    }
    require("game.controller.ChatSharedController").onSharedChatDialogV2019(tData)
end

--处理聊天消息点击逻辑
function GiantDragonMgr:handlerMessageClick(keyTbl)
    if self:checkCloseShareByFunKey() then
        return
    end
    local json = require("CommonLib.dkjson")
    local paramStr = json.encode(keyTbl)
    if keyTbl.senderUid == PlayerInfoController:getUid() then
        return
    end

    if not self:checkOpen() then
        LuaController:flyHint("", "", getLang("681296"))--681296=本次活动已结束
        return
    end
    if isCrossServerNow() then
        LuaController:flyHint("", "", getLang("52247030"))
        return
    end
    if self.m_curData and self.m_curData.acceptStatus ~= '2' then
        LuaController:flyHint("", "", getLang("52247026"))--52247026=请先接受巨龙邀请函
        return
    end

    local view = Drequire("game.activity.GiantDragon.GiantDragonCooperationConfirm"):create(keyTbl)
    PopupViewController:addPopupView(view)
end

function GiantDragonMgr:checkCloseShareByFunKey()
    return isFunOpenByKey('GiantDragonAct_NotSendChat')
end

function GiantDragonMgr:getCurDataMem( dataStr )
    return self.m_curData and self.m_curData[dataStr] or nil
end

function GiantDragonMgr:handlePushedMsg( tbl )
    self.m_redDotCount = 1
end

function GiantDragonMgr:checkForceShowView( )
    if table.isNilOrEmpty(self.m_curData) then
        return
    end
    local mainCityLv = FunBuildController:call("getMainCityLv")
    if mainCityLv > 6 then
        local curTime = getTimeStamp()
        local forceTime = atoi(self.m_curData.forceTime) / 1000
        if curTime < forceTime or self.m_curData.isRead == '1' then
            return
        end
        local view = Drequire("game.activity.GiantDragon.GiantDragonView"):create()
        if PopupViewController:call("getCurrViewCount") > 0 then
            PopupViewController:call("pushPop", view, true)
        else
            PopupViewController:addPopupView(view)
        end
    end
end

function GiantDragonMgr:getOpenTaskItemId()
    local para1Xml = luaXmlController:getPropByIdGroup("activity_panel", self:getActId(), "para1")
    return para1Xml
end

function GiantDragonMgr:getShareId()
    local shareId = luaXmlController:getPropByIdGroup("activity_panel", self:getActId(), "para2")
    return shareId
end

function GiantDragonMgr:getGroupTxtTbl()
    return {{'52246989','52246990'},{'52246991','52246992'},{'52246993','52246994'},{'52246995','52246996'}}
end

function GiantDragonMgr:getShareTxtTbl()
    return {'52247019', '52247020', '52247021', '52247022'}
end

function GiantDragonMgr:getTaskDataById( task_id )
    local taskArray = self.m_curData.taskArray
    local info = table.find(taskArray, function(cur)
        return cur.taskId == task_id
    end)
    return info or {}
end

function GiantDragonMgr:checkGoupTaskOpen( groupIndex )
    local groupList = self.m_curData.taskGroup.groupList
    local groupData = groupList[groupIndex]
    local curTime = getTimeStamp()
    local openTime = atoi(groupData.groupOpenTime) / 1000
    return openTime < curTime
end

function GiantDragonMgr:getGroupDataByIndex( groupIndex )
    local groupList = self.m_curData.taskGroup.groupList
    local groupData = groupList[groupIndex]
    return groupData
end

function GiantDragonMgr:checkNotReqLineData( lineUUId )
    return table.isNilOrEmpty(self.m_curData.lineData)
end

function GiantDragonMgr:checkActiviyLineData( groupIndex )
    if table.isNilOrEmpty(self.m_curData) or table.isNilOrEmpty(self.m_curData.lineData) then
        return false
    end
    local lineData = self.m_curData.lineData
    if atoi(lineData.groupIndex) ~= atoi(groupIndex) then
        return false
    end
    return true
end

function GiantDragonMgr:getMyLineNodeData( lineData )
    local mineUid = PlayerInfoController:getUid()
    local myLineData = {}
    for idx = 1, 4 do
        if lineData['uid'..idx] == mineUid then
            local nodeTbl = string.split(lineData['node'..idx], ';')
            return nodeTbl
        end
    end
end

function GiantDragonMgr:getLineDataAllProcess( tmpLineData )
    local lineData = tmpLineData
    if not lineData then
        if table.isNilOrEmpty(self.m_curData) or table.isNilOrEmpty(self.m_curData.lineData) then
            return 0
        end
        lineData = self.m_curData.lineData
    end
    local count = 0
    for idx = 1, 4 do
        local nodeStr = lineData['node'..idx]
        if not string.isNilOrEmpty(nodeStr) and string.find(nodeStr, ';') then
            local nodeTbl = string.split(nodeStr, ';')
            if nodeTbl[3] == '1' then
                count = count + 1
            end
        end
    end
    return count
end

function GiantDragonMgr:checkBoxCanGetReward()
    if table.isNilOrEmpty(self.m_curData) then
        return false, 0
    end
    local groupList = self.m_curData.taskGroup.groupList
    local finishGroup = 0
    for _, groupData in ipairs(groupList) do
        local finishTaskCount = 0
        for i = 1, 2 do
            local taskData = self:getTaskDataById(groupData['groupTaskId' .. i])
            if not table.isNilOrEmpty(taskData) then
                local process = atoi(taskData.process)
                local targetNum = atoi(taskData.targetNum)
                if process >= targetNum then
                    finishTaskCount = finishTaskCount + 1
                end
            end
        end
        if finishTaskCount == 2 then
            finishGroup = finishGroup + 1
        end
    end
    return finishGroup == 4, finishGroup
end

function GiantDragonMgr:checkHightLetter()
    if table.isNilOrEmpty(self.m_curData) then
        return false
    end
    return self.m_curData.goldEnvelop == '1'
end

function GiantDragonMgr:checkLineTaskNotFail()
    if table.isNilOrEmpty(self.m_curData) or table.isNilOrEmpty(self.m_curData.lineData) then
        return false
    end
    local lineData = self.m_curData.lineData
    for idx = 1, 4 do
        local nodeStr = lineData['node'..idx]
        if not string.isNilOrEmpty(nodeStr) and string.find(nodeStr, ';') then
            local nodeTbl = string.split(nodeStr, ';')
            local curTime = getTimeStamp()
            local endTime = atoi(nodeTbl[2]) / 1000
            local taskEndTimeLast = endTime - curTime
            if nodeTbl[3] == '0' and taskEndTimeLast < 0 then
                return false
            end
        end
    end
    return true
end

function GiantDragonMgr:checkSpecialReward( rwd_data )
    local rewardData = rwd_data.data
    local info = table.findAll(rewardData, function(cur)
        return cur.value.num == '0'
    end)
    if table.isNilOrEmpty(info) then
        return false
    end
    local parseRewardData = {}
    parseRewardData.fixed = {}
    parseRewardData.random = {}
    for k, v in ipairs(rewardData) do
        if v.value.num ~= '0' then
            local tmpInfo = table.find(info, function(cur)
                return cur.value.id == v.value.id
            end)
            if table.isNilOrEmpty(tmpInfo) then
                table.insert(parseRewardData.fixed, v)
            else
                table.insert(parseRewardData.random, v)
            end
        end
    end
    parseRewardData.fixedId = rwd_data.id
    parseRewardData.randomId = rwd_data.id
    return true, parseRewardData
end

function GiantDragonMgr:parseChatChanel(channelType)
    if channelType == 1 then
        return CHAT_ALLIANCE
    elseif channelType == 0 then
        return CHAT_COUNTRY
    end
    return CHAT_CUSTOM
end

function GiantDragonMgr:checkHadAcceptTask()
    if table.isNilOrEmpty(self.m_curData) or self.m_curData.acceptStatus ~= '2' then
        return false
    end
    return true
end

function GiantDragonMgr:getShareTimeLimit()
    local shareTimeLimit = luaXmlController:getPropByIdGroup("activity_panel", self:getActId(), "para3")
    return atoi(shareTimeLimit)
end

function GiantDragonMgr:checkGroupCanGetRwd( gourpIdx )
    if not table.isNilOrEmpty(self.m_curData) then
        local groupList = self.m_curData.taskGroup.groupList
        local groupData = groupList[gourpIdx]
        local finishCount = 0
        if groupData.groupAwardStatus == '0' then
            for i = 1, 2 do
                local taskData = self:getTaskDataById(groupData['groupTaskId' .. i])
                if self:checkGoupTaskOpen(gourpIdx) then
                    local process = atoi(taskData.process)
                    local targetNum = atoi(taskData.targetNum)
                    if process >= targetNum then
                        finishCount = finishCount + 1
                    end
                end
            end
            if finishCount == 2 then
                return true
            end
        end
        if groupData.lineAwardStatus == '0' then
            local lineData = self.m_curData.lineData
            if not table.isNilOrEmpty(lineData) and groupData.lineAwardStatus == '0'
            and self:checkGroupUuidValid( groupData )
            and (atoi(lineData.groupIndex) ~= gourpIdx or lineData.status == '1') then
                return true
            end
        end
    end
    return false
end

function GiantDragonMgr:checkGroupUuidValid( groupData )
    return not string.isNilOrEmpty(groupData.lineUUId) and groupData.lineUUId ~= '0'
end

function GiantDragonMgr:checkCanInvitePlayer( tmpLineData )
    local lineData = tmpLineData
    if not lineData then
        if table.isNilOrEmpty(self.m_curData) or table.isNilOrEmpty(self.m_curData.lineData) then
            return false
        end
        lineData = self.m_curData.lineData
    end
    local inviteIdx = 0
    for idx = 1, 4 do
        local nodeName = 'node' .. idx
        if lineData[nodeName] == 'PLUS' then
            inviteIdx = idx
            break
        end
    end
    if inviteIdx > 0 then
        local ownerUid = lineData.uid1
        local myUid = PlayerInfoController:getUid()
        if ownerUid == myUid then
            return true
        end
        if lineData.inviteUid == myUid then
            return true
        end
    end
    return false
end

return GiantDragonMgr
