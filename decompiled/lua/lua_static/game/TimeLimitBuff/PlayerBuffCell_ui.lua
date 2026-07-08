----------------------------
-- Author: Elex
-- Date: 2020-07-02 Thursday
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
local PlayerBuffCell_ui = class("PlayerBuffCell_ui")

--#ui propertys


--#function
function PlayerBuffCell_ui:create(owner, viewType, paramTable)
	local ret = PlayerBuffCell_ui.new()
	CustomUtility:LoadUi("PlayerBuffCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PlayerBuffCell_ui:initLang()
	LabelSmoker:setText(self.m_lbl3, "624919")
end

function PlayerBuffCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PlayerBuffCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return PlayerBuffCell_ui

