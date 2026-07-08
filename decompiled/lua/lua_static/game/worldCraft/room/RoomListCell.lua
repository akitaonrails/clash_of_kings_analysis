local RoomListCell = class("RoomListCell", cc.TableViewCell)

function RoomListCell:create()
    local cell = RoomListCell.new()
    Drequire("game.worldCraft.room.RoomListCell_ui"):create(cell, 0)
    return cell
end

function RoomListCell:ctor()
    self.ctrl = require("game.worldCraft.room.RoomController").getInstance()
end

function RoomListCell:refreshCell(info, idx)
    self.info = info

    self.ui.m_idText:setString(info.id)

    local numStr = string.join("", info.now, "/", info.max)
    self.ui.m_numText:setString(numStr)

    -- self.ui.m_phaseText1:setString("")
    -- self.ui.m_phaseText2:setString("")
    -- self.ui.m_phaseSp1:setVisible(false)
    -- self.ui.m_phaseSp2:setVisible(false)

    -- local range = self.ctrl:getPhaseRange(info.phaseId)
    -- for index, data in ipairs(range) do
    --     local textIdx = string.join("", "m_phaseText", index)
    --     local iconIdx = string.join("", "m_phaseSp", index)

    --     self.ui[textIdx]:setString(data.text)

    --     if data.icon then
    --         local sf = CCLoadSprite:call("loadResource", data.icon)
    --         self.ui[iconIdx]:setVisible(true)
    --         self.ui[iconIdx]:setSpriteFrame(sf)
    --     end 
    -- end

    -- if self.ctrl:isPhaseSatisfy(info.phaseId) then
    --     self.ui.m_phaseText1:setColor(cc.c3b(132, 233, 170))
    --     self.ui.m_phaseText2:setColor(cc.c3b(132, 233, 170))
    -- else
    --     self.ui.m_phaseText1:setColor(cc.c3b(255, 35, 35))
    --     self.ui.m_phaseText2:setColor(cc.c3b(255, 35, 35))
    -- end
    
    local lockPath = "ICON_suo02.png"
    if info.lock == "1" then
        lockPath = "ICON_suo01.png"
    end
    local sf = CCLoadSprite:call("loadResource", lockPath)
    self.ui.m_lockSp:setSpriteFrame(sf)

    self:refreshSelect()
end

function RoomListCell:refreshSelect()
    if self.info.selectCb then
        local beSelected = self.info.selectCb(self.info.id)
        self.ui.m_selectSp:setVisible(beSelected)
    end
end

function RoomListCell:onEnter()
    registerScriptObserver(self, self.refreshSelect, "msg.craft.select")
end

function RoomListCell:onExit()
    unregisterScriptObserver(self, "msg.craft.select")
end

return RoomListCell