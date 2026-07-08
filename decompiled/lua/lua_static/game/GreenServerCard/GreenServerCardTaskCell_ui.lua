----------------------------
-- Author: Elex
-- Date: 2026-06-11 Thursday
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
local GreenServerCardTaskCell_ui = class("GreenServerCardTaskCell_ui")

--#ui propertys


--#function
function GreenServerCardTaskCell_ui:create(owner, viewType, paramTable)
	local ret = GreenServerCardTaskCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("GreenServerCardTaskCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GreenServerCardTaskCell_ui:initLang()
	ButtonSmoker:setText(self.m_gotoBtn, "106228")
end

function GreenServerCardTaskCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GreenServerCardTaskCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GreenServerCardTaskCell_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

return GreenServerCardTaskCell_ui

