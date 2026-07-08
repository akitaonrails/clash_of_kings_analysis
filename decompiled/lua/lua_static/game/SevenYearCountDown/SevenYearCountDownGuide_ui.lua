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
local SevenYearCountDownGuide_ui = class("SevenYearCountDownGuide_ui")

--#ui propertys


--#function
function SevenYearCountDownGuide_ui:create(owner, viewType, paramTable)
	local ret = SevenYearCountDownGuide_ui.new()
	CustomUtility:LoadUi("SevenYearCountDownGuide.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SevenYearCountDownGuide_ui:initLang()
end

function SevenYearCountDownGuide_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SevenYearCountDownGuide_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SevenYearCountDownGuide_ui:onClickBtnEnter(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnEnter", pSender, event)
end

function SevenYearCountDownGuide_ui:onClickBtnBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBox", pSender, event)
end

function SevenYearCountDownGuide_ui:onClickBtnBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBox", pSender, event)
end

function SevenYearCountDownGuide_ui:onClickBtnBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBox", pSender, event)
end

function SevenYearCountDownGuide_ui:onClickBtnBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBox", pSender, event)
end

function SevenYearCountDownGuide_ui:onClickBtnBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBox", pSender, event)
end

function SevenYearCountDownGuide_ui:onClickBtnBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBox", pSender, event)
end

return SevenYearCountDownGuide_ui

