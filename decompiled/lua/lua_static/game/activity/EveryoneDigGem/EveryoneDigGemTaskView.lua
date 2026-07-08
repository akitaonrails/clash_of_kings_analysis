local superClass = Drequire("game.WelfareIntegrate.integrateCommon.integrateCommonTaskView")
local EveryoneDigGemTaskView = class("EveryoneDigGemTaskView",superClass)

------------------------------领取奖励COMMAND-------------------------------------
local FinishTaskCommand = class("FinishTaskCommand",LuaCommandBase)
function FinishTaskCommand.create(CMDName,Func)
    local ret = FinishTaskCommand.new()
    if CMDName and CMDName ~= "" then
        ret:initWithName(tostring(CMDName))
        ret.callbackFun = Func
        return ret
    end
end

--value_type: 0/传String  1/传int型
function FinishTaskCommand:addExtParams(key,value,value_type)
    if nil == value_type then value_type = 0 end
    if value_type == 0 then
        self:putParam(tostring(key), CCString:create(tostring(value)))
    elseif value_type == 1 then
        self:putParam(tostring(key), CCInteger:create(tonumber(value)))
    end
end

function FinishTaskCommand:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    CCSafeNotificationCenter:postNotification("msg.integrateCommonTaskView.finishTaskFunc",dict)
    return true
end
------------------------------领取奖励COMMAND-------------------------------------

function EveryoneDigGemTaskView:create(viewSize,taskData,type)
    local view = EveryoneDigGemTaskView.new()
    Drequire("game.WelfareIntegrate.integrateCommon.integrateCommonTaskView_ui"):create(view,0,viewSize)
    if view:initView(taskData,type) then
        return view
    end
end

function EveryoneDigGemTaskView:sendFinishTask(taskId)
    if nil == taskId or taskId == "" or self.finishTaskId ~= "" then
        return
    end
    self.finishTaskId = taskId
    local cmd = FinishTaskCommand.create(self.m_commandName)
    local paramName = self.taskIdParamName or "taskId"
    cmd:addExtParams(paramName,taskId,0)
    for k, v in pairs (self.m_commandExtParamTbl or {}) do
        local type = v.type
        local name = v.name
        local value = v.value
        cmd:addExtParams(name,value,tonumber(type))
    end
    cmd:send()
end

function EveryoneDigGemTaskView:finishTaskFunc(dict)
    local tbl = dictToLuaTable(dict)
    if table.isNilOrEmpty(tbl) then
        return
    end

    local params = tbl.params
    if params and params.rewardArr then
        createTableFlyReward(params.rewardArr)
    end
    local mgrIns = require("game.activity.EveryoneDigGem.EveryoneDigGemMgr").getInstance()
    if params and params.process then
        local infoData = mgrIns and mgrIns.infoData
        if infoData then
            infoData.process = params.process
            for _,v in ipairs(infoData.taskArr) do
                if v.taskId == self.finishTaskId then
                    v.status = "1"
                    v.cur = v.target
                    break
                end
            end
        end
        mgrIns.nowProgress = params.process
        mgrIns:getBoxChangeEvent():emit()
        mgrIns:resetRedCount()
    end

    --任务领取后匹配任务列表，修改状态
    local finish_state
    local function changeTaskStateById(_taskId)
        local res = false
        local taskData = self.themeTbl[self.selectIndex].taskArr
        for k,v in pairs(taskData) do
            if v.id == _taskId then
                v.status = tbl.status
                v.state = 1
                finish_state = 1
                res = true
                break
            end
        end
        return res
    end
    local marchOK = false
    if self.finishTaskId ~= "" then
        marchOK = changeTaskStateById(self.finishTaskId)
    end
    --成功修改
    if marchOK then
        local offset = self.ui.m_listTableView:getContentOffset()
        self.ui.m_listTableView:reloadData()
        self.ui.m_listTableView:setContentOffset(offset)
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(self.finishTaskId), 'taskId')
        if finish_state then
            dict:setObject(CCString:create(tostring(finish_state)), 'state')
        end
        CCSafeNotificationCenter:postNotification("msg.commonTaskView.finish",dict)
    end
    self.finishTaskId = "" --重置
end
function EveryoneDigGemTaskView:setExtraThemeData()
      -- 排行榜tab添加
      if CCCommonUtilsForLua:isFunOpenByKey('gem_activity_rank_ui') then
        -- if 1 then   -- ranking is open 
            local tmpData = {}
            tmpData.index = #self.themeTbl + 1
            tmpData.dialogId = '50005023'   --50005023=宝石排行
            tmpData.taskArr = {}
            table.insert( self.themeTbl, tmpData)
            self.themeCount = self.themeCount + 1
        end
end
--点击任务主题
function EveryoneDigGemTaskView:onClickTheme(index)
    superClass.onClickTheme(self,index)

    local themeNum = #self.themeTbl
    if CCCommonUtilsForLua:isFunOpenByKey('gem_activity_rank_ui')
    and index == themeNum and not self.initRank then
    -- if 1 and index == themeNum and not self.initRank then  -- ranking is open
        self.initRank = true
     
        local params = {
            name = "GemActivity",
            id = "52081802",
            viewSize = self.ui.m_listNode:getContentSize(),
        }
        local CommonRankRealTimeView = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView")
        local rankView = CommonRankRealTimeView:create(params)
        if rankView then
            self.ui.m_listNode:addChild(rankView)
            self.rankView = rankView
        end
    end

    if self.rankView then
        self.rankView:setVisible(index == themeNum)
    end
end
return EveryoneDigGemTaskView