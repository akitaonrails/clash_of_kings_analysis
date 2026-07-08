----------------------------
-- Author: Elex
-- Date: 2021-04-21 Wednesday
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
local HeroBPBtnCell_ui = class("HeroBPBtnCell_ui")

--#ui propertys


--#function
function HeroBPBtnCell_ui:create(owner, viewType, paramTable)
	local ret = HeroBPBtnCell_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("HeroBPBtnCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroBPBtnCell_ui:initLang()
end

function HeroBPBtnCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroBPBtnCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HeroBPBtnCell_ui

