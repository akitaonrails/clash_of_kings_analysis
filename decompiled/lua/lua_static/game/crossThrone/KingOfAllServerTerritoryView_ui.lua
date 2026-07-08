----------------------------
-- Author: Elex
-- Date: 2018-09-17 Monday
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
local KingOfAllServerTerritoryView_ui = class("KingOfAllServerTerritoryView_ui")

--#ui propertys


--#function
function KingOfAllServerTerritoryView_ui:create(owner, viewType, paramTable)
	local ret = KingOfAllServerTerritoryView_ui.new()
	CustomUtility:LoadUi("KingOfAllServerTerritoryView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingOfAllServerTerritoryView_ui:initLang()
end

function KingOfAllServerTerritoryView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingOfAllServerTerritoryView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return KingOfAllServerTerritoryView_ui

