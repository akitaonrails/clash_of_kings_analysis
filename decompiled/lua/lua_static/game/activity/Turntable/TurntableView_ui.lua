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
local TurntableView_ui = class("TurntableView_ui")

--#ui propertys


--#function
function TurntableView_ui:create(owner, viewType, paramTable)
	local ret = TurntableView_ui.new()
	CustomUtility:DoRes(310, true)
	CustomUtility:LoadUi("TurntableView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TurntableView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "560001")
	LabelSmoker:setText(self.m_labelDes, "560002")
	LabelSmoker:setText(self.m_labelTotal, "560029")
	LabelSmoker:setText(self.m_labelRevive, "560030")
	LabelSmoker:setText(self.m_labelDrawTitle, "560004")
	ButtonSmoker:setText(self.m_btnRecord, "560007")
end

function TurntableView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TurntableView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TurntableView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function TurntableView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function TurntableView_ui:onClickBtnDraw(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDraw", pSender, event)
end

function TurntableView_ui:onClickBtnRecord(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRecord", pSender, event)
end

return TurntableView_ui

