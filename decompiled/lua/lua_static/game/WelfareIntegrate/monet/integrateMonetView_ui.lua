----------------------------
-- Author: Elex
-- Date: 2021-12-09 Thursday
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
local integrateMonetView_ui = class("integrateMonetView_ui")

--#ui propertys


--#function
function integrateMonetView_ui:create(owner, viewType, paramTable)
	local ret = integrateMonetView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("integrateMonetView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateMonetView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF60, "52045512")
	ButtonSmoker:setText(self.m_lookBtn, "106228")
	ButtonSmoker:setText(self.m_teamBtn, "52045490")
end

function integrateMonetView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateMonetView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateMonetView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function integrateMonetView_ui:onClickRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRank", pSender, event)
end

function integrateMonetView_ui:onClickSkill(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSkill", pSender, event)
end

function integrateMonetView_ui:onClickLook(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLook", pSender, event)
end

function integrateMonetView_ui:onClickTeam(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTeam", pSender, event)
end

return integrateMonetView_ui

