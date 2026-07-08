----------------------------
-- Author: Elex
-- Date: 2023-12-12 Tuesday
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
local SBFEStoreView_ui = class("SBFEStoreView_ui")

--#ui propertys


--#function
function SBFEStoreView_ui:create(owner, viewType, paramTable)
	local ret = SBFEStoreView_ui.new()
	CustomUtility:LoadUi("SBFEStoreView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SBFEStoreView_ui:initLang()
end

function SBFEStoreView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFEStoreView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFEStoreView_ui:onHelpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpButtonClick", pSender, event)
end

function SBFEStoreView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.FestivalStore.FestivalStoreCell", 1, 5, "FestivalStoreCell")
end

function SBFEStoreView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SBFEStoreView_ui

