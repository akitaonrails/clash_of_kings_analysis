----------------------------
-- Author: Elex
-- Date: 2021-03-11 Thursday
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
local PveMapNode_v2_ui = class("PveMapNode_v2_ui")

--#ui propertys


--#function
function PveMapNode_v2_ui:create(owner, viewType, paramTable)
	local ret = PveMapNode_v2_ui.new()
	CustomUtility:DoRes(10, true)
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("PveMapNode_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PveMapNode_v2_ui:initLang()
end

function PveMapNode_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PveMapNode_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PveMapNode_v2_ui:onBoxClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBoxClick", pSender, event)
end

function PveMapNode_v2_ui:onCityClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCityClick", pSender, event)
end

return PveMapNode_v2_ui

