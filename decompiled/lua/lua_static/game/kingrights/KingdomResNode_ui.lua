----------------------------
-- Author: Elex
-- Date: 2026-05-12 Tuesday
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
local KingdomResNode_ui = class("KingdomResNode_ui")

--#ui propertys


--#function
function KingdomResNode_ui:create(owner, viewType, paramTable)
	local ret = KingdomResNode_ui.new()
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("KingdomResNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingdomResNode_ui:initLang()
end

function KingdomResNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingdomResNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingdomResNode_ui:onAllotClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAllotClick", pSender, event)
end

function KingdomResNode_ui:onAllotRecordClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAllotRecordClick", pSender, event)
end

return KingdomResNode_ui

