----------------------------
-- Author: Elex
-- Date: 2018-09-28 Friday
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
local ShuaHaoPingView_ui = class("ShuaHaoPingView_ui")

--#ui propertys


--#function
function ShuaHaoPingView_ui:create(owner, viewType, paramTable)
	local ret = ShuaHaoPingView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(100, true)
	CustomUtility:LoadUi("ShuaHaoPingView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ShuaHaoPingView_ui:initLang()
	LabelSmoker:setText(self.m_msgLabel, "180228")
	LabelSmoker:setText(self.m_pLabelTTF15, "180226")
	ButtonSmoker:setText(self.m_chaPingBtn, "180226")
	ButtonSmoker:setText(self.m_haoPingBtn, "180227")
end

function ShuaHaoPingView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ShuaHaoPingView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ShuaHaoPingView_ui:onChaPingBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onChaPingBtnClick", pSender, event)
end

function ShuaHaoPingView_ui:onHaoPingBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHaoPingBtnClick", pSender, event)
end

function ShuaHaoPingView_ui:onClickCloseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCloseBtn", pSender, event)
end

return ShuaHaoPingView_ui

