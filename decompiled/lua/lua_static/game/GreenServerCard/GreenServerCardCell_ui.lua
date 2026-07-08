----------------------------
-- Author: Elex
-- Date: 2026-06-24 Wednesday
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
local GreenServerCardCell_ui = class("GreenServerCardCell_ui")

--#ui propertys


--#function
function GreenServerCardCell_ui:create(owner, viewType, paramTable)
	local ret = GreenServerCardCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("GreenServerCardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GreenServerCardCell_ui:initLang()
	ButtonSmoker:setText(self.m_receiveBtn, "164205")
end

function GreenServerCardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GreenServerCardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GreenServerCardCell_ui:onClickReceive(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReceive", pSender, event)
end

return GreenServerCardCell_ui

