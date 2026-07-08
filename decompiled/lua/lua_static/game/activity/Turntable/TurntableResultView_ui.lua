----------------------------
-- Author: Elex
-- Date: 2019-04-09 Tuesday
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
local TurntableResultView_ui = class("TurntableResultView_ui")

--#ui propertys


--#function
function TurntableResultView_ui:create(owner, viewType, paramTable)
	local ret = TurntableResultView_ui.new()
	CustomUtility:DoRes(310, true)
	CustomUtility:LoadUi("TurntableResultView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TurntableResultView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "169846")
end

function TurntableResultView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TurntableResultView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TurntableResultView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

return TurntableResultView_ui

