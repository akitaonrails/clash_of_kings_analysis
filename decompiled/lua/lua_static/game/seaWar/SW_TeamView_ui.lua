----------------------------
-- Author: Elex
-- Date: 2022-05-24 Tuesday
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
local SW_TeamView_ui = class("SW_TeamView_ui")

--#ui propertys


--#function
function SW_TeamView_ui:create(owner, viewType, paramTable)
	local ret = SW_TeamView_ui.new()
	CustomUtility:LoadUi("SW_TeamView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SW_TeamView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "9200774")
	ButtonSmoker:setText(self.m_btnDonate, "164228")
end

function SW_TeamView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SW_TeamView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SW_TeamView_ui:onClickBtnTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTip", pSender, event)
end

function SW_TeamView_ui:onClickBtnDonate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDonate", pSender, event)
end

return SW_TeamView_ui

