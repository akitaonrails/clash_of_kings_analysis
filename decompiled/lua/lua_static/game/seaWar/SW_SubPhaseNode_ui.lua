----------------------------
-- Author: Elex
-- Date: 2022-05-05 Thursday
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
local SW_SubPhaseNode_ui = class("SW_SubPhaseNode_ui")

--#ui propertys


--#function
function SW_SubPhaseNode_ui:create(owner, viewType, paramTable)
	local ret = SW_SubPhaseNode_ui.new()
	CustomUtility:LoadUi("SW_SubPhaseNode.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SW_SubPhaseNode_ui:initLang()
end

function SW_SubPhaseNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SW_SubPhaseNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SW_SubPhaseNode_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

return SW_SubPhaseNode_ui

