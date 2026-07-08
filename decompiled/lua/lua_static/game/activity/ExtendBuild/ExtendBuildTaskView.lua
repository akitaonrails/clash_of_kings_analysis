-- @Author:fenghaibin 
-- @Date: 2020-01-06
-- @Description: 装备强化狂欢任务列表view类

local NodeSmoker = Drequire("Editor.NodeSmoker")
local CustomUtility = Drequire("Editor.CustomUtility")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

local view_ui_supper = Drequire("game.WelfareIntegrate.integrateCommon.integrateCommonTaskView_ui")
local ExtendBuildTaskView_ui = class("ExtendBuildTaskView_ui",view_ui_supper)

function ExtendBuildTaskView_ui:initTableView()
    TableViewSmoker:createView(self, "m_listTableView", "game.activity.ExtendBuild.ExtendBuildTaskCell", 1, 6, "integrateCommonTaskCell")
end

function ExtendBuildTaskView_ui:create(owner, viewType, paramTable)
    local ret = ExtendBuildTaskView_ui.new()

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
local ExtendBuildTaskView = class("ExtendBuildTaskView",superClass)
function ExtendBuildTaskView:create(viewSize,taskData,type,parentIns)
    local view = ExtendBuildTaskView.new()
    view.m_parentIns = parentIns
    ExtendBuildTaskView_ui:create(view,0,viewSize)
    if view:initView(taskData,type) then
        return view
    end
end

function ExtendBuildTaskView:checkParams(taskData)
    return true
end

function ExtendBuildTaskView:finishTaskFunc(dict)
    local tbl = dictToLuaTable(dict)

    if table.isNilOrEmpty(tbl) then
        return
    end

    local params = tbl.params
    if params and params.rewardArr then
        createTableFlyReward(params.rewardArr)
    end

    local mgrIns = require("game.activity.ExtendBuild.ExtendBuildMgr").getInstance()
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

function ExtendBuildTaskView:offsetTableView( off_y )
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
function ExtendBuildTaskView:onClickTheme(index)
    superClass.onClickTheme(self,index)

    local off_y = index == 3 and 80 or 0
    local desc_str = index == 3 and getLang("9461426") or ""
    self:offsetTableView(off_y)
    self.m_parentIns:setBottomDesc(desc_str)
end

return ExtendBuildTaskView