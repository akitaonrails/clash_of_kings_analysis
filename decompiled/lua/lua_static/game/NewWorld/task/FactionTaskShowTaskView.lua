-- @Author:fenghaibin 
-- @Date: 2020-01-06
-- @Description: 装备强化狂欢任务列表view类

local NodeSmoker = Drequire("Editor.NodeSmoker")
local CustomUtility = Drequire("Editor.CustomUtility")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

local view_ui_supper = Drequire("game.WelfareIntegrate.integrateCommon.integrateCommonTaskView_ui")
local FactionTaskShowTaskView_ui = class("FactionTaskShowTaskView_ui",view_ui_supper)

function FactionTaskShowTaskView_ui:initTableView()
    -- local FactionRallyView = Drequire('game.NewWorld.FactionRallyView')
    TableViewSmoker:createView(self, "m_listTableView", "game.NewWorld.task.FactionTaskShowTaskCell", 1, 6, "FactionTaskShowTaskCell")
end

function FactionTaskShowTaskView_ui:create(owner, viewType, paramTable)
    local ret = FactionTaskShowTaskView_ui.new()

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
local FactionTaskShowTaskView = class("FactionTaskShowTaskView",superClass)
local FactionCtrlIns = require("game.NewWorld.FactionController").getInstance()
function FactionTaskShowTaskView:create(viewSize,taskData,type)
    local view = FactionTaskShowTaskView.new()
    FactionTaskShowTaskView_ui:create(view,0,viewSize)
    if view:initView(taskData,type) then
        return view
    end
end

function FactionTaskShowTaskView:initView(taskData,type)
    if not self:checkParams(taskData) then
        return false
    end

    if nil == type then
        self.m_type = 0
    else
        self.m_type = type
    end
    if self.m_type == 0 then
        self.ui.m_themeNode:setPositionY(self.ui.m_themeNode:getPositionY()+60)
        local o_size = self.ui.m_listTableView:getViewSize()        
        self.ui.m_listTableView:setViewSize(cc.size(o_size.width,o_size.height+60))
        local pos_y = self.ui.m_listTableView:getPositionY()
    end
    self.ui.m_themeNode:setVisible(false)
    self.theme_y = self.ui.m_themeNode:getPositionY()

    self.taskData = taskData --包含theme,cell数据
    self.m_commandName = self.taskData.commandName    
    self.m_commandExtParamTbl = self.taskData.commandExtParamTbl or {}--除了taskId以外的附加参数
    --任务列表和任务主题列表
    self.taskXMLName = self.taskData.taskXMLName --任务表 open_server_task
    self.taskThemeName = self.taskData.taskThemeName --任务主题表 open_server_theme

    self.taskIdParamName = taskData.taskIdParamName

    self.finishTaskId = ""
    self.themeTbl = {} --任务主题 key->index
    self.themeCount = 0
    self.selectIndex = 0
    self.rewardDouble = FactionCtrlIns:checkCurHasEffect("6952")
    self:setData()
    self:setTitleNode()

    return true
end
function FactionTaskShowTaskView:cellSizeForTable(tab, idx)
    return self:setCellSize(tab, idx)
end
-- --根据reward数组大小来选择cell尺寸
function FactionTaskShowTaskView:setCellSize(tab, idx)
    local width = 640
    local height = 170
    local data = self.themeTbl[self.selectIndex]  
    local index = idx + 1
    if data and data.taskArr[index] then
        local rewardId = data.taskArr[index].rewardId
        local rwd = GlobalData:call("getCachedRewardData", rewardId)
        local rwdData = arrayToLuaTable(rwd)
        data.taskArr[index].rewardNum = #rwdData
        data.taskArr[index].rewardDouble = self.rewardDouble
        if #rwdData > 5 then
            height = 170 * 1.4
        end
    end
    return width,height
end

return FactionTaskShowTaskView