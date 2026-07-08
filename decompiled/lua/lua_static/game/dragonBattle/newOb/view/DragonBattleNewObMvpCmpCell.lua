
local DragonBattleNewObMvpCmpCell = class( "DragonBattleNewObMvpCmpCell", function() return cc.Layer:create() end )

function DragonBattleNewObMvpCmpCell:create()
    local cell = DragonBattleNewObMvpCmpCell.new()
    Drequire("game.dragonBattle.DragonBattleObMvpCmpCell_ui"):create(cell, 0)
    cell:initView()
    return cell
end

function DragonBattleNewObMvpCmpCell:initView()
end

function DragonBattleNewObMvpCmpCell:refreshCell(data, idx)
	self.v_data = data

	self.ui.m_titleLabel:setString(getLang(data.title))

	self.ui.m_name1:setString(data.left.name)
	self.ui.m_name2:setString(data.right.name)
	self.ui.m_num1:setString(data.left.num)
	self.ui.m_num2:setString(data.right.num)
	
	-- local color1, color2 = cc.c3b(69, 110, 225), cc.c3b(222, 52, 35)
	-- if tonumber(data.left.num) < tonumber(data.right.num) then
	-- 	color1, color2 = color2, color1
	-- elseif tonumber(data.left.num) == tonumber(data.right.num) then
	-- 	color2 = color1
	-- end
	-- self.ui.m_num1:setColor(color1)
	-- self.ui.m_name1:setColor(color1)
	-- self.ui.m_num2:setColor(color2)
	-- self.ui.m_name2:setColor(color2)


	-- local fontWidth = self.ui.m_titleLabel:getContentSize().width
	-- self.ui.m_titleBg:setScaleX(fontWidth / 176 + 0.4)
    
    local nodeSize = self.ui.nodeccb:getContentSize()
	self:setContentSize(nodeSize)

	-- local num1 = tonumber(data.left.num)
	-- local num2 = tonumber(data.right.num)
	-- local max = num1 > num2 and num1 or num2

	-- self.ui.m_num1:setString(CC_CMDITOA(num1))
	-- self.ui.m_num2:setString(CC_CMDITOA(num2))

	-- if num1 == max and num2 ~= max then
	-- 	self.ui.m_num1:setColor(cc.c3b(69, 194, 225))
	-- 	self.ui.m_num2:setColor(cc.c3b(222, 52, 35))
	-- elseif num1 ~= max and num2 == max then
	-- 	self.ui.m_num1:setColor(cc.c3b(222, 52, 35))
	-- 	self.ui.m_num2:setColor(cc.c3b(69, 194, 225))
	-- else
	-- 	self.ui.m_num1:setColor(cc.c3b(222, 52, 35))
	-- 	self.ui.m_num2:setColor(cc.c3b(69, 194, 225))
	-- end

	-- local pro1 = 0
	-- local pro2 = 0
	
	-- if max > 0 then
	-- 	pro1 = num1 / max
	-- 	pro2 = num2 / max
	-- end

    -- local scaleAc1 = cc.ScaleTo:create(flexTime, pro1, 1)
    -- local scaleAc2 = cc.ScaleTo:create(flexTime, pro2, 1)
    -- self.ui.m_pro1:stopAllActions()
    -- self.ui.m_pro2:stopAllActions()
    -- self.ui.m_pro1:runAction(scaleAc1)
    -- self.ui.m_pro2:runAction(scaleAc2)
end


return DragonBattleNewObMvpCmpCell
