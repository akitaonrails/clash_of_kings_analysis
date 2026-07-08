----------------------------
-- Author: Elex
-- Date: 2022-12-05 Monday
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
local FactionKingdomTechRecommentCell_ui = class("FactionKingdomTechRecommentCell_ui")

--#ui propertys


--#function
function FactionKingdomTechRecommentCell_ui:create(owner, viewType, paramTable)
	local ret = FactionKingdomTechRecommentCell_ui.new()
	CustomUtility:LoadUi("FactionKingdomTechRecommentCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FactionKingdomTechRecommentCell_ui:initLang()
end

function FactionKingdomTechRecommentCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionKingdomTechRecommentCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FactionKingdomTechRecommentCell_ui:onSelectChange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectChange", pSender, event)
end

return FactionKingdomTechRecommentCell_ui

