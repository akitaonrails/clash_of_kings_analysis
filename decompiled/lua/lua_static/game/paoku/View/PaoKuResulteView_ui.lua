----------------------------
-- Author: Elex
-- Date: 2026-03-17 Tuesday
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
local PaoKuResulteView_ui = class("PaoKuResulteView_ui")

--#ui propertys


--#function
function PaoKuResulteView_ui:create(owner, viewType, paramTable)
	local ret = PaoKuResulteView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PaoKuResulteView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PaoKuResulteView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "103702")
	ButtonSmoker:setText(self.m_btnRetry, "53109984")
end

function PaoKuResulteView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PaoKuResulteView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PaoKuResulteView_ui:onClickRetry(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRetry", pSender, event)
end

return PaoKuResulteView_ui

