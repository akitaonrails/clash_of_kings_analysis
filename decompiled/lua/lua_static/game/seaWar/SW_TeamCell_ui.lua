----------------------------
-- Author: Elex
-- Date: 2023-10-30 Monday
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
local SW_TeamCell_ui = class("SW_TeamCell_ui")

--#ui propertys


--#function
function SW_TeamCell_ui:create(owner, viewType, paramTable)
	local ret = SW_TeamCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SW_TeamCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SW_TeamCell_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle2, "9711101")
end

function SW_TeamCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SW_TeamCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SW_TeamCell_ui

