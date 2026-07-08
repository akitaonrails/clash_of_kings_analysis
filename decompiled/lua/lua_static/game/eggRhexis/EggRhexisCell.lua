local EggRhexisCell = class("EggRhexisCell")
EggRhexisCell.__index = EggRhexisCell
local EggRhexisCell = class("EggRhexisCell", 
	function()
		return cc.TableViewCell:create()
	end
)

function EggRhexisCell:create()
	MyPrint("-------call EggRhexisCell:create -----")
	local view = EggRhexisCell.new()
	Drequire("game.eggRhexis.EggRhexisCell_ui"):create(view,1)
	if view:initView() == true then
		return view
	end
end

function EggRhexisCell:initView()
	return true
end

function EggRhexisCell:refreshCell(info, idx,view)
	local idx_list = EggController:getInstance().m_buffer_idx_list
	-- if idx_list[idx] ~= nil and idx_list[idx] >= 0 then --idx会被多次刷新
	-- 	return 
	-- end
	local EggRhexisEggCell = require("game.eggRhexis.EggRhexisEggCell")
	local size = CCDirector:sharedDirector():getIFWinSize()
	local dw = 640/5
	local perline = 5
	
	local index = #idx_list
	table.insert(idx_list,index,idx)
	for k = 1,perline,1 do --info 5个蛋为一组
		local index    = idx * 5 + k 
		MyPrint("EggRhexisCell idex in list = ",index)
		local egg_data = EggController:getInstance().m_total_list[index]
		local egg_cell = EggRhexisEggCell:create(egg_data,index - 1,view)
		self:addChild(egg_cell)
		egg_cell:setPositionX(dw * (tonumber(k) - 1) + 10)
		EggController:getInstance():addEggCell(egg_cell,index)
	end
end

function EggRhexisCell:onEnter() 	
 	
end

function EggRhexisCell:onExit()
end

function  EggRhexisCell:onTouchBegan( x,y )
	-- body
	MyPrint("EggRhexisCell:onTouchBegan")
	return true
end

function EggRhexisCell:onTouchEnded( x,y )

end

return EggRhexisCell
