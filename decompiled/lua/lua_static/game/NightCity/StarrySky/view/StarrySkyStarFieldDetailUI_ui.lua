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
local StarrySkyStarFieldDetailUI_ui = class("StarrySkyStarFieldDetailUI_ui")

--#ui propertys


--#function
function StarrySkyStarFieldDetailUI_ui:create(owner, viewType, paramTable)
	local ret = StarrySkyStarFieldDetailUI_ui.new()
	CustomUtility:LoadUi("NightCityStarrySkyStarFieldDetailUI.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function StarrySkyStarFieldDetailUI_ui:initLang()
end

function StarrySkyStarFieldDetailUI_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StarrySkyStarFieldDetailUI_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StarrySkyStarFieldDetailUI_ui:onReturnButtonClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClicked", pSender, event)
end

function StarrySkyStarFieldDetailUI_ui:onHelpClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClicked", pSender, event)
end

function StarrySkyStarFieldDetailUI_ui:onAdvanceClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAdvanceClicked", pSender, event)
end

return StarrySkyStarFieldDetailUI_ui

