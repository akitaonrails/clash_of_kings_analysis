----------------------------
-- Author: Elex
-- Date: 2017-05-24 10:35:03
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
local DragonWorldCupAllianceMessageView_ui = class("DragonWorldCupAllianceMessageView_ui")

--#ui propertys


--#function
function DragonWorldCupAllianceMessageView_ui:create(owner, viewType)
	local ret = DragonWorldCupAllianceMessageView_ui.new()
	CustomUtility:DoRes(9, true)
	CustomUtility:LoadUi("DragonWorldCupAllianceMessageView.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonWorldCupAllianceMessageView_ui:initLang()
end

function DragonWorldCupAllianceMessageView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonWorldCupAllianceMessageView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonWorldCupAllianceMessageView_ui

