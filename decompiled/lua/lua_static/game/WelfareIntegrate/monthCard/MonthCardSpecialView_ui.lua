----------------------------
-- Author: Elex
-- Date: 2019-11-04 Monday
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
local MonthCardSpecialView_ui = class("MonthCardSpecialView_ui")

--#ui propertys


--#function
function MonthCardSpecialView_ui:create(owner, viewType, paramTable, ccbiName)
	local ret = MonthCardSpecialView_ui.new()
	CustomUtility:LoadUi(ccbiName or "MonthCardSpecialView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MonthCardSpecialView_ui:initLang()
end

function MonthCardSpecialView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MonthCardSpecialView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MonthCardSpecialView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function MonthCardSpecialView_ui:onGetRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetRewardClick", pSender, event)
end

function MonthCardSpecialView_ui:onBuyLibaoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyLibaoClick", pSender, event)
end

return MonthCardSpecialView_ui

