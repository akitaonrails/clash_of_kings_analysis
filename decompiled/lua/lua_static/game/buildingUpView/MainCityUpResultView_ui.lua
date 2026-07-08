----------------------------
-- Author: Elex
-- Date: 2019-03-06 Wednesday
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
local MainCityUpResultView_ui = class("MainCityUpResultView_ui")

--#ui propertys


--#function
function MainCityUpResultView_ui:create(owner, viewType, paramTable)
	local ret = MainCityUpResultView_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(504, true)
	CustomUtility:LoadUi("MainCityUpResultView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MainCityUpResultView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF11, "9700460")
	LabelSmoker:setText(self.m_labelExp, "107509")
	LabelSmoker:setText(self.m_labelPower, "107510")
	LabelSmoker:setText(self.m_labelTitle, "9700459")
	ButtonSmoker:setText(self.m_btn, "110031")
end

function MainCityUpResultView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MainCityUpResultView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MainCityUpResultView_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return MainCityUpResultView_ui

