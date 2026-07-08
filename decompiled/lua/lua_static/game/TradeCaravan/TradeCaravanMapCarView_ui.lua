----------------------------
-- Author: Elex
-- Date: 2025-09-29 Monday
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
local TradeCaravanMapCarView_ui = class("TradeCaravanMapCarView_ui")

--#ui propertys


--#function
function TradeCaravanMapCarView_ui:create(owner, viewType, paramTable)
	local ret = TradeCaravanMapCarView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TradeCaravanMapCarView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TradeCaravanMapCarView_ui:initLang()
	ButtonSmoker:setText(self.m_btnDetail, "53")
	ButtonSmoker:setText(self.m_btnAttack, "23")
end

function TradeCaravanMapCarView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TradeCaravanMapCarView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TradeCaravanMapCarView_ui:onClickDetail(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetail", pSender, event)
end

function TradeCaravanMapCarView_ui:onClickAtk(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAtk", pSender, event)
end

function TradeCaravanMapCarView_ui:onClickHead(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHead", pSender, event)
end

return TradeCaravanMapCarView_ui

