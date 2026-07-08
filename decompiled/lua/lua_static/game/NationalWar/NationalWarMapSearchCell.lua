local NationalWarMapSearchCell =
    class(
    "NationalWarMapSearchCell",
    function()
        return cc.Layer:create()
    end
)

NationalWarMapSearchCell.__index = NationalWarMapSearchCell

local nwCtl = require("game.NationalWar.NationalWarController").getInstance()

function NationalWarMapSearchCell:create(idx)
    local ret = NationalWarMapSearchCell.new()
    require("game.NationalWar.NationalWarMapSearchCell_ui"):create(ret)
    return ret
end

function NationalWarMapSearchCell:refreshCell(info, idx)
    self.serverId = tonumber(info.serverId)
    self.ui.m_lblBtn:setString(_lang("146365"))
    self.ui.m_lblServerNum:setString("#" .. tostring(self.serverId))
    self.ui.m_lblServerName:setString(tostring(info.name))
    self.ui.m_lblServerArea:setString(tostring(tonumber(info.groupId)) + 1)
end

function NationalWarMapSearchCell:onClickConfirm()
    if nwCtl:isInNationalServerMap() then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("115869"))
    else
        local worldMapView = WorldMapView:call("instance")
        if worldMapView then
            PopupViewController:call("forceClearAll", true)
            WorldMapView:call("gotoTilePoint1", ccp(600, 600), self.serverId, true)
        end
    end
end

function NationalWarMapSearchCell:onEnterFrame()
end

function NationalWarMapSearchCell:onEnter()
end

function NationalWarMapSearchCell:onExit()
end

return NationalWarMapSearchCell
