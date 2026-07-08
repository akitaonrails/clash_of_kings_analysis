----------------------------
-- Author: Elex
-- Date: 2025-03-10 Monday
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
local RamadanTheme2024BPView_ui = class("RamadanTheme2024BPView_ui")

--#ui propertys


--#function
function RamadanTheme2024BPView_ui:create(owner, viewType, paramTable)
	local ret = RamadanTheme2024BPView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("RamadanTheme2024BPView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RamadanTheme2024BPView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF67, "52665627")
	LabelSmoker:setText(self.m_pLabelTTF68, "52665628")
	LabelSmoker:setText(self.m_pLabelTTF69, "52665629")
	LabelSmoker:setText(self.m_lbDesc1, "52665626")
	LabelSmoker:setText(self.m_labelTitle, "350236")
end

function RamadanTheme2024BPView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RamadanTheme2024BPView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RamadanTheme2024BPView_ui:onClickBtnBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBuy", pSender, event)
end

function RamadanTheme2024BPView_ui:onClickBtnBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBuy", pSender, event)
end

function RamadanTheme2024BPView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function RamadanTheme2024BPView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function RamadanTheme2024BPView_ui:onGetAllClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetAllClick", pSender, event)
end

return RamadanTheme2024BPView_ui

