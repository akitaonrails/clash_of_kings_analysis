----------------------------
-- Author: Elex
-- Date: 2019-03-16 Saturday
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
local Glory6Introduce4_ui = class("Glory6Introduce4_ui")

--#ui propertys


--#function
function Glory6Introduce4_ui:create(owner, viewType, paramTable)
	local ret = Glory6Introduce4_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(200, true)
	CustomUtility:DoRes(510, true)
	CustomUtility:LoadUi("Glory6Introduce4.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Glory6Introduce4_ui:initLang()
end

function Glory6Introduce4_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Glory6Introduce4_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Glory6Introduce4_ui:onIntroBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onIntroBtnClick", pSender, event)
end

function Glory6Introduce4_ui:onReturnBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnBtnClick", pSender, event)
end

return Glory6Introduce4_ui

