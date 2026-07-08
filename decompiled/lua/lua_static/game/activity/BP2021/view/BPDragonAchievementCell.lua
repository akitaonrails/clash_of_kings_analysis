local BPDragonAchievementCell = class("BPDragonAchievementCell",
	function()
		return cc.Layer:create()
	end
)


function BPDragonAchievementCell:create(idx)
	local cell = BPDragonAchievementCell.new()
	Drequire("game.activity.BP2021.view.BPDragonAchievementCell_ui"):create(cell)
	return cell
end

function BPDragonAchievementCell:refreshCell(info, idx)
	self.info = info
	local taskName = getLang(self.info.taskConfig.dialogId)
	local pro = CC_CMDITOA(atoi(self.info.cur)) .. "/" .. CC_CMDITOA(atoi(self.info.taskConfig.target_num))
	
	local fontSize = 18
	
	self.ui.m_desLabel1:setSystemFontSize(fontSize)
	self.ui.m_desLabel2:setSystemFontSize(fontSize)
	self.ui.m_desLabel1:setString(string.format("%s  %s", taskName, pro))
	
	if self.ui.m_desLabel1:getContentSize().width > 360 then
		fontSize = 16
	end
	self.ui.m_desLabel2:setVisible(self.info.taskConfig.new == "1")
	self.ui.m_desLabel2:setString(getLang("624949"))

	if atoi(info.cur) < atoi(info.taskConfig.target_num) then
		local dialog = string.join("", taskName, "  {0}")
		local rich = utils.getLinkTextStr(dialog, pro, fontSize, "ECDCAAFF", "FF2323FF")
    	replaceRichText(self.ui.m_desLabel1, rich, 666)
	else
		local parent = self.ui.m_desLabel1:getParent()
		if parent then parent:removeChildByTag(666) end

		self.ui.m_desLabel1:setVisible(true)
	end
end

function BPDragonAchievementCell:onEnter( ... )

end

function BPDragonAchievementCell:onExit( ... )

end

return BPDragonAchievementCell