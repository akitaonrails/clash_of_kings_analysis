----------------------------
-- Author: Elex
-- Date: 2019-06-14 Friday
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
local FestivalActKingdomTransNode_ui = class("FestivalActKingdomTransNode_ui")

--#ui propertys


--#function
function FestivalActKingdomTransNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActKingdomTransNode_ui.new()
	CustomUtility:LoadUi("FestivalActKingdomTransNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActKingdomTransNode_ui:initLang()
end

function FestivalActKingdomTransNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActKingdomTransNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActKingdomTransNode_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

return FestivalActKingdomTransNode_ui

