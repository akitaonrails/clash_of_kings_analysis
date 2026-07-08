-- @Author:fenghaibin 
-- @Date: 2020-10-29
-- @Description: 阵法活动任务列表view类

local NodeSmoker = Drequire("Editor.NodeSmoker")
local CustomUtility = Drequire("Editor.CustomUtility")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local CommonRankRealTimeView = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView")

local view_ui_supper = Drequire("game.WelfareIntegrate.integrateCommon.integrateCommonTaskView_ui")
local FormationTrainCarnivalTaskView_ui = class("FormationTrainCarnivalTaskView_ui",view_ui_supper)

function FormationTrainCarnivalTaskView_ui:initTableView()
    TableViewSmoker:createView(self, "m_listTableView", "game.activity.FormationTrainCarnival.FormationTrainCarnivalTaskCell", 1, 6, "integrateCommonTaskCell")
end

function FormationTrainCarnivalTaskView_ui:create(owner, viewType, paramTable)
    local ret = FormationTrainCarnivalTaskView_ui.new()

    ret.initTableView = self.initTableView

    CustomUtility:LoadUi("integrateCommonTaskView.ccbi", ret, owner, false, viewType, paramTable)
    NodeSmoker:registerNodeEvent(ret)
    ret:initLang()
    if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
        owner:initTableViewByOwner()
    else
        ret:initTableView()
    end
    return ret
end

local superClass = Drequire("game.WelfareIntegrate.integrateCommon.integrateCommonTaskView")
local FormationTrainCarnivalTaskView = class("FormationTrainCarnivalTaskView",superClass)
function FormationTrainCarnivalTaskView:create(viewSize,taskData,type,parentIns)
    local view = FormationTrainCarnivalTaskView.new()
    view.m_parentIns = parentIns
    FormationTrainCarnivalTaskView_ui:create(view,0,viewSize)
    if view:initView(taskData,type) then
        return view
    end
end

function FormationTrainCarnivalTaskView:checkParams(taskData)
    return true
end

--封装数据
function FormationTrainCarnivalTaskView:setData()
    local taskXmlData = CCCommonUtilsForLua:getGroupByKey(self.taskXMLName) --任务表
    --分主题
    local taskArr = self.taskData.taskArr
    local tempTbl={}
    local rewardTbl = {}
    for k,v in pairs(taskArr) do
        local id = v.taskId
        local process = tonumber(v.process)
        local targetNum = tonumber(v.targetNum)
        local info = taskXmlData[id]
        local rewardId = v.rewardId
        local state = tonumber(v.state)
        if rewardId then
            rewardTbl[rewardId] = rewardId
        end
        if info then
            info.process = process
            info.targetNum = targetNum
            info.rewardId = rewardId
            info.state = state
            info.parent = self

            -- 奖励翻倍数据
            if info.reward_add_rate then
                local rewardAddArr = string.split(info.reward_add_rate, "|")
                local rewardAddRate = {}
                for index, value in ipairs(rewardAddArr) do
                    if value then
                        local valueArr = string.split(value, ";")
                        if #valueArr > 0 then
                            rewardAddRate[valueArr[1]] = valueArr[2]
                        end
                    end
                end

                if #rewardAddRate then
                    info.rewardAddRate = rewardAddRate
                end
            end

            if self.m_type == 1 then
                local themeId = info.themeid
                if tempTbl[themeId] == nil then
                    tempTbl[themeId] = {}
                    tempTbl[themeId].taskArr = {}
                end                
                table.insert( tempTbl[themeId].taskArr, info)
            else
                if nil == tempTbl.taskArr then
                    tempTbl.taskArr = {}
                end
                table.insert( tempTbl.taskArr, info)
            end
        else
            dump(id,"there is no taskID in 'open_server_task' :")
        end
    end

    self.themeCount = 0
    self.themeTbl = {}
    local function sortByIndex(a,b)
        return tonumber(a.index) < tonumber(b.index)
    end

    local function sortByState(a, b)
        if a.state and b.state and a.process and b.process and a.targetNum and b.targetNum then
            if tonumber(a.state) < tonumber(b.state) then
                return true
            elseif tonumber(a.state) > tonumber(b.state) then
                return false
            else
                if tonumber(b.process) >= tonumber(b.targetNum) then
                    return false
                elseif tonumber(a.process) >= tonumber(a.targetNum) then
                    return true
                elseif tonumber(a.index) < tonumber(b.index) then
                    return true
                else
                    return false
                end
            end
        else
            return sortByIndex(a, b)
        end
    end
    local sortFunc = sortByState
    
    if self.m_type == 1 then
        for k,v in pairs(tempTbl) do
            local key = k            
            local index = CCCommonUtilsForLua:getPropByIdGroup(self.taskThemeName, key, "index")
            local dialogId = CCCommonUtilsForLua:getPropByIdGroup(self.taskThemeName, key, "dialogid")
            v.themeId = key
            v.index = tonumber(index)
            v.dialogId = dialogId
            local taskArr = v.taskArr
            table.sort( taskArr, sortFunc )
            table.insert( self.themeTbl,v)
            self.themeCount = self.themeCount + 1
        end
    else
        local taskArr = tempTbl.taskArr
        table.sort( taskArr, sortFunc )
        table.insert( self.themeTbl,tempTbl)
    end

    -- 排行榜tab添加
    if CCCommonUtilsForLua:isFunOpenByKey('formation_train_rank') then
    -- if 1 then   -- ranking is open 
        local tmpData = {}
        tmpData.index = #self.themeTbl + 1
        tmpData.dialogId = '9461487'   --9461487=阵法排行
        tmpData.taskArr = {}
        table.insert( self.themeTbl, tmpData)
        self.themeCount = self.themeCount + 1
    end

    table.sort( self.themeTbl, sortFunc)
    local rewardArr = {}
    for k,v in pairs(rewardTbl) do
        table.insert( rewardArr, v )
    end
    GlobalData:call("shared"):call("requestMultiRewardData", rewardArr)
