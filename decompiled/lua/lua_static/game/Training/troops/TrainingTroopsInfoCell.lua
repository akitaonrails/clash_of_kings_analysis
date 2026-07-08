--[[ 
    军团降临限时活动-信息单元格
	2019.1.11	Awen
 ]]
 local TrainingTroopsInfoCell = class("TrainingTroopsInfoCell",
	function() 
		return cc.Layer:create()
	end
)

function TrainingTroopsInfoCell:create(idx)
	local view = TrainingTroopsInfoCell.new()
	Drequire("game.Training.troops.TrainingTroopsInfoCell_ui"):create(view, 0)
	return view
end

function TrainingTroopsInfoCell:refreshCell(info, idx)
	dump(info, "TrainingTroopsInfoCell:refreshCell "..idx)
	self.ui.m_labelTitle:setString(getLang(info.name))
	self.ui.m_labelScore:setString('+'..info.points)
end

return TrainingTroopsInfoCell