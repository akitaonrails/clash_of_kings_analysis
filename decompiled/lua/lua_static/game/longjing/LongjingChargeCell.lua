local LongjingChargeCell = class("LongjingChargeCell", function()
    return cc.Layer:create()
end)

function LongjingChargeCell:create(idx)
    local ret = LongjingChargeCell.new()
    Drequire("game.longjing.LongjingChargeCell_ui"):create(ret)
    return ret
end

function LongjingChargeCell:refreshCell(info , idx)
	if info.desc then 
		self.ui.m_propLabel:setString(getLang(info.desc))
		if info.desc == "260007" then 
			self.ui.m_propLabel:setPositionY(27)
		else
			self.ui.m_propLabel:setPositionY(40)
		end
	end
	if info.pm and info.curNum and info.maxNum and info.pf then
		self.ui.m_numLabel:setString(info.pm .. tostring(info.curNum).."/"..tostring(info.maxNum) ..info.pf)
	end
	if info.numStr then
		self.ui.m_numLabel:setString(info.numStr)
	end
end

function LongjingChargeCell:onEnter(  )
end

function LongjingChargeCell:onExit( )
end



return LongjingChargeCell