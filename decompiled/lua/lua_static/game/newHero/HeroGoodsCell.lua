--HeroGoodsCell部分


local HeroGoodsCell = class("HeroGoodsCell",
	function ()
		CCNode:call("create",1)
	end)

HeroGoodsCell.__index = HeroGoodsCell
	
function HeroGoodsCell:create(heroId,idx)
	local node = HeroGoodsCell.new()
	Drequire("game.newHero.HeroGoodsCell_ui"):create(node,1)

	if node:initView() then
		return node

	else
		return nil
	end
end


function HeroGoodsCell:initView()
	-- body
end

function HeroGoodsCell:setData( ... )
	-- body
end

function HeroGoodsCell:hideTip( ... )
	-- body
end

function HeroGoodsCell:showTip( ... )
	-- body
end


function HeroGoodsCell:onTouchBegan( ... )
	-- body
end

function HeroGoodsCell:onTouchMoved( ... )
	-- body
end

 function HeroGoodsCell:onTouchEnded( ... )
	-- body
end
 function HeroGoodsCell:onEnter( ... )
	-- body
end

function HeroGoodsCell:onExit( ... )
	-- body
end

return HeroGoodsCell