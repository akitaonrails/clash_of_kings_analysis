----------------------------
-- Author: Elex
-- Date: 2019-08-01 Thursday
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
local FestivalActGiftWarBoxPopView_ui = class("FestivalActGiftWarBoxPopView_ui")

--#ui propertys


--#function
function FestivalActGiftWarBoxPopView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActGiftWarBoxPopView_ui.new()
	CustomUtility:DoRes(204, true)
	CustomUtility:LoadUi("FestivalActGiftWarBoxPopView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActGiftWarBoxPopView_ui:initLang()
	LabelSmoker:setText(self.m_itemText4, "102162")
	LabelSmoker:setText(self.m_lbTitle1, "101452")
	LabelSmoker:setText(self.m_lbDesc2, "650338")
	LabelSmoker:setText(self.m_lbTitle, "650337")
	LabelSmoker:setText(self.m_lbBtn, "150273")
end

function FestivalActGiftWarBoxPopView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActGiftWarBoxPopView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActGiftWarBoxPopView_ui:onAttackButton(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAttackButton", pSender, event)
end

function FestivalActGiftWarBoxPopView_ui:onAddAttackTime(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddAttackTime", pSender, event)
end

return FestivalActGiftWarBoxPopView_ui

