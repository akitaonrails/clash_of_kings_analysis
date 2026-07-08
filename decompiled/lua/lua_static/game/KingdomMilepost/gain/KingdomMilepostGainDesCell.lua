

local KingdomMilepostGainDesCell = class("KingdomMilepostGainDesCell", function (  )
	return cc.Layer:create()
end)


function KingdomMilepostGainDesCell:create()
    local view = KingdomMilepostGainDesCell.new()
    Drequire("game.KingdomMilepost.gain.KingdomMilepostGainDesCell_ui"):create(view, 0)
    return view
end

function KingdomMilepostGainDesCell:refreshCell(info)
    --<s 16><c ad9d88ff>活动期间，遗迹废墟内出现了无数关于巨龙的宝藏，前往探险将会有几率获得道具：龙王宝箱，并有小几率直接获得龙王钥匙。<n><c 7cfc00ff>开启龙王宝箱需消耗一枚龙王钥匙<n><c ba3434ff>提示：龙王钥匙可前往背包商城购买
    local text = IFHyperlinkText:call("create", "    "..getLang(info), cc.size(370, 80), true, false)
	text:setAnchorPoint(cc.p(0, 0))
	self.ui.m_txt:addChild(text)
end

return KingdomMilepostGainDesCell