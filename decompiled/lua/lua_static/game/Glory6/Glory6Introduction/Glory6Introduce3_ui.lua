----------------------------
-- Author: Elex
-- Date: 2017-04-18 20:08:14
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
local Glory6Introduce3_ui = class("Glory6Introduce3_ui")

--#ui propertys


--#function
function Glory6Introduce3_ui:create(owner, viewType)
	local ret = Glory6Introduce3_ui.new()
	CustomUtility:DoRes(204, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("Glory6Introduce3.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Glory6Introduce3_ui:initLang()
end

function Glory6Introduce3_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Glory6Introduce3_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Glory6Introduce3_ui:onArmyBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onArmyBtn1", pSender, event)
end

function Glory6Introduce3_ui:onArmyBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onArmyBtn2", pSender, event)
end

function Glory6Introduce3_ui:onArmyBtn3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onArmyBtn3", pSender, event)
end

function Glory6Introduce3_ui:onArmyBtn4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onArmyBtn4", pSender, event)
end

function Glory6Introduce3_ui:onReturnBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnBtnClick", pSender, event)
end

return Glory6Introduce3_ui

