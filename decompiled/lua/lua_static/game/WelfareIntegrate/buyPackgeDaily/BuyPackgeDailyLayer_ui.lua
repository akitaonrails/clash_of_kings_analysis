----------------------------
-- Author: Elex
-- Date: 2020-06-18 Thursday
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
local BuyPackgeDailyLayer_ui = class("BuyPackgeDailyLayer_ui")

--#ui propertys


--#function
function BuyPackgeDailyLayer_ui:create(owner, viewType, paramTable)
	local ret = BuyPackgeDailyLayer_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("BuyPackgeDailyLayer.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BuyPackgeDailyLayer_ui:initLang()
	LabelSmoker:setText(self.m_headText, "9461260")
	LabelSmoker:setText(self.m_PreviewTxt, "350405")
	LabelSmoker:setText(self.m_pLabelGetFree, "137702")
	LabelSmoker:setText(self.m_buyOverTxt, "9461267")
	LabelSmoker:setText(self.m_bottomDesTxt, "9461295")
	MarqueeSmoker:setText(self.m_desLabel, "9461261")
end

function BuyPackgeDailyLayer_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BuyPackgeDailyLayer_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BuyPackgeDailyLayer_ui:onBtnBoxPreview(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnBoxPreview", pSender, event)
end

function BuyPackgeDailyLayer_ui:onBtnPreview(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnPreview", pSender, event)
end

function BuyPackgeDailyLayer_ui:onFreeBoxBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFreeBoxBtn", pSender, event)
end

function BuyPackgeDailyLayer_ui:onClickBtnBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBuy", pSender, event)
end

function BuyPackgeDailyLayer_ui:onShowDesBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShowDesBtn", pSender, event)
end

return BuyPackgeDailyLayer_ui

