-- @Author:fenghaibin 
-- @Date: 2020-03-19
-- @Description: 黄金探宝任务公示列表CELL
local GoldDigTreasureTaskListCell = class("GoldDigTreasureTaskListCell", cc.TableViewCell)
function GoldDigTreasureTaskListCell:create()
    local cell = GoldDigTreasureTaskListCell.new()
    local viewSize = nil
    utils.getExtendClass( "Template_ui" ):create(cell,"GoldDigTreasureTaskListCell.ccbi",0,viewSize,true)
    if cell:initView() then
    	return cell
    end
end

function GoldDigTreasureTaskListCell:initView()
    return true
end

function GoldDigTreasureTaskListCell:refreshCell( info, idx)
    self.info = info
    if table.isNilOrEmpty(self.info) then
        return
    end

    local taskName = CCCommonUtilsForLua:call("getPropByIdGroup", "dig_treasure_task", self.info.taskId, "task_dialog")
    self.ui.m_itemDes:setString(getLang(taskName, self.info.targetNum))
    self.ui.m_selectedIcon:setVisible(true)
    if self.info.finishCount and self.info.finishCount == "0" then
        self.ui.m_selectedIcon:setVisible(false)
    end
end

return GoldDigTreasureTaskListCell