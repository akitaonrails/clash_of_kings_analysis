----------------------------
-- Author: Elex
-- Date: 2025-06-19 Thursday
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
local FestivalSignInRewardCell_ui = class("FestivalSignInRewardCell_ui")

--#ui propertys


--#function
function FestivalSignInRewardCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalSignInRewardCell_ui.new()
	CustomUtility:LoadUi("FestivalSignInRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalSignInRewardCell_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF50, "164236")
end

function FestivalSignInRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalSignInRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FestivalSignInRewardCell_ui

