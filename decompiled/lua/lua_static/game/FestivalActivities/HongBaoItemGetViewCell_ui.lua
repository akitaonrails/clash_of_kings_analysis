----------------------------
-- Author: Elex
-- Date: 2019-08-15 Thursday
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
local HongBaoItemGetViewCell_ui = class("HongBaoItemGetViewCell_ui")

--#ui propertys


--#function
function HongBaoItemGetViewCell_ui:create(owner, viewType, paramTable)
	local ret = HongBaoItemGetViewCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("HongBaoItemGetViewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HongBaoItemGetViewCell_ui:initLang()
	LabelSmoker:setText(self.m_luckyTxt, "160260")
end

function HongBaoItemGetViewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HongBaoItemGetViewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HongBaoItemGetViewCell_ui

