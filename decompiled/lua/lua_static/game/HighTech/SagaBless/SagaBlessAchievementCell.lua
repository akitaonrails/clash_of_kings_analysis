local SagaBlessAchievementCell = class("SagaBlessAchievementCell",
	function()
		return cc.Layer:create()
	end
)

function SagaBlessAchievementCell:create(idx)
	local cell = SagaBlessAchievementCell.new()
	Drequire("game.civilization.Blessing.AncestorsBlessingAchievementCell_ui"):create(cell)
	return cell
end

function SagaBlessAchievementCell:refreshCell(info, idx)
	self.info = info
	self.sbCtrl = require("game.HighTech.SagaBless.SagaBlessController").getInstance()
	local taskName = self.sbCtrl:getTaskName(self.info.missionId)
	local pro = CC_CMDITOA(atoi(self.info.value)) .. "/" .. CC_CMDITOA(atoi(self.info.needTimes))
	
	local fontSize = 18
	
	self.ui.m_desLabel1:setSystemFontSize(fontSize)
	self.ui.m_desLabel2:setSystemFontSize(fontSize)
	self.ui.m_desLabel1:setString(string.format("%s  %s", taskName, pro))
	
	if self.ui.m_desLabel1:getContentSize().width > 360 then
		fontSize = 16
	end
	self.ui.m_desLabel2:setVisible(self.info.isNew == 1)
	self.ui.m_desLabel2:setString(getLang("624949"))

	if atoi(info.value) < atoi(info.needTimes) then
		local dialog = string.join("", taskName, "  {0}")
		local rich = utils.getLinkTextStr(dialog, pro, fontSize, "ECDCAAFF", "FF2323FF")
    	replaceRichText(self.ui.m_desLabel1, rich, 666)
	else
		local parent = self.ui.m_desLabel1:getParent()
		if parent then parent:removeChildByTag(666) end

		self.ui.m_desLabel1:setVisible(true)
	end
end

function SagaBlessAchievementCell:onEnter( ... )

end

function SagaBlessAchievementCell:onExit( ... )

end

return SagaBlessAchievementCell