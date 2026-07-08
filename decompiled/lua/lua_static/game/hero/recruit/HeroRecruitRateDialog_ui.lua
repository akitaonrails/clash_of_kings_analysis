----------------------------
-- Author: Elex
-- Date: 2021-05-25 Tuesday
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
local HeroRecruitRateDialog_ui = class("HeroRecruitRateDialog_ui")

--#ui propertys


--#function
function HeroRecruitRateDialog_ui:create(owner, viewType, paramTable)
	local ret = HeroRecruitRateDialog_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("HeroRecruitRateDialog.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroRecruitRateDialog_ui:initLang()
end

function HeroRecruitRateDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroRecruitRateDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HeroRecruitRateDialog_ui

