----------------------------
-- Author: Elex
-- Date: 2019-04-11 Thursday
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
local ReviveRankCell_ui = class("ReviveRankCell_ui")

--#ui propertys


--#function
function ReviveRankCell_ui:create(owner, viewType, paramTable)
	local ret = ReviveRankCell_ui.new()
	CustomUtility:LoadUi("ReviveRankLuaCell_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ReviveRankCell_ui:initLang()
end

function ReviveRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ReviveRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ReviveRankCell_ui

