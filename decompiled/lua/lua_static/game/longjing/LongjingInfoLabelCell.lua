local LongjingInfoLabelCell = class("LongjingInfoLabelCell", function()
    return cc.Layer:create()
end)

function LongjingInfoLabelCell:create(idx)
    local ret = LongjingInfoLabelCell.new()
    Drequire("game.longjing.LongjingInfoLabelCell_ui"):create(ret)
    return ret
end

function LongjingInfoLabelCell:refreshCell(info , idx)
	dump(info,"LongjingInfoLabelCell:refreshCell")
	self.ui.m_propLabel:setString(getLang(info.desc))
	
	self.ui.m_numLabel:setString(info.pm..info.num..info.pf)
	self.ui.m_propLabel:setColor(cc.c3b(236,220,170))
	self.ui.m_numLabel:setColor(cc.c3b(236,220,170))
	self.ui.m_addLabel:setString("")
	local extraCount = tonumber(info.extraCount)
	local longjingId = tostring(info.longjingId)
	local longjingColor = CCCommonUtilsForLua:getPropByIdGroup("equipment",longjingId, "color")
	if idx >= extraCount and tonumber(longjingColor) > 1 then 
		local isLongjing2023 = EquipmentController:call("getInstance"):call("isLongjing2023ById", info.longjingId)
		if isLongjing2023 then -- 高级属性
			local r4_color = cc.c3b(219, 176, 58)-- 177,101,33
			self.ui.m_propLabel:setColor(r4_color)
			self.ui.m_numLabel:setColor(r4_color)
		else
			local pro = EquipmentController:getRandomValuePro(longjingId, info.desc, tonumber(info.num))
			pro = tonumber(string.pointNf(pro, 2))
			local color = EquipmentController:getColorByValue(pro)
			self.ui.m_propLabel:setColor(color)
			self.ui.m_numLabel:setColor(color)
		end
	end
	if info.addNum > 0 then 
		self.ui.m_addLabel:setString(info.pm..info.addNum..info.pf)
	end
	if info.final then 
		self.ui.m_propLabel:setColor(cc.c3b(0,255,255))
		self.ui.m_numLabel:setColor(cc.c3b(0,255,255))
	end
end

function LongjingInfoLabelCell:onEnter(  )
end

function LongjingInfoLabelCell:onExit( )
end



return LongjingInfoLabelCell