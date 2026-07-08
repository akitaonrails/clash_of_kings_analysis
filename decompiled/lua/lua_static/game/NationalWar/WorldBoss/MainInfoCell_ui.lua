----------------------------
-- Author: Elex
-- Date: 2019-12-05 Thursday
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
local MainInfoCell_ui = class("MainInfoCell_ui")

--#ui propertys


--#function
function MainInfoCell_ui:create(owner, viewType, paramTable)
	local ret = MainInfoCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("WorldBossMainInfoCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MainInfoCell_ui:initLang()
end

function MainInfoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MainInfoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return MainInfoCell_ui

