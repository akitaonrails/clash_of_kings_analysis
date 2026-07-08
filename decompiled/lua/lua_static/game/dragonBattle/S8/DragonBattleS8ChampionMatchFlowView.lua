-- 巨龙s8 胜者组和败者组对阵图
local DragonBattleS8ChampionMatchFlowView = class("DragonBattleS8ChampionMatchFlowView",
	function()
		return PopupBaseView:create()
	end
)
DragonBattleS8ChampionMatchFlowView.__index = DragonBattleS8ChampionMatchFlowView

local CELL_HEIGHT2 = 80
local CELL_WIDTH2 = 290

function DragonBattleS8ChampionMatchFlowView:create(params)
	local view = DragonBattleS8ChampionMatchFlowView.new()
	Drequire("game.dragonBattle.S8.DragonBattleS8ChampionMatchFlowView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function DragonBattleS8ChampionMatchFlowView:initView(params)
	self.isWin = params.win
	self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
	self:getData()
	return true
end

function DragonBattleS8ChampionMatchFlowView:onEnter()
	UIComponent:call("showPopupView", 1)
end

function DragonBattleS8ChampionMatchFlowView:onExit()
	
end

function DragonBattleS8ChampionMatchFlowView:getData(params)
	if self.isWin == 1 then
		utils.requestServer('dragonBattle8.winGroup', 
		nil, nil, function ( tbl )
			-- dump(tbl, "dragonBattle8.winGroup", 10)
			self:createWinView(self:sortData(tbl.teams), self.ui.m_layerContent:getContentSize())
		end )
		self.ui.m_labelTitle:setString(getLang("10200402"))
	else
		utils.requestServer('dragonBattle8.loseGroup', 
		nil, nil, function ( tbl )
			-- dump(tbl, "dragonBattle8.loseGroup", 10)
			local data = {}
			for i,v in ipairs(tbl.teams) do
				if #v > 0 then
					table.insert( data, v)
				end
			end
			self:createLoseView(self:sortData(data))
		end )
		self.ui.m_labelTitle:setString(getLang("10200403"))
	end
end

function DragonBattleS8ChampionMatchFlowView:sortData(data)
	for k, v in ipairs(data or {}) do
		table.sort( v, function (a, b)
			return atoi(a.sign) < atoi(b.sign)
		end )
	end
	return data or {}
end

function DragonBattleS8ChampionMatchFlowView:setDataDetail(data)
	for k=#data, 1, -1 do
		if data[k+1] then
			for s=1, #data[k] do
				for t=1, #data[k+1] do
					if data[k][s].sign == data[k+1][t].sign then
						data[k][s].isWin = true
					end
				end
			end
		end
	end
	return data
end

function DragonBattleS8ChampionMatchFlowView:dealWinData(data)
	for k=#data, 1, -1 do
		local preData = clone(data[k])
		local nextData = clone(data[k+1])
		if nextData and #nextData > 0 and #preData / 2 > #nextData then
			for s=1, #preData / 2 do
				data[k+1][s] = {}
			end
			for s=1, #nextData do
				for t=1, #preData do
					if nextData[s].sign == preData[t].sign then
						data[k+1][math.floor((t-1)/2)+1] = nextData[s]
					end
				end
			end
		end
	end
	return data
end

function DragonBattleS8ChampionMatchFlowView:createWinView(winData, size)
	winData = self:dealWinData(winData)
	winData = self:setDataDetail(winData)
	local node = Drequire("game.dragonBattle.S8.DragonBattleS8ChampionWinFlowNode"):create(winData, size)
	self.ui.m_layerContent:addChild(node)
	self.ui.m_labelTitle:setString(getLang("10200402"))
end

function DragonBattleS8ChampionMatchFlowView:createLoseView(loseData)
	loseData = self:setDataDetail(loseData)
	local scrollView = cc.ScrollView:create()
	local viewSize = self.ui.m_layerContent:getContentSize()
	scrollView:setViewSize(viewSize)
	scrollView:setPosition(CCPoint(0,0))
	scrollView:setScale(1.0)
	scrollView:ignoreAnchorPointForPosition(true)
	scrollView:setClippingToBounds(true)
	scrollView:setBounceable(true)
	self.ui.m_layerContent:addChild(scrollView)
	self.m_loseScrollView = scrollView

	local winSize = cc.Director:getInstance():getIFWinSize()
	local baseNum = self.dbs8Ctrl.allPlayerNum / 4 
	local numMax = self.dbs8Ctrl.allPlayerNum / 4  -- 败者组人数
	local height = viewSize.height
	local count = 0
	local scale = 1
	for k1, v1 in ipairs(loseData) do
		if k1 == 1 then
			local totalHeight = #v1 * CELL_HEIGHT2
			if totalHeight > height then
				if winSize.height > 1139 then
					scale = height / totalHeight
					scrollView:setDirection(0)
				else
					height = totalHeight
					scrollView:setDirection(2)
				end
			end
		end
		local tempH = CELL_HEIGHT2 * scale
		local startY = height / 2 + #v1 / 2 * tempH + 30
		if #v1 > 0 then
			count = count + 1
		end
		for k2, v2 in ipairs(v1) do
			if k2 %2 == 1 then
				v2.isVs = true
				-- if baseNum == numMax or numMax == 2 then
				-- 	v2.isLast = #v1 == 1
				-- end
				v2.isLast = #v1 == 1
				if v2.isLast then
					v2.isWin = true
				end
			end
			local cell = Drequire("game.dragonBattle.S8.DragonBattleS8ChampionFlowCell3"):create(v2, k2)
			cell:setScale(scale)
			scrollView:addChild(cell)
			cell:setPosition(ccp(-30 + (k1-1)*CELL_WIDTH2 * scale, startY - k2*tempH))
		end
	end

	scrollView:setContentSize(cc.size(80+count*CELL_WIDTH2, height))
	scrollView:setContentOffset(CCPoint(0, viewSize.height - height))
	self.ui.m_labelTitle:setString(getLang("10200403"))
end

function DragonBattleS8ChampionMatchFlowView:onClickBtnBack()
	self:call("closeSelf")
end

function DragonBattleS8ChampionMatchFlowView:onBtnReward()
	self.dbs8Ctrl:openRoundRewardView()
end

return DragonBattleS8ChampionMatchFlowView
