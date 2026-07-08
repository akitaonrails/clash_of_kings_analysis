local AutoQueueFormatCell = class("AutoQueueFormatCell", cc.TableViewCell)

function AutoQueueFormatCell:create(idx)
    local cell = AutoQueueFormatCell.new()
    Drequire("game.autoQueue.AutoQueueFormatCell_ui"):create(cell, 0)
    return cell
end

function AutoQueueFormatCell:ctor()
    
end

function AutoQueueFormatCell:refreshCell(info, idx)
    self.info = info
    self.index = atoi(self.info.index)

    self.ui.m_appendBtn:setSwallowsTouches(false)
    self.ui.m_formatBtn:setSwallowsTouches(false)

    local name = TroopsController:call("getFormatNameByIndex", self.index)
    if name == "" then
        name = getLang("103699",tostring(self.index))
    end
    self.ui.m_formatName:setString(name)
    --icon
    local picIdx = TroopsController:call("getFormatPicByIndex", self.index)
    local sprName = 'chuzheng_icon'
    if not string.isNilOrEmpty(picIdx) then
        sprName = string.join('', sprName, picIdx, '.png')
    end
    local picFrame = utils.getSafeSpriteFrame(sprName, "chuzheng_icon0.png")
    self.ui.m_formatSp1:setSpriteFrame(picFrame)
    CCCommonUtilsForLua:setSpriteMaxSize(self.ui.m_formatSp1, 40, true)
    self:refreshSelect()
end

function AutoQueueFormatCell:refreshSelect()
    if self.info.cb then
        local visible = self.info.cb(self.index)
        self.ui.m_selectSp:setVisible(visible)
    end
end

function AutoQueueFormatCell:onEnter()
    registerScriptObserver(self, self.refreshSelect, "AUTO_QUEUE_FORMAT")
end

function AutoQueueFormatCell:onExit()
    unregisterScriptObserver(self, "AUTO_QUEUE_FORMAT")
end

function AutoQueueFormatCell:onClickAppend()
    if self.info.appendCb then 
        self.info.appendCb(self.index) 
        CCSafeNotificationCenter:postNotification("AUTO_QUEUE_FORMAT")
    end
end

function AutoQueueFormatCell:onClickFormat()
    if self.info.openCb then
        self.info.openCb(self.index)
    end
end

return AutoQueueFormatCell