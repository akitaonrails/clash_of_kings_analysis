----------------------------
-- Author: Elex
-- Date: 2019-07-02 Tuesday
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
local FavorabilityNode_v2_ui = class("FavorabilityNode_v2_ui")

--#ui propertys


--#function
function FavorabilityNode_v2_ui:create(owner, viewType, paramTable)
	local ret = FavorabilityNode_v2_ui.new()
	CustomUtility:LoadUi("FavorabilityNode_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FavorabilityNode_v2_ui:initLang()
end

function FavorabilityNode_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FavorabilityNode_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FavorabilityNode_v2_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

return FavorabilityNode_v2_ui

