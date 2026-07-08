----------------------------
-- Author: Elex
-- Date: 2025-07-01 Tuesday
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
local StarrySkyDomainUI_ui = class("StarrySkyDomainUI_ui")

--#ui propertys


--#function
function StarrySkyDomainUI_ui:create(owner, viewType, paramTable)
	local ret = StarrySkyDomainUI_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("NightCityStarrySkyDomainUI.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function StarrySkyDomainUI_ui:initLang()
end

function StarrySkyDomainUI_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StarrySkyDomainUI_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StarrySkyDomainUI_ui:onReturnButtonClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClicked", pSender, event)
end

function StarrySkyDomainUI_ui:onHelpClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClicked", pSender, event)
end

return StarrySkyDomainUI_ui

