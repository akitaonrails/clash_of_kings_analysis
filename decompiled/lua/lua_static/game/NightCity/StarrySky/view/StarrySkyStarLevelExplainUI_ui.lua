----------------------------
-- Author: Elex
-- Date: 2025-06-10 Tuesday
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
local StarrySkyStarLevelExplainUI_ui = class("StarrySkyStarLevelExplainUI_ui")

--#ui propertys


--#function
function StarrySkyStarLevelExplainUI_ui:create(owner, viewType, paramTable)
	local ret = StarrySkyStarLevelExplainUI_ui.new()
	CustomUtility:LoadUi("NightCityStarryStarLevelExplainUI.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function StarrySkyStarLevelExplainUI_ui:initLang()
end

function StarrySkyStarLevelExplainUI_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StarrySkyStarLevelExplainUI_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StarrySkyStarLevelExplainUI_ui:onCloseButtonClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClicked", pSender, event)
end

return StarrySkyStarLevelExplainUI_ui

