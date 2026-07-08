----------------------------
-- Author: Elex
-- Date: 2024-07-22 Monday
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
local HeroRecruitPreviewCell_ui = class("HeroRecruitPreviewCell_ui")

--#ui propertys


--#function
function HeroRecruitPreviewCell_ui:create(owner, viewType, paramTable)
	local ret = HeroRecruitPreviewCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HeroRecruitPreviewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroRecruitPreviewCell_ui:initLang()
end

function HeroRecruitPreviewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroRecruitPreviewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HeroRecruitPreviewCell_ui

