local DragonBuffCell = class("DragonBuffCell",function ()
	return cc.TableViewCell:create()
end)

DragonBuffCell.__index = DragonBuffCell


function DragonBuffCell:create()
	local ret = DragonBuffCell.new()
    Drequire("game.NewDragon.NewDragon_V2.DragonBuffCell_ui"):create(ret)
    ret:initView()
    return ret
end

function DragonBuffCell:initView()
	self.ui.m_titleNode:setVisible(false)
	self.ui.m_infoNode:setVisible(false)
	return true
end

function DragonBuffCell:refreshCell(info, idx)
	local showType = info.type
	local des = info.des
	local area = info.area
	if showType ~= 0 then
		--buff
		self.ui.m_titleNode:setVisible(false)
		self.ui.m_infoNode:setVisible(true)		
		self.ui.m_nameTxt:setString(des)
	else
		--标题
		self.ui.m_titleNode:setVisible(true)
		self.ui.m_infoNode:setVisible(false)
		self.ui.m_tipLabel:setString(des)
	end
end

return DragonBuffCell