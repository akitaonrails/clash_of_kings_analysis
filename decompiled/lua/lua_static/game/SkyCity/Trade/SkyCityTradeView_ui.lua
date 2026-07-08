----------------------------
-- Author: Elex
-- Date: 2024-06-24 Monday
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
local SkyCityTradeView_ui = class("SkyCityTradeView_ui")

--#ui propertys


--#function
function SkyCityTradeView_ui:create(owner, viewType, paramTable)
	local ret = SkyCityTradeView_ui.new()
	CustomUtility:DoRes(307, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SkyCityTradeView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCityTradeView_ui:initLang()
	LabelSmoker:setText(self.m_lbKingdom, "105300")
	LabelSmoker:setText(self.m_lbName, "52525553")
	LabelSmoker:setText(self.m_lbContent, "160252")
	LabelSmoker:setText(self.m_lb2, "52691706")
	LabelSmoker:setText(self.m_titleTxt, "52691704")
	ButtonSmoker:setText(self.m_btnSearch, "146374")
	ButtonSmoker:setText(self.m_btnSend, "105302")
end

function SkyCityTradeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityTradeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCityTradeView_ui:onClickPaste(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPaste", pSender, event)
end

function SkyCityTradeView_ui:onClickSearch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSearch", pSender, event)
end

function SkyCityTradeView_ui:onBtnItemGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnItemGet", pSender, event)
end

function SkyCityTradeView_ui:onClickSend(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSend", pSender, event)
end

function SkyCityTradeView_ui:onClickFAQ(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFAQ", pSender, event)
end

function SkyCityTradeView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

return SkyCityTradeView_ui

