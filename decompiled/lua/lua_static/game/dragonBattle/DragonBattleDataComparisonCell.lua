local DragonBattleDataComparisonCell = class("DragonBattleDataComparisonCell",
    function()
        return cc.Layer:create()
    end
)

local showType = {
		int = 1, --整数
		percentage = 2, --百分比
		unit = 3, --单位
	}

local flexTime = 1

function DragonBattleDataComparisonCell:create(index, mainView)
    local view = DragonBattleDataComparisonCell.new()
    Drequire("game.dragonBattle.DragonBattleDataComparisonCell_ui"):create(view, 1)
    if view:initNode(index, mainView) then
        return view
    end
end

function DragonBattleDataComparisonCell:initNode(index, mainView)
	self.ui.m_pro1:setScaleX(0)
	self.ui.m_pro2:setScaleX(0)


	self.mainView = mainView
	self.config = mainView.config[index]
	self.type = self.config.id
	self.showType = atoi(self.config.type)


	self.ui.m_titleLabel:setString(getLang(self.config.name))

	local fontWidth = self.ui.m_titleLabel:getContentSize().width
	self.ui.m_titleBg:setScaleX(fontWidth / 176 + 0.4)
    
    local nodeSize = self.ui.nodeccb:getContentSize()
    self:setContentSize(nodeSize)

    self:freshNode()
    
    return true
end

function DragonBattleDataComparisonCell:freshNode()
	local num1 = 0
	local num2 = 0
	
	if self.mainView.comparison then
		for _, v in ipairs(self.mainView.comparison[1] or {}) do
			if v.t == self.type then
				num1 = atoi(v.v)
				break
			end
		end

		for _, v in ipairs(self.mainView.comparison[2] or {}) do
			if v.t == self.type then
				num2 = atoi(v.v)
				break
			end
		end
	end

	local max = num1 > num2 and num1 or num2

	if self.showType == showType.int then
		self.ui.m_num1:setString(CC_CMDITOA(num1))
		self.ui.m_num2:setString(CC_CMDITOA(num2))
	elseif self.showType == showType.percentage then
		self.ui.m_num1:setString(string.format("%.1f", num1 * 100) .. "%")
		self.ui.m_num2:setString(string.format("%.1f", num2 * 100) .. "%")
	elseif self.showType == showType.unit then
		self.ui.m_num1:setString(CC_ITOA_K(num1))
		self.ui.m_num2:setString(CC_ITOA_K(num2))
	else
		self.ui.m_num1:setString(CC_CMDITOA(num1))
		self.ui.m_num2:setString(CC_CMDITOA(num2))
	end

	if num1 == max and num2 ~= max then
		self.ui.m_num1:setColor(cc.c3b(69, 194, 225))
		self.ui.m_num2:setColor(cc.c3b(222, 52, 35))
	elseif num1 ~= max and num2 == max then
		self.ui.m_num1:setColor(cc.c3b(222, 52, 35))
		self.ui.m_num2:setColor(cc.c3b(69, 194, 225))
	else
		self.ui.m_num1:setColor(cc.c3b(222, 52, 35))
		self.ui.m_num2:setColor(cc.c3b(69, 194, 225))
	end

	local pro1 = 0
	local pro2 = 0
	
	if max > 0 then
		pro1 = num1 / max
		pro2 = num2 / max
	end

    local scaleAc1 = cc.ScaleTo:create(flexTime, pro1, 1)
    local scaleAc2 = cc.ScaleTo:create(flexTime, pro2, 1)
    self.ui.m_pro1:stopAllActions()
    self.ui.m_pro2:stopAllActions()
    self.ui.m_pro1:runAction(scaleAc1)
    self.ui.m_pro2:runAction(scaleAc2)
end

function DragonBattleDataComparisonCell:onEnter()
    local function callback1() self:freshNode() end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "dragon.battle.comparison.refresh")
end

function DragonBattleDataComparisonCell:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "dragon.battle.comparison.refresh")
end


return DragonBattleDataComparisonCell