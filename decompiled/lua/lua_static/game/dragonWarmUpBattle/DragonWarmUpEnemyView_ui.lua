----------------------------
-- Author: Elex
-- Date: 2019-06-14 Friday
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
local DragonWarmUpEnemyView_ui = class("DragonWarmUpEnemyView_ui")

--#ui propertys


--#function
function DragonWarmUpEnemyView_ui:create(owner, viewType, paramTable)
	local ret = DragonWarmUpEnemyView_ui.new()
	CustomUtility:DoRes(512, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("DragonWarmUpEnemyView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonWarmUpEnemyView_ui:initLang()
end

function DragonWarmUpEnemyView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonWarmUpEnemyView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonWarmUpEnemyView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return DragonWarmUpEnemyView_ui

