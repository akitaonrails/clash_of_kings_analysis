----------------------------
-- Author: Elex
-- Date: 2025-07-23 Wednesday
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
local StarrySkyLevelUpUI_ui = class("StarrySkyLevelUpUI_ui")

--#ui propertys


--#function
function StarrySkyLevelUpUI_ui:create(owner, viewType, paramTable)
	local ret = StarrySkyLevelUpUI_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("NightCityStarrySkyLevelUpUI.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function StarrySkyLevelUpUI_ui:initLang()
end

function StarrySkyLevelUpUI_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StarrySkyLevelUpUI_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StarrySkyLevelUpUI_ui:onReturnButtonClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClicked", pSender, event)
end

function StarrySkyLevelUpUI_ui:onHelpClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClicked", pSender, event)
end

function StarrySkyLevelUpUI_ui:onLevelUpClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLevelUpClicked", pSender, event)
end

function StarrySkyLevelUpUI_ui:onAdvanceClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAdvanceClicked", pSender, event)
end

return StarrySkyLevelUpUI_ui

