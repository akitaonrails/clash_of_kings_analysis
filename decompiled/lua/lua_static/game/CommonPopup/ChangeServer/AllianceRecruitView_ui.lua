----------------------------
-- Author: Elex
-- Date: 2019-01-29 Tuesday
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
local AllianceRecruitView_ui = class("AllianceRecruitView_ui")

--#ui propertys


--#function
function AllianceRecruitView_ui:create(owner, viewType, paramTable)
	local ret = AllianceRecruitView_ui.new()
	CustomUtility:LoadUi("AllianceRecruitView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceRecruitView_ui:initLang()
end

function AllianceRecruitView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceRecruitView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceRecruitView_ui:onClickBtnTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTip", pSender, event)
end

function AllianceRecruitView_ui:onClickPublish(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPublish", pSender, event)
end

return AllianceRecruitView_ui

