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
local DBTerritorialWarInfoView_ui = class("DBTerritorialWarInfoView_ui")

--#ui propertys


--#function
function DBTerritorialWarInfoView_ui:create(owner, viewType, paramTable)
	local ret = DBTerritorialWarInfoView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DBTerritorialWarInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DBTerritorialWarInfoView_ui:initLang()
end

function DBTerritorialWarInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DBTerritorialWarInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DBTerritorialWarInfoView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

return DBTerritorialWarInfoView_ui

