local TheHeavensFightPowerCell = class("TheHeavensFightPowerCell",
    function()
        return cc.Layer:create()
    end
)

TheHeavensFightPowerCell.__index = TheHeavensFightPowerCell

function TheHeavensFightPowerCell:create(data, idx)
    local ret = TheHeavensFightPowerCell.new()
	Drequire("game.TheHeavens.TheHeavensFightPowerCell_ui"):create(ret)
	if ret:initView(data, idx) then
		return ret
    end
    return nil
end

function TheHeavensFightPowerCell:initView(data, idx)
    self:setData(data, idx)
    return true
end

function TheHeavensFightPowerCell:setData(data, idx)
    self.info = data
    self.showType = data.showType
    self.idx = idx
    self.ui.m_title:setString(self.idx)
    self.ui.m_nodeAddCell:removeAllChildren()
    self.ui.m_nodeDetail:setVisible(self.showType == 1)
    self.ui.m_spArrow:setRotation(self.showType == 1 and 90 or 0)
    local height = 95
    if self.showType == 1 then
        self.ui.m_bg2:setContentSize(cc.size(620, 50*#self.info.subData + 20))
        height = height + 50*#self.info.subData + 20
        for k, v in ipairs(self.info.subData or {}) do
            local node = Drequire("game.TheHeavens.TheHeavensFightPowerDetailCell"):create(v)
            node:setPosition(ccp(-320,-50*k))
            self.ui.m_nodeAddCell:addChild(node)
        end
    end
    self.ui.m_powerInfoNode:setPositionY(height - 95)
    self.ui.m_nodeDetail:setPositionY(height - 100)
end

function TheHeavensFightPowerCell:onEnter()
    
end

function TheHeavensFightPowerCell:onExit()
    
end

return TheHeavensFightPowerCell