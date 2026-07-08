local WatchTowerSettingCell = class("WatchTowerSettingCell", cc.TableViewCell)

function WatchTowerSettingCell:create()
    local cell = WatchTowerSettingCell.new()
    Drequire("game.watchTower.WatchTowerSettingCell_ui"):create(cell, 0)
    return cell
end

function WatchTowerSettingCell:refreshCell(info, idx)
    self.info = info

    local itemId = atoi(info.id)
    local toolInfo = ToolController:call("getToolInfoByIdForLua", itemId)
    local name = toolInfo:call("getName")
    local des = getLang(toolInfo:getProperty("des"))
    local cnt = toolInfo:call("getCNT")

    self.ui.m_nameLabel:setString(name)
    self.ui.m_desLabel:setString(des)
    self.ui.m_numLabel:setString(tostring(cnt))

    CCCommonUtilsForLua:createGoodsIcon(itemId, self.ui.m_picNode, cc.size(92, 92))

    self:refreshSelect()
end

function WatchTowerSettingCell:getItemId()
    return self.info.id
end

function WatchTowerSettingCell:refreshSelect()
    if self.info.scb then
        local beSelected = self.info.scb(self.info.id)
        self.ui.m_selectSp:setVisible(beSelected)
    end
end

function WatchTowerSettingCell:onEnter()
    registerScriptObserver(self, self.refreshSelect, "msg.watchtower.select")
end

function WatchTowerSettingCell:onExit()
    unregisterScriptObserver(self, "msg.watchtower.select")
end

return WatchTowerSettingCell