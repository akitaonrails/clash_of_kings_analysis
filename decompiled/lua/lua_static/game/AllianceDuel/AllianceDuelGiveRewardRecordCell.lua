local AllianceDuelGiveRewardRecordCell = class("AllianceDuelGiveRewardRecordCell",
	function()
		return cc.Layer:create()
	end
)


function AllianceDuelGiveRewardRecordCell:create(idx)
	local cell = AllianceDuelGiveRewardRecordCell.new()
	Drequire("game.AllianceDuel.AllianceDuelGiveRewardRecordCell_ui"):create(cell)
	return cell
end

function AllianceDuelGiveRewardRecordCell:refreshCell(data, idx)
	self.adCtrl = require("game.AllianceDuel.AllianceDuelController").getInstance()
	local giftName = self.adCtrl:getGiftNameById(data.award)
	local name = data.info.name
    self.ui.m_desLabel1:setString(getLang("623975", name, getLang("623951", getLang(giftName))))
end

function AllianceDuelGiveRewardRecordCell:onEnter( ... )

end

function AllianceDuelGiveRewardRecordCell:onExit( ... )

end

return AllianceDuelGiveRewardRecordCell