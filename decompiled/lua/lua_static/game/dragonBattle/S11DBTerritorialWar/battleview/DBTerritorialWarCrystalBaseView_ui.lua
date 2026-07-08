----------------------------
-- Author: Elex
-- Date: 2023-10-08 Sunday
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
local DBTerritorialWarCrystalBaseView_ui = class("DBTerritorialWarCrystalBaseView_ui")

--#ui propertys


--#function
function DBTerritorialWarCrystalBaseView_ui:create(owner, viewType, paramTable)
	local ret = DBTerritorialWarCrystalBaseView_ui.new()
	CustomUtility:LoadUi("DBTerritorialWarCrystalBaseView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DBTerritorialWarCrystalBaseView_ui:initLang()
end

function DBTerritorialWarCrystalBaseView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DBTerritorialWarCrystalBaseView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DBTerritorialWarCrystalBaseView_ui:onInfoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInfoClick", pSender, event)
end

return DBTerritorialWarCrystalBaseView_ui

