local WomensDayRwdDisplayCell = class("WomensDayRwdDisplayCell", function()
	return cc.Layer:create()
end)
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

function WomensDayRwdDisplayCell:create()
	local view = WomensDayRwdDisplayCell.new()
	Drequire("game.activity.WomensDay.WomensDayRwdDisplayCell_ui"):create(view, 0)
	return view
end

 -- 3 = {
 --     "activityId"   = "57343"
 --     "material"     = "214700;30"
 --     "score"        = "46"
 --     "tblGoodsUsed" = {
 --         "214700" = "30"
 --         "214701" = "0"
 --         "214702" = "0"
 --     }
 --     "time"         = "15477141369
 --     "uid"          = "21625100018
 -- }
function WomensDayRwdDisplayCell:refreshCell(info, idx)
	-- dump(info,"WomensDayRwdDisplayCell:refreshCell+++11111",10)
	local index = 1
	for k,v in pairs(info.tblGoodsUsed) do 
		local node = self.ui["m_iconSpNode"..index] 
		local label = self.ui["m_iconNumLabel"..index] 
		node:removeAllChildren()
		local itemData = {}
		itemData.type = 0
		itemData.itemId = tonumber(k)
		itemData.desScale = 1
		itemData.num = tonumber(v)
		LibaoCommonFunc.createItemInfoShow(itemData, node, 66, nil, label, nil, true)
		index=index+1
	end
	self.ui.m_titleLabel:setString(info.rwdDesc)
end

return WomensDayRwdDisplayCell