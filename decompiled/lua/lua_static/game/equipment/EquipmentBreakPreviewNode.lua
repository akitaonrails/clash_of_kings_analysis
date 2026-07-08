-- @Author: yanwei
-- @Date: 2022-12-05 16:28:27
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-12-05 16:28:27
-- 装备分解奖励预览
local EquipmentBreakPreviewNode = class('EquipmentBreakPreviewNode', cc.Node)
local Utils = Drequire('game.formationTrain.utils.Utils')
local EquipmentBreakCell = class('EquipmentBreakCell', CCTableViewCell)

function EquipmentBreakPreviewNode:create(uuid, size)
    local view = EquipmentBreakPreviewNode.new()
    view:setAnchorPoint(cc.p(0, 0))
    view:setContentSize(size)
    if view:initNode(uuid) then
        return view
    end
end

function EquipmentBreakPreviewNode:initNode(uuid)
    self.m_uuid = uuid
    self.m_myEquipInfo = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", uuid)
    if not self.m_myEquipInfo then
        return false
    end
    self:generateData()
    self.m_tableView = Utils.createTableView({parent = self, owner = self})
    self.m_tableView:reloadData()
    return true
end

function EquipmentBreakPreviewNode:generateData()
    local new_break_get = CCCommonUtilsForLua:getPropByIdGroup("equipment", tostring(self.m_myEquipInfo:call('getEquipId')), "new_break_get")
    new_break_get = string.split(new_break_get, '|')
    local strengthLv = self.m_myEquipInfo:call('getStrengthLevel')
    local rewards = new_break_get[strengthLv+1] or new_break_get[#new_break_get]
    rewards = string.split(rewards, ';')
    self.m_listData = {}
    for i,v in ipairs(rewards) do
        local rwd = string.split(v, ':')
        if #rwd>=2 then
            table.insert(self.m_listData, {
                itemId = rwd[1],
                num = tonumber(rwd[2])
            })
        end
    end
end

function EquipmentBreakPreviewNode:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = EquipmentBreakCell:create()
    end
    cell:refreshCell(self.m_listData[idx+1], idx)
    return cell
end

function EquipmentBreakPreviewNode:numberOfCellsInTableView(tab)
    return #self.m_listData
end

function EquipmentBreakPreviewNode:cellSizeForTable(tab, idx)
    return 400, 62
end

-------------EquipmentBreakCell-----------
function EquipmentBreakCell:create()
    local cell = EquipmentBreakCell.new()
    CCBLoadFile('EquipmentBreakCell', cell)
    cell:initView()
    return cell
end

function EquipmentBreakCell:initView()
    
end

function EquipmentBreakCell:refreshCell(info, index)
    local itemId = info.itemId
    local num = info.num
    self.m_picNode:removeAllChildren()
    CCCommonUtilsForLua:createGoodsIcon(itemId, self.m_picNode, cc.size(53, 53))
    local toolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(itemId))
    self.m_nameLabel:setString(toolInfo:call('getName'))
    self.m_levelLabel:setString('+'..num)
end

return EquipmentBreakPreviewNode