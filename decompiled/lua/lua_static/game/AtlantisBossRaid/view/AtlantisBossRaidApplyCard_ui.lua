----------------------------
-- Author: Elex
-- Date: 2022-12-21 Wednesday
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
local AtlantisBossRaidApplyCard_ui = class("AtlantisBossRaidApplyCard_ui")

--#ui propertys


--#function
function AtlantisBossRaidApplyCard_ui:create(owner, viewType, paramTable)
	local ret = AtlantisBossRaidApplyCard_ui.new()
	CustomUtility:LoadUi("AtlantisBossRaidApplyCard.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AtlantisBossRaidApplyCard_ui:initLang()
end

function AtlantisBossRaidApplyCard_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AtlantisBossRaidApplyCard_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AtlantisBossRaidApplyCard_ui

