----------------------------
-- Author: Elex
-- Date: 2018-03-01 Thursday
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
local AllianceLegendMemberRankCell_ui = class("AllianceLegendMemberRankCell_ui")

--#ui propertys


--#function
function AllianceLegendMemberRankCell_ui:create(owner, viewType)
	local ret = AllianceLegendMemberRankCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("AllianceLegendMemberRankCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceLegendMemberRankCell_ui:initLang()
end

function AllianceLegendMemberRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceLegendMemberRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AllianceLegendMemberRankCell_ui

