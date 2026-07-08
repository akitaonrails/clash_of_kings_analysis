local HeroManager = require("game.hero.HeroManager")
-------------------------------------------- NewEquipLabelCell Start --------------------------------------------
local NewEquipLabelCell = class("NewEquipLabelCell", function()
    return cc.Layer:create()
end)

function NewEquipLabelCell:create(idx)
    local ret = NewEquipLabelCell.new()
    Drequire("game.equipment.NewEquip.NewEquipLabelCell_ui"):create(ret)
    return ret
end

function NewEquipLabelCell:refreshCell(info , idx)
	self.m_data = info
	if self.m_data then
		if self.m_data.title and self.m_data.title ~= "" then
		    self.ui.m_Label1:setString(getLang(self.m_data.title))
			local para = string.split(self.m_data.para , "|")
	        if para and para[1] and self.m_data.num then
	            local format1 = CCCommonUtilsForLua:call("getEffPM",tostring(para[1]))
	            local format2 = CCCommonUtilsForLua:call("getEffFormat",tostring(para[1]))
	            local effectNum = format1 .. string.format("%.2f", tostring(tonumber(self.m_data.num))) .. format2
	            self.ui.m_Label3:setString(effectNum )
	        end

			self.ui.m_Label1:setColor(cc.c3b(158, 130, 100))
	        if self.m_data.color == 0 then 
	        	self.ui.m_Label1:setColor(cc.c3b(199, 190, 179))
	        	self.ui.m_Label3:setColor(cc.c3b(199, 190, 179))
	        end
        	if self.m_data.color == 1 then 
        		self.ui.m_Label1:setColor(cc.c3b(86, 229, 120))
	        	self.ui.m_Label3:setColor(cc.c3b(86, 229, 120))
	        end
        	if self.m_data.color == 2 then 
        		self.ui.m_Label1:setColor(cc.c3b(69, 153, 248))
	        	self.ui.m_Label3:setColor(cc.c3b(69, 153, 248))
	        end
        	if self.m_data.color == 3 then 
        		self.ui.m_Label1:setColor(cc.c3b(175, 73, 234))
	        	self.ui.m_Label3:setColor(cc.c3b(175, 73, 234))
	        end
        	if self.m_data.color == 4 then 
        		self.ui.m_Label1:setColor(cc.c3b(232, 119, 31))
	        	self.ui.m_Label3:setColor(cc.c3b(232, 119, 31))
	        end
        	if self.m_data.color == 5 then 
        		self.ui.m_Label1:setColor(cc.c3b(255, 182, 0))
	        	self.ui.m_Label3:setColor(cc.c3b(255, 182, 0))
	        end
			
			-- self.ui.m_Label3:setColor(cc.c3b(86, 166, 40))
		else
			self.ui.m_Label1:setString(getLang("111655"))
			self.ui.m_Label3:setString("+ ? ?")
			-- self.ui.m_Label1:setColor(cc.c3b(69, 153, 248))
			-- self.ui.m_Label3:setColor(cc.c3b(69, 153, 248))
			self.ui.m_Label1:setColor(cc.c3b(255, 182, 0))
			self.ui.m_Label3:setColor(cc.c3b(255, 182, 0))

			self.ui.m_Label1:setColor(cc.c3b(255, 92, 92))
			self.ui.m_Label3:setColor(cc.c3b(255, 92, 92))
		end
	end
end

function NewEquipLabelCell:onEnter()
end

function NewEquipLabelCell:onExit()
end


-------------------------------------------- NewEquipLabelCell End --------------------------------------------

return NewEquipLabelCell