----------------------------
-- Author: Elex
-- Date: 2018-10-30 Tuesday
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
local SNKMetalSlugMonsterNode_ui = class("SNKMetalSlugMonsterNode_ui")

--#ui propertys


--#function
function SNKMetalSlugMonsterNode_ui:create(owner, viewType, paramTable)
	local ret = SNKMetalSlugMonsterNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SNKMetalSlugMonsterNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SNKMetalSlugMonsterNode_ui:initLang()
end

function SNKMetalSlugMonsterNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SNKMetalSlugMonsterNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SNKMetalSlugMonsterNode_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

return SNKMetalSlugMonsterNode_ui

