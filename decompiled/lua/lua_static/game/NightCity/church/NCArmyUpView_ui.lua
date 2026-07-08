----------------------------
-- Author: Elex
-- Date: 2021-07-06 Tuesday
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
local NCArmyUpView_ui = class("NCArmyUpView_ui")

--#ui propertys


--#function
function NCArmyUpView_ui:create(owner, viewType, paramTable)
	local ret = NCArmyUpView_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("NCArmyUpView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NCArmyUpView_ui:initLang()
	LabelSmoker:setText(self.txt_strenthBtn, "52226987")
	LabelSmoker:setText(self.m_blessEffect, "52226981")
	LabelSmoker:setText(self.m_nameLabel, "52226987")
	MarqueeSmoker:setText(self.m_btnLabel, "52226979")
end

function NCArmyUpView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCArmyUpView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NCArmyUpView_ui:onClickSrenth(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSrenth", pSender, event)
end

function NCArmyUpView_ui:onClickAddResource(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAddResource", pSender, event)
end

function NCArmyUpView_ui:onClickBless(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBless", pSender, event)
end

function NCArmyUpView_ui:onClickUseExpItem(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUseExpItem", pSender, event)
end

return NCArmyUpView_ui

