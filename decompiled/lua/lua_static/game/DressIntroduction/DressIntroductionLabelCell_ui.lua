----------------------------
-- Author: Elex
-- Date: 2018-03-19 Monday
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
local DressIntroductionLabelCell_ui = class("DressIntroductionLabelCell_ui")

--#ui propertys


--#function
function DressIntroductionLabelCell_ui:create(owner, viewType)
	local ret = DressIntroductionLabelCell_ui.new()
	CustomUtility:LoadUi("DressIntroductionLabelCell.ccbi", ret, owner, false, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DressIntroductionLabelCell_ui:initLang()
end

function DressIntroductionLabelCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DressIntroductionLabelCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DressIntroductionLabelCell_ui

