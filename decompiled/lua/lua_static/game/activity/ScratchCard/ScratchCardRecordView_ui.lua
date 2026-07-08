----------------------------
-- Author: Elex
-- Date: 2023-08-24 Thursday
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
local ScratchCardRecordView_ui = class("ScratchCardRecordView_ui")

--#ui propertys


--#function
function ScratchCardRecordView_ui:create(owner, viewType, paramTable)
	local ret = ScratchCardRecordView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("ScratchCardRecordView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ScratchCardRecordView_ui:initLang()
	LabelSmoker:setText(self.m_tRewardlb, "6000038")
	LabelSmoker:setText(self.m_labelTitle, "52655201")
end

function ScratchCardRecordView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ScratchCardRecordView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ScratchCardRecordView_ui:onLeftBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftBtnClick", pSender, event)
end

function ScratchCardRecordView_ui:onRightBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightBtnClick", pSender, event)
end

function ScratchCardRecordView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

function ScratchCardRecordView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

return ScratchCardRecordView_ui

