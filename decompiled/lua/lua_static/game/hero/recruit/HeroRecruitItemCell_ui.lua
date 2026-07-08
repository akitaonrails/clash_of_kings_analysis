----------------------------
-- Author: Elex
-- Date: 2022-06-08 Wednesday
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
local HeroRecruitItemCell_ui = class("HeroRecruitItemCell_ui")

--#ui propertys


--#function
function HeroRecruitItemCell_ui:create(owner, viewType, paramTable)
	local ret = HeroRecruitItemCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HeroRecruitItemCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroRecruitItemCell_ui:initLang()
end

function HeroRecruitItemCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroRecruitItemCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HeroRecruitItemCell_ui

