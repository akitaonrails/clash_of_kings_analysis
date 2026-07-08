----------------------------
-- Author: Elex
-- Date: 2018-04-08 Sunday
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
local ToNewServerChooseView_ui = class("ToNewServerChooseView_ui")

--#ui propertys


--#function
function ToNewServerChooseView_ui:create(owner, viewType)
	local ret = ToNewServerChooseView_ui.new()
	CustomUtility:DoRes(310, true)
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(509, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("ToNewServerChooseView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ToNewServerChooseView_ui:initLang()
end

function ToNewServerChooseView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ToNewServerChooseView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ToNewServerChooseView_ui:onNewBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNewBtnClick", pSender, event)
end

function ToNewServerChooseView_ui:onOldBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOldBtnClick", pSender, event)
end

return ToNewServerChooseView_ui

