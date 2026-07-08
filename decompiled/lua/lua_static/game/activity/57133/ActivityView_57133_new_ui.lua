----------------------------
-- Author: Elex
-- Date: 2017-04-25 22:27:20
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
local ActivityView_57133_new_ui = class("ActivityView_57133_new_ui")

--#ui propertys


--#function
function ActivityView_57133_new_ui:create(owner, viewType)
	local ret = ActivityView_57133_new_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("ActivityView_57133_new.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityView_57133_new_ui:initLang()
end

function ActivityView_57133_new_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityView_57133_new_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityView_57133_new_ui:onArrowBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onArrowBtnClick", pSender, event)
end

function ActivityView_57133_new_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function ActivityView_57133_new_ui:onClickBuyBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuyBtn1", pSender, event)
end

function ActivityView_57133_new_ui:onClickBuyBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuyBtn2", pSender, event)
end

return ActivityView_57133_new_ui

