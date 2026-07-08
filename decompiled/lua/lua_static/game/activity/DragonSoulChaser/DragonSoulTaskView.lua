

local NodeSmoker = Drequire("Editor.NodeSmoker")
local CustomUtility = Drequire("Editor.CustomUtility")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")


local view_ui_supper = Drequire("game.WelfareIntegrate.integrateCommon.integrateCommonTaskView_ui")
local DragonSoulTaskView_ui = class("DragonSoulTaskView_ui",view_ui_supper)

function DragonSoulTaskView_ui:initTableView()
    TableViewSmoker:createView(self, "m_listTableView", "game.activity.DragonSoulChaser.DragonSoulTaskCell", 1, 6, "integrateCommonTaskCell")
end

function DragonSoulTaskView_ui:create(owner, viewType, paramTable)
    local ret = DragonSoulTaskView_ui.new()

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
local DragonSoulTaskView = class("DragonSoulTaskView",superClass)

--检查一下传入的参数正确性
function DragonSoulTaskView:checkParams(taskData)
    return taskData and not table.isNilOrEmpty(taskData.taskArr)
end

function DragonSoulTaskView:create(viewSize,taskData,type)

    local view = superClass.new()

    --[[
        覆盖父类方法
    ]]
    view.checkParams = self.checkParams

    DragonSoulTaskView_ui:create(view,0,viewSize)
    if view:initView(taskData,type) then
        return view
    end
end

return DragonSoulTaskView