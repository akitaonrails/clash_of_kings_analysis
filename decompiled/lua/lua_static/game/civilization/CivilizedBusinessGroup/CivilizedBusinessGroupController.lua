-- 文明商团控制类，包含服务器协议与数据逻辑
local CivilizedBusinessGroupController = class("CivilizedBusinessGroupController")
local _CivilizedBusinessGroupController_ = _CivilizedBusinessGroupController_ or nil

local cbgOpType = {
    getInfo = 1,
    openView = 2,
    refreshView = 3,
}

---------------------- 1.任务列表 --------------------------------
local CivilizedBusinessGroupTaskListCommand = class("CivilizedBusinessGroupTaskListCommand", LuaCommandBase)
function CivilizedBusinessGroupTaskListCommand:create(getReward)
    local ret = CivilizedBusinessGroupTaskListCommand.new()
    ret:initWithName("civilize_corp.info")
    self.getReward = getReward
    return ret
end

function CivilizedBusinessGroupTaskListCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    Dprint("CivilizedBusinessGroupTaskListCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        
        return tbl
    end

    if self.getReward and self.getReward == true then
        CivilizedBusinessGroupController.getInstance():getReward()
    else
        CivilizedBusinessGroupController.getInstance():parseTaskListDataBack(params, cbgOpType.openView)
    end

    return true
end
----------------------------------------------------------------

-------------------------- 2.领取任务 --------------------------------
local CivilizedBusinessGroupGetTaskCommand = class("CivilizedBusinessGroupGetTaskCommand", LuaCommandBase)

function CivilizedBusinessGroupGetTaskCommand:create(linkId)
    local ret = CivilizedBusinessGroupGetTaskCommand.new()
    ret:initWithName("civilize_corp.choose")
    ret:putParam("linkId", CCString:create(linkId))
    return ret
end

function CivilizedBusinessGroupGetTaskCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("CivilizedBusinessGroupGetTaskCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end

    CivilizedBusinessGroupController.getInstance():parseTaskListDataBack(params, cbgOpType.openView)
    return true
end
----------------------------------------------------------------------

---------------------------3.领取奖励---------------------------
local CivilizedBusinessGroupGetRewardCommand = class("CivilizedBusinessGroupGetRewardCommand", LuaCommandBase)
function CivilizedBusinessGroupGetRewardCommand:create()
    local ret = CivilizedBusinessGroupGetRewardCommand.new()
    ret:initWithName("civilize_corp.reward")
    return ret
end

function CivilizedBusinessGroupGetRewardCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("CivilizedBusinessGroupGetRewardCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end
    if tbl.reward then
		createTableFlyReward(tbl.reward)
    end
    
    CivilizedBusinessGroupController.getInstance():parseTaskListDataBack(params, cbgOpType.refreshView)
    return true
end
--------------------------------------------------------

---------------------------4.开启下一任务---------------------------
local CivilizedBusinessGroupGetNextCommand = class("CivilizedBusinessGroupGetNextCommand", LuaCommandBase)
function CivilizedBusinessGroupGetNextCommand:create()
    local ret = CivilizedBusinessGroupGetNextCommand.new()
    ret:initWithName("civilize_corp.next")
    return ret
end

function CivilizedBusinessGroupGetNextCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("CivilizedBusinessGroupGetNextCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end
    
    CivilizedBusinessGroupController.getInstance():parseTaskListDataBack(params, cbgOpType.openView)
    return true
end
--------------------------------------------------------

---------------------------5.领取特殊任务---------------------------
local CivilizedBusinessGroupGetSpecialCommand = class("CivilizedBusinessGroupGetSpecialCommand", LuaCommandBase)
function CivilizedBusinessGroupGetSpecialCommand:create()
    local ret = CivilizedBusinessGroupGetSpecialCommand.new()
    ret:initWithName("civilize_corp.openfinal")
    return ret
end

function CivilizedBusinessGroupGetSpecialCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("CivilizedBusinessGroupGetSpecialCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end
    
    CivilizedBusinessGroupController.getInstance():parseTaskListDataBack(params, cbgOpType.refreshView)
    return true
end
--------------------------------------------------------

-----------------------------------------------------------------
function CivilizedBusinessGroupController.getInstance()
    if not _CivilizedBusinessGroupController_ then
        _CivilizedBusinessGroupController_ = CivilizedBusinessGroupController.new()
    end
    return _CivilizedBusinessGroupController_
end

function CivilizedBusinessGroupController:ctor()
    self.m_period = {
        past = 0,
        now = 1,
        future = 2,
    }
    self.m_subTasktbl = {} 
    self.npcLabelData = {}
    
end

function CivilizedBusinessGroupController:purge()
    self.show_level = nil
end

-- 请求任务命令
function CivilizedBusinessGroupController:requestTaskListData()
    local reqCmd = CivilizedBusinessGroupTaskListCommand:create()
    reqCmd:send()
end

-- 处理任务信息
function CivilizedBusinessGroupController:parseTaskListDataBack(params, type)
    -- type: 1-获取信息，不打开任何界面  2-打开新界面 3-更新界面信息
    local tbl = dictToLuaTable(params)
    dump(tbl, "CivilizedBusinessGroupController:parseTaskListDataBack", 10)
    self.npcLabelData = {}
    if tbl.curLinkId == "" then --未领取主任务链
        self:getTaskLinkInfo(tbl, type)
    else
        self:getSubTaskInfo(tbl, type)
    end
end

-- 获取任务链信息
function CivilizedBusinessGroupController:getTaskLinkInfo(tbl, type)
    if tbl.pools then
        local taskLinkArr = string.split(tbl.pools, ";")
        local taskLinktbl = {}
        for i=1, #taskLinkArr do
            local data = CCCommonUtilsForLua:getPropDictByIdGroup("business_task", taskLinkArr[i])
            local subTaskArr = string.split(data.sub_task, ";")
            data.totalTime = 0
            for j=1, #subTaskArr do 
                local time = CCCommonUtilsForLua:call("getPropByIdGroup", "business_task_sub", subTaskArr[i], "time")
                data.totalTime = data.totalTime + (tonumber(time) or 0)
            end
            table.insert( taskLinktbl, #taskLinktbl + 1, data)
        end
        table.sort( taskLinktbl, function(a, b)
            if a.quality and b.quality then
                return tonumber(a.quality) < tonumber(b.quality) 
            else
                return false
            end
        end )

        -- 未选择任务链 624201=领主\n请下命令吧
        self.npcLabelData.dialogType = 1

        if type == cbgOpType.openView then
            CCSafeNotificationCenter:postNotification("MsgCivilizedBusinessGroupCloseSingleTaskView")
            local view = Drequire("game.civilization.CivilizedBusinessGroup.CivilizedBusinessGroupMainTaskView"):create(taskLinktbl)
            PopupViewController:addPopupView(view)
        end
    end
end

-- 获取子任务信息
function CivilizedBusinessGroupController:getSubTaskInfo(tbl, type)
    if tbl.curLinkId then
        self.m_subTasktbl = {}
        local subTasktbl = {}
        local link_data = CCCommonUtilsForLua:getPropDictByIdGroup("business_task", tbl.curLinkId)
        local subTaskArr = string.split(link_data.sub_task, ";")
        for i=1, #subTaskArr do
            local sub_data = CCCommonUtilsForLua:getPropDictByIdGroup("business_task_sub", subTaskArr[i])
            sub_data.curLinkId = tbl.curLinkId
            sub_data.isSpecial = 0
            if tbl.taskFinal == "0" then -- 不是最终任务
                if tonumber(sub_data.id) < tonumber(tbl.curTaskId) then
                    sub_data.isCur = self.m_period.past
                elseif tonumber(sub_data.id) == tonumber(tbl.curTaskId) then
                    sub_data.isCur = self.m_period.now
                    sub_data.taskEnd = tonumber(tbl.taskEnd) or 0 
                    sub_data.taskBeginTime = tonumber(tbl.taskBeginTime) or 0 
                    sub_data.taskValue = tonumber(tbl.taskValue) or 0 
                    sub_data.configValue = tonumber(tbl.configValue) or 1 

                    -- 正在进行的普通任务 
                    self.npcLabelData = sub_data
                    self.npcLabelData.dialogType = 2
                else
                    sub_data.isCur = self.m_period.future
                end
            else
                sub_data.isCur = self.m_period.past
            end

            table.insert( subTasktbl, #subTasktbl + 1, sub_data )
        end

        local special_data = CCCommonUtilsForLua:getPropDictByIdGroup("business_task_special", link_data.special_task)
        special_data.isSpecial = 1
        special_data.curLinkId = tbl.curLinkId
        if tbl.taskFinal == "0" then
            special_data.isCur = self.m_period.future
        else
            special_data.isCur = self.m_period.now
            special_data.taskEnd = tonumber(tbl.taskEnd) or 0 
            special_data.taskBeginTime = tonumber(tbl.taskBeginTime) or 0 
            special_data.taskValue = tonumber(tbl.taskValue) or 0 
            special_data.configValue = tonumber(tbl.configValue) or 1 
            special_data.openFinal = tbl.openFinal 

            -- 正在进行的特殊任务 
            self.npcLabelData = special_data
            self.npcLabelData.dialogType = 3
        end
        table.insert( subTasktbl, #subTasktbl + 1, special_data )

        self.m_subTasktbl = subTasktbl

        if type == cbgOpType.openView then
            CCSafeNotificationCenter:postNotification("MsgCivilizedBusinessGroupCloseMainTaskView")
            local view = Drequire("game.civilization.CivilizedBusinessGroup.CivilizedBusinessGroupSingleTaskView"):create()
            PopupViewController:addPopupView(view)
        elseif type == cbgOpType.refreshView then
            CCSafeNotificationCenter:postNotification("MsgCivilizedBusinessGroupRefreshSingleTaskView")
        end
    end
end

-- 开始任务
function CivilizedBusinessGroupController:requestStartTask(linkId)
    local reqCmd = CivilizedBusinessGroupGetTaskCommand:create(linkId)
    reqCmd:send()
end

-- 领取任务奖励
function CivilizedBusinessGroupController:requestGetTaskReward(getReward)
    -- 服务器端要先触发info才能领奖
    local reqCmd = CivilizedBusinessGroupTaskListCommand:create(getReward)
    reqCmd:send()
end

-- 领奖
function CivilizedBusinessGroupController:getReward()
    local reqCmd = CivilizedBusinessGroupGetRewardCommand:create()
    reqCmd:send()
end

-- 开启下一任务
function CivilizedBusinessGroupController:requestGetNextLink()
    local reqCmd = CivilizedBusinessGroupGetNextCommand:create()
    reqCmd:send()
end

-- 领取特殊任务
function CivilizedBusinessGroupController:requestGetSpecialTask()
    local reqCmd = CivilizedBusinessGroupGetSpecialCommand:create()
    reqCmd:send()
end

-- 处理C++调用
function CivilizedBusinessGroupController:fireEventRef(key, dict)
	if key == "openUI" then
		self:requestTaskListData()
	elseif key == "isOpen" then
		if self:isOpen() then
			dict:setObject(CCString:create("1"), "state")
		else
			dict:setObject(CCString:create("0"), "state")
		end
	else
	end
end

-- 是否开启
function CivilizedBusinessGroupController:isOpen()
    if CCCommonUtilsForLua:isFunOpenByKey("civilizationcorps") and self:isActShowInLv() then
        return true
	end
	return false
end

-- 限制等级  
function CivilizedBusinessGroupController:isActShowInLv()
    local mainCityLv = tonumber(FunBuildController:call("getMainCityLv"))
    mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")

    local can_show = true
    if self.show_level == nil then
        self.show_level = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "time_event_npc", "20600006", "show_level")) or 0
    end
    if mainCityLv < self.show_level then
        can_show = false
    end
    return can_show
end

-- 创建NPC
function CivilizedBusinessGroupController:createNpc()
	return Drequire("game.civilization.CivilizedBusinessGroup.CivilizedBusinessGroupNpc").create()
end

-- 获取npc的坐标和缩放倍数
function CivilizedBusinessGroupController:getNpcData()
	local _x = -100
	local _y = -100

	local _raceType = CCCommonUtilsForLua:call("RACETYPE")
	local _pos = ""
	if _raceType == RACE_TYPE_LONG_YI then
		_pos = CCCommonUtilsForLua:call("getPropByIdGroup", "time_event_npc", "20600006", "npc_position_longyi") 
	elseif _raceType == RACE_TYPE_WEI_JING then
		_pos = CCCommonUtilsForLua:call("getPropByIdGroup", "time_event_npc", "20600006", "npc_position_weijing") 
	elseif _raceType == RACE_TYPE_DA_HE then
		_pos = CCCommonUtilsForLua:call("getPropByIdGroup", "time_event_npc", "20600006", "npc_position_dahe") 
	elseif _raceType == RACE_TYPE_HUA_XIA then
		_pos = CCCommonUtilsForLua:call("getPropByIdGroup", "time_event_npc", "20600006", "npc_position_huaxia") 
    elseif _raceType == RACE_TYPE_ARAB then
		_pos = CCCommonUtilsForLua:call("getPropByIdGroup", "time_event_npc", "20600006", "npc_position_arab") 
    end
    
    local posArr = {"2088,769", "1175,915", "2425,513", "2411,757", "1904, 574"}
    if _pos == "" then
        _pos = posArr[_raceType + 1]
    end

	if _pos then
		local _xy = string.split(_pos, ",")
		_x = tonumber(_xy[1]) or 0
		_y = tonumber(_xy[2]) or 0
	end

	local _xmlScale = CCCommonUtilsForLua:call("getPropByIdGroup", "time_event_npc", "20600006", "scale")
	local _scale = tonumber(_xmlScale) or 1

    local _xmlDynamicRes = CCCommonUtilsForLua:call("getPropByIdGroup", "time_event_npc", "20600006", "dynamicRes")
    local _dynamicRes = _xmlDynamicRes
    if _dynamicRes == "" then
        _dynamicRes = "TrainingTroop_face"
    end
    
	return {x = _x, y = _y, scale = _scale, dynamicRes = _dynamicRes}
end

function CivilizedBusinessGroupController:createBubble()
	local taskInfo = self.npcLabelData
	if table.isNilOrEmpty(taskInfo) then
		return
	end

	local dialogNode = cc.Node:create()
	local dialogBg = CCLoadSprite:call("createScale9Sprite", "feedback_head.png");
	dialogBg:setInsetBottom(10)
	dialogBg:setInsetLeft(10)
	dialogBg:setInsetRight(10)
	dialogBg:setInsetTop(19)
	dialogBg:setAnchorPoint(ccp(0.5, 0.5))
	dialogBg:setPosition(cc.p(0, 0))
	dialogBg:setContentSize(cc.size(190, 85))
	dialogNode:addChild(dialogBg)

	local sprArrow = CCLoadSprite:createSprite("feedback_head1.png")
	sprArrow:setPosition(cc.p(5, -45))
	dialogNode:addChild(sprArrow)

	local dialogLabel = cc.Label:createWithSystemFont(getLang(""), "Helvetica", 18, cc.size(0.0,0))
    dialogLabel:setColor(cc.c3b(91, 43, 2))
    dialogLabel:setPosition(cc.p(0, 0))
    dialogLabel:setAnchorPoint(cc.p(0.5, 0.5))
    dialogNode:addChild(dialogLabel)
	dialogLabel:setDimensions(165, 0)
    dialogNode:setPosition(cc.p(0, 150))
    self:setDialogLabelInfo(dialogLabel)

    return dialogNode, dialogBg
end

function CivilizedBusinessGroupController:setDialogLabelInfo(dialogLabel)
	local taskInfo = self.npcLabelData
	if table.isNilOrEmpty(taskInfo) then
		return
    end

	local now = WorldController:call("getInstance"):call("getTime")
	-- dump(taskInfo, "CivilizedBusinessGroupNpc:setDialogLabelInfo", 10)

	if taskInfo.dialogType == 2 then -- 普通任务
		local timeLeft = math.max(0, tonumber(taskInfo.taskEnd) - now)
		if timeLeft > 0 then 
			dialogLabel:setString(getLang("624210", format_time(timeLeft/1000)))
		else
			dialogLabel:setString(getLang("624204"))
		end
	elseif taskInfo.dialogType == 3 then -- 特殊任务
		local timeLeft = math.max(0, tonumber(taskInfo.taskEnd) - now)
		if timeLeft > 0 then 
			dialogLabel:setString(getLang("624210", format_time(timeLeft/1000)))
		else
			if taskInfo.taskValue <  taskInfo.configValue then
				dialogLabel:setString(getLang("624210", getLang("624209")))
			else
				dialogLabel:setString(getLang("624204"))
			end
		end
	else
		dialogLabel:setString(getLang("624201"))
	end
end

return CivilizedBusinessGroupController
