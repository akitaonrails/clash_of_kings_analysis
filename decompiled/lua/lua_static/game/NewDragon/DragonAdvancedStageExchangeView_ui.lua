----------------------------
-- Author: Elex
-- Date: 2018-05-15 Tuesday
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
local DragonAdvancedStageExchangeView_ui = class("DragonAdvancedStageExchangeView_ui")

--#ui propertys


--#function
function DragonAdvancedStageExchangeView_ui:create(owner, viewType)
	local ret = DragonAdvancedStageExchangeView_ui.new()
	CustomUtility:LoadUi("DragonAdvancedStageExchangeView.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonAdvancedStageExchangeView_ui:initLang()
end

function DragonAdvancedStageExchangeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonAdvancedStageExchangeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonAdvancedStageExchangeView_ui:onGoButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoButtonClick", pSender, event)
end

return DragonAdvancedStageExchangeView_ui

