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
local RechargeEveryDayView_ui = class("RechargeEveryDayView_ui")

--#ui propertys


--#function
function RechargeEveryDayView_ui:create(owner, viewType, paramTable)
	local ret = RechargeEveryDayView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("RechargeEveryDayView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RechargeEveryDayView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "9461029")
end

function RechargeEveryDayView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RechargeEveryDayView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RechargeEveryDayView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

return RechargeEveryDayView_ui

