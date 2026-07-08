-- 老国王章节任务控制类
OLegendChapterController = class("OLegendChapterController")
local _instance = nil
function OLegendChapterController.getInstance()
    if _instance == nil then
        _instance = OLegendChapterController.new()
    end
    return _instance
end

function OLegendChapterController:ctor()
    self.m_taskGroups = {} -- 任务组信息
    self.m_taskBlocks = {} -- 任务块信息
    self.recommendGroupId = ""
    self.collectedTaskGroupId = ""
    self.m_chapterRptList = {} -- 章节任务组可领取
    self.m_chapterRptCount = 0
end

function OLegendChapterController:purgeData( )
    _instance = nil
end

function OLegendChapterController:openChapterTaskViewById(groupId)
    if string.isNilOrEmpty(groupId) then
        groupId = self:getRecommendGroupId()
    end
    local view = Drequire("game.OutlandLegend.task.OLegendChapterTaskView"):create(groupId)
    PopupViewController:addPopupView(view)
end

function OLegendChapterController:openChapterView(groupId)
    local view = Drequire("game.OutlandLegend.task.OLegendChapterView"):create(groupId)
    PopupViewController:addPopupView(view)
end

function OLegendChapterController:openTaskConditionView(tbl)
    if table.isNilOrEmpty(tbl) then
        return
    end
    local view = Drequire("game.OutlandLegend.task.OLegendChapterConditionView"):create(tbl)
    PopupViewController:addPopupView(view)
end

-- 章节列表配置
function OLegendChapterController:getChapterCfg()
    if not self.m_chapters_cfg then
        local xmlData = luaXmlController:getGroupByKey('luaxml_outland_chapters')
        local cloneData = luaXmlController:getCloneLuaXml(xmlData)
        self.m_chapters_cfg = cloneData
    end
    return self.m_chapters_cfg
end

function OLegendChapterController:getChaptersShowData()
    self:getChapterCfg()

	local data = {}
	for _, v in pairs(self.m_chapters_cfg) do
        if v.show == "1" then
            table.insert(data, v)
        end
	end
	local function sortByOrder( a,b )
		return atoi(a.order) < atoi(b.order)
	end
	table.sort(data, sortByOrder)
    return data
end

-- 任务组
function OLegendChapterController:getChapterGroupCfg()
    if not self.m_chaptertaskgroup_cfg then
        local xmlData = luaXmlController:getGroupByKey('luaxml_outland_chaptertasks_group')
        local cloneData = luaXmlController:getCloneLuaXml(xmlData)
        self.m_chaptertaskgroup_cfg = cloneData
    end
    return self.m_chaptertaskgroup_cfg
end

function OLegendChapterController:getChapterGroupCfgById(id)
    if string.isNilOrEmpty(id) then
        return nil
    end
    self:getChapterGroupCfg()
    return self.m_chaptertaskgroup_cfg[id]
end

-- 任务块
function OLegendChapterController:getChaptertaskBlockCfg()
    if not self.m_chaptertaskblock_cfg then
        local cfg = luaXmlController:getGroupByKey('luaxml_outland_chaptertask_block')
        self.m_chaptertaskblock_cfg = cfg
    end
    return self.m_chaptertaskblock_cfg
end

function OLegendChapterController:getChapterBlockCfgById(id)
    self:getChaptertaskBlockCfg()
    return self.m_chaptertaskblock_cfg[id]
end

-- 子任务
function OLegendChapterController:getChaptersubtaskCfg()
    if not self.m_chaptersubtask_cfg then
        local cfg = luaXmlController:getGroupByKey('luaxml_outland_chaptertask_subtask')
        self.m_chaptersubtask_cfg = cfg
    end
    return self.m_chaptersubtask_cfg
end

function OLegendChapterController:getChapterSubtaskCfgById(id)
    self:getChaptersubtaskCfg()
    return self.m_chaptersubtask_cfg[id]
end

-- 获取默认任务组id
function OLegendChapterController:getRecommendGroupId()
    if string.isNilOrEmpty(self.recommendGroupId) then
        local cfg = self:getChapterGroupCfg()
        for key, value in pairs(cfg) do
            if string.isNilOrEmpty(self.recommendGroupId) then
                self.recommendGroupId = value.id
            end
            if value.recommend == "1" then
                self.recommendGroupId = value.id
                break
            end
        end
    end
    return self.recommendGroupId
end

function OLegendChapterController:getChapterIdByParam(groupId)
    if string.isNilOrEmpty(groupId) then 
        return "" 
    end
    local cfg = self:getChapterCfg()
    for _, value in pairs(cfg) do
        local taskgroupids = string.split(value.task_group_ids,";")
        local one_id = table.find(taskgroupids, function (cur)
            return cur == groupId
        end)
        if one_id then
            return value.id
        end
    end
    return ""
end

function OLegendChapterController:praseTaskGroupData(tbl)
    local taskgroudid = tbl.infoDic.taskgroupid
    self.m_taskGroups[taskgroudid] = {allGroups=tbl.allGroups, collect=tbl.collect}
    for key, value in pairs(tbl.allGroups or {}) do
        self:updateTaskBlockData(value.taskblockid, value)
    end
end

function OLegendChapterController:getChapterGroupDataById(gid)
    return self.m_taskGroups[gid] or {}
end

