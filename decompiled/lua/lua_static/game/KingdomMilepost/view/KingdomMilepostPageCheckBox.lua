

local KingdomMilepostPageCheckBox = class("KingdomMilepostPageCheckBox", function (  )
	return cc.Layer:create()
end)

function KingdomMilepostPageCheckBox:create(data)
    local view = KingdomMilepostPageCheckBox.new()
	Drequire("game.KingdomMilepost.view.KingdomMilepostPageCheckBox_ui"):create(view, 0)
    view:selected(data)
	return view
end

function KingdomMilepostPageCheckBox:selected(s)
    self.ui.m_spr:setVisible(s)
end

return KingdomMilepostPageCheckBox