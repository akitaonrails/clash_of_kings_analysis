----------------------------
-- Author: Elex
-- Date: 2018-01-16 Tuesday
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
local productionSoldierView_ui = class("productionSoldierView_ui")

--#ui propertys


--#function
function productionSoldierView_ui:create(owner, viewType)
	local ret = productionSoldierView_ui.new()
	--CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("productionSoldierViewForLua.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function productionSoldierView_ui:initLang()
end

function productionSoldierView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function productionSoldierView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function productionSoldierView_ui:onReduceClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReduceClick", pSender, event)
end

function productionSoldierView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function productionSoldierView_ui:onImmediateBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onImmediateBtnClick", pSender, event)
end

function productionSoldierView_ui:onTrainBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTrainBtnClick", pSender, event)
end

function productionSoldierView_ui:onInfoBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInfoBtnClick", pSender, event)
end

function productionSoldierView_ui:onFortHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFortHelpClick", pSender, event)
end

function productionSoldierView_ui:onClearCDClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClearCDClick", pSender, event)
end

return productionSoldierView_ui

