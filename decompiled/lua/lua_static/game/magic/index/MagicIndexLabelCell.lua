local MagicIndexLabelCell = class("MagicIndexLabelCell", function()
    return cc.Layer:create()
end)

function MagicIndexLabelCell:create(idx)
    local ret = MagicIndexLabelCell.new()
    Drequire("game.magic.index.MagicIndexLabelCell_ui"):create(ret)
    return ret
end

function MagicIndexLabelCell:refreshCell(info , idx)
	-- dump(info,"MagicIndexLabelCell:refreshCell")
	local showType = info.type 
	if tonumber(showType) == 1 then 
		self.ui.m_propLabel:setColor(cc.c3b(132, 233, 170))
	else
		self.ui.m_propLabel:setColor(cc.c3b(255, 255, 255))
	end
	if info.desc then 
		self.ui.m_propLabel:setString(getLang(tostring(info.desc)))
	end
	if info.num then 
		info.num = string.format("%.1f", info.num)
		if info.type == "1" then
			self.ui.m_numLabel:setString(tostring(info.num).."%")
		else
			self.ui.m_numLabel:setString(tostring(info.num))
		end
		if info.max then 
			info.max = string.format("%.1f", info.max)
			if info.type == "1" then
				self.ui.m_numLabel:setString(tostring(info.num).."% (max: " .. info.max .. "%)")
			else
				self.ui.m_numLabel:setString(tostring(info.num) .. "(max：" .. info.max .. ")")
			end
		end
	end
	if info.isActived then
		if info.isActived == "1" then
			self.ui.m_actLabel:setColor(cc.c3b(132, 233, 170))
			self.ui.m_actLabel:setString(getLang("130088"))
		elseif info.isActived == "0" then 
			local needStar = info.star
			self.ui.m_actLabel:setColor(cc.c3b(255, 255, 255))
			self.ui.m_actLabel:setString(getLang("176493", needStar))
		end
	end
	-- self.ui.m_numLabel:setPositionX(self.ui.m_propLabel:getPositionX() + self.ui.m_propLabel:getContentSize().width)
end

function MagicIndexLabelCell:onEnter(  )
end

function MagicIndexLabelCell:onExit( )
end



return MagicIndexLabelCell