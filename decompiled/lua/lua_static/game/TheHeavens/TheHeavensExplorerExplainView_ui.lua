----------------------------
-- Author: Elex
-- Date: 2020-10-26 Monday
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
local TheHeavensExplorerExplainView_ui = class("TheHeavensExplorerExplainView_ui")

--#ui propertys


--#function
function TheHeavensExplorerExplainView_ui:create(owner, viewType, paramTable)
	local ret = TheHeavensExplorerExplainView_ui.new()
	CustomUtility:LoadUi("TheHeavensExplorerExplainView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TheHeavensExplorerExplainView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel1, "108730")
	LabelSmoker:setText(self.m_titleLabel2, "52027134")
	LabelSmoker:setText(self.m_lblTitle1, "52027146")
	LabelSmoker:setText(self.m_lblTitle2, "52034811")
end

function TheHeavensExplorerExplainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TheHeavensExplorerExplainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TheHeavensExplorerExplainView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function TheHeavensExplorerExplainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView2", "game.TheHeavens.TheHeavensExplorerExplainCell", 1, 20, "TheHeavensExplorerExplainCell")
end

function TheHeavensExplorerExplainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TheHeavensExplorerExplainView_ui

