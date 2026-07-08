----------------------------
-- Author: Elex
-- Date: 2019-12-02 Monday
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
local AllianceDuelAllianceInfoCell_ui = class("AllianceDuelAllianceInfoCell_ui")

--#ui propertys


--#function
function AllianceDuelAllianceInfoCell_ui:create(owner, viewType, paramTable)
	local ret = AllianceDuelAllianceInfoCell_ui.new()
	CustomUtility:LoadUi("AllianceDuelAllianceInfoCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceDuelAllianceInfoCell_ui:initLang()
end

function AllianceDuelAllianceInfoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceDuelAllianceInfoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AllianceDuelAllianceInfoCell_ui

