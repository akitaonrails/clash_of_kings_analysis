-- 世界杯S4胜者组流程图layer
local S4ChampionWinFlowNode = class("S4ChampionWinFlowNode",
	function() 
		return cc.Layer:create()
	end
)

function S4ChampionWinFlowNode:create(params)
	local view = S4ChampionWinFlowNode.new()
	Drequire("game.dragonWorldCup.S4.Against.S4ChampionWinFlowNode_ui"):create(view, 0)
	if view:initView(params) then
		return view
	end
end

function S4ChampionWinFlowNode:initView(params)
	self.dwcs4Ctrl = require("game.dragonWorldCup.S4.DragonWorldCupS4Controller").getInstance()
	self.m_params = params
	if self.dwcs4Ctrl.allPlayerNum == 64 then
		self.ui.m_layer16:setVisible(true)
		for k1, v1 in ipairs(self.m_params) do
			for k2, v2 in ipairs (v1) do
				local lblName = string.format( "m_lbl16_%d_%d",k1,k2)
				local nodeName = string.format( "m_node16_%d_%d",k1,k2)
				local sprName = string.format( "m_win16_%d_%d",k1,k2)
				if self.ui[lblName] and not table.isNilOrEmpty(v2) then
					self.ui[lblName]:setString(string.format( "(%s)#%s",v2.abbr or "0",  v2.serverId or ""))
				end
				if self.ui[nodeName] then
					self.ui[nodeName]:setVisible(v2.isWin)
				end
				if self.ui[sprName] then
					self.ui[sprName]:setVisible(v2.isWin)
				end
			end
		end
	else
		self.ui.m_layer4:setVisible(true)
		for k1, v1 in ipairs(self.m_params) do
			for k2, v2 in ipairs (v1) do
				local lblName = string.format( "m_lbl4_%d_%d",k1,k2)
				local nodeName = string.format( "m_node4_%d_%d",k1,k2)
				local sprName = string.format( "m_win4_%d_%d",k1,k2)
				if self.ui[lblName] and not table.isNilOrEmpty(v2) then
					self.ui[lblName]:setString(string.format( "(%s)#%s",v2.abbr or "0",  v2.serverId or ""))
				end
				if self.ui[nodeName] then
					self.ui[nodeName]:setVisible(v2.isWin)
				end
				if self.ui[sprName] then
					self.ui[sprName]:setVisible(v2.isWin)
				end
			end
		end
	end 

	return true
end

function S4ChampionWinFlowNode:onEnter()
	
end

function S4ChampionWinFlowNode:onExit()
	
end

return S4ChampionWinFlowNode