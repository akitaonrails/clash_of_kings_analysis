-- @Author:fenghaibin 
-- @Date: 2020-01-06
-- @Description: 装备强化狂欢任务列表view类

local NodeSmoker = Drequire("Editor.NodeSmoker")
local CustomUtility = Drequire("Editor.CustomUtility")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

local view_ui_supper = Drequire("game.WelfareIntegrate.integrateCommon.integrateCommonTaskView_ui")
local EquipUpgradeCarnivalTaskView_ui = class("EquipUpgradeCarnivalTaskView_ui",view_ui_supper)

function EquipUpgradeCarnivalTaskView_ui:initTableView()
    TableViewSmoker:createView(self, "m_listTableView", "game.activity.EquipUpgradeCarnival.EquipUpgradeCarnivalTaskCell", 1, 6, "integrateCommonTaskCell")
end

function EquipUpgradeCarnivalTaskView_ui:create(owner, viewType, paramTable)
    local ret = EquipUpgradeCarnivalTaskView_ui.new()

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
local EquipUpgradeCarnivalTaskView = class("EquipUpgradeCarnivalTaskView",superClass)
function EquipUpgradeCarnivalTaskView:create(viewSize,taskData,type)
    local view = superClass.new()
    EquipUpgradeCarnivalTaskView_ui:create(view,0,viewSize)
    if view:initView(taskData,type) then
        return view
    end
end

return EquipUpgradeCarnivalTaskView