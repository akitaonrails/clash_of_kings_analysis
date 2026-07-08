local TheHeavensFightPowerDetailCell = class("TheHeavensFightPowerDetailCell", function()
        return cc.Layer:create()
    end
)

TheHeavensFightPowerDetailCell.__index = TheHeavensFightPowerDetailCell

function TheHeavensFightPowerDetailCell:create(data)
    local ret = TheHeavensFightPowerDetailCell.new()
    Drequire("game.TheHeavens.TheHeavensFightPowerDetailCell_ui"):create(ret)
    if ret:initView(data) then
		return ret
    end
    return nil
end

function TheHeavensFightPowerDetailCell:initView(data)
    self:setData(data)
    return true
end

function TheHeavensFightPowerDetailCell:setData(data)
    self.ui.m_lblBtn:setString(_lang("146365"))
    -- self.ui.m_lblServerNum:setString("#" .. tostring(info))
end

function TheHeavensFightPowerDetailCell:onClickConfirm()
    local worldMapView = WorldMapView:call("instance")
    if worldMapView then
        PopupViewController:call("forceClearAll", true)
        WorldMapView:call("gotoTilePoint1", ccp(600, 600), self.serverId, true)
    end
end

function TheHeavensFightPowerDetailCell:onEnterFrame()
end

function TheHeavensFightPowerDetailCell:onEnter()
end

function TheHeavensFightPowerDetailCell:onExit()
end

return TheHeavensFightPowerDetailCell
