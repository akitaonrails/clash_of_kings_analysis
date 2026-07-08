----------------------------
-- Author: Elex
-- Date: 2025-04-09 Wednesday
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
local MonthCardShowView_ui = class("MonthCardShowView_ui")

--#ui propertys


--#function
function MonthCardShowView_ui:create(owner, viewType, paramTable)
	local ret = MonthCardShowView_ui.new()
	CustomUtility:DoRes(310, true)
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("MonthCardShowView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MonthCardShowView_ui:initLang()
end

function MonthCardShowView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MonthCardShowView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MonthCardShowView_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

function MonthCardShowView_ui:onClickBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn2", pSender, event)
end

function MonthCardShowView_ui:onClickBtn3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn3", pSender, event)
end

function MonthCardShowView_ui:onBuyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick", pSender, event)
end

function MonthCardShowView_ui:onClickCloseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCloseBtn", pSender, event)
end

return MonthCardShowView_ui

