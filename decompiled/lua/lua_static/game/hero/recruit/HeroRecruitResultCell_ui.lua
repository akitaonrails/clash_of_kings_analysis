----------------------------
-- Author: Elex
-- Date: 2022-11-16 Wednesday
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
local HeroRecruitResultCell_ui = class("HeroRecruitResultCell_ui")

--#ui propertys


--#function
function HeroRecruitResultCell_ui:create(owner, viewType, paramTable)
	local ret = HeroRecruitResultCell_ui.new()
	CustomUtility:LoadUi("HeroRecruitResultCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroRecruitResultCell_ui:initLang()
end

function HeroRecruitResultCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroRecruitResultCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HeroRecruitResultCell_ui

