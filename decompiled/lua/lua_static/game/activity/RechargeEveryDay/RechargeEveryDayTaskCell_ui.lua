----------------------------
-- Author: Elex
-- Date: 2019-12-25 Wednesday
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
local RechargeEveryDayTaskCell_ui = class("RechargeEveryDayTaskCell_ui")

--#ui propertys


--#function
function RechargeEveryDayTaskCell_ui:create(owner, viewType, paramTable)
	local ret = RechargeEveryDayTaskCell_ui.new()
	CustomUtility:LoadUi("RechargeEveryDayTaskCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RechargeEveryDayTaskCell_ui:initLang()
end

function RechargeEveryDayTaskCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RechargeEveryDayTaskCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RechargeEveryDayTaskCell_ui:onGetButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetButtonClick", pSender, event)
end

function RechargeEveryDayTaskCell_ui:onClickBtnGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGo", pSender, event)
end

return RechargeEveryDayTaskCell_ui

