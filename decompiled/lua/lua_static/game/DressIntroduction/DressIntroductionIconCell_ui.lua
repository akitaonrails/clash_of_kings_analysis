----------------------------
-- Author: Elex
-- Date: 2018-01-24 Wednesday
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
local DressIntroductionIconCell_ui = class("DressIntroductionIconCell_ui")

--#ui propertys


--#function
function DressIntroductionIconCell_ui:create(owner, viewType)
	local ret = DressIntroductionIconCell_ui.new()
	CustomUtility:LoadUi("DressIntroductionIconCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DressIntroductionIconCell_ui:initLang()
end

function DressIntroductionIconCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DressIntroductionIconCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DressIntroductionIconCell_ui

