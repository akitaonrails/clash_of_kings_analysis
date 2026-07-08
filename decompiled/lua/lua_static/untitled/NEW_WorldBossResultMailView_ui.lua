----------------------------
-- Author: Elex
-- Date: 2026-03-02 Monday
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
local NEW_WorldBossResultMailView_ui = class("NEW_WorldBossResultMailView_ui")

--#ui propertys


--#function
function NEW_WorldBossResultMailView_ui:create(owner, viewType, paramTable)
	local ret = NEW_WorldBossResultMailView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("NEW_WorldBossResultMailView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NEW_WorldBossResultMailView_ui:initLang()
end

function NEW_WorldBossResultMailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NEW_WorldBossResultMailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NEW_WorldBossResultMailView_ui:onReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnClick", pSender, event)
end

function NEW_WorldBossResultMailView_ui:onWriteClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onWriteClick", pSender, event)
end

function NEW_WorldBossResultMailView_ui:onDeleteClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDeleteClick", pSender, event)
end

function NEW_WorldBossResultMailView_ui:onShareClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShareClick", pSender, event)
end

function NEW_WorldBossResultMailView_ui:onAddSaveClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddSaveClick", pSender, event)
end

function NEW_WorldBossResultMailView_ui:(pSender, event)
	ButtonSmoker:forwardFunction(self, "", pSender, event)
end

function NEW_WorldBossResultMailView_ui:(pSender, event)
	ButtonSmoker:forwardFunction(self, "", pSender, event)
end

return NEW_WorldBossResultMailView_ui

