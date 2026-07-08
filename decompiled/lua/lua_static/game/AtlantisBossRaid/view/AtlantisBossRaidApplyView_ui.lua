----------------------------
-- Author: Elex
-- Date: 2023-05-17 Wednesday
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
local AtlantisBossRaidApplyView_ui = class("AtlantisBossRaidApplyView_ui")

--#ui propertys


--#function
function AtlantisBossRaidApplyView_ui:create(owner, viewType, paramTable)
	local ret = AtlantisBossRaidApplyView_ui.new()
	CustomUtility:LoadUi("AtlantisBossRaidApplyView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AtlantisBossRaidApplyView_ui:initLang()
end

function AtlantisBossRaidApplyView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AtlantisBossRaidApplyView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AtlantisBossRaidApplyView_ui:onRefreshClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRefreshClick", pSender, event)
end

function AtlantisBossRaidApplyView_ui:onStartClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onStartClick", pSender, event)
end

return AtlantisBossRaidApplyView_ui