function OLegendChapterController:updateTaskBlockData(taskblockid, data)
    local subList = {}
    for _, v in ipairs(data.list) do
        subList[v.subTaskId] = v
    end
    data.list = subList
    self.m_taskBlocks[taskblockid] = data
end

function OLegendChapterController:getTaskBlockDataById(taskblockid)
    return self.m_taskBlocks[taskblockid]
end

function OLegendChapterController:updateRewardReceive(tbl)
    local taskblockid = tbl.infoDic.taskblockid
    local blockData = self:getTaskBlockDataById(taskblockid)
    if not self.m_taskBlocks[taskblockid] then
        self.m_taskBlocks[taskblockid] = {}
    end
    self.m_taskBlocks[taskblockid].receives = "2"
end

function OLegendChapterController:updateCollect(tbl)
    if tbl.collect == "1" then
        for _, value in pairs(self.m_taskGroups) do
            value.collect = "0"
        end
    end
    if not self.m_taskGroups[tbl.taskGroupId] then
        self.m_taskGroups[tbl.taskGroupId] = {}
    end
    self.m_taskGroups[tbl.taskGroupId].collect = tbl.collect
    self.collectedTaskGroupId = (tbl.collect == "1" and tbl.taskGroupId) and tbl.taskGroupId or ""
end

function OLegendChapterController:getCurCollectedTaskGroupId()
    return  self.collectedTaskGroupId
end

function OLegendChapterController:getChapterRedPtCount()
    return self.m_chapterRptCount
end

-- 章节组红点
function OLegendChapterController:getTaskGroupRedPt(groupId)
    local count = 0
    local groupCfg = self:getChapterGroupCfgById(groupId)
    local blockIdsStr = groupCfg and groupCfg.task_block_ids or ""
    if string.isNilOrEmpty(blockIdsStr) then 
        return count
    end
    local blockIds = string.split(blockIdsStr, ";")
    for _, value in ipairs(blockIds) do
        if self.m_chapterRptList[value] then
            count = count + 1
            break
        end
    end
    return count
end

function OLegendChapterController:getChapterRedPtCountById(chapterId)
    local total = 0
    local function getChapterRedCount(v)
        local count = 0
		local groupIds = string.split(v.task_group_ids,";")
        for _, groupId in ipairs(groupIds) do
            local gcount = self:getTaskGroupRedPt(groupId)
            if gcount > 0 then
                count = count + 1
            end
        end
        return count
	end
    if not string.isNilOrEmpty(chapterId) then
        local cfg = self:getChapterCfg()
        if cfg[chapterId] then
            local count = getChapterRedCount(cfg[chapterId])
            total = total + count
        end
        return total
    end

    local data = self:getChaptersShowData()
	for _, v in pairs(data) do
        local count = getChapterRedCount(v)
        total = total + count
	end
    return total
end

-- 章节信息
function OLegendChapterController:reqGetChapterInfo()
    utils.requestServer('outland.chapter.info', nil, nil, function (tbl)
        if not string.isNilOrEmpty(tbl.taskGroupId) then
            self:updateCollect({taskGroupId=tbl.taskGroupId,collect="1"})
        end
        gNotifierCenter:trigger("outlandLegend_chapterInfo", tbl)
	end)
end

-- 请求某个任务组info
function OLegendChapterController:reqChapterTaskGroupInfo(groupId)
    local params = {{"taskgroupid", CCString:create(groupId)}}
    utils.requestServer('outland.chapter.taskgroup.info', params, nil, function (tbl)
        self:praseTaskGroupData(tbl)
        gNotifierCenter:trigger("outlandLegend_TaskGroupInfo")
	end)
end

-- 任务组收藏/取消
function OLegendChapterController:reqChangeTaskGroupCollectState(id, isCollect)
    local params = {
        {"taskgroupid", CCString:create(id)},
        {"collect", CCInteger:create(isCollect)},
    }
    utils.requestServer('outland.chapter.taskgroup.collect', params, nil, function (tbl)
        self:updateCollect(tbl)
        local tipDesc = tbl.collect == "1" and getLang("52903489") or getLang("52903490")
        LuaController:flyHint("", "", tipDesc)
        gNotifierCenter:trigger("outlandLegend_TaskGroupCollectChange", tbl)
	end)
end

-- 领取任务块奖励
function OLegendChapterController:reqGetTaskBlockReward(id)
    local params = {{"taskblockid", CCString:create(id)}}
    utils.requestServer('outland.chapter.taskblock.reward', params, nil, function (tbl)
        self:updateRewardReceive(tbl)
        if not table.isNilOrEmpty(tbl.reward) then
            createTableFlyReward(tbl.reward)
        end
        gNotifierCenter:trigger("outlandLegend_TaskBlockReward", tbl)
	end)
end

-- 章节奖励状态
function OLegendChapterController:reqChapterRewardStatus()
    local cmdname = "outland.chapter.taskgroup.rewardStatus"
    utils.requestServer(cmdname, nil, nil, function (tbl)
        self.m_chapterRptCount = tbl.list and #tbl.list or 0
        require('game.OutlandLegend.OutlandLegendRedDotMgr').getInstance():syncData(cmdname, tbl)
        local arr = {}
        for _, id in ipairs(tbl.list) do
            arr[id] = id
        end
        self.m_chapterRptList = arr
        gNotifierCenter:trigger("outlandLegend_chapterRewardStatus", tbl)
	end)
end

return OLegendChapterController