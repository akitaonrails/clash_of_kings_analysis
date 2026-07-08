local NationalWarAlterOccupyInfoCell =
    class(
    "NationalWarAlterOccupyInfoCell",
    function()
        return cc.Layer:create()
    end
)
local nwCtl = require("game.NationalWar.NationalWarController").getInstance()

NationalWarAlterOccupyInfoCell.__index = NationalWarAlterOccupyInfoCell

function NationalWarAlterOccupyInfoCell:create(idx)
    local ret = NationalWarAlterOccupyInfoCell.new()
    require("game.NationalWar.NationalWarAlterOccupyInfoCell_ui"):create(ret)
    return ret
end

function NationalWarAlterOccupyInfoCell:refreshCell(info, idx)
    local pointX = CCCommonUtilsForLua:call("getPropByIdGroup", "ek_building", tostring(info.bId), "x")
	local pointY = CCCommonUtilsForLua:call("getPropByIdGroup", "ek_building", tostring(info.bId), "y")
    self.m_pos = ccp(tonumber(pointX), tonumber(pointY))
    local pic = CCCommonUtilsForLua:call("getPropByIdGroup", "ek_building", tostring(info.bId), "building_icon_out")
    
    if info.os ~= "" and info.os ~= "0" then
		self.ui.m_lbl2:setString("#" .. info.os)
	else
		self.ui.m_lbl2:setString(getLang("108714"))
    end
    
    local sf = CCLoadSprite:call("getSF", pic)
    if sf then
        self.ui.m_sprIcon:setSpriteFrame(sf)
        CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_sprIcon, 40, true)
    end
end

function NationalWarAlterOccupyInfoCell:onClickConfirm()
    nwCtl:gotoNaitonalWarServerMap(self.m_pos)
end

function NationalWarAlterOccupyInfoCell:onEnterFrame()
end

function NationalWarAlterOccupyInfoCell:onEnter()
end

function NationalWarAlterOccupyInfoCell:onExit()
end

return NationalWarAlterOccupyInfoCell
