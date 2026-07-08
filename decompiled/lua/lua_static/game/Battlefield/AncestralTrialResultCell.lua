--[[
	先祖战场结算奖励单元格
	2018.8.2	Awen	
]]

local AncestralTrialResultCell = class("AncestralTrialResultCell", 
	function ( )
		return cc.TableViewCell:create()
	end
)
AncestralTrialResultCell.__index = AncestralTrialResultCell

function AncestralTrialResultCell.create(  )
    local view = AncestralTrialResultCell.new()
    Drequire("game.Battlefield.AncestralTrialResultCell_ui"):create(view, 0)
    return view
end

function AncestralTrialResultCell:refreshCell( data, idx )
    -- dump(info, 'AncestralTrialResultCell:refreshCell')
    local t = tonumber(data.type)
	if t == 7 or t == 14 then
		-- 道具 装备
		local value = data.value
	    if nil ~= value then
	    	self.itemId = tostring(value.id)

		    local itemData = {
			    type = 0,
			    itemId = self.itemId,
			    num = value.num
		    }
		    local icon_node = self.m_iconNode
		    local iconSize = 60
		    LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_iconNode, iconSize, nil, nil, nil, true)

		    if nil ~= value.num then
		    	self.ui.m_labelNum:setString('x'..value.num)
		    end
	    end
	end
end


return AncestralTrialResultCell