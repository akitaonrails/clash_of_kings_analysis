local DragonBuffCellNew = class("DragonBuffCellNew",function ()
	return cc.Layer:create()
end)

DragonBuffCellNew.__index = DragonBuffCellNew


function DragonBuffCellNew:create()
	local ret = DragonBuffCellNew.new()
    Drequire("game.NewDragon.NewDragon_V2.DragonBuffCellNew_ui"):create(ret)
    ret:initView()
    return ret
end

function DragonBuffCellNew:initView()
	return true
end

function DragonBuffCellNew:refreshData(param)
	self.ui.m_lblText:setString(param.des)
	self.ui.m_lblValue:setString(param.value)
end

return DragonBuffCellNew