----------------------------
-- Author: Elex
-- Date: 2018-03-27 Tuesday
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
local ArtillerySelectView_ui = class("ArtillerySelectView_ui")

--#ui propertys


--#function
function ArtillerySelectView_ui:create(owner, viewType, paramTable)
	local ret = ArtillerySelectView_ui.new()
	CustomUtility:LoadUi("ArtillerySelectView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ArtillerySelectView_ui:initLang()
end

function ArtillerySelectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArtillerySelectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ArtillerySelectView_ui:onUseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseButtonClick", pSender, event)
end

function ArtillerySelectView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.artillery.ArtillerySelectCell", 0, 5, "ArtillerySelectCell")
end

function ArtillerySelectView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ArtillerySelectView_ui

