----------------------------
-- Author: Elex
-- Date: 2020-11-04 Wednesday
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
local KingReturnConfirmView_ui = class("KingReturnConfirmView_ui")

--#ui propertys


--#function
function KingReturnConfirmView_ui:create(owner, viewType, paramTable)
	local ret = KingReturnConfirmView_ui.new()
	CustomUtility:LoadUi("KingReturnConfirmView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingReturnConfirmView_ui:initLang()
	LabelSmoker:setText(self.m_lbTitle, "45005685")
	LabelSmoker:setText(self.m_lbDesc, "45005686")
	ButtonSmoker:setText(self.m_btnGo, "45005687")
end

function KingReturnConfirmView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingReturnConfirmView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingReturnConfirmView_ui:onClickBtnGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGo", pSender, event)
end

function KingReturnConfirmView_ui:onClickBtnCopy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnCopy", pSender, event)
end

return KingReturnConfirmView_ui

