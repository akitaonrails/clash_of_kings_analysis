----------------------------
-- Author: Elex
-- Date: 2025-04-14 Monday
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
local BPPayView_ui = class("BPPayView_ui")

--#ui propertys


--#function
function BPPayView_ui:create(owner, viewType, paramTable)
	local ret = BPPayView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("BPPayView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BPPayView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "664015")
	LabelSmoker:setText(self.m_pLabelTTF53, "102148")
	LabelSmoker:setText(self.m_pLabelTTF54, "102148")
end

function BPPayView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BPPayView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BPPayView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function BPPayView_ui:onClickBtnVip1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnVip1", pSender, event)
end

function BPPayView_ui:onClickBtnVip2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnVip2", pSender, event)
end

return BPPayView_ui

