----------------------------
-- Author: Elex
-- Date: 2023-08-23 Wednesday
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
local FactionKingdomSelectAvatarCell_ui = class("FactionKingdomSelectAvatarCell_ui")

--#ui propertys


--#function
function FactionKingdomSelectAvatarCell_ui:create(owner, viewType, paramTable)
	local ret = FactionKingdomSelectAvatarCell_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FactionKingdomSelectAvatarCell.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FactionKingdomSelectAvatarCell_ui:initLang()
	LabelSmoker:setText(self.m_pLabelActivate, "52145739")
end

function FactionKingdomSelectAvatarCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionKingdomSelectAvatarCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FactionKingdomSelectAvatarCell_ui

