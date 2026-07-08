local SexAreaAreaCell = class("SexAreaAreaCell",
    function()
        return cc.Layer:create()
    end
)
SexAreaAreaCell.__index = SexAreaAreaCell

function SexAreaAreaCell:create(idx)
    local ret = SexAreaAreaCell.new()
    Drequire("game.role.SexAreaAreaCell_ui"):create(ret)
    ret:initView()
    return ret
end

function SexAreaAreaCell:initView()
end

function SexAreaAreaCell:refreshCell(info , idx)
	self._areaInfo = info
	self._parentView = info.parentView
	self.ui.m_pAreaLabel:setString(getLang(info.name))
end

function SexAreaAreaCell:getAreaId()
	return tonumber(self._areaInfo.region)
end

return SexAreaAreaCell