----------------------------
-- Author: Elex
-- Date: 2025-03-17 Monday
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
local GreenDragonTipsView_ui = class("GreenDragonTipsView_ui")

--#ui propertys


--#function
function GreenDragonTipsView_ui:create(owner, viewType, paramTable)
	local ret = GreenDragonTipsView_ui.new()
	CustomUtility:DoRes(100, true)
	CustomUtility:LoadUi("GreenDragonTipsView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GreenDragonTipsView_ui:initLang()
	ButtonSmoker:setText(self.m_btn, "164952")
end

function GreenDragonTipsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GreenDragonTipsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GreenDragonTipsView_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return GreenDragonTipsView_ui

