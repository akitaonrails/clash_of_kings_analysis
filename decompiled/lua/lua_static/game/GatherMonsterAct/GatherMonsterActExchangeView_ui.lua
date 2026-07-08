----------------------------
-- Author: Elex
-- Date: 2026-05-11 Monday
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
local GatherMonsterActExchangeView_ui = class("GatherMonsterActExchangeView_ui")

--#ui propertys


--#function
function GatherMonsterActExchangeView_ui:create(owner, viewType, paramTable)
	local ret = GatherMonsterActExchangeView_ui.new()
	CustomUtility:LoadUi("GatherMonsterActExchangeView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function GatherMonsterActExchangeView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "53142910")
	LabelSmoker:setText(self.m_des, "53142911")
end

function GatherMonsterActExchangeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GatherMonsterActExchangeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GatherMonsterActExchangeView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function GatherMonsterActExchangeView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.GatherMonsterAct.GatherMonsterActExchangeCell", 1, 2, "GatherMonsterActExchangeCell")
end

function GatherMonsterActExchangeView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return GatherMonsterActExchangeView_ui

