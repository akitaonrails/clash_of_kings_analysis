----------------------------
-- Author: Elex
-- Date: 2023-10-16 Monday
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
local PVETouchTipsCell_ui = class("PVETouchTipsCell_ui")

--#ui propertys


--#function
function PVETouchTipsCell_ui:create(owner, viewType, paramTable)
	local ret = PVETouchTipsCell_ui.new()
	CustomUtility:LoadUi("PVETouchTipsCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PVETouchTipsCell_ui:initLang()
end

function PVETouchTipsCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVETouchTipsCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return PVETouchTipsCell_ui

