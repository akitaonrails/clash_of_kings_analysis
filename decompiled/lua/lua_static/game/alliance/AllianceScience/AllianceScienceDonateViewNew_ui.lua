----------------------------
-- Author: Elex
-- Date: 2026-04-28 Tuesday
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
local AllianceScienceDonateViewNew_ui = class("AllianceScienceDonateViewNew_ui")

--#ui propertys


--#function
function AllianceScienceDonateViewNew_ui:create(owner, viewType, paramTable)
	local ret = AllianceScienceDonateViewNew_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("AllianceScienceDonateViewNew.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceScienceDonateViewNew_ui:initLang()
	LabelSmoker:setText(self.m_title1, "53142865")
	LabelSmoker:setText(self.m_noticeLabel, "115805")
end

function AllianceScienceDonateViewNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceScienceDonateViewNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceScienceDonateViewNew_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function AllianceScienceDonateViewNew_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function AllianceScienceDonateViewNew_ui:onClickGold(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGold", pSender, event)
end

function AllianceScienceDonateViewNew_ui:onClickFree(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFree", pSender, event)
end

function AllianceScienceDonateViewNew_ui:onClickRec(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRec", pSender, event)
end

return AllianceScienceDonateViewNew_ui

