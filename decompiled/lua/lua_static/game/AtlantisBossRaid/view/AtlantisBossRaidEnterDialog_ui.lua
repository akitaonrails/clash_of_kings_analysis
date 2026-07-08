----------------------------
-- Author: Elex
-- Date: 2022-12-14 Wednesday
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
local AtlantisBossRaidEnterDialog_ui = class("AtlantisBossRaidEnterDialog_ui")

--#ui propertys


--#function
function AtlantisBossRaidEnterDialog_ui:create(owner, viewType, paramTable)
	local ret = AtlantisBossRaidEnterDialog_ui.new()
	CustomUtility:LoadUi("AtlantisBossRaidEnterDialog.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AtlantisBossRaidEnterDialog_ui:initLang()
end

function AtlantisBossRaidEnterDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AtlantisBossRaidEnterDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AtlantisBossRaidEnterDialog_ui:onClickBtnOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOK", pSender, event)
end

function AtlantisBossRaidEnterDialog_ui:onClickBtnCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnCancel", pSender, event)
end

return AtlantisBossRaidEnterDialog_ui

