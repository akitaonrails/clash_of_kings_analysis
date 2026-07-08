----------------------------
-- Author: Elex
-- Date: 2022-11-19 Saturday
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
local HeroRecruitResultCell100_ui = class("HeroRecruitResultCell100_ui")

--#ui propertys


--#function
function HeroRecruitResultCell100_ui:create(owner, viewType, paramTable)
	local ret = HeroRecruitResultCell100_ui.new()
	CustomUtility:LoadUi("HeroRecruitResultCell100.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroRecruitResultCell100_ui:initLang()
end

function HeroRecruitResultCell100_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroRecruitResultCell100_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HeroRecruitResultCell100_ui

