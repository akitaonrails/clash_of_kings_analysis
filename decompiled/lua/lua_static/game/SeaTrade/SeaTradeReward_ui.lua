----------------------------
-- Author: Elex
-- Date: 2025-03-12 Wednesday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local SeaTradeReward_ui = class("SeaTradeReward_ui")

--#ui propertys


--#function
function SeaTradeReward_ui:create(owner, viewType, paramTable)
	local ret = SeaTradeReward_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SeaTradeReward.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SeaTradeReward_ui:initLang()
	LabelSmoker:setText(self.m_lbTitle, "52226947")
end

function SeaTradeReward_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SeaTradeReward_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SeaTradeReward_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function SeaTradeReward_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.SeaTrade.SeaTradeRewardCell", 1, 10, "SeaTradeRewardCell")
end

function SeaTradeReward_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SeaTradeReward_ui

