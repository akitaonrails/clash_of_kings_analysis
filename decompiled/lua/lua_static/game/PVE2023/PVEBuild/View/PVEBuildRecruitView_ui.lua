----------------------------
-- Author: Elex
-- Date: 2023-12-07 Thursday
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
local PVEBuildRecruitView_ui = class("PVEBuildRecruitView_ui")

--#ui propertys


--#function
function PVEBuildRecruitView_ui:create(owner, viewType, paramTable)
	local ret = PVEBuildRecruitView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PVEBuildRecruitView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PVEBuildRecruitView_ui:initLang()
end

function PVEBuildRecruitView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVEBuildRecruitView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVEBuildRecruitView_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function PVEBuildRecruitView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function PVEBuildRecruitView_ui:onClickRecruiment(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRecruiment", pSender, event)
end

return PVEBuildRecruitView_ui

