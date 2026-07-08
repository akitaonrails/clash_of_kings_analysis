----------------------------
-- Author: Elex
-- Date: 2026-02-06 Friday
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
local AllianceBoxRewardResult_ui = class("AllianceBoxRewardResult_ui")

--#ui propertys


--#function
function AllianceBoxRewardResult_ui:create(owner, viewType, paramTable)
	local ret = AllianceBoxRewardResult_ui.new()
	CustomUtility:LoadUi("AllianceBoxRewardResult.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceBoxRewardResult_ui:initLang()
end

function AllianceBoxRewardResult_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceBoxRewardResult_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AllianceBoxRewardResult_ui

