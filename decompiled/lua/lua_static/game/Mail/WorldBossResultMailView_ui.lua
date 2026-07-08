----------------------------
-- Author: Elex
-- Date: 2026-03-26 Thursday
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
local WorldBossResultMailView_ui = class("WorldBossResultMailView_ui")

--#ui propertys


--#function
function WorldBossResultMailView_ui:create(owner, viewType, paramTable)
	local ret = WorldBossResultMailView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(9, true)
	CustomUtility:LoadUi("WorldBossResultMailView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorldBossResultMailView_ui:initLang()
end

function WorldBossResultMailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldBossResultMailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WorldBossResultMailView_ui:onClickBtnReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnReward", pSender, event)
end

function WorldBossResultMailView_ui:onWriteClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onWriteClick", pSender, event)
end

function WorldBossResultMailView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function WorldBossResultMailView_ui:onDeleteClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDeleteClick", pSender, event)
end

function WorldBossResultMailView_ui:onShareClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShareClick", pSender, event)
end

function WorldBossResultMailView_ui:onAddSaveClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddSaveClick", pSender, event)
end

return WorldBossResultMailView_ui

