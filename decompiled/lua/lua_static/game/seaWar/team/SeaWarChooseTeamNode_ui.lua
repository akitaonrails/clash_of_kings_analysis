----------------------------
-- Author: Elex
-- Date: 2022-06-16 Thursday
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
local SeaWarChooseTeamNode_ui = class("SeaWarChooseTeamNode_ui")

--#ui propertys


--#function
function SeaWarChooseTeamNode_ui:create(owner, viewType, paramTable)
	local ret = SeaWarChooseTeamNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SeaWarChooseTeamNode.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SeaWarChooseTeamNode_ui:initLang()
end

function SeaWarChooseTeamNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SeaWarChooseTeamNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SeaWarChooseTeamNode_ui

