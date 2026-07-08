----------------------------
-- Author: Elex
-- Date: 2021-01-12 Tuesday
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
local HonorView_ui = class("HonorView_ui")

--#ui propertys


--#function
function HonorView_ui:create(owner, viewType, paramTable)
	local ret = HonorView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("Honor_HonorView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HonorView_ui:initLang()
	LabelSmoker:setText(self.m_topTitle, "137402")
	LabelSmoker:setText(self.m_titleTxt, "137400")
end

function HonorView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HonorView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HonorView_ui:onClickModel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickModel", pSender, event)
end

function HonorView_ui:onClickFAQ(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFAQ", pSender, event)
end

return HonorView_ui

