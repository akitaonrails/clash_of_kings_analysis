----------------------------
-- Author: Elex
-- Date: 2021-06-29 Tuesday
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
local SevenYearCountDownPost_ui = class("SevenYearCountDownPost_ui")

--#ui propertys


--#function
function SevenYearCountDownPost_ui:create(owner, viewType, paramTable)
	local ret = SevenYearCountDownPost_ui.new()
	CustomUtility:LoadUi("SevenYearCountDownPost.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SevenYearCountDownPost_ui:initLang()
	LabelSmoker:setText(self.m_lb1, "690144")
	ButtonSmoker:setText(self.m_shareBtn, "107098")
end

function SevenYearCountDownPost_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SevenYearCountDownPost_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SevenYearCountDownPost_ui:onClickShare(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShare", pSender, event)
end

function SevenYearCountDownPost_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return SevenYearCountDownPost_ui

