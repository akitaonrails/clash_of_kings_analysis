----------------------------
-- Author: Elex
-- Date: 2025-06-09 Monday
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
local StarrySkyDomainCell_ui = class("StarrySkyDomainCell_ui")

--#ui propertys


--#function
function StarrySkyDomainCell_ui:create(owner, viewType, paramTable)
	local ret = StarrySkyDomainCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("NightCityStarrySkyDomainCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function StarrySkyDomainCell_ui:initLang()
end

function StarrySkyDomainCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StarrySkyDomainCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StarrySkyDomainCell_ui:onExpandOrCollapse(pSender, event)
	ButtonSmoker:forwardFunction(self, "onExpandOrCollapse", pSender, event)
end

return StarrySkyDomainCell_ui

