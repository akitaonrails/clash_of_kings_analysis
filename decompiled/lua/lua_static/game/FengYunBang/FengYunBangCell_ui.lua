----------------------------
-- Author: Elex
-- Date: 2021-08-30 Monday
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
local FengYunBangCell_ui = class("FengYunBangCell_ui")

--#ui propertys


--#function
function FengYunBangCell_ui:create(owner, viewType, paramTable)
	local ret = FengYunBangCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("FengYunBangCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FengYunBangCell_ui:initLang()
end

function FengYunBangCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FengYunBangCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FengYunBangCell_ui

