

local KingdomMilepostFinishCell = class("KingdomMilepostFinishCell", function ()
	return cc.Layer:create()
end)

function KingdomMilepostFinishCell:create()
	local view = KingdomMilepostFinishCell.new()
	Drequire("game.KingdomMilepost.finish.KingdomMilepostFinishCell_ui"):create(view, 0)
	return view
end

function KingdomMilepostFinishCell:refreshCell(data, idx)
    self.ui.m_icon:setSpriteFrame(data.icon..".png")

    local pvalue = data.process/data.task_num*100
    if data.task_grade ~= nil and pvalue > data.task_grade[3].max then 
        pvalue = data.task_grade[3].max
    else
        pvalue = data.process/data.task_num*100
    end
    self.ui.m_processLabel:setString( string.join("", "x", math.floor(pvalue), "%"))

    for index = 2, 1,-1 do
        if data.task_grade == nil then 
            self.ui["m_starC"..index]:setVisible( false ) --不评级的
        else
            self.ui["m_starC"..index]:setVisible( true ) 
            self.ui["m_star"..index]:setVisible( index <= data.starNum ) --处理星星是否获得
        end
    end
end

return KingdomMilepostFinishCell