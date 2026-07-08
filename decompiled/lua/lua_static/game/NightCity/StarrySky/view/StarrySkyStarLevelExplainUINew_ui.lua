----------------------------
-- Author: Elex
-- Date: 2025-07-15 Tuesday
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
local StarrySkyStarLevelExplainUINew_ui = class("StarrySkyStarLevelExplainUINew_ui")

--#ui propertys


--#function
function StarrySkyStarLevelExplainUINew_ui:create(owner, viewType, paramTable)
	local ret = StarrySkyStarLevelExplainUINew_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("NightCityStarryStarLevelExplainUINew.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function StarrySkyStarLevelExplainUINew_ui:initLang()
end

function StarrySkyStarLevelExplainUINew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StarrySkyStarLevelExplainUINew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StarrySkyStarLevelExplainUINew_ui:onCloseButtonClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClicked", pSender, event)
end

function StarrySkyStarLevelExplainUINew_ui:onSelectCurrLevel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectCurrLevel", pSender, event)
end

function StarrySkyStarLevelExplainUINew_ui:onSelectLevelInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectLevelInfo", pSender, event)
end

return StarrySkyStarLevelExplainUINew_ui

