----------------------------
-- Author: Elex
-- Date: 2019-07-10 Wednesday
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
local KingdomTransView_ui = class("KingdomTransView_ui")

--#ui propertys


--#function
function KingdomTransView_ui:create(owner, viewType, paramTable)
	local ret = KingdomTransView_ui.new()
	CustomUtility:LoadUi("KingdomTransView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingdomTransView_ui:initLang()
	LabelSmoker:setText(self.m_btn1Label, "650187")
	LabelSmoker:setText(self.m_btn2Label, "182079")
	LabelSmoker:setText(self.m_btn3Label, "182080")
	LabelSmoker:setText(self.m_titleTxt, "650184")
end

function KingdomTransView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingdomTransView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingdomTransView_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

function KingdomTransView_ui:onClickBtnRankAll(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRankAll", pSender, event)
end

function KingdomTransView_ui:onClickBtnRankLocal(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRankLocal", pSender, event)
end

function KingdomTransView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

return KingdomTransView_ui

