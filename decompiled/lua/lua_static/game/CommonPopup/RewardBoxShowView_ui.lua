----------------------------
-- Author: Elex
-- Date: 2026-01-20 Tuesday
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
local RewardBoxShowView_ui = class("RewardBoxShowView_ui")

--#ui propertys


--#function
function RewardBoxShowView_ui:create(owner, viewType, paramTable)
	local ret = RewardBoxShowView_ui.new()
	CustomUtility:LoadUi("RewardBoxShowView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RewardBoxShowView_ui:initLang()
end

function RewardBoxShowView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RewardBoxShowView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return RewardBoxShowView_ui

