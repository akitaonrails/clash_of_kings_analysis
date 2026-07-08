----------------------------
-- Author: Elex
-- Date: 2018-10-15 Monday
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
local LongjingInfoLabelCell_ui = class("LongjingInfoLabelCell_ui")

--#ui propertys


--#function
function LongjingInfoLabelCell_ui:create(owner, viewType, paramTable)
	local ret = LongjingInfoLabelCell_ui.new()
	CustomUtility:LoadUi("LongjingInfoLabelCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function LongjingInfoLabelCell_ui:initLang()
end

function LongjingInfoLabelCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LongjingInfoLabelCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return LongjingInfoLabelCell_ui

