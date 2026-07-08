----------------------------
-- Author: Elex
-- Date: 2025-04-07 Monday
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
local RechargeEveryDayNSView_ui = class("RechargeEveryDayNSView_ui")

--#ui propertys


--#function
function RechargeEveryDayNSView_ui:create(owner, viewType, paramTable)
	local ret = RechargeEveryDayNSView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("RechargeEveryDayNSView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RechargeEveryDayNSView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "9461029")
end

function RechargeEveryDayNSView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RechargeEveryDayNSView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RechargeEveryDayNSView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

return RechargeEveryDayNSView_ui

