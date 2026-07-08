----------------------------
-- Author: Elex
-- Date: 2026-01-13 Tuesday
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
local FestivalSignInVBRewardCell_ui = class("FestivalSignInVBRewardCell_ui")

--#ui propertys


--#function
function FestivalSignInVBRewardCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalSignInVBRewardCell_ui.new()
	CustomUtility:LoadUi("FestivalSignInVBRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalSignInVBRewardCell_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF50, "164236")
end

function FestivalSignInVBRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalSignInVBRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FestivalSignInVBRewardCell_ui