end

function FormationTrainCarnivalTaskView:finishTaskFunc(dict)
    local tbl = dictToLuaTable(dict)

    if table.isNilOrEmpty(tbl) then
        return
    end

    local params = tbl.params
    if params and params.rewardArr then
        createTableFlyReward(params.rewardArr)
    end
    local mgrIns = require("game.activity.FormationTrainCarnival.FormationTrainCarnivalMgr").getInstance()
    if params and params.process then
        
        local infoData = mgrIns and mgrIns.infoData
        if infoData then
            infoData.process = params.process
        end
        mgrIns.nowProgress = params.process
        self.m_parentIns:refreshScore()
        self.m_parentIns:updateProgressView()

        require("game.RedDotMgr.KpiActRedDotMgr").getInstance(mgrIns:getActControlType()):checkActHasRedDots({mgrIns:getActId()})
    end

    -- if tbl.params then 
    --     local rewardArr = tbl.params.rewardArray or tbl.params.reward
    --     GCMRewardController:call("getInstance"):call("retReward2", luaTableToArray(rewardArr), true)
    -- end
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

    local infoData = mgrIns and mgrIns.infoData
    if infoData then
        local taskArr = infoData.taskArr
        for _,v in ipairs(taskArr) do
            if v.taskId == self.finishTaskId then
                v.status = "1"
                v.cur = v.target
                break
            end
        end
    end
    mgrIns:tryHideRedDot()
    self.finishTaskId = "" --重置
end

function FormationTrainCarnivalTaskView:offsetTableView( off_y )
    local tbl_view = self.ui.m_listTableView
    local ori_y = self.m_ori_y
    if not ori_y then
        ori_y = tbl_view:getPositionY()
        self.m_ori_y = ori_y
    end

    local ori_h = self.m_ori_h
    if not ori_h then
        ori_h = tbl_view:getViewSize().height
        self.m_ori_h = ori_h
    end

    self.m_last_offy = self.m_last_offy or ori_y

    local new_y = ori_y + off_y
    if new_y ~= self.m_last_offy then
        self.m_last_offy = new_y
        local th = ori_h - off_y
        local tw = tbl_view:getViewSize().width
        tbl_view:setPositionY(new_y)
        tbl_view:setViewSize(cc.size(tw,th))
        tbl_view:reloadData()
    end
end

--点击任务主题
function FormationTrainCarnivalTaskView:onClickTheme(index)
    superClass.onClickTheme(self,index)

    local themeNum = #self.themeTbl
    if CCCommonUtilsForLua:isFunOpenByKey('formation_train_rank')
    and index == themeNum and not self.initRank then
    -- if 1 and index == themeNum and not self.initRank then  -- ranking is open
        self.initRank = true
        local config_id = nil
        local config_id_2 = nil
        -- type 0 本服，1全服，2都开
        if self.taskData.type == '0' then
            config_id = '52049911'
        elseif self.taskData.type == '1' then
            config_id = '52049912'
        elseif self.taskData.type == '2' then
            config_id = '52049912'
            config_id_2 = '52049911'
        end
        local params = {
            name = "formation",
            id = config_id,
            secondShowId = config_id_2,
            viewSize = self.ui.m_listNode:getContentSize(),
        }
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

return FormationTrainCarnivalTaskView